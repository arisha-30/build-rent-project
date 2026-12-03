import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/account_model.dart';
import 'auth_repository.dart';

/// Local prototype only: never use client-side credentials for production auth.
/// Passwords are salted/digested rather than saved as plaintext. A backend should
/// replace this entire repository, including password handling and validation.
class LocalAuthRepository implements AuthRepository {
  static const storageKey = 'build_rent_accounts_v1';
  static const vendorEmail = 'admin@gmail.com';
  static const vendorPassword = 'admin123';
  static const customerEmail = 'user@gmail.com';
  static const customerPassword = 'user123';
  static const vendorId = 'demo-vendor';
  static const customerId = 'demo-customer';
  Future<void> _queue = Future.value();

  String _digest(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
  Future<List<Map<String, dynamic>>> _read(SharedPreferences prefs) async {
    final raw = prefs.getString(storageKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  Future<Account> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required AccountRole role,
  }) {
    final operation = _queue.then((_) async {
      final normalized = email.trim().toLowerCase();
      if (firstName.trim().isEmpty || lastName.trim().isEmpty) {
        throw const AuthException('Please enter your first and last name.');
      }
      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(normalized)) {
        throw const AuthException('Enter a valid email address.');
      }
      if (password.trim().length < 8) {
        throw const AuthException('Use a password with at least 8 characters.');
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        final records = await _read(prefs);
        if ([vendorEmail, customerEmail].contains(normalized) ||
            records.any((r) => r['account']['email'] == normalized)) {
          throw const AuthException(
            'An account with this email already exists. Please sign in.',
          );
        }
        final random = Random.secure();
        final salt = base64UrlEncode(
          List.generate(24, (_) => random.nextInt(256)),
        );
        final id = base64UrlEncode(
          List.generate(18, (_) => random.nextInt(256)),
        );
        final account = Account(
          id: id,
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          email: normalized,
          role: role,
        );
        records.add({
          'account': account.toJson(),
          'salt': salt,
          'digest': _digest(password, salt),
        });
        if (!await prefs.setString(storageKey, jsonEncode(records))) {
          throw const AuthException(
            'Could not save your account. Please try again.',
          );
        }
        return account;
      } on AuthException {
        rethrow;
      } catch (_) {
        throw const AuthException(
          'Account storage is unavailable. Please try again.',
        );
      }
    });
    _queue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return operation;
  }

  @override
  Future<Account> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (normalized == vendorEmail && password == vendorPassword) {
      return const Account(
        id: vendorId,
        firstName: 'Ali',
        lastName: 'Builders',
        email: vendorEmail,
        role: AccountRole.vendor,
      );
    }
    if (normalized == customerEmail && password == customerPassword) {
      return const Account(
        id: customerId,
        firstName: 'Shahla',
        lastName: 'Abbasi',
        email: customerEmail,
        role: AccountRole.customer,
      );
    }
    try {
      final records = await _read(await SharedPreferences.getInstance());
      for (final record in records) {
        if (record['account']['email'] == normalized &&
            _digest(password, record['salt']) == record['digest']) {
          return Account.fromJson(Map<String, dynamic>.from(record['account']));
        }
      }
    } catch (_) {
      throw const AuthException(
        'Account storage is unavailable. Please try again.',
      );
    }
    throw const AuthException('The email or password is incorrect.');
  }

  @override
  Future<void> signOut() async {}
}
