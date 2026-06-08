import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends AuthEvent {
  final String username;
  final String password;
  final bool rememberMe;

  const LoginSubmitted({
    required this.username,
    required this.password,
    required this.rememberMe,
  });

  @override
  List<Object?> get props => [username, password, rememberMe];
}

class ForgotPasswordSubmitted extends AuthEvent {
  final String email;

  const ForgotPasswordSubmitted({required this.email});

  @override
  List<Object?> get props => [email];
}

class VerificationCodeSubmitted extends AuthEvent {
  final String code;

  const VerificationCodeSubmitted({required this.code});

  @override
  List<Object?> get props => [code];
}

class ResetPasswordSubmitted extends AuthEvent {
  final String password;
  final String confirmPassword;

  const ResetPasswordSubmitted({
    required this.password,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [password, confirmPassword];
}

class ResendCodeRequested extends AuthEvent {
  final String email;

  const ResendCodeRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

class TimerTick extends AuthEvent {
  final int secondsRemaining;

  const TimerTick(this.secondsRemaining);

  @override
  List<Object?> get props => [secondsRemaining];
}

class CheckAuthStatus extends AuthEvent {
  const CheckAuthStatus();
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
