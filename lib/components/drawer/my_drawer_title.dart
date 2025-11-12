/*

Drawer title

this is a simple tile for each item in the menu drawer


To use this widget, you need:

title: ("Home")
icon
function
*/

import 'package:flutter/material.dart';

class MyDrawerTitle extends StatelessWidget {
  const MyDrawerTitle({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary),
      ),
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      onTap: onTap,
    );
  }
}
