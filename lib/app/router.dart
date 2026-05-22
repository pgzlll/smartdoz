import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../app/di.dart';
import '../domain/entities/medication.dart';
import '../presentation/ai_summary/ai_summary_screen.dart';
import '../presentation/ai_summary/bloc/ai_summary_bloc.dart';
import '../presentation/analytics/adherence_dashboard_screen.dart';
import '../presentation/analytics/bloc/analytics_cubit.dart';
import '../presentation/personalization/personalization_suggestions_screen.dart';
import '../presentation/personalization/bloc/personalization_cubit.dart';
import '../presentation/auth/bloc/auth_bloc.dart';
import '../presentation/auth/login_screen.dart';
import '../presentation/auth/register_screen.dart';
import '../presentation/interactions/bloc/interaction_bloc.dart';
import '../presentation/interactions/interaction_check_screen.dart';
import '../presentation/medications/add_edit_medication_screen.dart';
import '../presentation/medications/bloc/medication_bloc.dart';
import '../presentation/medications/medication_list_screen.dart';
import '../presentation/ocr/bloc/ocr_bloc.dart';
import '../presentation/ocr/ocr_camera_screen.dart';
import '../presentation/reminders/bloc/reminder_bloc.dart';

import '../presentation/reminders/calendar_screen.dart';
import '../presentation/voice/bloc/voice_bloc.dart';
import '../presentation/voice/voice_assistant_screen.dart';
import '../presentation/caregiver/caregiver_inbox_screen.dart';
import '../presentation/settings/notification_preferences_screen.dart';
import '../presentation/widgets/lottie_loading.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: LottieLoading(message: 'Yükleniyor...')),
      );
}

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterAuthNotifier(authBloc),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isOnSplash = state.matchedLocation == '/splash';
      final isOnAuth =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (authState is AuthInitial || authState is AuthLoading) {
        return '/splash';
      }
      if (authState is AuthAuthenticated) {
        return isOnAuth || isOnSplash ? '/home' : null;
      }
      if (authState is AuthUnauthenticated || authState is AuthFailureState) {
        return isOnAuth ? null : '/login';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),

      // ── Home ───────────────────────────────────────────────────────────────
      GoRoute(
        path: '/home',
        builder: (context, state) {
          final uid = (authBloc.state as AuthAuthenticated).user.uid;
          return BlocProvider(
            create: (_) =>
                sl<MedicationBloc>()..add(MedicationWatchStarted(uid)),
            child: const MedicationListScreen(),
          );
        },
      ),

      // ── İlaç Ekle ──────────────────────────────────────────────────────────
      GoRoute(
        path: '/medications/add',
        builder: (context, state) {
          final bloc = state.extra as MedicationBloc? ?? sl<MedicationBloc>();
          return BlocProvider.value(
            value: bloc,
            child: const AddEditMedicationScreen(),
          );
        },
      ),

      // ── İlaç Düzenle ───────────────────────────────────────────────────────
      GoRoute(
        path: '/medications/edit/:id',
        builder: (context, state) {
          Medication? medication;
          MedicationBloc bloc;
          final extra = state.extra;
          if (extra is (Medication, MedicationBloc)) {
            medication = extra.$1;
            bloc = extra.$2;
          } else if (extra is Medication) {
            medication = extra;
            bloc = sl<MedicationBloc>();
          } else {
            bloc = sl<MedicationBloc>();
          }
          return BlocProvider.value(
            value: bloc,
            child: AddEditMedicationScreen(medication: medication),
          );
        },
      ),

      // ── Takvim ─────────────────────────────────────────────────────────────
      GoRoute(
        path: '/calendar',
        builder: (context, state) {
          final uid = (authBloc.state as AuthAuthenticated).user.uid;
          return BlocProvider(
            create: (_) => sl<ReminderBloc>(),
            child: CalendarScreen(uid: uid),
          );
        },
      ),
      GoRoute(
        path: '/reminders',
        builder: (context, state) {
          final uid = (authBloc.state as AuthAuthenticated).user.uid;
          return BlocProvider(
            create: (_) => sl<ReminderBloc>(),
            child: CalendarScreen(uid: uid),
          );
        },
      ),

      // ── OCR Kamera ─────────────────────────────────────────────────────────
      GoRoute(
        path: '/ocr',
        builder: (context, state) {
          final uid = (authBloc.state as AuthAuthenticated).user.uid;
          return BlocProvider(
            create: (_) => sl<OcrBloc>(),
            child: OcrCameraScreen(uid: uid),
          );
        },
      ),

      // ── İlaç Etkileşim Kontrolü (Phase 5) ─────────────────────────────────
      GoRoute(
        path: '/interactions',
        builder: (context, state) {
          final extra = state.extra;
          List<Medication> medications;
          bool voiceMode = false;
          if (extra is Map<String, dynamic>) {
            medications =
                (extra['medications'] as List?)?.cast<Medication>() ?? [];
            voiceMode = extra['voiceMode'] as bool? ?? false;
          } else {
            medications = extra as List<Medication>? ?? [];
          }
          return BlocProvider(
            create: (_) => sl<InteractionBloc>(),
            child: InteractionCheckScreen(
              medications: medications,
              voiceMode: voiceMode,
            ),
          );
        },
      ),

      // ── Sesli Asistan (Phase 8) ───────────────────────────────────────────
      GoRoute(
        path: '/voice',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<VoiceBloc>(),
          child: const VoiceAssistantScreen(),
        ),
      ),

      // ── AI Prospektüs Özeti (Phase 5) ─────────────────────────────────────
      GoRoute(
        path: '/ai-summary',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          final medication = args['medication'] as Medication;
          final uid = args['uid'] as String;
          final voiceMode = args['voiceMode'] as bool? ?? false;
          final autoScan = args['autoScan'] as bool? ?? false;
          return BlocProvider(
            create: (_) => sl<AiSummaryBloc>(),
            child: AiSummaryScreen(
              medication: medication,
              uid: uid,
              voiceMode: voiceMode,
              autoScan: autoScan,
            ),
          );
        },
      ),

      // ── Bildirim / Bakıcı Ayarları (Phase 6) ──────────────────────────────
      GoRoute(
        path: '/settings/notifications',
        builder: (context, state) => const NotificationPreferencesScreen(),
      ),
      GoRoute(
        path: '/caregiver/inbox',
        builder: (context, state) => const CaregiverInboxScreen(),
      ),

      // ── Analytics Dashboard (Phase 7) ─────────────────────────────────────
      GoRoute(
        path: '/analytics',
        builder: (context, state) {
          final uid = (authBloc.state as AuthAuthenticated).user.uid;
          return BlocProvider(
            create: (_) => sl<AnalyticsCubit>(),
            child: AdherenceDashboardScreen(uid: uid),
          );
        },
      ),

      // ── Akıllı Öneriler (Phase 9) ─────────────────────────────────────────
      GoRoute(
        path: '/personalization',
        builder: (context, state) {
          final uid = (authBloc.state as AuthAuthenticated).user.uid;
          return BlocProvider(
            create: (_) => sl<PersonalizationCubit>()..start(uid),
            child: const PersonalizationSuggestionsScreen(),
          );
        },
      ),
    ],
  );
}

class GoRouterAuthNotifier extends ChangeNotifier {
  GoRouterAuthNotifier(AuthBloc authBloc) {
    _subscription = authBloc.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
