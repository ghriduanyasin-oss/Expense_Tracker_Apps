import 'package:flutter/foundation.dart' show immutable;

@immutable
abstract class AuthEvent {
  const AuthEvent();
}

class AuthEventInitialize extends AuthEvent {
  const AuthEventInitialize();
}

class AuthEventEmailVerification extends AuthEvent {
  const AuthEventEmailVerification();
}


class AuthEventLogIn extends AuthEvent {
  final String email;
  final String password;
  const AuthEventLogIn(this.email, this.password);
}

class AuthEventRegister extends AuthEvent {
  final String userName;
  final String email;
  final String password;
  const AuthEventRegister(this.userName, this.email, this.password);
}

class AuthEventSholdRegister extends AuthEvent {
  const AuthEventSholdRegister();
}

class AuthEventForgotPassword extends AuthEvent {
  final String? email;
  const AuthEventForgotPassword({this.email});
}


class AuthEventLogOut extends AuthEvent {
  const AuthEventLogOut();
}