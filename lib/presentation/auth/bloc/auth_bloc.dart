import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/usecases/auth/get_auth_state_use_case.dart';
import '../../../domain/usecases/auth/register_use_case.dart';
import '../../../domain/usecases/auth/sign_in_use_case.dart';
import '../../../domain/usecases/auth/sign_out_use_case.dart';


part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required SignInUseCase signInUseCase,
    required RegisterUseCase registerUseCase,
    required SignOutUseCase signOutUseCase,
    required GetAuthStateUseCase getAuthStateUseCase,
  })  : _signIn = signInUseCase,
        _register = registerUseCase,
        _signOut = signOutUseCase,
        _getAuthState = getAuthStateUseCase,
        super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthForgotPasswordRequested>(_onForgotPassword);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthProfileUpdated>(_onProfileUpdated);
  }

  final SignInUseCase _signIn;
  final RegisterUseCase _register;
  final SignOutUseCase _signOut;
  final GetAuthStateUseCase _getAuthState;

  // _authSubscription artık emit.onEach ile yönetildiği için
  // manuel subscription tutmaya gerek yok — temizlendi.

  // ── Handlers ───────────────────────────────────────────────────────────────

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    await emit.onEach(
      _getAuthState(),
      onData: (user) {
        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(const AuthUnauthenticated());
        }
      },
      onError: (_, __) => emit(const AuthUnauthenticated()),
    );
  }

  Future<void> _onSignIn(
      AuthSignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _signIn(
        email: event.email,
        password: event.password,
      ).timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw const UnknownAuthFailure(
          'Sunucu yanıt vermedi. İnternet bağlantını kontrol et.',
        ),
      );
      emit(AuthAuthenticated(user));
    } on AuthFailure catch (e) {
      emit(AuthFailureState(e.message));
    } catch (e) {
      emit(AuthFailureState('Beklenmedik hata: ${e.toString()}'));
    }
  }

  Future<void> _onRegister(
      AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _register(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      ).timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw const UnknownAuthFailure(
          'Sunucu yanıt vermedi. İnternet bağlantını kontrol et.',
        ),
      );
      emit(AuthAuthenticated(user));
    } on AuthFailure catch (e) {
      emit(AuthFailureState(e.message));
    } catch (e) {
      emit(AuthFailureState('Beklenmedik hata: ${e.toString()}'));
    }
  }

  Future<void> _onSignOut(
      AuthSignOutRequested event, Emitter<AuthState> emit) async {
    try {
      await _signOut();
      // authStateChanges stream otomatik olarak AuthUnauthenticated emit eder
    } catch (_) {
      // Çıkış hatası kullanıcıyı bloklamasın — sessizce geç
    }
  }

  Future<void> _onGoogleSignIn(
      AuthGoogleSignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      // Burası önemli: signInUseCase üzerinden repository'ye erişiyoruz
      final user = await _signIn.repository.signInWithGoogle();
      emit(AuthAuthenticated(user));
    } on AuthFailure catch (e) {
      emit(AuthFailureState(e.message));
    } catch (e) {
      emit(const AuthFailureState('Google girişi başarısız oldu.'));
    }
  }

  Future<void> _onForgotPassword(
      AuthForgotPasswordRequested event, Emitter<AuthState> emit) async {
    try {
      await _signIn.repository.sendPasswordResetEmail(email: event.email);
      // Başarılı olursa bir şey emit etmiyoruz, ekran tarafında snackbar göstereceğiz.
    } catch (e) {
      emit(const AuthFailureState('Sıfırlama e-postası gönderilemedi.'));
    }
  }

  void _onProfileUpdated(
      AuthProfileUpdated event, Emitter<AuthState> emit) {
    emit(AuthAuthenticated(event.user));
  }
}