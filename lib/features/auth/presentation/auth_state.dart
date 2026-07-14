import '../data/models/current_user.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  const AuthState({this.status = AuthStatus.initial, this.user, this.message});

  final AuthStatus status;
  final CurrentUser? user;
  final String? message;

  AuthState copyWith({
    AuthStatus? status,
    CurrentUser? user,
    String? message,
    bool clearUser = false,
    bool clearMessage = false,
  }) => AuthState(
    status: status ?? this.status,
    user: clearUser ? null : user ?? this.user,
    message: clearMessage ? null : message ?? this.message,
  );
}
