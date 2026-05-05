import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'app/di.dart';
import 'app/firebase_options.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'presentation/auth/bloc/auth_bloc.dart';
import 'services/notification/local_notification_service.dart';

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

  // ── Firebase ───────────────────────────────────────────────────────────────
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ── Dependency Injection ───────────────────────────────────────────────────
  await setupDependencies();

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

class SmartDozApp extends StatelessWidget {
  const SmartDozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>()..add(const AuthStarted()),
      child: Builder(
        builder: (context) {
          final authBloc = context.read<AuthBloc>();
          final router = createRouter(authBloc);

          return MaterialApp.router(
            title: 'SmartDoz',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            routerConfig: router,
          );
        },
      ),
    );
  }
}