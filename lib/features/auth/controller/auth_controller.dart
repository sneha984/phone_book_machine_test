import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/user_storage.dart';
import '../repository/auth_repository.dart';

class AuthController extends StateNotifier<void> {
  final AuthRepository repository;
  String? _currentUserId;

  AuthController(this.repository) : super(null);

  String? get currentUserId => _currentUserId;

  Future<bool> signIn(String email, String password) async {
    final userId = await repository.signIn(email, password);
    if (userId != null) {
      _currentUserId = userId;
      return true;
    }
    return false;
  }

  Future<bool> signUp(String email, String password) async {
    final userId = await repository.signUp(email, password);
    if (userId != null) {
      _currentUserId = userId;
      return true;
    }
    return false;
  }

  Future<void> signOut() async {
    _currentUserId = null;
    await repository.signOut();
    await UserStorage.clearUserId();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, void>((ref) {
  return AuthController(AuthRepository());
});
