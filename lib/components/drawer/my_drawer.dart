/*
Drawer

This is a menu drawer which is usually access on the left side of the app bar

--------------------------------

Contains 5 menu options:
Home
Profile
Search
Settings
Logout
*/

import 'package:flutter/material.dart';
import 'package:networksociety/components/drawer/my_drawer_title.dart';
import 'package:networksociety/page/profile/profile_page.dart';
import 'package:networksociety/page/search/search_page.dart';
import 'package:networksociety/page/settings/setting_page.dart';
import 'package:networksociety/service/auth/auth_service.dart';

class MyDrawer extends StatelessWidget {
  MyDrawer({super.key});

  final auth = AuthService();
  void logout() {
    auth.logOut();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 50.0),
                child: Icon(
                  Icons.person,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              Divider(color: Theme.of(context).colorScheme.secondary),

              const SizedBox(height: 10),

              MyDrawerTitle(
                title: "H O M E",
                icon: Icons.home,
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              MyDrawerTitle(
                title: "P R O F I L E",
                icon: Icons.person,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProfilePage(uid: auth.getCurrentUid()),
                    ),
                  );
                },
              ),
              MyDrawerTitle(
                title: "S E T T I N G S",
                icon: Icons.settings,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingPage()),
                  );
                },
              ),
              MyDrawerTitle(
                title: "S E A R C H",
                icon: Icons.search,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SearchPage()),
                  );
                },
              ),
              const Spacer(),
              MyDrawerTitle(
                title: "L O G O U T S",
                icon: Icons.logout,
                onTap: logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
