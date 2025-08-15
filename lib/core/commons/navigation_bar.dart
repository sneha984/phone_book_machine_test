import 'package:flutter/material.dart';
import 'package:phone_book_machine_test/core/commons/snackbar.dart';
import 'package:phone_book_machine_test/features/contacts/screens/add_contacts.dart';
import 'package:phone_book_machine_test/features/contacts/screens/favorite_screen.dart';
import 'package:phone_book_machine_test/features/contacts/screens/phone_list.dart';
import 'package:phone_book_machine_test/theme/palette.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  _NavBarState createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    PhoneListPage(),
    AddContactPage(),
    FavoriteContactsPage()
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await confirmQuitDialog(context);
        if (shouldPop == true) {}
        return shouldPop ?? false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Palette.blackColor,
        body: _pages[_selectedIndex],
        floatingActionButton: FloatingActionButton(
          shape: const CircleBorder(),
          onPressed: () {
            _onItemTapped(1);
          },
          backgroundColor: Palette.primaryColor,
          child: Icon(
            Icons.add,
            size: screenHeight * 0.035,
            color: Palette.whiteColor,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: SizedBox(
          height: screenHeight * 0.075,
          child: BottomAppBar(
            color: Colors.grey.withOpacity(0.2),
            shape: const CircularNotchedRectangle(),
            notchMargin: 6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.home,
                    color: _selectedIndex == 0
                        ? Palette.primaryColor
                        : Palette.secondaryColor,
                  ),
                  onPressed: () => _onItemTapped(0),
                ),
                const SizedBox(width: 40),
                IconButton(
                  icon: Icon(
                    Icons.star,
                    color: _selectedIndex == 2
                        ? Palette.primaryColor
                        : Palette.secondaryColor,
                  ),
                  onPressed: () => _onItemTapped(2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
