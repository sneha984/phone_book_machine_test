import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_book_machine_test/core/commons/navigation_bar.dart';
import 'package:phone_book_machine_test/theme/palette.dart';

import '../../../core/commons/global_variables/global_variables.dart';
import '../controller/contacts_controller.dart';

class EditContactPage extends ConsumerStatefulWidget {
  final String contactId;
  final String currentName;
  final String currentPhone;

  const EditContactPage({
    super.key,
    required this.contactId,
    required this.currentName,
    required this.currentPhone,
  });

  @override
  ConsumerState<EditContactPage> createState() => _EditContactPageState();
}

class _EditContactPageState extends ConsumerState<EditContactPage> {
  late TextEditingController nameController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.currentName);
    phoneController = TextEditingController(text: widget.currentPhone);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> updateContact() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill out all fields')),
      );
      return;
    }

    try {
      await ref
          .read(contactsControllerProvider.notifier)
          .updateContact(widget.contactId, name, phone);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact updated successfully!')),
      );

      await ref.read(contactsControllerProvider.notifier).fetchContacts();

      Navigator.pop(context, true);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactsControllerProvider);

    return Scaffold(
      backgroundColor: Palette.blackColor,
      appBar: AppBar(
        title: Text(
          'Edit Contact',
          style: GoogleFonts.urbanist(
            color: Palette.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: width * 0.07,
          ),
        ),
        leading: GestureDetector(
          onTap: () {
            Navigator.push(
                context, MaterialPageRoute(builder: (context) => NavBar()));
          },
          child: Padding(
            padding: EdgeInsets.only(
                left: width * 0.026, top: height * 0.01, bottom: height * 0.01),
            child: Container(
              width: height * 0.02,
              height: height * 0.02,
              decoration: BoxDecoration(
                color: Palette.whiteColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_outlined,
                color: Palette.primaryColor,
                size: height * 0.023,
              ),
            ),
          ),
        ),
        backgroundColor: Palette.blackColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.05,
          vertical: height * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: height * 0.02),
            TextField(
              controller: nameController,
              style: GoogleFonts.urbanist(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Name',
                labelStyle: GoogleFonts.urbanist(color: Colors.white70),
                filled: true,
                fillColor: Colors.grey.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(width * 0.03),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: height * 0.02),
            TextField(
              controller: phoneController,
              style: GoogleFonts.urbanist(color: Colors.white),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone',
                labelStyle: GoogleFonts.urbanist(color: Colors.white70),
                filled: true,
                fillColor: Colors.grey.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(width * 0.03),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: height * 0.04),
            SizedBox(
              width: double.infinity,
              height: height * 0.06,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(width * 0.03),
                  ),
                ),
                onPressed: state.isLoading ? null : updateContact,
                child: state.isLoading
                    ? SizedBox(
                        height: height * 0.03,
                        width: height * 0.03,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Update Contact',
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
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
