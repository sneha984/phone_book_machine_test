import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repository/contacts_repository.dart';

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  return ContactsRepository(Supabase.instance.client);
});

class ContactsState {
  final List<Map<String, dynamic>> contacts;
  final bool isLoading;
  final String searchQuery;

  ContactsState({
    required this.contacts,
    required this.isLoading,
    required this.searchQuery,
  });

  ContactsState copyWith({
    List<Map<String, dynamic>>? contacts,
    bool? isLoading,
    String? searchQuery,
  }) {
    return ContactsState(
      contacts: contacts ?? this.contacts,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ContactsController extends StateNotifier<ContactsState> {
  final ContactsRepository repository;

  ContactsController(this.repository)
      : super(ContactsState(
          contacts: [],
          isLoading: true,
          searchQuery: '',
        ));

  Future<void> fetchContacts() async {
    state = state.copyWith(isLoading: true);
    try {
      final data = await repository.fetchContacts();
      state = state.copyWith(contacts: data, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addContact(String name, String phone) async {
    if (name.isEmpty || phone.isEmpty) {
      throw Exception("Please enter both name and phone");
    }
    await repository.addContact(name: name, phone: phone);
  }

  Future<void> updateContact(String id, String name, String phone) async {
    if (name.isEmpty || phone.isEmpty) {
      throw Exception("Please enter both name and phone");
    }
    await repository.updateContact(id: id, name: name, phone: phone);
  }

  Future<void> deleteContact(int index) async {
    final id = state.contacts[index]['id'];
    await repository.deleteContact(id);
    final updatedList = List<Map<String, dynamic>>.from(state.contacts)
      ..removeAt(index);
    state = state.copyWith(contacts: updatedList);
  }

  Future<void> toggleFavorite(int index) async {
    final contact = state.contacts[index];
    final newFavorite = !(contact['is_favorite'] ?? false);
    await repository.toggleFavorite(contact['id'], newFavorite);

    final updatedList = List<Map<String, dynamic>>.from(state.contacts);
    updatedList[index]['is_favorite'] = newFavorite;
    state = state.copyWith(contacts: updatedList);
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  List<Map<String, dynamic>> get filteredContacts {
    if (state.searchQuery.isEmpty) return state.contacts;
    return state.contacts.where((c) {
      return c['name']
              .toString()
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase()) ||
          c['phone']
              .toString()
              .toLowerCase()
              .contains(state.searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> fetchFavorites() async {
    state = state.copyWith(isLoading: true);
    try {
      final data = await repository.fetchFavorites();
      state = state.copyWith(contacts: data, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> toggleFavoriteById(String id, bool isFavorite) async {
    await repository.toggleFavorite(id, isFavorite);
    final updatedList = state.contacts.map((c) {
      if (c['id'] == id) {
        return {...c, 'is_favorite': !(c['is_favorite'] ?? false)};
      }
      return c;
    }).toList();

    state = state.copyWith(contacts: updatedList);
  }

  Future<void> removeFavoriteById(String id) async {
    await repository.removeFromFavorites(id);

    final updatedList = state.contacts.map((c) {
      if (c['id'] == id) {
        return {...c, 'is_favorite': false};
      }
      return c;
    }).toList();

    state = state.copyWith(contacts: updatedList);
  }
}

final contactsControllerProvider =
    StateNotifierProvider<ContactsController, ContactsState>((ref) {
  return ContactsController(ref.watch(contactsRepositoryProvider));
});
