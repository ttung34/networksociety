/*

COMMENT TITLE
This is the comment tile widget which belongs below a post. It's similar to the
post tile widget, but let's make the comments look slightly different to posts

To use this.widget, yoi need:
- the comment
- a function (for when the user taps and wants to go to the user profile of this comment)

*/

import 'package:flutter/material.dart';
import 'package:networksociety/model/comment_model.dart';
import 'package:networksociety/provider/database/database_provider.dart';
import 'package:networksociety/service/auth/auth_service.dart';
import 'package:provider/provider.dart';

class MyCommentTitle extends StatelessWidget {
  const MyCommentTitle({
    super.key,
    required this.commentModel,
    required this.onUserTap,
  });
  final CommentModel commentModel;
  final void Function()? onUserTap;

  // show option post
  void _showOption(BuildContext context) {
    String currentUid = AuthService().getCurrentUid();
    final bool isOwnComment = commentModel.uid == currentUid;

    // show option
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              // this post belong to current user
              if (isOwnComment)
                // delete message button
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: Text("Delete"),
                  onTap: () async {
                    Navigator.pop(context);
                    await Provider.of<DatabaseProvider>(
                      context,
                      listen: false,
                    ).deleteComment(commentModel.id, commentModel.postId);
                  },
                )
              else ...[
                // report post button
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: Text("Report"),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                //block user button
                ListTile(
                  leading: const Icon(Icons.block),
                  title: Text("Block User"),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ],
              // cancel button
              ListTile(
                leading: const Icon(Icons.cancel),
                title: Text("Cancel"),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 25, vertical: 5),

      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onUserTap,
            child: Row(
              children: [
                Icon(
                  Icons.person,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 10),
                // name
                Text(
                  commentModel.name,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 5),

                // username
                Text(
                  '@${commentModel.username}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showOption(context),
                  child: Icon(
                    Icons.more_horiz,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // message
          Text(
            commentModel.message,
            style: TextStyle(
              color: Theme.of(context).colorScheme.inversePrimary,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
