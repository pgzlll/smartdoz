import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/medication.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/entities/voice_intent.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/repositories/medication_repository.dart';
import '../../../domain/repositories/reminder_repository.dart';
import '../../../domain/services/voice_readout_policy.dart';
import '../../../domain/usecases/personalization/get_voice_readout_med_ids_use_case.dart';
import '../../../domain/usecases/personalization/watch_voice_readout_med_ids_use_case.dart';
import '../../../domain/usecases/stock/decrement_stock_use_case.dart';
import '../../../services/notification/local_notification_service.dart';
import '../../../services/voice/voice_service.dart';
import 'voice_event.dart';
import 'voice_state.dart';

class VoiceBloc extends Bloc<VoiceEvent, VoiceState> {
  VoiceBloc({
    required VoiceService voiceService,
    required ReminderRepository reminderRepository,
    required MedicationRepository medicationRepository,
    required DecrementStockUseCase decrementStock,
    required LocalNotificationService notificationService,
    required FirebaseAuth firebaseAuth,
    required AuthRepository authRepository,
    required GetVoiceReadoutMedIdsUseCase getVoiceReadoutMedIds,
    required WatchVoiceReadoutMedIdsUseCase watchVoiceReadoutMedIds,
  })  : _voice = voiceService,
        _reminderRepo = reminderRepository,
        _medicationRepo = medicationRepository,
        _decrementStock = decrementStock,
        _notifications = notificationService,
        _auth = firebaseAuth,
        _authRepo = authRepository,
        _getVoiceReadout = getVoiceReadoutMedIds,
        _watchVoiceReadout = watchVoiceReadoutMedIds,
        super(const VoiceInitial()) {
    on<VoiceStarted>(_onStarted);
    on<VoiceListenRequested>(_onListenRequested);
    on<VoiceListenStopped>(_onListenStopped);
    on<VoiceSoundLevelChanged>(_onSoundLevelChanged);
    on<VoiceResultReceived>(_onResultReceived);
    on<VoiceActionConfirmed>(_onActionConfirmed);
    on<VoiceActionRejected>(_onActionRejected);
    on<VoiceReset>(_onReset);
  }

  final VoiceService _voice;
  final ReminderRepository _reminderRepo;
  final MedicationRepository _medicationRepo;
  final DecrementStockUseCase _decrementStock;
  final LocalNotificationService _notifications;
  final FirebaseAuth _auth;
  final AuthRepository _authRepo;
  final GetVoiceReadoutMedIdsUseCase _getVoiceReadout;
  final WatchVoiceReadoutMedIdsUseCase _watchVoiceReadout;

  VoiceResult? _pendingResult;
  List<Reminder> _todayReminders = [];
  List<Medication> _medications = [];
  Set<String> _voiceReadoutMedIds = {};
  StreamSubscription<Set<String>>? _voiceReadoutSub;
  bool _proactiveReadDone = false;

  // ── Hatırlatıcı seçimi ─────────────────────────────────────────────────────

  DateTime _effectiveDue(Reminder r) {
    if (r.status == ReminderStatus.snoozed && r.snoozedUntil != null) {
      return r.snoozedUntil!;
    }
    return r.plannedAt;
  }

  String _hhmm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  String _normTr(String s) {
    return s.toLowerCase().trim().replaceAll('ı', 'i').replaceAll('ğ', 'g').replaceAll('ü', 'u').replaceAll('ş', 's').replaceAll('ö', 'o').replaceAll('ç', 'c');
  }

  Reminder? _matchReminderBySpokenName(String? said, List<Reminder> candidates) {
    if (said == null || said.isEmpty) return null;
    final n = _normTr(said);
    for (final r in candidates) {
      final mn = _normTr(r.medicationName);
      if (mn.isNotEmpty && (n.contains(mn) || mn.contains(n))) return r;
    }
    return null;
  }

