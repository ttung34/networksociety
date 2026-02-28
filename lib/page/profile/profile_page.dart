import 'package:flutter/material.dart';
import 'package:networksociety/components/bio/my_bio.dart';
import 'package:networksociety/components/bio/my_input_alert_box.dart';
import 'package:networksociety/components/follow/my_follow_button.dart';
import 'package:networksociety/components/post/my_post_tile.dart';
import 'package:networksociety/components/profile/my_profile_state.dart';
import 'package:networksociety/helper/navigate_page.dart';
import 'package:networksociety/model/user_model.dart';
import 'package:networksociety/page/following/following_page.dart';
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

  // loading
  bool _isLoading = true;
  // following
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    // get the user profile info
    user = await databaseProvider.userProfile(widget.uid);

    // load follower and following for this user
    await databaseProvider.loadUserFollower(widget.uid);
    await databaseProvider.loadUserFollowing(widget.uid);

    // update following state
    _isFollowing = databaseProvider.isFollowing(widget.uid);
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

  // toggle follow/unfollow
  Future<void> toggleFollow() async {
    //unfollow
    if (_isFollowing) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Unfollow"),
          content: Text("Are you sure you want to unfollow"),
          actions: [
            //cancel
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            // Yes
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await databaseProvider.unfollowUser(widget.uid);
              },
              child: const Text("Yes"),
            ),
          ],
        ),
      );
    } else {
      await databaseProvider.followerUser(widget.uid);
    }

    //update isFollowing state
    setState(() {
      _isFollowing = !_isFollowing;
    });
  }

  // BUILD UI
  @override
  Widget build(BuildContext context) {
    // listen to user posts
    final allUserPost = listeningProvider.filterUserPosts(widget.uid);
    // listen to following state
    _isFollowing = listeningProvider.isFollowing(widget.uid);

    // listen to follower and following count
    final followerCount = listeningProvider.getFollowerCount(widget.uid);
    final followingCount = listeningProvider.getFollowingCount(widget.uid);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(_isLoading ? '' : user?.name ?? ''),
        foregroundColor: Theme.of(context).colorScheme.primary,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => goHomePage(context),
        ),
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
          MyProfileState(
            postCount: allUserPost.length,
            followerCount: followerCount,
            followingCount: followingCount,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FollowingPage(uid: widget.uid),
              ),
            ),
          ),

          // follow/ unfollow button
          // only show if the user is viewing someone else's profile
          if (user != null && user!.uid != currentUerId)
            MyFollowButton(onPressed: toggleFollow, isFollowing: _isFollowing),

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
