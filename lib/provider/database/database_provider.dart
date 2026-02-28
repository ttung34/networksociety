/* 

Database provider

This provider is to separate the firestore data handling and the UI of our app
-------------------------------

- The database service class handles data to and from firestore
- The database provider class processes the data to display in our app

This is to make our code muck more modular, cleaner, anf easier to read and test
Particularly as the number of pages grow, we need this provider to properly manage
the different states of the app
- Also, if one day, we decide to changes our backend(from firebase to somethings else)
then it's much easier to manger and switch out different database
*/

import 'package:flutter/material.dart';
import 'package:networksociety/model/comment_model.dart';
import 'package:networksociety/model/post_model.dart';
import 'package:networksociety/model/user_model.dart';
import 'package:networksociety/service/auth/auth_service.dart';
import 'package:networksociety/service/data/firestore_service.dart';

class DatabaseProvider extends ChangeNotifier {
  /*
SERVICE
*/

  // get db and auth service

  final auth = AuthService();
  final db = FirestoreService();

  /* 
  USER PROFILE
  */

  // get user profile given uid
  Future<UserProfile?> userProfile(String uid) => db.getUserFromFirestore(uid);

  Future<void> updateBio(String bio) => db.updateUserBiInFirebase(bio);

  /*
 
 PostModel 
  */

  // local list of PostModel
  List<PostModel> _allPosts = [];

  // get all post
  List<PostModel> _followingPosts = [];

  // get post
  List<PostModel> get allPosts => _allPosts;
  List<PostModel> get followingPosts => _followingPosts;

  // post message
  Future<void> postMessage(String message) async {
    await db.postModelMessageInFirebase(message);
    await loadAllPost();
  }

  // fetch all post

  Future<void> loadAllPost() async {
    final allPosts = await db.getAllPostsFromFirebase();

    final blockedUserIds = await db.getBlockedUidFromFirebase();

    _allPosts = allPosts
        .where((post) => !blockedUserIds.contains(post.uid))
        .toList();

    // filter out the following post
    loadFollowingPost();

    // initialize local like data
    initializeLikeMap();

    // update UI
    notifyListeners();
  }

  // filter and return posts given uid
  List<PostModel> filterUserPosts(String uid) {
    return _allPosts.where((post) => post.uid == uid).toList();
  }

  // load following posts => posts from users that the current user follower
  Future<void> loadFollowingPost() async {
    //get currentId
    String currentUserId = auth.getCurrentUid();

    //get list of uid that the current logged in use follower
    final followingUserIds = await db.getFollowingUiFromFirebase(currentUserId);

    // filter all posts to be the once for the following tab
    _followingPosts = _allPosts
        .where((post) => followingUserIds.contains(post.uid))
        .toList();

    notifyListeners();
  }

  //delete post
  Future<void> deletePost(String postId) async {
    await db.deletePostFromFirebase(postId);

    await loadAllPost();
  }

  /*
  LIKES
 */

  //load map to track like counts for each post

  Map<String, int> _likeCounts = {};

  // Local list to track posts liked by current user
  List<String> _likedPost = [];

  // does current user like this post
  bool isPostLikedByCurrentUser(String postId) => _likedPost.contains(postId);

  // get like count of a post
  int getLikeCount(String postId) => _likeCounts[postId] ?? 0;

  void initializeLikeMap() {
    final currentUserId = auth.getCurrentUid();

    // clear likes post( for when user signs in clear local data)
    _likedPost.clear();

    for (var post in _allPosts) {
      // update like count map
      _likeCounts[post.id] = post.likeCount;
      // if the current user already likes this post
      if (post.likeBy.contains(currentUserId)) {
        _likedPost.add(post.id);
      }
    }
  }

  // toggle like
  Future<void> toggleLike(String postId) async {
    /* this first part will update the local values  first so that the UI feels
     immediate and responsive. We will update the UI optimistically, and revert
     back if anything goes wrong while writing to the database
     
     Optimistically updating the local values like this is important because:
     reading and writing from the database take some time(1-2 seconds, depending on the internet connection)
     So we don't want to give the user a slow lagged experience
     */

    // store original values in case it fails
    final likedPostsOriginal = _likedPost;
    final likeCountOriginal = _likeCounts;

    //perform like/ unlike
    if (_likedPost.contains(postId)) {
      _likedPost.remove(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 0) - 1;
    } else {
      _likedPost.add(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 0) + 1;
    }

    // update UI locally
    notifyListeners();

    // attempt like in database
    try {
      await db.toggleLikeInFirebase(postId);
    } catch (e) {
      _likedPost = likedPostsOriginal;
      _likeCounts = likeCountOriginal;
      notifyListeners();
    }
  }