  Future<List<Reminder>> _collectActiveReminders() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));

    try {
      final reminders = await _reminderRepo
          .watchRemindersForRange(uid: uid, from: todayStart, to: todayEnd)
          .first;
      _todayReminders = reminders;

      final active = reminders.where((r) {
        return r.status == ReminderStatus.notified ||
            r.status == ReminderStatus.pending ||
            r.status == ReminderStatus.snoozed;
      }).toList();

      return VoiceReadoutPolicy.prioritizeReminders(
        reminders: active,
        voiceReadoutMedIds: _voiceReadoutMedIds,
        effectiveDue: _effectiveDue,
      );
    } catch (_) {
      return [];
    }
  }

  Future<List<Reminder>> _getTodayReminders() async {
    if (_todayReminders.isNotEmpty) return _todayReminders;
    await _collectActiveReminders();
    return _todayReminders;
  }

  Future<List<Medication>> _getMedications() async {
    if (_medications.isNotEmpty) return _medications;
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];
    try {
      _medications = await _medicationRepo.watchMedications(uid).first;
    } catch (_) {}
    return _medications;
  }

  Future<void> _applySnooze(
    Reminder target,
    Emitter<VoiceState> emit, {
    required VoiceIntent intent,
    required String transcription,
  }) async {
    final snoozedUntil = DateTime.now().add(const Duration(minutes: 30));
    await _reminderRepo.markSnoozed(
      reminderId: target.id,
      snoozedUntil: snoozedUntil,
    );
    await _notifications.cancelReminder(target.id);
    final rescheduled = target.copyWith(plannedAt: snoozedUntil);
    await _notifications.scheduleReminder(rescheduled);
    await _voice.speak(
        '${target.medicationName} hatırlatıcısı 30 dakika ertelendi.');
    emit(VoiceActionExecuted(
      intent: intent,
      transcription: transcription,
      reminderName: target.medicationName,
    ));
  }

  Future<void> _applyUserSpeechRate() async {
    final user = await _authRepo.getCurrentUser();
    final rate = user?.notificationPrefs.speechRate ?? 1.0;
    final ttsRate = (rate * VoiceReadoutPolicy.defaultSpeechRate).clamp(0.1, 1.0);
    await _voice.setSpeechRate(ttsRate);
  }

  /// Yaklaşan sesli okuma dozlarını okur; okunan doz sayısını döndürür.
  Future<int> _maybeProactiveVoiceReadout() async {
    if (_proactiveReadDone || _voiceReadoutMedIds.isEmpty) return 0;
    final reminders = await _getTodayReminders();
    final due = VoiceReadoutPolicy.dueForProactiveReadout(
      reminders: reminders,
      voiceReadoutMedIds: _voiceReadoutMedIds,
      effectiveDue: _effectiveDue,
    );
    if (due.isEmpty) return 0;
    _proactiveReadDone = true;
    await _voice.readProactiveVoiceReadout(
      reminders: reminders,
      voiceReadoutMedIds: _voiceReadoutMedIds,
      effectiveDue: _effectiveDue,
    );
    return due.length;
  }

  // ── Handlers ────────────────────────────────────────────────────────────────

  Future<void> _onStarted(VoiceStarted event, Emitter<VoiceState> emit) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      emit(const VoiceInitial());
      return;
    }

    await _voiceReadoutSub?.cancel();
    _voiceReadoutMedIds = await _getVoiceReadout(uid);
    _voiceReadoutSub = _watchVoiceReadout(uid).listen((ids) {
      _voiceReadoutMedIds = ids;
    });

    await _applyUserSpeechRate();
    emit(VoiceSessionReady(voiceReadoutMedIds: _voiceReadoutMedIds));
    final proactiveCount = await _maybeProactiveVoiceReadout();
    if (proactiveCount > 0) {
      emit(
        VoiceSessionReady(
          voiceReadoutMedIds: _voiceReadoutMedIds,
          proactiveReadCount: proactiveCount,
        ),
      );
    }
  }

  Future<void> _onListenRequested(
    VoiceListenRequested event,
    Emitter<VoiceState> emit,
  ) async {
    if (state is VoiceListening) {
      await _voice.stopSpeaking();
      await _voice.stopListening();
      emit(const VoiceInitial());
      return;
    }

    await _voice.stopSpeaking();
    await _voice.cancelListening();

    final hasPermission = await _voice.hasMicPermission();
    if (!hasPermission) {
      final granted = await _voice.requestMicPermission();
      if (!granted) {
        emit(const VoicePermissionDenied());
        return;
      }
    }

    final initialized = await _voice.initialize();
    if (!initialized) {
      emit(const VoiceUnavailable('Konuşma tanıma bu cihazda kullanılamıyor.'));
      return;
    }

    emit(const VoiceListening());

    await _voice.startListening(
      onSoundLevel: (level) {
        if (!isClosed) add(VoiceSoundLevelChanged(level));
      },
      onResult: (result) {
        if (!isClosed) add(VoiceResultReceived(result));
      },
      onListeningDone: () {
        if (!isClosed && state is VoiceListening) {
          add(const VoiceListenStopped());
        }
      },
    );
  }

  void _onSoundLevelChanged(
    VoiceSoundLevelChanged event,
    Emitter<VoiceState> emit,
  ) {
    if (state is VoiceListening) {
      emit(VoiceListening(soundLevel: event.level));
    }
  }

  Future<void> _onListenStopped(
    VoiceListenStopped event,
    Emitter<VoiceState> emit,
  ) async {
    await _voice.stopListening();
    if (state is VoiceListening) emit(const VoiceProcessing());
  }

  Future<void> _onResultReceived(
    VoiceResultReceived event,
    Emitter<VoiceState> emit,
  ) async {
    emit(const VoiceProcessing());
    final result = event.result;

    if (result.intent == VoiceIntent.voiceStop) {
      await _voice.stopSpeaking();
      await _voice.cancelListening();
      emit(const VoiceInitial());
      return;
    }

    if (result.intent == VoiceIntent.unknown) {
      await _voice.speak('Komutu anlayamadım. Lütfen tekrar deneyin.');
      emit(const VoiceCancelled(reason: 'Komut anlaşılamadı'));
      return;
    }

    if (result.intent.isNavigation) {
      final label = result.intent.label;
      await _voice.speak(label);

      if (result.intent == VoiceIntent.navigateInteraction) {
        final meds = await _getMedications();
        emit(VoiceNavigateTo(
          result.intent.route,
          extra: {'medications': meds, 'voiceMode': true},
        ));
        return;
      }
      if (result.intent == VoiceIntent.navigateProspectus) {
        final meds = await _getMedications();
        if (meds.isEmpty) {
          await _voice.speak('Kayıtlı ilaç bulunamadı.');
          emit(const VoiceCancelled(reason: 'İlaç yok'));
          return;
        }
        final uid = _auth.currentUser?.uid ?? '';
        emit(VoiceNavigateTo(
          result.intent.route,
          extra: {
            'medication': meds.first,
            'uid': uid,
            'voiceMode': true,
            'autoScan': true,
          },
        ));
        return;
      }

      emit(VoiceNavigateTo(result.intent.route));
      return;
    }

    if (result.intent == VoiceIntent.readReminders) {
      emit(const VoiceReadingReminders());
      final reminders = await _getTodayReminders();
      await _voice.readRemindersAloud(
        reminders,
        voiceReadoutMedIds: _voiceReadoutMedIds,
        effectiveDue: _effectiveDue,
      );
      await _applyUserSpeechRate();
      emit(VoiceActionExecuted(
        intent: result.intent,
        transcription: result.transcription,
      ));
      return;
    }

    final active = await _collectActiveReminders();
    if (active.isEmpty) {
      await _voice.speak('Şu an için aktif bir ilaç hatırlatıcısı bulunamadı.');
      emit(const VoiceCancelled(reason: 'Aktif hatırlatıcı yok'));
      return;
    }

    if (result.intent == VoiceIntent.snoozed) {
      if (active.length >= 2) {
        final parts = active
            .map((r) => '${r.medicationName}, ${_hhmm(_effectiveDue(r))}')
            .join('; ');
        emit(VoiceSnoozePickPending(candidates: active));
        await _voice.speak(
            'Birden fazla hatırlatıcı var: $parts. Hangisini erteleyelim? İlaç adını söyleyin.');
        emit(const VoiceProcessing());
        final said = await _voice.listenOnceRaw();
        final picked = _matchReminderBySpokenName(said, active);
        if (picked == null) {
          await _voice.speak('İlacı anlayamadım. Tekrar Ertele deyin veya takvimden seçin.');
          emit(const VoiceCancelled(reason: 'Eşleşme yok'));
          return;
        }
        await _applySnooze(picked, emit,
            intent: result.intent, transcription: said ?? '');
        return;
      }
      await _applySnooze(active.first, emit,
          intent: result.intent, transcription: result.transcription);
      return;
    }

    final nextReminder = active.first;
    final readoutHint = VoiceReadoutPolicy.isVoiceReadoutEnabled(
      nextReminder.medId,
      _voiceReadoutMedIds,
    );

    if (result.intent == VoiceIntent.taken || result.intent == VoiceIntent.skipped) {
      _pendingResult = result;
      final prefix = readoutHint ? 'Sesli okuma öncelikli ilaç. ' : '';
      final prompt =
          '$prefix${nextReminder.medicationName} için ${_voice.confirmationPromptFor(result.intent)}';
      await _voice.speak(
        prompt,
        speechRate: readoutHint
            ? VoiceReadoutPolicy.readoutSpeechRate
            : null,
      );
      await _applyUserSpeechRate();
      emit(VoiceConfirmationPending(
        intent: result.intent,
        transcription: result.transcription,
        reminderName: nextReminder.medicationName,
        reminderId: nextReminder.id,
        medId: nextReminder.medId,
      ));
    }
  }

  Future<void> _onActionConfirmed(
    VoiceActionConfirmed event,
    Emitter<VoiceState> emit,
  ) async {
    final pending = _pendingResult;
    if (pending == null || state is! VoiceConfirmationPending) return;
    final confirmState = state as VoiceConfirmationPending;
    _pendingResult = null;

    if (pending.intent == VoiceIntent.taken) {
      await _reminderRepo.markAcked(confirmState.reminderId);
      await _notifications.cancelReminder(confirmState.reminderId);
      if (confirmState.medId.isNotEmpty) {
        try {
          await _decrementStock(confirmState.medId);
        } catch (_) {}
      }
      await _voice.speak('${confirmState.reminderName} alındı olarak işaretlendi.');
    } else {
      await _reminderRepo.markMissed(confirmState.reminderId);
      await _notifications.cancelReminder(confirmState.reminderId);
      await _voice.speak('${confirmState.reminderName} dozu atlandı.');
    }

    emit(VoiceConfirmed(
      intent: pending.intent,
      reminderName: confirmState.reminderName,
    ));
  }

  Future<void> _onActionRejected(
    VoiceActionRejected event,
    Emitter<VoiceState> emit,
  ) async {
    _pendingResult = null;
    await _voice.speak('İptal edildi.');
    emit(const VoiceCancelled(reason: 'Kullanıcı reddetti'));
  }

  void _onReset(VoiceReset event, Emitter<VoiceState> emit) {
    _pendingResult = null;
    _todayReminders = [];
    _medications = [];
    if (_voiceReadoutMedIds.isEmpty) {
      emit(const VoiceInitial());
    } else {
      emit(VoiceSessionReady(voiceReadoutMedIds: _voiceReadoutMedIds));
    }
  }

  @override
  Future<void> close() async {
    await _voiceReadoutSub?.cancel();
    await _voice.cancelListening();
    return super.close();
  }
}
