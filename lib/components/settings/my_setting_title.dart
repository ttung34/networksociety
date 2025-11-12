import 'package:flutter/material.dart';

/*
Settins list title

This is simple title for each item in the settings pages.
--------------------------------

To use this widget, you need;

-title(e.g. "Dark mode")
-action(e.g toggleTheme())
*/

class MySettingTitle extends StatelessWidget {
  const MySettingTitle({super.key, required this.title, required this.action});

  final String title;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.only(left: 25, right: 25, top: 10),
      padding: EdgeInsets.all(25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          action,
        ],
      ),
    );
  }
}
