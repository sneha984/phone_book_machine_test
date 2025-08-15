import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final supabase = Supabase.instance.client;

  Future<String?> signUp(String email, String password) async {
    final response =
        await supabase.auth.signUp(email: email, password: password);
    return response.user?.id;
  }

  Future<String?> signIn(String email, String password) async {
    final response = await supabase.auth
        .signInWithPassword(email: email, password: password);
    return response.user?.id;
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }
}
