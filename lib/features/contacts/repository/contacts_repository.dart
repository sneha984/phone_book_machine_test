import 'package:supabase_flutter/supabase_flutter.dart';

class ContactsRepository {
  final SupabaseClient _client;

  ContactsRepository(this._client);

  Future<List<Map<String, dynamic>>> fetchContacts() async {
    final response = await _client
        .from('contacts')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> deleteContact(String id) async {
    await _client.from('contacts').delete().eq('id', id);
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    await _client
        .from('contacts')
        .update({'is_favorite': isFavorite}).eq('id', id);
  }

  Future<void> addContact({
    required String name,
    required String phone,
  }) async {
    final response = await _client.from('contacts').insert({
      'name': name,
      'phone': phone,
    }).select();

    if (response.isEmpty) {
      throw Exception("Error adding contact");
    }
  }

  Future<void> updateContact({
    required String id,
    required String name,
    required String phone,
  }) async {
    final response = await _client
        .from('contacts')
        .update({'name': name, 'phone': phone})
        .eq('id', id)
        .select();

    if (response.isEmpty) {
      throw Exception("Error updating contact");
    }
  }

  Future<List<Map<String, dynamic>>> fetchFavorites() async {
    final response = await _client
        .from('contacts')
        .select()
        .eq('is_favorite', true)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> removeFromFavorites(String id) async {
    await _client.from('contacts').update({'is_favorite': false}).eq('id', id);
  }
}
