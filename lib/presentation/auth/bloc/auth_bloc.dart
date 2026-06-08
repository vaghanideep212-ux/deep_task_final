import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  Timer? _timer;
  String _currentEmail = '';

  AuthBloc() : super(const AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<ForgotPasswordSubmitted>(_onForgotPasswordSubmitted);
    on<VerificationCodeSubmitted>(_onVerificationCodeSubmitted);
    on<ResetPasswordSubmitted>(_onResetPasswordSubmitted);
    on<ResendCodeRequested>(_onResendCodeRequested);
    on<TimerTick>(_onTimerTick);
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      final username = prefs.getString('username');
      if (isLoggedIn && username != null) {
        emit(LoginSuccess(username));
      } else {
        emit(const AuthInitial());
      }
    } catch (_) {
      emit(const AuthInitial());
    }
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    if (event.username.trim().isEmpty) {
      emit(const AuthFailure("Username cannot be empty"));
      return;
    }
    if (event.password.length < 4) {
      emit(const AuthFailure("Password must be at least 4 characters"));
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('username', event.username);
    } catch (_) {}

    emit(LoginSuccess(event.username));
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('is_logged_in');
      await prefs.remove('username');
    } catch (_) {}
    emit(const AuthInitial());
  }

  Future<void> _onForgotPasswordSubmitted(
    ForgotPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    final email = event.email.trim();
    if (email.isEmpty || !email.contains('@')) {
      emit(const AuthFailure("Please enter a valid email address"));
      return;
    }

    _currentEmail = email;
    emit(ForgotPasswordEmailSent(email));

    emit(VerificationPending(
      email: email,
      secondsRemaining: 20,
      isResendEnabled: false,
    ));

    _startTimer(email);
  }

  void _onTimerTick(
    TimerTick event,
    Emitter<AuthState> emit,
  ) {
    if (state is VerificationPending) {
      final currentState = state as VerificationPending;
      emit(currentState.copyWith(
        secondsRemaining: event.secondsRemaining,
        isResendEnabled: event.secondsRemaining == 0,
      ));
    }
  }

  Future<void> _onVerificationCodeSubmitted(
    VerificationCodeSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    final code = event.code.trim();
    if (code.length != 4) {
      emit(const AuthFailure("Please enter a 4-digit code"));
      // Restore verification state
      emit(VerificationPending(
        email: _currentEmail,
        secondsRemaining: 0,
        isResendEnabled: true,
      ));
      return;
    }

    // Mock validation: accept any code, but check if user inputted something
    if (code == "7423" || code == "1234" || code.isNotEmpty) {
      _timer?.cancel();
      emit(VerificationSuccess(code));
    } else {
      emit(const AuthFailure("Invalid code"));
      emit(VerificationPending(
        email: _currentEmail,
        secondsRemaining: 0,
        isResendEnabled: true,
      ));
    }
  }

  Future<void> _onResendCodeRequested(
    ResendCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 500));

    emit(VerificationPending(
      email: event.email,
      secondsRemaining: 20,
      isResendEnabled: false,
    ));

    _startTimer(event.email);
  }

  Future<void> _onResetPasswordSubmitted(
    ResetPasswordSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));

    if (event.password.length < 6) {
      emit(const AuthFailure("Password must be at least 6 characters"));
      return;
    }
    if (event.password != event.confirmPassword) {
      emit(const AuthFailure("Passwords do not match"));
      return;
    }

    emit(const PasswordResetSuccess());
  }

  void _startTimer(String email) {
    _timer?.cancel();
    int count = 20;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      count--;
      if (count <= 0) {
        timer.cancel();
        add(const TimerTick(0));
      } else {
        add(TimerTick(count));
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
