import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_book_machine_test/core/commons/global_variables/global_variables.dart';
import 'package:phone_book_machine_test/theme/palette.dart';

import '../controller/contacts_controller.dart';

final favoriteContactsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final state = ref.watch(contactsControllerProvider);
  return state.contacts.where((c) => c['is_favorite'] == true).toList();
});

class FavoriteContactsPage extends ConsumerStatefulWidget {
  const FavoriteContactsPage({super.key});

  @override
  ConsumerState<FavoriteContactsPage> createState() =>
      _FavoriteContactsPageState();
}

class _FavoriteContactsPageState extends ConsumerState<FavoriteContactsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(contactsControllerProvider);
      if (state.contacts.isEmpty) {
        ref.read(contactsControllerProvider.notifier).fetchFavorites();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactsControllerProvider);
    final controller = ref.read(contactsControllerProvider.notifier);
    final favorites = ref.watch(favoriteContactsProvider);

    final tealColor = const Color(0xFF009688);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Favorite Contacts',
          style: GoogleFonts.urbanist(
            color: Palette.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Palette.primaryColor),
        elevation: 0,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : favorites.isEmpty
              ? Center(
                  child: Text(
                    'No favorites yet',
                    style: GoogleFonts.urbanist(color: Colors.white54),
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.all(width * 0.04),
                  itemCount: favorites.length,
                  separatorBuilder: (context, index) =>
                      SizedBox(height: height * 0.015),
                  itemBuilder: (context, index) {
                    final contact = favorites[index];

                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.04,
                        vertical: height * 0.015,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: tealColor.withOpacity(0.2),
                            radius: width * 0.07,
                            child: Text(
                              (contact['name']?.isNotEmpty ?? false)
                                  ? contact['name'][0].toUpperCase()
                                  : '?',
                              style: GoogleFonts.urbanist(
                                color: tealColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(width: width * 0.04),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  contact['name'] ?? '',
                                  style: GoogleFonts.urbanist(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: height * 0.005),
                                Text(
                                  contact['phone'] ?? '',
                                  style: GoogleFonts.urbanist(
                                      color: Colors.white54),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.star,
                              color: Palette.primaryColor,
                              size: width * 0.07,
                            ),
                            onPressed: () =>
                                controller.removeFavoriteById(contact['id']),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
