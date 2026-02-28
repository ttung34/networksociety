/*
POST TILE

ALL post will be displayed using this post tile widget 



To use this widget, you need

- the post
- a function for onPostTap(go to the individual post to see it's comments)
- a function for onUSerTap(go to user's profile page)

*/

import 'package:flutter/material.dart';
import 'package:networksociety/components/bio/my_input_alert_box.dart';
import 'package:networksociety/helper/time_formatter.dart';
import 'package:networksociety/model/post_model.dart';
import 'package:networksociety/provider/database/database_provider.dart';
import 'package:networksociety/service/auth/auth_service.dart';
import 'package:provider/provider.dart';

class MyPostTile extends StatefulWidget {
  const MyPostTile({
    super.key,
    required this.postModel,
    required this.onUserTap,
    required this.onPostUser,
  });

  final PostModel postModel;
  final void Function()? onUserTap;
  final void Function()? onPostUser;

  @override
  State<MyPostTile> createState() => _MyPostTileState();
}

class _MyPostTileState extends State<MyPostTile> {
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  late final listeningProvider = Provider.of<DatabaseProvider>(context);

  final commentController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadComment();
  }

  // show option post
  void _showOption() {
    String currentUid = AuthService().getCurrentUid();
    final bool isOwnPost = widget.postModel.uid == currentUid;

    // show option
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              // this post belong to current user
              if (isOwnPost)
                // delete message button
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: Text("Delete"),
                  onTap: () async {
                    Navigator.pop(context);
                    await databaseProvider.deletePost(widget.postModel.id);
                  },
                )
              else ...[
                // report post button
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: Text("Report"),
                  onTap: () {
                    Navigator.pop(context);
                    _reportPostConfirmationBox();
                  },
                ),
                //block user button
                ListTile(
                  leading: const Icon(Icons.block),
                  title: Text("Block User"),
                  onTap: () {
                    Navigator.pop(context);
                    _blockPostConfirmationBox();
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

  //report confirmation box
  void _reportPostConfirmationBox() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Report Message"),
        content: const Text("Are you sure you want to report this message"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await databaseProvider.reportUser(
                widget.postModel.id,
                widget.postModel.uid,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Message reported")));
            },
            child: const Text("Report"),
          ),
        ],
      ),
    );
  }

  //block confirmation box
  void _blockPostConfirmationBox() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Block Message"),
        content: const Text("Are you sure you want to block this message"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await databaseProvider.blockUser(widget.postModel.uid);
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Message blocked")));
            },
            child: const Text("Block"),
          ),
        ],
      ),
    );
  }

  // toggle like post
  void _toggleLikePost() async {
    try {
      await databaseProvider.toggleLike(widget.postModel.id);
    } catch (e) {
      print(e);
    }
  }

  /* 
  COMMENTS
  */

  // open comment box -> user wants to type new comment;
  void _openNewCommentBox() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: commentController,
        hintText: "Type a comment...",
        onPressed: () async {
          await _addComment();
        },
        onPressedText: "Post",
      ),
    );
  }

  // user tapped post to add comment

  Future<void> _addComment() async {
    if (commentController.text.trim().isEmpty) return;

    try {
      await databaseProvider.addComment(
        widget.postModel.id,
        commentController.text.trim(),
      );
    } catch (e) {
      print(e);
    }
  }

  // load comment
  Future<void> _loadComment() async {
    await databaseProvider.loadComments(widget.postModel.id);
  }

  /*
SHOW OPTION

Case 1: This post belongs to current user
- Delete
- Cancel

Case 2: This post does NOT belong to current user
- Report
- Block
- Cancel

 */
  @override
  Widget build(BuildContext context) {
    bool likeCountCurrentUser = listeningProvider.isPostLikedByCurrentUser(
      widget.postModel.id,
    );
    // listen to like count
    int likeCounts = listeningProvider.getLikeCount(widget.postModel.id);

    // listen to comment count
    int commentCounts = listeningProvider
        .getComments(widget.postModel.id)
        .length;
    return GestureDetector(
      onTap: widget.onPostUser,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 25, vertical: 5),

        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: widget.onUserTap,
              child: Row(
                children: [
                  Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  // name
                  Text(
                    widget.postModel.name,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 5),

                  // username
                  Text(
                    '@${widget.postModel.username}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _showOption,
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
              widget.postModel.message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary,
              ),
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                // LIKE
                SizedBox(
                  width: 60,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _toggleLikePost,
                        child: likeCountCurrentUser
                            ? Icon(Icons.favorite, color: Colors.red)
                            : Icon(
                                Icons.favorite_border,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                      ),

                      const SizedBox(width: 5),
                      // like count
                      Text(
                        likeCounts != 0 ? likeCounts.toString() : "",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                // COMMENTS SECTION
                Row(
                  children: [
                    GestureDetector(
                      onTap: _openNewCommentBox,
                      child: Icon(
                        Icons.comment,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      commentCounts != 0 ? commentCounts.toString() : "",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  formateTimestamp(widget.postModel.timestamp),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
