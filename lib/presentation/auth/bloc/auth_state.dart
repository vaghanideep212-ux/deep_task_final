import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class LoginSuccess extends AuthState {
  final String username;
  const LoginSuccess(this.username);

  @override
  List<Object?> get props => [username];
}

class ForgotPasswordEmailSent extends AuthState {
  final String email;
  const ForgotPasswordEmailSent(this.email);

  @override
  List<Object?> get props => [email];
}

class VerificationPending extends AuthState {
  final String email;
  final int secondsRemaining;
  final bool isResendEnabled;

  const VerificationPending({
    required this.email,
    required this.secondsRemaining,
    this.isResendEnabled = false,
  });

  VerificationPending copyWith({
    String? email,
    int? secondsRemaining,
    bool? isResendEnabled,
  }) {
    return VerificationPending(
      email: email ?? this.email,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isResendEnabled: isResendEnabled ?? this.isResendEnabled,
    );
  }

  @override
  List<Object?> get props => [email, secondsRemaining, isResendEnabled];
}

class VerificationSuccess extends AuthState {
  final String code;
  const VerificationSuccess(this.code);

  @override
  List<Object?> get props => [code];
}

class PasswordResetSuccess extends AuthState {
  const PasswordResetSuccess();
}

class AuthFailure extends AuthState {
  final String error;
  const AuthFailure(this.error);

  @override
  List<Object?> get props => [error];
}
