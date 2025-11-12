/*

Blocked user page

This page display a list users that have been blocked

- you can unblocked users here

*/

import 'package:flutter/material.dart';
import 'package:networksociety/provider/database/database_provider.dart';
import 'package:provider/provider.dart';

class BlockUserPage extends StatefulWidget {
  const BlockUserPage({super.key});

  @override
  State<BlockUserPage> createState() => _BlockUserPageState();
}

class _BlockUserPageState extends State<BlockUserPage> {
  // provider
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  @override
  void initState() {
    super.initState();

    // load blocked user
    loadBlockedUser();
  }

  Future<void> loadBlockedUser() async {
    await databaseProvider.loadBlockedUser();
  }

  void _showUnblock(String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Unblock User"),
        content: const Text("Are you sure you want to unblock this user"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await databaseProvider.unblockedUser(userId);
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Unblock user")));
            },
            child: const Text("UnBlock"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blockedUser = listeningProvider.blockedUser;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text("Blocked User"),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: blockedUser.isEmpty
          ? Center(child: Text("no blocked user..,"))
          : ListView.builder(
              itemCount: blockedUser.length,
              itemBuilder: (context, index) {
                final user = blockedUser[index];
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text("@${user.username}"),
                  trailing: IconButton(
                    onPressed: () => _showUnblock(user.uid),
                    icon: Icon(Icons.block),
                  ),
                );
              },
            ),
    );
  }
}
