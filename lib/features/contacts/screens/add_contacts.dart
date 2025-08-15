import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_book_machine_test/theme/palette.dart';

import '../../../core/commons/global_variables/global_variables.dart';
import '../controller/contacts_controller.dart';

class AddContactPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<AddContactPage> createState() => _AddContactPageState();
}

class _AddContactPageState extends ConsumerState<AddContactPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  Future<void> _addContact() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter both name and phone')),
      );
      return;
    }

    try {
      await ref
          .read(contactsControllerProvider.notifier)
          .addContact(name, phone);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Contact added successfully!')),
      );

      _nameController.clear();
      _phoneController.clear();

      await ref.read(contactsControllerProvider.notifier).fetchContacts();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding contact: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.blackColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Palette.blackColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Palette.primaryColor),
        title: Text(
          'Add Contact',
          style: GoogleFonts.urbanist(
            color: Palette.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: width * 0.07,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: height * 0.03,
            ),
            SizedBox(
              height: height * 0.07,
              child: TextField(
                controller: _nameController,
                style: GoogleFonts.urbanist(
                    color: Colors.white, fontSize: width * 0.045),
                decoration: InputDecoration(
                  labelText: 'Name',
                  labelStyle: GoogleFonts.urbanist(
                    color: Colors.grey[400],
                    fontSize: width * 0.045 * 0.9,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1E1E1E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(height: height * 0.02),
            SizedBox(
              height: height * 0.07,
              child: TextField(
                controller: _phoneController,
                style: GoogleFonts.urbanist(
                    color: Colors.white, fontSize: width * 0.045),
                decoration: InputDecoration(
                  labelText: 'Phone',
                  labelStyle: GoogleFonts.urbanist(
                    color: Colors.grey[400],
                    fontSize: width * 0.045 * 0.9,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1E1E1E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),
            ),
            SizedBox(height: height * 0.07),
            SizedBox(
              height: height * 0.065,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.zero,
                ),
                onPressed: _addContact,
                child: Text(
                  'Save',
                  style: GoogleFonts.urbanist(
                    fontSize: width * 0.045,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
