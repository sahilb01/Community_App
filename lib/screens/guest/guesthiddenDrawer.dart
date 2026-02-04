import 'package:anand_ms_main/screens/guest/GuestExPresidentList.dart';
import 'package:flutter/material.dart';
import 'package:anand_ms_main/screens/guest/Just_view.dart';
import 'package:anand_ms_main/screens/guest/guestCommitteeDetails.dart';
import 'package:anand_ms_main/screens/other/login.dart';
import 'package:anand_ms_main/screens/other/searchScreen.dart';
import 'package:hidden_drawer_menu/hidden_drawer_menu.dart';

class guestHiddenDrawer extends StatefulWidget {
  const guestHiddenDrawer({super.key});

  @override
  _guestHiddenDrawerState createState() => _guestHiddenDrawerState();
}

class _guestHiddenDrawerState extends State<guestHiddenDrawer> {
  @override
  Widget build(BuildContext context) {
    List<ScreenHiddenDrawer> items = [
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'City',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.orange, fontSize: 24),
          colorLineSelected: Colors.orange,
        ),
        const GuestHomeScreen(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'Samity',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.orange, fontSize: 24),
          colorLineSelected: Colors.orange,
        ),
        const GuestcommitteeDetailsScreen(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'Admin',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.amber, fontSize: 24),
          colorLineSelected: Colors.amber,
        ),
        const MyLogin(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'Search',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.amber, fontSize: 24),
          colorLineSelected: Colors.amber,
        ),
        const SearchScreen(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'Ex-Presidents',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.amber, fontSize: 24),
          colorLineSelected: Colors.amber,
        ),
        const GuestExPresidentList(),
      ),
    ];

    return HiddenDrawerMenu(
      backgroundColorMenu: Colors.teal.shade200,
      backgroundColorAppBar: Colors.lightBlue.shade600,
      screens: items,
      slidePercent: 50.0,
      contentCornerRadius: 40.0,
    );
  }
}
