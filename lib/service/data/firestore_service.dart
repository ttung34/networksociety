/*
Data base 

This  class handles all the data from and to firebase

- User Profile
- PostModel message
- Like
- Comments
- Account stuff
- Follow/unFollow
- Search users

*/

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:networksociety/model/comment_model.dart';
import 'package:networksociety/model/post_model.dart';
import 'package:networksociety/model/user_model.dart';
import 'package:networksociety/service/auth/auth_service.dart';

class FirestoreService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final CollectionReference userCollection = FirebaseFirestore.instance
      .collection("Users");
  final CollectionReference postModelCollection = FirebaseFirestore.instance
      .collection("PostModels");
  final CollectionReference commentCollection = FirebaseFirestore.instance
      .collection("Comments");
  final CollectionReference reportsCollection = FirebaseFirestore.instance
      .collection("Reports");
  final CollectionReference blockCollection = FirebaseFirestore.instance
      .collection("Blocks");

  final FirebaseAuth auth = FirebaseAuth.instance;

  /*
  User profile
  When a new user register, we created an account for them, 
  but let's also store their details in the database to display on their profile page
  
  */
  // Save user info

  Future<void> saveUserInfoInFirebase({
    required String name,
    required String email,
  }) async {
    if (auth.currentUser == null) {
      return;
    }

    String uid = auth.currentUser!.uid;

    String username = email.split('@')[0];

    UserProfile user = UserProfile(
      uid: uid,
      name: name,
      email: email,
      username: username,
      bio: '',
    );

    final userMap = user.toMap();

    await userCollection.doc(uid).set(userMap);
  }

  // get user info
  Future<UserProfile?> getUserFromFirestore(String uid) async {
    try {
      // retrieve user doc from firestore
      DocumentSnapshot userDoc = await userCollection.doc(uid).get();
      return UserProfile.fromDocument(userDoc);
    } catch (e) {
      print(e);
      return null;
    }
  }

  // update user bio
  Future<void> updateUserBiInFirebase(String bio) async {
    String uid = AuthService().getCurrentUid();
    try {
      await userCollection.doc(uid).update({'bio': bio});
    } catch (e) {
      print(e);
    }
  }

  // delete user info
  Future<void> deleteUserInfoFromFirebase(String uid) async {
    WriteBatch batch = firestore.batch();

    // delete user doc
    DocumentReference userDoc = userCollection.doc(uid);
    batch.delete(userDoc);

    // delete user posts
    QuerySnapshot userPosts = await postModelCollection
        .where('uid', isEqualTo: uid)
        .get();
    for (var post in userPosts.docs) {
      batch.delete(post.reference);
    }

    // delete user comments
    QuerySnapshot userComment = await commentCollection
        .where('uid', isEqualTo: uid)
        .get();

    for (var comment in userComment.docs) {
      batch.delete(comment.reference);
    }

    // delete like done by this user
    QuerySnapshot allPosts = await postModelCollection.get();
    for (QueryDocumentSnapshot post in allPosts.docs) {
      Map<String, dynamic> postData = post.data() as Map<String, dynamic>;
      var likeBy = postData['likedBy'] as List<dynamic>? ?? [];

      if (likeBy.contains(uid)) {
        batch.update(post.reference, {
          'likedBy': FieldValue.arrayRemove([uid]),
          'likeCount': FieldValue.increment(-1),
        });
      }
    }

    // update follower and following records accordingly

    //commit batch
    await batch.commit();
  }
  /*
  
  PostModel MESSAGE
   */

  // PostModel a message
  Future<void> postModelMessageInFirebase(String message) async {
    try {
      if (auth.currentUser == null) {
        return;
      }

      String uid = auth.currentUser!.uid;

      UserProfile? user = await getUserFromFirestore(uid);

      PostModel newPostModel = PostModel(
        id: '',
        uid: uid,
        name: user!.name,
        username: user.username,
        message: message,
        timestamp: Timestamp.now(),
        likeCount: 0,
        likeBy: [],
      );

      Map<String, dynamic> newPostModelMap = newPostModel.toMap();
      await postModelCollection.add(newPostModelMap);
    } catch (e) {
      print(e);
    }
  }

  // get all post
  Future<List<PostModel>> getAllPostsFromFirebase() async {
    try {
      // get this data
      QuerySnapshot snapshot = await postModelCollection
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs.map((doc) => PostModel.fromDocument(doc)).toList();
    } catch (e) {
      return [];
    }
  }

  //delete post
  Future<void> deletePostFromFirebase(String uid) async {
    try {
      await postModelCollection.doc(uid).delete();
    } catch (e) {
      print(e);
    }
  }

  /*
  LIKE
   */

  // Like a post
  Future<void> toggleLikeInFirebase(String postId) async {
    try {
      String uid = auth.currentUser!.uid;

      DocumentReference postDocs = postModelCollection.doc(postId);

      await firestore.runTransaction((transaction) async {
        DocumentSnapshot postSnapshot = await transaction.get(postDocs);

        // get like of user who like this post
        List<String> likeBy = List<String>.from(postSnapshot['likeBy'] ?? []);

        // get like count
        int currentLikeCount = postSnapshot['likeCount'];

        // if user has not liked this post yet -> then like
        if (!likeBy.contains(uid)) {
          likeBy.add(uid);
          currentLikeCount++;
        }
        // if user has already liked this post yet -> then unlike
        else {
          likeBy.remove(uid);
          currentLikeCount--;
        }
        transaction.update(postDocs, {
          'likeCount': currentLikeCount,
          'likeBy': likeBy,
        });
      });
    } catch (e) {
      print(e);
    }
  }

  /*
  COMMENTS
*/

  // add a comment to a post
  Future<void> addCommentInFirebase(String postId, message) async {
    try {
      String uid = auth.currentUser!.uid;

      UserProfile? user = await getUserFromFirestore(uid);

      CommentModel newComment = CommentModel(
        id: '',
        postId: postId,
        uid: uid,
        name: user!.name,
        username: user.username,
        message: message,
        timestamp: Timestamp.now(),
      );

      Map<String, dynamic> newCommentMap = newComment.toMap();
      await commentCollection.add(newCommentMap);
    } catch (e) {
      print(e);
    }
  }

  // Delete a comment from a post

  Future<void> deleteCommentInFirebase(String commentId) async {
    try {
      await commentCollection.doc(commentId).delete();
    } catch (e) {
      print(e);
    }
  }

  // Fetch comment for a post
  Future<List<CommentModel>> getCommentsFromFirestore(String postId) async {
    try {
      QuerySnapshot snapshot = await commentCollection
          .where("postId", isEqualTo: postId)
          .get();

      return snapshot.docs
          .map((doc) => CommentModel.fromDocument(doc))
          .toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  /*
ACCOUNT STUFF

These are requirement if you wish to publish this to the app store!
*/

  // Report post

  Future<void> reportUserInFirebase(String postId, userId) async {
    final currentUserId = auth.currentUser!.uid;

    final report = {
      'reportedBy': currentUserId,
      'messageId': postId,
      'messageOwnerId': userId,
      'timestamp': FieldValue.serverTimestamp(),
    };

    await reportsCollection.add(report);
  }

  // block user
  Future<void> blockUserInFirebase(String userId) async {
    final currentUserId = auth.currentUser!.uid;

    await userCollection
        .doc(currentUserId)
        .collection("BlocksUser")
        .doc(userId)
        .set({});
  }

  // Unblock User
  Future<void> unblockUserInFirebase(String blockedUserId) async {
    // get current user id
    final currentUserId = auth.currentUser!.uid;

    // unblock in firebase

    await userCollection
        .doc(currentUserId)
        .collection("BlocksUser")
        .doc(blockedUserId)
        .delete();
  }

  // get list of blocked user ids
  Future<List<String>> getBlockedUidFromFirebase() async {
    final currentUserId = auth.currentUser!.uid;

    // get data of blocked users
    final snapshot = await userCollection
        .doc(currentUserId)
        .collection("BlocksUser")
        .get();

    return snapshot.docs.map((doc) => doc.id).toList();
  }

  /*
  FOLLOW/UNFOLLOW
  */

  //FOLLOW USER
  Future<void> followUserInFirebase(String uid) async {
    final currentUserId = auth.currentUser!.uid;
    await userCollection
        .doc(currentUserId)
        .collection("Following")
        .doc(uid)
        .set({});

    await userCollection
        .doc(uid)
        .collection("Followers")
        .doc(currentUserId)
        .set({});
  }

  Future<void> unFollowUserInFirebase(String uid) async {
    final currentUserId = auth.currentUser!.uid;
    await userCollection
        .doc(currentUserId)
        .collection("Following")
        .doc(uid)
        .delete();

    await userCollection
        .doc(uid)
        .collection("Followers")
        .doc(currentUserId)
        .delete();
  }

  Future<List<String>> getFollowerUiFromFirebase(String uid) async {
    final snapshot = await userCollection
        .doc(uid)
        .collection("Followers")
        .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  Future<List<String>> getFollowingUiFromFirebase(String uid) async {
    final snapshot = await userCollection
        .doc(uid)
        .collection("Following")
        .get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  /*
  
  SEARCH USER
  
   */

  // Search for users by name
  Future<List<UserProfile>> searchUserInFirebase(String searchTerm) async {
    try {
      QuerySnapshot snapshot = await userCollection
          .where("username", isGreaterThanOrEqualTo: searchTerm)
          .where('username', isLessThanOrEqualTo: '$searchTerm\uf8ff')
          .get();

      return snapshot.docs.map((doc) => UserProfile.fromDocument(doc)).toList();
    } catch (e) {
      return [];
    }
  }
}
