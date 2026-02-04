import 'package:anand_ms_main/screens/admin/AdminExPresidentList.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:anand_ms_main/screens/admin/admincommitteeDetails.dart';
import 'package:anand_ms_main/screens/guest/guesthiddenDrawer.dart';
import 'package:anand_ms_main/screens/admin/home_screen.dart';
import 'package:anand_ms_main/screens/other/searchScreen.dart';
import 'package:hidden_drawer_menu/hidden_drawer_menu.dart';

class AdminHiddenDrawer extends StatefulWidget {
  const AdminHiddenDrawer({super.key});

  @override
  _AdminHiddenDrawerState createState() => _AdminHiddenDrawerState();
}

class _AdminHiddenDrawerState extends State<AdminHiddenDrawer> {
  void _signOut() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const guestHiddenDrawer()),
    );
  }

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
        const AdminHomeScreen(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'Samity',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.orange, fontSize: 24),
          colorLineSelected: Colors.orange,
        ),
        const CommitteeDetailsScreen(),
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
          name: 'Ex-President List',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.amber, fontSize: 24),
          colorLineSelected: Colors.amber,
        ),
        const AdminExPresidentList(),
      ),
      ScreenHiddenDrawer(
        ItemHiddenMenu(
          name: 'Sign Out',
          baseStyle: const TextStyle(color: Colors.white, fontSize: 22),
          selectedStyle: const TextStyle(color: Colors.red, fontSize: 24),
          colorLineSelected: Colors.red,
        ),
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: _signOut,
              child: const Text('Sign Out'),
            ),
          ),
        ),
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
