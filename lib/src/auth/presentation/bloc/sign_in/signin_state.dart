part of 'signin_cubit.dart';

sealed class SignInState extends Equatable {
  const SignInState();

  @override
  List<Object?> get props => [];
}

final class SignInInitial extends SignInState {}

class SignInLoading extends SignInState {}

class SignInFailure extends SignInState {
  final String error;
  const SignInFailure(this.error);
  @override
  List<Object?> get props => [error];
}

class SignInSuccess extends SignInState {}

class PasswordResetSuccess extends SignInState {}
