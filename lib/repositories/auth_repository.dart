import '../model/account_model.dart';

/// Implement this contract with your API/Firebase client when the backend is ready.
/// The server must determine the returned account role and enforce ownership.
abstract class AuthRepository {
  Future<Account> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required AccountRole role,
  });
  Future<Account> signIn({required String email, required String password});
  Future<void> signOut();
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}
