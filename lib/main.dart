import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/di.dart';
import 'app/firebase_options.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'package:smartdoz/presentation/auth/bloc/auth_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase başlat
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Dependency Injection kurulumu
  await setupDependencies();

  runApp(const SmartDozApp());
}

class SmartDozApp extends StatelessWidget {
  const SmartDozApp({super.key});

  @override
  Widget build(BuildContext context) {
    // AuthBloc en üste — tüm uygulama boyunca tek örnek
    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>()..add(const AuthStarted()),
      child: Builder(
        builder: (context) {
          // Router, authBloc'u dinlemek için BuildContext'e ihtiyaç duyar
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