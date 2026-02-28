import 'package:flutter/material.dart';
import 'package:networksociety/components/bio/my_input_alert_box.dart';
import 'package:networksociety/components/drawer/my_drawer.dart';
import 'package:networksociety/components/post/my_post_tile.dart';
import 'package:networksociety/helper/navigate_page.dart';
import 'package:networksociety/model/post_model.dart';
import 'package:networksociety/provider/database/database_provider.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  late final listeningProvider = Provider.of<DatabaseProvider>(context);

  final TextEditingController messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadAllPosts();
  }

  Future<void> loadAllPosts() async {
    await databaseProvider.loadAllPost();
  }

  //show post message dialog box
  void _openPostMessageBox() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: messageController,
        hintText: "What's on your mind",
        onPressed: () async {
          await postMessage(messageController.text.trim());
        },
        onPressedText: "Post",
      ),
    );
  }

  Future<void> postMessage(String message) async {
    await databaseProvider.postMessage(message);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        drawer: MyDrawer(),
        appBar: AppBar(
          title: Text("H O M E"),
          foregroundColor: Theme.of(context).colorScheme.primary,
          bottom: TabBar(
            dividerColor: Colors.transparent,
            labelColor: Theme.of(context).colorScheme.inversePrimary,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.secondary,

            tabs: const [
              Tab(text: "For you"),
              Tab(text: "Following"),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openPostMessageBox,
          child: Icon(Icons.add),
        ),
        body: TabBarView(
          children: [
            _buildPostList(listeningProvider.allPosts),
            _buildPostList(listeningProvider.followingPosts),
          ],
        ),
      ),
    );
  }

  Widget _buildPostList(List<PostModel> posts) {
    return posts.isEmpty
        ? Center(child: Text("Nothing here..."))
        : ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              // get each individual post
              final post = posts[index];
              return MyPostTile(
                postModel: post,
                onUserTap: () => goUserPage(context, post.uid),
                onPostUser: () => goPostPage(context, post),
              );
            },
          );
  }
}
