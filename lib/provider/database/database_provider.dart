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

  // get post
  List<PostModel> get allPosts => _allPosts;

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

    // initialize local like data
    initializeLikeMap();

    // update UI
    notifyListeners();
  }

  // filter and return posts given uid
  List<PostModel> filterUserPosts(String uid) {
    return _allPosts.where((post) => post.uid == uid).toList();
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
}