  /*
  COMMENTS

  {
    postId1: [comment1, comment2,...],
    postId2: [comment1, comment2,...],
  }
*/

  // local list of comments
  final Map<String, List<CommentModel>> _comments = {};

  List<CommentModel> getComments(String postId) => _comments[postId] ?? [];

  //fetch comment from database for a post
  Future<void> loadComments(String postId) async {
    final allComments = await db.getCommentsFromFirestore(postId);

    _comments[postId] = allComments;

    notifyListeners();
  }

  // add a comments
  Future<void> addComment(String postId, message) async {
    await db.addCommentInFirebase(postId, message);
    await loadComments(postId);
  }

  // delete a comment
  Future<void> deleteComment(String commentId, postId) async {
    await db.deleteCommentInFirebase(commentId);

    // reload comment;
    await loadComments(postId);
  }

  /*
ACCOUNT STUFF
*/

  // local list of blocked user
  List<UserProfile> _blockedUser = [];

  // get list  of blocked users
  List<UserProfile> get blockedUser => _blockedUser;

  // fetch blocked users
  Future<void> loadBlockedUser() async {
    final blockedUserIds = await db.getBlockedUidFromFirebase();

    //get full user details using uid
    final blockedUserData = await Future.wait(
      blockedUserIds.map((id) => db.getUserFromFirestore(id)),
    );

    // return as a list
    _blockedUser = blockedUserData.whereType<UserProfile>().toList();

    notifyListeners();
  }

  // block user
  Future<void> blockUser(String userId) async {
    //perform block in firebase
    await db.blockUserInFirebase(userId);

    //reload
    await loadBlockedUser();

    //reload
    await loadAllPost();

    //update UI
    notifyListeners();
  }

  // unblocked user
  Future<void> unblockedUser(String blockedUserId) async {
    // perform unblocked in firebase
    await db.unblockUserInFirebase(blockedUserId);

    // reload block
    await loadBlockedUser();

    // reload post
    await loadAllPost();

    // update UI
    notifyListeners();
  }

  // report user and post
  Future<void> reportUser(String postId, userId) async {
    await db.reportUserInFirebase(postId, userId);
  }

  /*
  FOLLOW
  Everything here is done with uids(String)

  Each user id had a list of
    - follower uid
    - following uid
   */

  // Local map
  final Map<String, List<String>> _followers = {};
  final Map<String, List<String>> _following = {};
  final Map<String, int> _followerCount = {};
  final Map<String, int> _followingCount = {};

  int getFollowerCount(String uid) => _followerCount[uid] ?? 0;
  int getFollowingCount(String uid) => _followingCount[uid] ?? 0;

  Future<void> loadUserFollower(String uid) async {
    final listOfFollowerUids = await db.getFollowerUiFromFirebase(uid);

    //update local data
    _followers[uid] = listOfFollowerUids;
    _followerCount[uid] = listOfFollowerUids.length;

    //update UI
    notifyListeners();
  }

  Future<void> loadUserFollowing(String uid) async {
    final listOfFollowingUids = await db.getFollowingUiFromFirebase(uid);

    _following[uid] = listOfFollowingUids;
    _followingCount[uid] = listOfFollowingUids.length;
    //update UI
    notifyListeners();
  }

