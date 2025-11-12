import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:networksociety/components/settings/my_setting_title.dart';
import 'package:networksociety/helper/navigate_page.dart';
import 'package:networksociety/provider/theme/theme_provider.dart';
import 'package:provider/provider.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text("S E T T I N G S"),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Column(
        children: [
          MySettingTitle(
            title: "Dark Mode",
            action: CupertinoSwitch(
              value: Provider.of<ThemeProvider>(
                context,
                listen: false,
              ).isDarkMode,
              onChanged: (value) => Provider.of<ThemeProvider>(
                context,
                listen: false,
              ).toggleTheme(),
            ),
          ),

          // blocked user
          MySettingTitle(
            title: "Blocked User",
            action: GestureDetector(
              onTap: () => goBlockedUserPage(context),
              child: Icon(
                Icons.arrow_forward,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),

          MySettingTitle(
            title: "Account Settings",
            action: IconButton(
              onPressed: () => goAccountSettingPage(context),
              icon: Icon(
                Icons.settings,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
