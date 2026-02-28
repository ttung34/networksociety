import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:networksociety/model/post_model.dart';
import 'package:networksociety/page/block/block_user_page.dart';
import 'package:networksociety/page/home_page.dart';
import 'package:networksociety/page/post/post_page.dart';
import 'package:networksociety/page/profile/profile_page.dart';
import 'package:networksociety/page/settings/account_setting.dart';

void goUserPage(BuildContext context, String uid) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => ProfilePage(uid: uid)),
  );
}

void goPostPage(BuildContext context, PostModel post) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => PostPage(postModel: post)),
  );
}

// go to blocked user page

void goBlockedUserPage(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => BlockUserPage()),
  );
}

// go to account setting page
void goAccountSettingPage(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => AccountSettingPage()),
  );
}

//go home page(but remove all previous router, this is good for reload)
void goHomePage(BuildContext context) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => HomePage()),
    (route) => route.isFirst,
  );
}
