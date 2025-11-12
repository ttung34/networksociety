import 'package:flutter/material.dart';
import 'package:networksociety/components/comments/my_comment_title.dart';
import 'package:networksociety/components/post/my_post_tile.dart';
import 'package:networksociety/helper/navigate_page.dart';
import 'package:networksociety/model/post_model.dart';
import 'package:networksociety/provider/database/database_provider.dart';
import 'package:provider/provider.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key, required this.postModel});
  final PostModel postModel;

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  @override
  Widget build(BuildContext context) {
    // listen to all comment for this post
    final allComments = listeningProvider.getComments(widget.postModel.id);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(widget.postModel.message),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: ListView(
        children: [
          MyPostTile(
            postModel: widget.postModel,
            onUserTap: () => goUserPage(context, widget.postModel.id),
            onPostUser: () {},
          ),

          // comment on this post
          allComments.isEmpty
              ? Center(child: Text("No comments yet..."))
              : ListView.builder(
                  itemCount: allComments.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final comment = allComments[index];
                    return MyCommentTitle(
                      commentModel: comment,
                      onUserTap: () => goUserPage(context, comment.uid),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