  // follow user
  Future<void> followerUser(String targetUserId) async {
    final currentUserId = auth.getCurrentUid();
    _following.putIfAbsent(currentUserId, () => []);
    _followers.putIfAbsent(targetUserId, () => []);

    /*
    Optimistic UI change: Update the local data and revert back if database request fails
    */

    //follow if current user is not one of the target user's followers.
    if (!_followers[targetUserId]!.contains(currentUserId)) {
      _followers[targetUserId]?.add(currentUserId);
      //update follow
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) + 1;

      // then add target user to current user following
      _following[currentUserId]?.add(targetUserId);

      //update following count
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) + 1;
    }

    notifyListeners();

    // UI has been optimistically update above with local data
    // Now let's try to make this request to our database

    try {
      //follow user in firebase
      await db.followUserInFirebase(targetUserId);

      //reload current user's follower
      await loadUserFollower(targetUserId);
      // reload current user's following
      await loadUserFollowing(currentUserId);
    } catch (e) {
      //remove current user from target user's follower
      _followers[targetUserId]?.remove(currentUserId);
      //update follower count
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) - 1;
      //remove from current current user's following
      _following[currentUserId]?.remove(targetUserId);
      //update following count
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) - 1;

      notifyListeners();
    }
  }

  //unfollow user
  Future<void> unfollowUser(String targetUserId) async {
    /* 
    currently logged in user wants to unfollow target user
    */

    //get current user uid
    final currentUserId = auth.getCurrentUid();
    _following.putIfAbsent(currentUserId, () => []);
    _followers.putIfAbsent(targetUserId, () => []);

    /* 
    Optimistic UI changes: Update the local data first and revert back if the database
    request fails
    */

    // unfollow if current user is one of the target user's following
    if (_followers[targetUserId]!.contains(currentUserId)) {
      // remove current user from target user's following
      _followers[targetUserId]?.remove(currentUserId);
      //update follower count
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 1) - 1;
      // remove target user from current user's following
      _following[currentUserId]?.remove(targetUserId);
      //update following count
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 1) - 1;
    }

    notifyListeners();

    /* 
    UI has been optimistically updated with local data above
    Now let's try to make this request to our database
    */

    try {
      //unfollow target
      await db.unFollowUserInFirebase(targetUserId);

      //reload user follower
      await loadUserFollower(currentUserId);
      //reload user following
      await loadUserFollowing(currentUserId);
    } catch (e) {
      //add current user back into target
      _followers[targetUserId]?.add(currentUserId);

      //update follower count
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) + 1;

      notifyListeners();
    }
  }

  // is current user following target user?
  bool isFollowing(String uid) {
    final currentUserId = auth.getCurrentUid();

    return _followers[uid]?.contains(currentUserId) ?? false;
  }

  /* 
  MAP OF PROFILE

  for a given uid

  - list of followers profiles
  - list of following profiles
  */

  final Map<String, List<UserProfile>> _followerProfiles = {};
  final Map<String, List<UserProfile>> _followingProfiles = {};

  // get list of follower profiles for a given user
  List<UserProfile> getListOfFollowerProfile(String uid) =>
      _followerProfiles[uid] ?? [];

  // get list of following profiles for a given user
  List<UserProfile> getListOfFollowingProfile(String uid) =>
      _followingProfiles[uid] ?? [];

  // load follower profile for a given uid
  Future<void> loadUserFollowerProfile(String uid) async {
    try {
      // get list of follower uids from firebase
      final followerIds = await db.getFollowerUiFromFirebase(uid);
      // create list of user profiles
      List<UserProfile> followerProfiles = [];
      // got thru each follower id
      for (String followerId in followerIds) {
        UserProfile? followerProfile = await db.getUserFromFirestore(
          followerId,
        );

        // add to follower profile
        if (followerProfile != null) {
          followerProfiles.add(followerProfile);
        }
      }

      //update local data
      _followerProfiles[uid] = followerProfiles;
      notifyListeners();
      //update UI
    } catch (e) {
      print(e);
    }
  }

  // load following profile for a given uid
  Future<void> loadUserFollowingProfile(String uid) async {
    try {
      // get list of following uids from firebase
      final followingIds = await db.getFollowingUiFromFirebase(uid);
      // create list of user profiles
      List<UserProfile> followingProfiles = [];
      // got thru each following id
      for (String followingId in followingIds) {
        UserProfile? followingProfile = await db.getUserFromFirestore(
          followingId,
        );

        // add to following profile
        if (followingProfile != null) {
          followingProfiles.add(followingProfile);
        }
      }

      //update local data
      _followingProfiles[uid] = followingProfiles;
      notifyListeners();
      //update UI
    } catch (e) {
      print(e);
    }
  }

  /* 
  
  Search user
  
  */

  // List of search result
  List<UserProfile> _searchResults = [];

  // get list of search results
  List<UserProfile> get searchResult => _searchResults;

  // method to search for a user
  Future<void> searchUsers(String searchTerm) async {
    try {
      //search user in firebase
      final results = await db.searchUserInFirebase(searchTerm);

      // update local data
      _searchResults = results;

      // update UI
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }
}
