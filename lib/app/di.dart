import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/datasources/remote/firestore_medication_datasource.dart';
import '../data/datasources/remote/firestore_user_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/medication_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/medication_repository.dart';
import '../domain/usecases/auth/get_auth_state_use_case.dart';
import '../domain/usecases/auth/register_use_case.dart';
import '../domain/usecases/auth/sign_in_use_case.dart';
import '../domain/usecases/auth/sign_out_use_case.dart';
import '../domain/usecases/medications/add_medication_use_case.dart';
import '../domain/usecases/medications/delete_medication_use_case.dart';
import '../domain/usecases/medications/update_medication_use_case.dart';
import '../domain/usecases/medications/watch_medications_use_case.dart';
import '../presentation/auth/bloc/auth_bloc.dart';
import '../presentation/medications/bloc/medication_bloc.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // ── Firebase ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn());

  // ── Datasources ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<FirestoreUserDatasource>(
    () => FirestoreUserDatasource(firestore: sl()),
  );
  sl.registerLazySingleton<FirestoreMedicationDatasource>(
    () => FirestoreMedicationDatasource(firestore: sl()),
  );

  // ── Repositories ───────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      firebaseAuth: sl(),
      googleSignIn: sl(),
      userDatasource: sl(),
    ),
  );
  sl.registerLazySingleton<MedicationRepository>(
    () => MedicationRepositoryImpl(
      datasource: sl(),
      firebaseAuth: sl(),
    ),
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
    ),
  );
}