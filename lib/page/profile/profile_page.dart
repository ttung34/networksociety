import 'package:flutter/material.dart';
import 'package:networksociety/components/bio/my_bio.dart';
import 'package:networksociety/components/bio/my_input_alert_box.dart';
import 'package:networksociety/components/post/my_post_tile.dart';
import 'package:networksociety/helper/navigate_page.dart';
import 'package:networksociety/model/user_model.dart';
import 'package:networksociety/provider/database/database_provider.dart';
import 'package:networksociety/service/auth/auth_service.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.uid});

  final String uid;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final bioTextController = TextEditingController();

  // provider
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  late final listeningProvider = Provider.of<DatabaseProvider>(context);

  UserProfile? user;
  String currentUerId = AuthService().getCurrentUid();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    user = await databaseProvider.userProfile(widget.uid);

    setState(() {
      _isLoading = false;
    });
  }

  void _showEditBioBox() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: bioTextController,
        hintText: "Bio",
        onPressed: saveBio,
        onPressedText: "Save",
      ),
    );
  }

  Future<void> saveBio() async {
    setState(() {
      _isLoading = true;
    });

    await databaseProvider.updateBio(bioTextController.text);
    await loadUser();
    setState(() {
      _isLoading = false;
    });
    print("saving....");
  }

  @override
  Widget build(BuildContext context) {
    final allUserPost = listeningProvider.filterUserPosts(widget.uid);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(_isLoading ? '' : user?.name ?? ''),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: ListView(
        children: [
          // username handle
          Center(
            child: Text(
              _isLoading ? '' : '@${user?.username}',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(height: 20),
          // profile picture
          Center(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(25),
              ),
              padding: EdgeInsets.all(25),
              child: Icon(
                Icons.person,
                size: 72,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),

          const SizedBox(height: 25),
          // profile stats -> number of posts/follower// following

          // follow/ unfollow button

          //edit bio
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Bio",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                // only show edit button if it's current user page
                if (user != null && user!.uid == currentUerId)
                  GestureDetector(
                    onTap: _showEditBioBox,
                    child: Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
              ],
            ),
          ),

          // bio
          MyBioBox(text: _isLoading ? "..." : user?.bio ?? ""),

          Padding(
            padding: const EdgeInsets.only(left: 25, top: 25),
            child: Text(
              "Posts",
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),

          // list of post from user
          allUserPost.isEmpty
              ? const Center(child: Text("No post yet..."))
              : ListView.builder(
                  itemCount: allUserPost.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final post = allUserPost[index];
                    return MyPostTile(
                      postModel: post,
                      onUserTap: () {},
                      onPostUser: () => goPostPage(context, post),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
