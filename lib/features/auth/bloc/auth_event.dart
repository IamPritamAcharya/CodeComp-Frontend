abstract class AuthEvent {}

class AppStarted extends AuthEvent {}

class LoggedIn extends AuthEvent {
  final String token;
  final int userId;
  final String email;

  LoggedIn(this.token, this.userId, this.email);
}

class LoggedOut extends AuthEvent {}