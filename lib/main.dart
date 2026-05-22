import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'app/di.dart';
import 'app/firebase_bootstrap.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'presentation/auth/bloc/auth_bloc.dart';
import 'services/background/missed_reminder_task.dart';
import 'services/notification/local_notification_service.dart';
import 'services/phase6/phase6_coordinator.dart';
import 'services/phase9/phase9_coordinator.dart';
import 'domain/usecases/reminders/reconcile_missed_reminders_use_case.dart';
import 'package:workmanager/workmanager.dart';

/// macOS masaüstünde değilsek true döner — mobil eklentileri korumak için.
bool get _isMobile =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

Future<void> _requestCriticalPermissions() async {
  if (!_isMobile) return; // macOS/desktop'ta bu izinler geçersiz

  // Bildirim izni (Android 13+)
  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }

  // Tam zamanlı alarm izni (Android 14+)
  final androidImpl = FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  await androidImpl?.requestExactAlarmsPermission();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Timezone ───────────────────────────────────────────────────────────────
  tz.initializeTimeZones();
  try {
    final timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));
  } catch (_) {
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  }

  // ── Firebase (hot restart'ta duplicate-app korumalı) ─────────────────────
  await ensureFirebaseInitialized();

  // ── Dependency Injection ───────────────────────────────────────────────────
  await setupDependencies();

  // ── Phase 6: WorkManager (Android arka plan MISSED kontrolü) ─────────────
  if (_isMobile && defaultTargetPlatform == TargetPlatform.android) {
    try {
      await Workmanager().initialize(missedReminderCallbackDispatcher);
      // Bakıcı cihazında arka plan kontrolü — uygulama kapalıyken de çalışır
      await Workmanager().registerPeriodicTask(
        caregiverCheckUniqueTask,
        caregiverCheckTaskName,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (e) {
      debugPrint('⚠️ Workmanager başlatılamadı: $e');
    }
  }

  // ── Local Notifications (yalnızca mobil) ────────────────────────────────────
  if (_isMobile) {
    try {
      await LocalNotificationService.instance.init();
    } catch (e) {
      debugPrint('⚠️ Bildirim servisi başlatılamadı: $e');
    }
  }

  // ── İzinler (yalnızca mobil) ───────────────────────────────────────────────
  await _requestCriticalPermissions();

  runApp(const SmartDozApp());
}

class SmartDozApp extends StatefulWidget {
  const SmartDozApp({super.key});

  @override
  State<SmartDozApp> createState() => _SmartDozAppState();
}

class _SmartDozAppState extends State<SmartDozApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reconcileMissedIfAuthenticated();
    }
  }

  Future<void> _reconcileMissedIfAuthenticated() async {
    final authBloc = sl<AuthBloc>();
    final authState = authBloc.state;
    if (authState is AuthAuthenticated) {
      await sl<ReconcileMissedRemindersUseCase>()();
      await sl<Phase9Coordinator>().runEvaluation(uid: authState.user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>()..add(const AuthStarted()),
      child: Builder(
        builder: (context) {
          final authBloc = context.read<AuthBloc>();
          final router = createRouter(authBloc);

          return BlocListener<AuthBloc, AuthState>(
            listener: (context, state) async {
              final phase6 = sl<Phase6Coordinator>();
              final phase9 = sl<Phase9Coordinator>();
              if (state is AuthAuthenticated) {
                await phase6.onUserAuthenticated(state.user);
                await phase9.onUserAuthenticated(state.user);
              } else if (state is AuthUnauthenticated) {
                await phase6.onUserSignedOut();
              }
            },
            child: MaterialApp.router(
              title: 'SmartDoz',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              routerConfig: router,
            ),
          );
        },
      ),
    );
  }
}