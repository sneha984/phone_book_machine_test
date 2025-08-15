import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_book_machine_test/theme/palette.dart';

import '../../../core/commons/global_variables/global_variables.dart';
import '../../auth/controller/auth_controller.dart';
import '../../auth/screens/login_screen.dart';
import '../controller/contacts_controller.dart';
import 'edit_contacts.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredContactsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final state = ref.watch(contactsControllerProvider);
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return state.contacts;
  return state.contacts
      .where((c) =>
          c['name'].toString().toLowerCase().contains(query.toLowerCase()))
      .toList();
});

class PhoneListPage extends ConsumerStatefulWidget {
  const PhoneListPage({super.key});

  @override
  ConsumerState<PhoneListPage> createState() => _PhoneListPageState();
}

class _PhoneListPageState extends ConsumerState<PhoneListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(contactsControllerProvider);
      if (state.contacts.isEmpty) {
        ref.read(contactsControllerProvider.notifier).fetchContacts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactsControllerProvider);
    final controller = ref.read(contactsControllerProvider.notifier);
    final filteredContacts = ref.watch(filteredContactsProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Contacts',
          style: GoogleFonts.urbanist(
              color: Palette.secondaryColor,
              fontWeight: FontWeight.bold,
              fontSize: width * 0.075),
        ),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: Icon(
              Icons.logout,
              color: Palette.secondaryColor,
              size: width * 0.05,
            ),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const SignInScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: state.isLoading
          ? Center(
              child: CircularProgressIndicator(
              color: Palette.primaryColor,
            ))
          : Column(
              children: [
                SizedBox(height: height * 0.02),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                  child: TextField(
                    onChanged: (value) =>
                        ref.read(searchQueryProvider.notifier).state = value,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      prefixIcon:
                          const Icon(Icons.search, color: Colors.white54),
                      hintText: 'Search',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.grey[900],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height * 0.036),
                Expanded(
                  child: filteredContacts.isEmpty
                      ? const Center(
                          child: Text(
                            'No contacts found',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.separated(
                          itemCount: filteredContacts.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: height * 0.02),
                          itemBuilder: (context, index) {
                            final contact = filteredContacts[index];
                            final realIndex = state.contacts.indexOf(contact);

                            return Dismissible(
                              key: UniqueKey(),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                alignment: Alignment.centerRight,
                                child: const Icon(Icons.delete,
                                    color: Colors.white),
                              ),
                              onDismissed: (_) =>
                                  controller.deleteContact(realIndex),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditContactPage(
                                        contactId: contact['id'],
                                        currentName: contact['name'].toString(),
                                        currentPhone: contact['phone'],
                                      ),
                                    ),
                                  ).then((updated) {
                                    if (updated == true) {
                                      controller.fetchContacts();
                                    }
                                  });
                                },
                                child: Container(
                                  width: width * 0.9,
                                  height: height * 0.1,
                                  margin: EdgeInsets.symmetric(
                                      horizontal: width * 0.05),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: width * 0.03,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[900],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.white10, width: 1),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.5),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: height * 0.06,
                                        height: height * 0.06,
                                        decoration: BoxDecoration(
                                          color: Palette.primaryColor
                                              .withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.person,
                                          color: Palette.primaryColor,
                                          size: height * 0.035,
                                        ),
                                      ),
                                      SizedBox(width: width * 0.04),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              contact['name'] ?? '',
                                              style: GoogleFonts.urbanist(
                                                color: Colors.white,
                                                fontSize: height * 0.022,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              contact['phone'] ?? '',
                                              style: GoogleFonts.urbanist(
                                                color: Colors.white70,
                                                fontSize: height * 0.018,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          (contact['is_favorite'] ?? false)
                                              ? Icons.star
                                              : Icons.star_border,
                                          color:
                                              (contact['is_favorite'] ?? false)
                                                  ? Palette.primaryColor
                                                  : Colors.white,
                                          size: height * 0.03,
                                        ),
                                        onPressed: () =>
                                            controller.toggleFavoriteById(
                                                contact['id'],
                                                contact['is_favorite']),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
