/* 

USER LIST TITLE

This is to display each user as a nic tile. We will use this when we need to 
display a list of users, for in the user search result por viewing the follower of a user

-----------------------------------
To use this widget, you need:
- a user

*/

import 'package:flutter/material.dart';
import 'package:networksociety/model/user_model.dart';
import 'package:networksociety/page/profile/profile_page.dart';

class MyUserTitle extends StatelessWidget {
  const MyUserTitle({super.key, required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    return Container(
      //padding outside
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        title: Text(user.name),
        titleTextStyle: TextStyle(
          color: Theme.of(context).colorScheme.inversePrimary,
        ),

        subtitle: Text('@${user.username}'),
        subtitleTextStyle: TextStyle(
          color: Theme.of(context).colorScheme.primary,
        ),

        leading: Icon(
          Icons.person,
          color: Theme.of(context).colorScheme.primary,
        ),

        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfilePage(uid: user.uid)),
        ),

        trailing: Icon(
          Icons.arrow_forward,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
