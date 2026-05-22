import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/datasources/remote/firestore_interaction_datasource.dart';
import '../data/datasources/remote/firestore_analytics_datasource.dart';
import '../data/datasources/remote/firestore_dose_event_datasource.dart';
import '../data/datasources/remote/groq_ai_datasource.dart';
import '../data/datasources/remote/firestore_medication_datasource.dart';
import '../data/datasources/remote/firestore_ocr_datasource.dart';
import '../data/datasources/remote/firestore_reminder_datasource.dart';
import '../data/datasources/remote/firestore_escalation_datasource.dart';
import '../data/datasources/remote/firestore_personalization_datasource.dart';
import '../data/datasources/remote/firestore_caregiver_link_datasource.dart';
import '../data/datasources/remote/firestore_user_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/analytics_repository_impl.dart';
import '../data/repositories/interaction_repository_impl.dart';
import '../data/repositories/dose_event_repository_impl.dart';
import '../data/repositories/medication_repository_impl.dart';
import '../data/repositories/reminder_repository_impl.dart';
import '../data/repositories/escalation_repository_impl.dart';
import '../data/repositories/personalization_repository_impl.dart';
import '../data/repositories/caregiver_link_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/escalation_repository.dart';
import '../domain/repositories/personalization_repository.dart';
import '../domain/repositories/caregiver_link_repository.dart';
import '../domain/repositories/analytics_repository.dart';
import '../domain/repositories/interaction_repository.dart';
import '../domain/repositories/dose_event_repository.dart';
import '../domain/repositories/medication_repository.dart';
import '../domain/repositories/ocr_repository.dart';
import '../domain/repositories/reminder_repository.dart';
import '../domain/usecases/ai_summary/get_medication_summary_use_case.dart';
import '../domain/usecases/analytics/get_adherence_metrics_use_case.dart';
import '../domain/usecases/analytics/mirror_daily_rollups_use_case.dart';
import '../domain/usecases/analytics/watch_adherence_metrics_use_case.dart';
import '../domain/usecases/personalization/confirm_secondary_reminder_suggestion_use_case.dart';
import '../domain/usecases/personalization/confirm_time_shift_suggestion_use_case.dart';
import '../domain/usecases/personalization/confirm_voice_readout_suggestion_use_case.dart';
import '../domain/usecases/personalization/dismiss_personalization_suggestion_use_case.dart';
import '../domain/usecases/personalization/evaluate_pattern_escalations_use_case.dart';
import '../domain/usecases/personalization/evaluate_personalization_suggestions_use_case.dart';
import '../domain/usecases/personalization/watch_personalization_params_use_case.dart';
import '../domain/usecases/personalization/get_voice_readout_med_ids_use_case.dart';
import '../domain/usecases/personalization/watch_voice_readout_med_ids_use_case.dart';
import '../domain/usecases/ai_summary/summarize_prospectus_use_case.dart';
import '../domain/usecases/auth/get_auth_state_use_case.dart';
import '../domain/usecases/auth/register_use_case.dart';
import '../domain/usecases/auth/sign_in_use_case.dart';
import '../domain/usecases/auth/sign_out_use_case.dart';
import '../domain/usecases/interactions/check_drug_interaction_use_case.dart';
import '../domain/usecases/interactions/detect_conflicts_use_case.dart';
import '../domain/usecases/interactions/query_explicit_interaction_use_case.dart';
import '../domain/usecases/medications/add_medication_use_case.dart';
import '../domain/usecases/medications/delete_medication_use_case.dart';
import '../domain/usecases/medications/update_medication_use_case.dart';
import '../domain/usecases/medications/watch_medications_use_case.dart';
import '../domain/usecases/reminders/acknowledge_reminder_use_case.dart';
import '../domain/usecases/reminders/get_reminders_for_day_use_case.dart';
import '../domain/usecases/reminders/log_dose_event_use_case.dart';
import '../domain/usecases/reminders/mark_missed_use_case.dart';
import '../domain/usecases/reminders/reconcile_missed_reminders_use_case.dart';
import '../domain/usecases/reminders/snooze_reminder_use_case.dart';
import '../domain/ports/missed_check_port.dart';
import '../domain/usecases/stock/decrement_stock_use_case.dart';
import '../presentation/ai_summary/bloc/ai_summary_bloc.dart';
import '../presentation/analytics/bloc/analytics_cubit.dart';
import '../presentation/personalization/bloc/personalization_cubit.dart';
import '../presentation/auth/bloc/auth_bloc.dart';
import '../presentation/interactions/bloc/interaction_bloc.dart';
import '../presentation/medications/bloc/medication_bloc.dart';
import '../presentation/ocr/bloc/ocr_bloc.dart';
import '../presentation/reminders/bloc/reminder_bloc.dart';
import '../services/ai/conflict_detection_service.dart';
import '../services/analytics/analytics_filter_store.dart';
import '../services/notification/local_notification_service.dart';
import '../services/notification/notification_scheduler.dart';
import '../services/notification/caregiver_escalation_listener.dart';
import '../services/background/missed_check_scheduler.dart';
import '../services/phase6/phase6_coordinator.dart';
import '../services/phase9/phase9_coordinator.dart';
import '../services/ocr/ml_kit_ocr_service.dart';
import '../services/stock/stock_notification_service.dart';
import '../services/voice/voice_service.dart';
import '../presentation/voice/bloc/voice_bloc.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // ── Firebase ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // ── Datasources ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FirestoreUserDatasource>(
    () => FirestoreUserDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreMedicationDatasource>(
    () => FirestoreMedicationDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreReminderDatasource>(
    () => FirestoreReminderDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreOcrDatasource>(
    () => FirestoreOcrDatasource(firestore: sl(), storage: sl()),
  );
  sl.registerLazySingleton<FirestoreInteractionDatasource>(
    () => FirestoreInteractionDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreAnalyticsDatasource>(
    () => FirestoreAnalyticsDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreDoseEventDatasource>(
    () => FirestoreDoseEventDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreEscalationDatasource>(
    () => FirestoreEscalationDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestorePersonalizationDatasource>(
    () => FirestorePersonalizationDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreCaregiverLinkDatasource>(
    () => FirestoreCaregiverLinkDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<GroqAiDatasource>(() => GroqAiDatasource());

  // ── Repositories ───────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      firebaseAuth: sl(),
      googleSignIn: sl(),
      userDatasource: sl(),
    ),
  );
  sl.registerLazySingleton<MedicationRepository>(
    () => MedicationRepositoryImpl(datasource: sl(), firebaseAuth: sl()),
  );
  sl.registerLazySingleton<ReminderRepository>(
    () => ReminderRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton<OcrRepository>(() => sl<FirestoreOcrDatasource>());
  sl.registerLazySingleton<InteractionRepository>(
    () => InteractionRepositoryImpl(
      firestoreDatasource: sl(),
      geminiDatasource: sl(),
    ),
  );
  sl.registerLazySingleton<AnalyticsRepository>(
    () => AnalyticsRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton<DoseEventRepository>(
    () => DoseEventRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton<EscalationRepository>(
    () => EscalationRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton<CaregiverLinkRepository>(
    () => CaregiverLinkRepositoryImpl(datasource: sl()),
  );
  sl.registerLazySingleton<PersonalizationRepository>(
    () => PersonalizationRepositoryImpl(datasource: sl()),
  );

  // ── Services ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<LocalNotificationService>(
    () => LocalNotificationService.instance,
  );
  sl.registerLazySingleton<MissedCheckScheduler>(() => MissedCheckScheduler());
  sl.registerLazySingleton<MissedCheckPort>(() => sl<MissedCheckScheduler>());
  sl.registerLazySingleton<NotificationScheduler>(
    () => NotificationScheduler(
      reminderRepository: sl(),
      notificationService: sl(),
      firestore: sl(),
      authRepository: sl(),
      missedCheckScheduler: sl(),
    ),
  );
  sl.registerLazySingleton<CaregiverEscalationListener>(
    () => CaregiverEscalationListener(
      escalationRepository: sl(),
      notificationService: sl(),
    ),
  );
  sl.registerLazySingleton<Phase6Coordinator>(
    () => Phase6Coordinator(
      missedCheckScheduler: sl(),
      caregiverListener: sl(),
      reconcileMissed: sl(),
    ),
  );
  sl.registerLazySingleton<Phase9Coordinator>(
    () => Phase9Coordinator(
      evaluateSuggestions: sl(),
      evaluateEscalations: sl(),
    ),
  );
  sl.registerLazySingleton<AnalyticsFilterStore>(
    () => SharedPrefsAnalyticsFilterStore(),
  );

  // ── Auth Use Cases ─────────────────────────────────────────────────────────
  sl.registerFactory(() => SignInUseCase(sl()));
  sl.registerFactory(() => RegisterUseCase(sl()));
  sl.registerFactory(() => SignOutUseCase(sl()));
  sl.registerFactory(() => GetAuthStateUseCase(sl()));

  // ── Medication Use Cases ───────────────────────────────────────────────────
  sl.registerFactory(() => WatchMedicationsUseCase(sl()));
  sl.registerFactory(() => AddMedicationUseCase(sl()));
  sl.registerFactory(() => UpdateMedicationUseCase(sl()));
  sl.registerFactory(() => DeleteMedicationUseCase(sl()));

  // ── Reminder Use Cases ─────────────────────────────────────────────────────
  sl.registerFactory(() => GetRemindersForDayUseCase(sl()));
  sl.registerFactory(() => AcknowledgeReminderUseCase(sl(), sl()));
  sl.registerFactory(
    () => MarkMissedUseCase(
      reminderRepository: sl(),
      authRepository: sl(),
      escalationRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => ReconcileMissedRemindersUseCase(
      firestore: sl(),
      authRepository: sl(),
      markMissed: sl(),
    ),
  );
  sl.registerFactory(() => SnoozeReminderUseCase(sl()));
  sl.registerFactory(
    () => LogDoseEventUseCase(
      doseEventRepository: sl(),
      reminderRepository: sl(),
    ),
  );

  // ── AI / Interaction Use Cases (Phase 5) ──────────────────────────────────
  sl.registerFactory(() => CheckDrugInteractionUseCase(sl()));
  sl.registerFactory(() => const DetectConflictsUseCase());
  sl.registerFactory(() => QueryExplicitInteractionUseCase(sl()));
  sl.registerFactory(() => GetMedicationSummaryUseCase(sl()));
  sl.registerFactory(() => SummarizeProspectusUseCase(sl()));
  sl.registerFactory(() => GetAdherenceMetricsUseCase(sl()));
  sl.registerFactory(() => WatchAdherenceMetricsUseCase(sl()));
  sl.registerFactory(() => MirrorDailyRollupsUseCase(sl()));

  // ── Personalization Use Cases (Phase 9) ───────────────────────────────────
  sl.registerFactory(() => WatchPersonalizationParamsUseCase(sl()));
  sl.registerFactory(() => EvaluatePersonalizationSuggestionsUseCase(
        personalizationRepository: sl(),
        analyticsRepository: sl(),
      ));
  sl.registerFactory(() => EvaluatePatternEscalationsUseCase(
        personalizationRepository: sl(),
        analyticsRepository: sl(),
        escalationRepository: sl(),
        authRepository: sl(),
      ));
  sl.registerFactory(
    () => ConfirmTimeShiftSuggestionUseCase(
      personalizationRepository: sl(),
      medicationRepository: sl(),
      notificationScheduler: sl(),
    ),
  );
  sl.registerFactory(
    () => ConfirmSecondaryReminderSuggestionUseCase(
      personalizationRepository: sl(),
      medicationRepository: sl(),
      notificationScheduler: sl(),
    ),
  );
  sl.registerFactory(() => ConfirmVoiceReadoutSuggestionUseCase(sl()));
  sl.registerFactory(() => DismissPersonalizationSuggestionUseCase(sl()));
  sl.registerFactory(() => GetVoiceReadoutMedIdsUseCase(sl()));
  sl.registerFactory(() => WatchVoiceReadoutMedIdsUseCase(sl()));

  // ── OCR Services ─────────────────────────────────────────────────────────────
  sl.registerSingleton<MlKitOcrService>(MlKitOcrService.instance);

  // ── AI Services (Phase 5) ─────────────────────────────────────────────────
  sl.registerSingleton<ConflictDetectionService>(
    ConflictDetectionService.instance,
  );

  // ── Stock Services (Phase 3.5) ───────────────────────────────────────────────
  sl.registerLazySingleton<StockNotificationService>(
    () => StockNotificationService(
      notifications: sl<LocalNotificationService>().plugin,
    ),
  );
  sl.registerFactory(
    () => DecrementStockUseCase(stockService: sl(), firestore: sl()),
  );

  // ── Auth BLoC ──────────────────────────────────────────────────────────────
  sl.registerFactory(
    () => AuthBloc(
      signInUseCase: sl(),
      registerUseCase: sl(),
      signOutUseCase: sl(),
      getAuthStateUseCase: sl(),
    ),
  );

  // ── Medication BLoC ────────────────────────────────────────────────────────
  sl.registerFactory(
    () => MedicationBloc(
      watchMedications: sl(),
      addMedication: sl(),
      updateMedication: sl(),
      deleteMedication: sl(),
      scheduler: sl(),
    ),
  );

  // ── Reminder BLoC ──────────────────────────────────────────────────────────
  sl.registerFactory(
    () => ReminderBloc(
      getRemindersForDay: sl(),
      acknowledgeReminder: sl(),
      snoozeReminder: sl(),
      decrementStock: sl(),
      logDoseEvent: sl(),
    ),
  );

  // ── OCR BLoC ───────────────────────────────────────────────────────────────
  sl.registerFactory(
    () => OcrBloc(
      ocrService: sl(),
      medicationRepository: sl(),
      firestore: sl(),
      scheduler: sl(),
    ),
  );

  // ── Interaction BLoC (Phase 5) ─────────────────────────────────────────────
  sl.registerFactory(
    () => InteractionBloc(
      checkInteraction: sl(),
      queryExplicit: sl(),
      repository: sl(),
    ),
  );

  // ── AI Summary BLoC (Phase 5) ─────────────────────────────────────────────
  sl.registerFactory(
    () => AiSummaryBloc(getSummary: sl(), summarizeProspectus: sl()),
  );

  // ── Voice Service + BLoC (Phase 8) ────────────────────────────────────────
  sl.registerLazySingleton<VoiceService>(() => VoiceService.instance);
  sl.registerFactory(
    () => VoiceBloc(
      voiceService: sl(),
      reminderRepository: sl(),
      medicationRepository: sl(),
      decrementStock: sl(),
      notificationService: sl(),
      firebaseAuth: sl(),
      authRepository: sl(),
      getVoiceReadoutMedIds: sl(),
      watchVoiceReadoutMedIds: sl(),
    ),
  );

  // ── Analytics Cubit (Phase 7) ─────────────────────────────────────────────
  sl.registerFactory(
    () => AnalyticsCubit(
      watchAdherence: sl(),
      mirrorDailyRollups: sl(),
      filterStore: sl(),
    ),
  );

  // ── Personalization Cubit (Phase 9) ───────────────────────────────────────
  sl.registerFactory(
    () => PersonalizationCubit(
      watchParams: sl(),
      evaluateSuggestions: sl(),
      confirmTimeShift: sl(),
      confirmSecondary: sl(),
      confirmVoice: sl(),
      dismiss: sl(),
      medicationRepository: sl(),
    ),
  );
}
