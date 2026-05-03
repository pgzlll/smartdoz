import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/medication.dart';
import '../../../domain/entities/ocr_result.dart';
import '../../../domain/repositories/medication_repository.dart';
import '../../../services/notification/notification_scheduler.dart';
import '../../../services/ocr/ml_kit_ocr_service.dart';
import '../../../utils/constants/firestore_paths.dart';

part 'ocr_event.dart';
part 'ocr_state.dart';

/// OCR BLoC — Firebase Storage kullanmaz.
/// ML Kit ile cihazda metni okur → kullanıcıya onaylatır → ilaç kaydı oluşturur.
/// CLAUDE.md Rule 1: Medication YALNIZCA kullanıcı onayından (OcrResultConfirmed) sonra oluşturulur.
class OcrBloc extends Bloc<OcrEvent, OcrState> {
  OcrBloc({
    required MlKitOcrService ocrService,
    required MedicationRepository medicationRepository,
    required FirebaseFirestore firestore,
    required NotificationScheduler scheduler,
  })  : _ocrService = ocrService,
        _medicationRepository = medicationRepository,
        _firestore = firestore,
        _scheduler = scheduler,
        super(OcrInitial()) {
    on<OcrJobSubmitted>(_onJobSubmitted);
    on<OcrResultConfirmed>(_onResultConfirmed);
    on<OcrResultRejected>(_onResultRejected);
  }

  final MlKitOcrService _ocrService;
  final MedicationRepository _medicationRepository;
  final FirebaseFirestore _firestore;
  final NotificationScheduler _scheduler;

  // Geçici sonuç ID'si — Firestore'daki ocrResults belgesi
  String? _currentResultId;

  // ── OcrJobSubmitted ─────────────────────────────────────────────────────────
  // Firebase Storage kullanılmıyor! Metin doğrudan cihazda okunuyor.

  Future<void> _onJobSubmitted(
      OcrJobSubmitted event, Emitter<OcrState> emit) async {
    emit(OcrLoading(message: 'İlaç etiketi okunuyor...'));

    try {
      // 1. ML Kit ile cihazda metin tanı
      final (fields, rawText) = await _ocrService.extractFromImage(event.imagePath);

      // 2. Sonucu Firestore'a kaydet (ocrResults koleksiyonu)
      final resultRef =
          _firestore.collection(FirestorePaths.ocrResults).doc();
      _currentResultId = resultRef.id;

      await resultRef.set({
        'resultId': resultRef.id,
        'jobId': 'on_device',
        'uid': event.uid,
        'extractedFields': {
          'name': fields.name,
          'dosage': fields.dosage,
          'frequency': fields.frequency,
          'schedule': fields.schedule,
        },
        'fuzzyMatches': <String, dynamic>{},
        'status': 'pending_user_confirmation',
        'confirmedAt': null,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4. OcrResult entity oluştur ve UI'ye gönder
      final result = OcrResult(
        id: _currentResultId!,
        jobId: 'on_device',
        uid: event.uid,
        extractedFields: fields,
        fuzzyMatches: const {}, // Öneri gösterilmiyor
        status: OcrResultStatus.pendingUserConfirmation,
        createdAt: DateTime.now(),
      );

      emit(OcrResultReady(result, rawText: rawText));
    } catch (e) {
      emit(OcrError('Metin okunamadı: $e'));
    }
  }

  // ── OcrResultConfirmed ──────────────────────────────────────────────────────
  // CLAUDE.md Rule 1: Medication YALNIZCA bu event üzerinden oluşturulur.

  Future<void> _onResultConfirmed(
      OcrResultConfirmed event, Emitter<OcrState> emit) async {
    emit(OcrLoading(message: 'İlaç kaydediliyor...'));
    try {
      final fields = event.editedFields;

      // 1. Medication kaydını oluştur (source: ocr)
      final medication = Medication(
        id: '',
        uid: event.uid,
        name: fields.name ?? 'Bilinmeyen İlaç',
        dosage: fields.dosage ?? '',
        frequency: fields.frequency ?? '',
        usageTimes: fields.schedule ?? [],
        duration: MedicationDuration(startDate: DateTime.now()),
        stock: MedicationStock(
          initial: 30,
          perDose: 1,
          current: 30,
          minThreshold: 5,
          lastUpdated: DateTime.now(),
        ),
        source: MedicationSource.ocr,
        createdAt: DateTime.now(),
      );
      // Firestore'a kaydet, ID'li halini al
      final saved = await _medicationRepository.addMedication(medication);

      // 2. Reminder + Schedule oluştur (Manuel eklemede de böyle yapılıyor)
      await _scheduler.generateRemindersForMedication(medication: saved);

      // 2. ocrResults belgesini "confirmed" yap
      if (_currentResultId != null) {
        await _firestore
            .collection(FirestorePaths.ocrResults)
            .doc(_currentResultId)
            .update({
          'status': 'confirmed',
          'confirmedAt': FieldValue.serverTimestamp(),
        });
      }

      emit(OcrConfirmSuccess());
    } catch (e) {
      emit(OcrError('Kayıt oluşturulamadı: $e'));
    }
  }

  // ── OcrResultRejected ───────────────────────────────────────────────────────
  // CLAUDE.md Rule 1: Reddedilen sonuçlar medications/ koleksiyonunu etkilemez.

  Future<void> _onResultRejected(
      OcrResultRejected event, Emitter<OcrState> emit) async {
    try {
      if (_currentResultId != null) {
        await _firestore
            .collection(FirestorePaths.ocrResults)
            .doc(_currentResultId)
            .update({'status': 'rejected'});
      }
      emit(OcrRejected());
    } catch (_) {
      emit(OcrRejected());
    }
  }

  // ── Örnek İlaç Adı Sözlüğü (Fuzzy Matching için) ──────────────────────────
  // İlerleyen aşamada Firestore'daki kullanıcı ilaç listesinden dinamik çekilecek

  static const _commonMedicationNames = [
    'Parol', 'Paracetamol', 'Aspirin', 'Ibuprofen', 'Brufen',
    'Amoksisilin', 'Augmentin', 'Metformin', 'Coumadin', 'Warfarin',
    'Lipitor', 'Atorvastatin', 'Omeprazol', 'Pantoprazol', 'Lansoprazol',
    'Novalgin', 'Voltaren', 'Majezik', 'Diklofenak', 'Naproksen',
    'Amlodipin', 'Ramipril', 'Metoprolol', 'Bisoprolol', 'Enalapril',
    'Levotiroksin', 'Euthyrox', 'Prednizon', 'Deksametazon',
    'Sertralin', 'Fluoksetin', 'Escitalopram', 'Alprazolam',
  ];
}
