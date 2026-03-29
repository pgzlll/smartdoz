import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/datasources/remote/firestore_user_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/auth/get_auth_state_use_case.dart';
import '../domain/usecases/auth/register_use_case.dart';
import '../domain/usecases/auth/sign_in_use_case.dart';
import '../domain/usecases/auth/sign_out_use_case.dart';
import '../presentation/auth/bloc/auth_bloc.dart';

final sl = GetIt.instance; // sl = service locator

/// Tüm bağımlılıkları kaydeder.
/// [main.dart] içinde [WidgetsFlutterBinding.ensureInitialized()] sonrası çağrılır.
Future<void> setupDependencies() async {
  // ── Firebase (Singleton — uygulama boyunca tek örnek) ──────────────────────
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // ── Datasources ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FirestoreUserDatasource>(
    () => FirestoreUserDatasource(firestore: sl()),
  );

  // ── Repositories ───────────────────────────────────────────────────────────
  // Interface'e karşı kayıt: presentation ve domain katmanları
  // AuthRepository tipini görür, AuthRepositoryImpl'i değil.
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      firebaseAuth: sl(),
      googleSignIn: sl(),
      userDatasource: sl(),
    ),
  );

  // ── Use Cases (Factory — her çağrıda yeni örnek) ───────────────────────────
  sl.registerFactory(() => SignInUseCase(sl()));
  sl.registerFactory(() => RegisterUseCase(sl()));
  sl.registerFactory(() => SignOutUseCase(sl()));
  sl.registerFactory(() => GetAuthStateUseCase(sl()));

  // ── BLoC (Factory — her widget tree ihtiyacında yeni örnek) ───────────────
  sl.registerFactory(
    () => AuthBloc(
      signInUseCase: sl(),
      registerUseCase: sl(),
      signOutUseCase: sl(),
      getAuthStateUseCase: sl(),
    ),
  );
}