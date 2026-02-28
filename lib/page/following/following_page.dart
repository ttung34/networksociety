/* 
FOLLOWING PAGE

This page display a tab bar for (a given uid)

- a list of all follower
- a list of all following

*/

import 'package:flutter/material.dart';
import 'package:networksociety/components/profile/my_user_title.dart';
import 'package:networksociety/model/user_model.dart';
import 'package:networksociety/provider/database/database_provider.dart';
import 'package:provider/provider.dart';

class FollowingPage extends StatefulWidget {
  final String uid;
  const FollowingPage({super.key, required this.uid});

  @override
  State<FollowingPage> createState() => _FollowingPageState();
}

class _FollowingPageState extends State<FollowingPage> {
  //providers
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  @override
  void initState() {
    super.initState();
    // load follower list
    loadFollowerList();
    // load following list
    loadFollowingList();
  }

  // load follower
  Future<void> loadFollowerList() async {
    await databaseProvider.loadUserFollowerProfile(widget.uid);
  }

  // load following
  Future<void> loadFollowingList() async {
    await databaseProvider.loadUserFollowingProfile(widget.uid);
  }

  // BUILD UI
  @override
  Widget build(BuildContext context) {
    // listen to follower and following
    final follower = listeningProvider.getListOfFollowerProfile(widget.uid);
    final following = listeningProvider.getListOfFollowingProfile(widget.uid);

    // TAB CONTROLLER
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          foregroundColor: Theme.of(context).colorScheme.primary,
          bottom: TabBar(
            dividerColor: Colors.transparent,
            labelColor: Theme.of(context).colorScheme.inversePrimary,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.secondary,

            tabs: const[
              Tab(text: "Followers"),
              Tab(text: "Following"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildUserList(follower, "No followers yet..."),
            _buildUserList(following, "Not following anyone yet..."),
          ],
        ),
      ),
    );
  }

  // build user list, given a list of profiles
  Widget _buildUserList(List<UserProfile> userList, String emptyMessage) {
    return userList.isEmpty
        ? Center(child: Text(emptyMessage))
        : ListView.builder(
            itemBuilder: (context, index) {
              final user = userList[index];
              return MyUserTitle(user: user);
            },
            itemCount: userList.length,
          );
  }
}
