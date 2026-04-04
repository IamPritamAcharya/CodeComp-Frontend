import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/token_storage.dart';
import '../models/user_model.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final TokenStorage storage;

  AuthBloc(this.storage) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoggedIn>(_onLoggedIn);
    on<LoggedOut>(_onLoggedOut);
  }

  Future<void> _onAppStarted(
      AppStarted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final token = await storage.getToken();

    if (token != null) {
      // NOTE: userId/email not stored yet → we’ll improve later
      emit(AuthAuthenticated(
        UserModel(token: token, userId: 0, email: ""),
      ));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoggedIn(
      LoggedIn event, Emitter<AuthState> emit) async {
    await storage.saveToken(event.token);

    emit(AuthAuthenticated(UserModel(
      token: event.token,
      userId: event.userId,
      email: event.email,
    )));
  }

  Future<void> _onLoggedOut(
      LoggedOut event, Emitter<AuthState> emit) async {
    await storage.clear();
    emit(AuthUnauthenticated());
  }
}