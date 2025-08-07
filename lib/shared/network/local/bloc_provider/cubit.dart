import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/models/comments_model.dart';
import 'package:jobstags/models/like_model.dart';
import 'package:jobstags/models/posts_model.dart';
import 'package:jobstags/modules/chats/chats_screen.dart';
import 'package:jobstags/modules/home/home_screen.dart';
import 'package:jobstags/modules/send_post/edit_post.dart';
import 'package:jobstags/modules/send_post/send_post_screan.dart';
import 'package:jobstags/modules/settings/settings_screan.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:jobstags/shared/network/local/bloc_provider/states.dart';
import '../../../../models/messages_model.dart';
import '../../../../models/tags_model.dart';
import '../../../../models/user_model.dart';
import '../../../../modules/groups/groups_screen.dart';
import '../../../../modules/home/post_info.dart';
import '../../../../modules/user_profile/show_selected_user_screen.dart';
import '../../../../modules/user_profile/edit_profile.dart';
import '../../../../modules/user_profile/thired_profile.dart';

@immutable
class AppHomeCubit extends Cubit<AppHomeStates> {
  AppHomeCubit() : super(HomeLayoutInitialState());

  static AppHomeCubit get(context) => BlocProvider.of(context);

  final thisUser =
      FirebaseFirestore.instance.collection('users').doc(uId).get();

  Future<bool?> showGreenMessageOnScreen() {
    return showMessageOnScreen(
      message: ' Successfully :) ',
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  void getUserData(String id) async {
    emit(GetUserDataLoadingState());
    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .get()
        .then((value) {
      currentUser = UsersModel.fromJson(value.data());
      print(currentUser);
      uId = currentUser?.uId;
      print(value.data());
      getPosts();
      emit(GetUserDataSuccessState());
    }).catchError((error) {
      print(error.toString());
    });
    // gettingInfo(uId);
  }

  bool isInRead = false;

  void readability() {
    if (isInRead) {
      emit(IsNotReading());
      isInRead = !isInRead;
    } else {
      isInRead = !isInRead;
    }
    emit(IsReading());
  }

  List<Widget> Screans = [
    const HomeScreen(),
    const ChatsScreen(),
    const PostsScreen(),
    const GroupsScreen(),
    const SettingsScrean(),
  ];

  int currentIndex = 0;

  void ChangeNavBarIndex(value, context) {
    if (value == 2) {
      emit(AddNewPostState());
      navigateTo(context, Screans[2]);
    } else {
      currentIndex = value;
      emit(ChangeNavBarState());
    }
  }

  void displayUserProfileScreen(context, id) {
    navigateTo(
      context,
      ThirdProfile(),
    );
    emit(UserProfileViewState());
    // getUserData(context);
  }

  XFile? postFile;
  File? post;
  String? postPath;

  Future getPostImageFromCamera() async {
    try {
      File img = await pickPostImage(ImageSource.camera);
      post = img;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future getPostImageFromGallery() async {
    try {
      File img = await pickPostImage(ImageSource.gallery);
      post = img;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future pickPostImage(ImageSource source) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      postFile = Files;
      post = File(Files.path);
      emit(GetImageSuccessState());
      return await Files.readAsBytes();
    } else
      print("No Image Selected");
    emit(GetImageErrorState());
  }

  void uploadPostImage(PostModel model) {
    final storage = FirebaseStorage.instance
        .ref()
        .child('posts/${Uri.file(post!.path).pathSegments.last}')
        .putFile(post!)
        .then((value) {
      value.ref.getDownloadURL().then((value) {
        showMessageOnScreen(
            message: ' Success upload :) ',
            backgroundColor: Colors.green,
            textColor: Colors.white);
        postPath = value.toString();
        print(value);
        updatePosts(model, posImage: value);
      }).catchError((error) {
        firebaseErrorMessage(error: error.toString());
        print(error.toString());
        emit(UploadPostImageErrorState());
      });
    }).catchError((error) {
      showMessageOnScreen(
        message: error.toString(),
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      print(error.toString());
      emit(UploadPostImageErrorState());
    });
  }

  void updatePosts(PostModel model, {required String posImage}) async {
    model.postImage = posImage;
    // UsersModel appUser;
    currentUser!.postsList.add(model.postID);
    DocumentReference userRef =
        FirebaseFirestore.instance.collection('users').doc(uId);
    DocumentSnapshot snapshot = await userRef.get();
    List<dynamic> myList = snapshot.get('postsList');
    myList.add(model.postID);
    if (model.tags.isNotEmpty) {
      model.tags.forEach((tag) async {
        DocumentReference _tag =
            FirebaseFirestore.instance.collection('tags').doc(tag);
        DocumentSnapshot tagSnapshot = await _tag.get();
        List<dynamic> tagPosts = tagSnapshot.get('posts');
        final usedTimes = tagSnapshot.get('usedTimes');
        tagPosts.add(model.postID);
        await _tag.update({
          'posts': tagPosts,
          'usedTimes': usedTimes + 1,
        });
      });
    }
    await userRef.update({
      "postsList": myList,
    });
    await FirebaseFirestore.instance
        .collection('posts')
        .doc(model.postID)
        .set(model.toMap())
        .then((value) {
      addingPost = false;
      showMessageOnScreen(
          message: ' Successfully send the post :) ',
          backgroundColor: Colors.green,
          textColor: Colors.white);
      post = null;
      tagsIds = [];
      postSelectedTags = [];
      postPath = null;
      getPosts();
      emit(UploadPostImageSuccessState());
    }).catchError((error) {
      firebaseErrorMessage(error: error.toString());
      print(error.toString());
      emit(UploadPostImageErrorState());
    });
    // thisUser.then((value) async {
    //   appUser = UsersModel.fromJson(value.data());
    //   appUser.postsList.add(model.postID);
    //   await FirebaseFirestore.instance
    //       .collection('users')
    //       .doc(appUser.uId)
    //       .set(appUser.toMap())
    //       .then((value) async {
    //     await FirebaseFirestore.instance
    //         .collection('posts')
    //         .doc(model.postID)
    //         .set(model.toMap())
    //         .then((value) {
    //       addingPost = false;
    //       showMessageOnScreen(
    //           message: ' Successfully send the post :) ',
    //           backgroundColor: Colors.green,
    //           textColor: Colors.white);
    //       post = null;
    //       postPath = null;
    //       getPosts();
    //       emit(UploadPostImageSuccessState());
    //     }).catchError((error) {
    //       firebaseErrorMessage(error: error.toString());
    //       print(error.toString());
    //       emit(UploadPostImageErrorState());
    //     });
    //   }).catchError((e) {
    //     firebaseErrorMessage(error: e.toString());
    //     print(e.toString());
    //     emit(UploadPostImageErrorState());
    //   });
    // }).catchError((e) {});
  }

  bool addingPost = false;

  Future<void> updatePostIndexes({
    required String userName,
    required String image,
    required String posImage,
    required String uId,
    required String text,
    required String date,
    required String time,
  }) async {
    addingPost = true;
    emit(CreatePostsLoadingState());
    final postIdRef = FirebaseFirestore.instance;
    PostModel model = PostModel(
      postID: postIdRef.collection('posts').doc().id,
      userName: userName,
      image: image,
      uIdKey: uId,
      text: text,
      postImage: posImage,
      date: date,
      time: time,
      timestamp: Timestamp.now(),
      likes: [],
      comments: [],
      saved: [],
      tags: tagsIds.isNotEmpty ? tagsIds : [],
    );
    if (post != null) {
      try {
        uploadPostImage(model);
      } catch (e) {
        showMessageOnScreen(
          message: e.toString(),
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        print(e.toString());
        emit(UploadPostImageErrorState());
      }
    } else {
      try {
        updatePosts(
          model,
          posImage: posImage,
        );
      } catch (e) {
        showMessageOnScreen(
          message: e.toString(),
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        emit(CreatePostsErrorState());
      }
    }
    getPosts();
  }

  List<PostModel> posts = [];
  List<String> postsIds = [];
  List<String> likesIds = [];
  List<List> postLikes = [];
  List<bool> userLikePost = [];
  List<LikeModel> likes = [];
  List<int> likesLength = [];

  void getPosts() {
    emit(GetAllPostsDataLoadingState());
    try {
      FirebaseFirestore.instance
          .collection("posts")
          .orderBy('timestamp', descending: true)
          .snapshots()
          .listen((value) {
        postsIds = [];
        posts = [];
        value.docs.forEach((element) {
          posts.add(PostModel.fromJson(element.data()));
          postsIds.add(element.id);
          // getPostsLikes(postID: element.id);
        });
        emit(GetAllPostsDataSuccessState());
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetAllPostsDataErrorState(error: e.toString()));
    }
  }

  void tryToSetLike(
      {required String selectedPostId,
      required String time,
      required bool isLiked}) {
    PostModel post;
    emit(SetPostDataLoadingState());
    FirebaseFirestore.instance
        .collection('posts')
        .doc(selectedPostId)
        .get()
        .then((value) {
      post = PostModel.fromJson(value.data());
      if (post.likes.contains(uId)) {
        disLikePost(selectedPostId: selectedPostId);
      } else {
        addPostLike(selectedPostId: selectedPostId, time: time);
      }
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(SetPostDataErrorState(error: e.toString()));
    });
  }

  Future<bool?> firebaseErrorMessage({required String error}) =>
      showMessageOnScreen(
          backgroundColor: Colors.red,
          message: error.toString(),
          textColor: Colors.white);
  List<UsersModel> users = [];
  List<MessagesModel> userMessages = [];

  QueryDocumentSnapshot<Map<String, dynamic>> getMessage(element) {
    return element.reference.collection('messages').get().then((value) {
      value.docs.forEach((element) {
        userMessages.add(MessagesModel.fromJson(element.data()));
      });
    }).catchError((error) {
      firebaseErrorMessage(error: error.toString());
    });
  }

  UsersModel? selectedUser;

  void gettingSelectedUserInfo(id, context, model) async {
    emit(GetSelectedUserDataLoadingState());
    UsersModel _user;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .get()
        .then((value) {
      selectedUser = UsersModel.fromJson(value.data());
      _user = UsersModel.fromJson(value.data());
      emit(GetSelectedUserDataSuccessState());
      if (_user.uId == uId) {
        displayUserProfileScreen(context, _user);
      } else {
        navigateTo(
            context,
            UserProfileScreen(
              id: id,
              user: _user,
            ));
      }
    }).catchError((error) {
      firebaseErrorMessage(error: error.toString());
      emit(GetSelectedUserDataErrorState(error: error.toString()));
    });
  }

  Stream<QuerySnapshot> likesStream({required String postID}) {
    return FirebaseFirestore.instance
        .collection('posts')
        .doc(postID)
        .collection('likes')
        .snapshots();
  }

  var theDateOfToday =
      "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";

  void addPostLike({
    required String selectedPostId,
    required String time,
  }) {
    emit(SetPostDataLoadingState());
    LikeModel model = LikeModel(
      uId: uId.toString(),
      date: theDateOfToday,
      time: time,
      timestamp: Timestamp.now(),
    );
    PostModel post;
    FirebaseFirestore.instance
        .collection('posts')
        .doc(selectedPostId)
        .collection('likes')
        .doc(uId)
        .set(model.toMap())
        .then((value) {
      FirebaseFirestore.instance
          .collection('posts')
          .doc(selectedPostId)
          .get()
          .then((value) {
        post = PostModel.fromJson(value.data());
        post.likes.add(uId);
        FirebaseFirestore.instance
            .collection('posts')
            .doc(selectedPostId)
            .set(post.toMap())
            .then((value) {
          emit(SetPostDataSuccessState());
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(SetPostDataErrorState(error: e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(SetPostDataErrorState(error: e.toString()));
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(SetPostDataErrorState(error: e.toString()));
    });
  }

  void disLikePost({
    required String selectedPostId,
  }) {
    PostModel post;
    FirebaseFirestore.instance
        .collection('posts')
        .doc(selectedPostId)
        .collection('likes')
        .doc(uId)
        .delete()
        .then((value) {
      FirebaseFirestore.instance
          .collection('posts')
          .doc(selectedPostId)
          .get()
          .then((value) {
        post = PostModel.fromJson(value.data());
        post.likes.remove(uId);
        FirebaseFirestore.instance
            .collection('posts')
            .doc(selectedPostId)
            .set(post.toMap())
            .then((value) {
          emit(SetPostDataSuccessState());
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(SetPostDataErrorState(error: e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(SetPostDataErrorState(error: e.toString()));
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(SetPostDataErrorState(error: e.toString()));
    });
  }

  List<String> userPosts = [];

  List<PostModel> currentUserPosts = [];

  void postsFiles() {
    emit(GetAllPostsDataLoadingState());
    FirebaseFirestore.instance.collection('posts').snapshots().listen((event) {
      currentUserPosts = [];
      event.docs.forEach((element) {
        if (element.data().containsValue(uId)) {
          currentUserPosts.add(PostModel.fromJson(element.data()));
        }
        emit(GetAllPostsDataSuccessState());
      });
    });
  }

  bool follow = false;

  void sendComment(
    context, {
    required String postId,
    required String userCommentId,
    required String userName,
    required String userImage,
    required String comment,
    required int index,
  }) async {
    emit(SendCommentsLoadingState());
    try {
      DocumentReference postRef =
          FirebaseFirestore.instance.collection('posts').doc(postId);
      final commentsCollection = FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments');
      DocumentSnapshot postSnapshot = await postRef.get();
      List<dynamic> postCommentsList = postSnapshot.get('comments');
      CommentsModel model = CommentsModel(
        commentID: commentsCollection.doc().id,
        uId: userCommentId,
        userName: userName,
        userImage: userImage,
        comment: comment,
        date: theDateOfToday,
        time: TimeOfDay.now().format(context).toString(),
        timestamp: Timestamp.now(),
      );
      postCommentsList.add(model.commentID);
      await postRef.update({
        'comments': postCommentsList,
      }).then((onValue) async {
        await FirebaseFirestore.instance
            .collection('posts')
            .doc(postId)
            .collection('comments')
            .doc(model.commentID)
            .set(model.toMap())
            .then((value) {
          posts[index].comments.add(model);
          emit(SendCommentsSuccessState());
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(SendCommentsErrorState(error: e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendCommentsErrorState(error: e.toString()));
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(SendCommentsErrorState(error: e.toString()));
    }
  }

  List<CommentsModel> comments = [];

  void getComments({required String postID}) {
    // emit(GetCommentsLoadingState());
    try {
      FirebaseFirestore.instance
          .collection('posts')
          .doc(postID)
          .collection('comments')
          .orderBy('timestamp')
          .get()
          .then((event) {
        comments = [];
        event.docs.forEach((element) {
          comments.add(CommentsModel.fromJson(element.data()));
        });
        emit(GetCommentsSuccessState());
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetCommentsErrorState(error: e.toString()));
    }
  }

  void addPostToSavedListOfUser({
    required postID,
    required saverId,
    required String image,
    required String text,
    required index,
  }) async {
    emit(AddPostToSavedLoadingState());
    print(uId);
    try {
      DocumentReference userRef =
          FirebaseFirestore.instance.collection('users').doc(saverId);
      DocumentReference postRef =
          FirebaseFirestore.instance.collection('posts').doc(postID);
      DocumentSnapshot snapshot = await userRef.get();
      DocumentSnapshot postSnapshot = await postRef.get();
      List<dynamic> mySavedList = snapshot.get('savedList');
      List<dynamic> postSavedList = postSnapshot.get('saved');
      SavedModel saved = SavedModel(
        postID: postID,
        image: image,
        text: text,
        timestamp: Timestamp.now(),
      );
      if (postSavedList.contains(saverId)) {
        postSavedList.remove(saverId);
        mySavedList.remove(postID);
        posts[index].saved.remove(saverId);

        await postRef.update({
          'saved': postSavedList,
        }).then((onValue1) async {
          await userRef.update({
            'savedList': mySavedList,
          }).then((onValue2) {
            FirebaseFirestore.instance
                .collection('users')
                .doc(saverId)
                .collection('saved')
                .doc(postID)
                .delete()
                .then((value) {
              emit(AddPostToSavedSuccessState());
            }).catchError((e) {
              firebaseErrorMessage(error: e.toString());
              emit(AddPostToSavedErrorState(e: e.toString()));
            });
          }).catchError((e) {
            firebaseErrorMessage(error: e.toString());
            emit(AddPostToSavedErrorState(e: e.toString()));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(AddPostToSavedErrorState(e: e.toString()));
        });
      } else {
        postSavedList.add(saverId);
        mySavedList.add(postID);
        posts[index].saved.add(saverId);

        await postRef.update({
          'saved': postSavedList,
        }).then((onValue1) async {
          await userRef.update({
            'savedList': mySavedList,
          }).then((onValue2) {
            FirebaseFirestore.instance
                .collection('users')
                .doc(saverId)
                .collection('saved')
                .doc(postID)
                .set(saved.toMap())
                .then((value) {
              emit(AddPostToSavedSuccessState());
            }).catchError((e) {
              firebaseErrorMessage(error: e.toString());
              emit(AddPostToSavedErrorState(e: e.toString()));
            });
          }).catchError((e) {
            firebaseErrorMessage(error: e.toString());
            emit(AddPostToSavedErrorState(e: e.toString()));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(AddPostToSavedErrorState(e: e.toString()));
        });
      }
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(AddPostToSavedErrorState(e: e.toString()));
    }
  }

  void downloadSelectedImage() {}

  void openSelectedImage() {}

  // void openSelectedUserProfile({
  //   required BuildContext context,
  //   required String id,
  // }) {
  //   navigateTo(
  //       context,
  //       UserProfileScreen(
  //         id: id,
  //       ));
  // }

  void removeSelectedImage() {}

  void openPostInfoScreen() {}

  bool isUplouding = false;

  void openEditPost(
    context, {
    required String editPostID,
    required String editedContent,
    required String editedImage,
  }) {
    emit(EditPostLoadingState());
    FirebaseFirestore.instance.collection('posts').doc(editPostID).update({
      'text': editedContent,
      'postImage': postPath ?? editedImage,
    }).then((value) {
      addingPost = false;
      showMessageOnScreen(
          message: ' Successfully send the post :) ',
          backgroundColor: Colors.green,
          textColor: Colors.white);
      post = null;
      postPath = null;
      getPosts();
      emit(EditPostSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      print(e.toString());
      emit(EditPostErrorState(e: e.toString()));
    }).whenComplete(() {
      Navigator.of(context).pop();
    });
  }

  void editPostImage(
    context, {
    required String editPostID,
    required String editedContent,
  }) {
    FirebaseStorage.instance
        .ref()
        .child('posts/${Uri.file(post!.path).pathSegments.last}')
        .putFile(post!)
        .then((value) {
      value.ref.getDownloadURL().then((value) {
        showMessageOnScreen(
            message: ' Success upload :) ',
            backgroundColor: Colors.green,
            textColor: Colors.white);
        postPath = value.toString();
        print(value);
        openEditPost(context,
            editPostID: editPostID,
            editedContent: editedContent,
            editedImage: value);
      }).catchError((error) {
        firebaseErrorMessage(error: error.toString());
        print(error.toString());
        emit(UploadPostImageErrorState());
      });
    }).catchError((error) {
      showMessageOnScreen(
        message: error.toString(),
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      print(error.toString());
      emit(UploadPostImageErrorState());
    });
  }

  void editUserPost(
    context, {
    required String editPostID,
    required String editedContent,
    required String editedImage,
  }) {
    if (post == null) {
      openEditPost(context,
          editPostID: editPostID,
          editedContent: editedContent,
          editedImage: editedImage);
    } else {
      editPostImage(context,
          editPostID: editPostID, editedContent: editedContent);
    }
  }

  void deleteUserPost(id) async {
    emit(DeletePostLoadingState());
    DocumentReference userRef =
        FirebaseFirestore.instance.collection('users').doc(uId);
    DocumentSnapshot snapshot = await userRef.get();
    List<dynamic> myList = snapshot.get('postsList');
    myList.remove(id);
    await userRef.update({
      'postsList': myList,
    }).then((value) async {
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(id)
          .get()
          .then((deletedPost) async {
        PostModel model = PostModel.fromJson(deletedPost.data());
        if (model.tags.isNotEmpty) {
          model.tags.forEach((tag) async {
            DocumentReference _tag =
                FirebaseFirestore.instance.collection('tags').doc(tag);
            DocumentSnapshot tagSnapshot = await _tag.get();
            List<dynamic> tagPosts = tagSnapshot.get('posts');
            final usedTimes = tagSnapshot.get('usedTimes');
            tagPosts.remove(model.postID);
            await _tag.update({
              'posts': tagPosts,
              'usedTimes': usedTimes - 1,
            }).then((onValue) async {
              await FirebaseFirestore.instance
                  .collection('posts')
                  .doc(id)
                  .delete()
                  .then((VALUE2) {
                emit(DeletePostSuccessState());
              }).catchError((e) {
                firebaseErrorMessage(error: e.toString());
                emit(DeletePostErrorState(e: e.toString()));
              });
            }).catchError((e) {
              firebaseErrorMessage(error: e.toString());
              emit(DeletePostErrorState(e: e.toString()));
            });
          });
        } else {
          await FirebaseFirestore.instance
              .collection('posts')
              .doc(id)
              .delete()
              .then((VALUE2) {
            emit(DeletePostSuccessState());
          }).catchError((e) {
            firebaseErrorMessage(error: e.toString());
            emit(DeletePostErrorState(e: e.toString()));
          });
        }
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(DeletePostErrorState(e: e.toString()));
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(DeletePostErrorState(e: e.toString()));
    });
  }

  void openChattingScreen() {}

  void tryToAddFollow(beFollower, otherUser) async {
    DocumentReference appUserRef =
        FirebaseFirestore.instance.collection('users').doc(uId);
    DocumentReference otherUserRef =
        FirebaseFirestore.instance.collection('users').doc(otherUser);
    DocumentSnapshot snapshot = await appUserRef.get();
    DocumentSnapshot secundSnapshot = await otherUserRef.get();
    List<dynamic> myFollowingList = snapshot.get('following');
    List<dynamic> myFriendsList = snapshot.get('friends');
    List<dynamic> otherFollowersList = secundSnapshot.get('followers');
    List<dynamic> otherFriendsList = secundSnapshot.get('friends');

    if (myFollowingList.contains(otherUser)) {
      myFollowingList.remove(otherUser);
      otherFollowersList.remove(beFollower);
      if (myFriendsList.contains(otherUser)) {
        myFriendsList.remove(otherUser);
        otherFriendsList.remove(beFollower);
      }
      await appUserRef.update({
        'friends': myFriendsList,
        'following': myFollowingList,
      }).then((value) async {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(beFollower)
            .collection('following')
            .doc(otherUser)
            .delete()
            .then((onValue) async {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(otherUser)
              .collection('followers')
              .doc(beFollower)
              .delete()
              .then((onValue) async {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(uId)
                .get()
                .then((value) {
              currentUser = UsersModel.fromJson(value.data());
              print(currentUser);
              uId = currentUser?.uId;
              emit(GetUserDataSuccessState());
            }).catchError((e) {
              print(e.toString());
              firebaseErrorMessage(error: e.toString());
              emit(GetUserDataErrorState(e: e.toString()));
            });
            showGreenMessageOnScreen();
            emit(AddFollowSuccessState());
          }).catchError((e) {
            firebaseErrorMessage(error: e.code);
            emit(AddFollowErrorState(
              error: e.toString(),
            ));
          });
          ;
        }).catchError((e) {
          firebaseErrorMessage(error: e.code);
          emit(AddFollowErrorState(
            error: e.toString(),
          ));
        });
        ;
      }).catchError((e) {
        firebaseErrorMessage(error: e.code);
        emit(AddFollowErrorState(
          error: e.toString(),
        ));
      });
    } else {
      myFollowingList.add(otherUser);
      otherFollowersList.add(beFollower);
      if (!myFriendsList.contains(otherUser)) {
        myFriendsList.add(otherUser);
        otherFriendsList.add(beFollower);
      }
      await appUserRef.update({
        'friends': myFriendsList,
        'following': myFollowingList,
      }).then((value) async {
        await otherUserRef.update({
          'friends': otherFriendsList,
          'followers': otherFollowersList,
        }).then((onValue) async {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(otherUser)
              .get()
              .then((fetchedOtherUser) async {
            UsersModel user = UsersModel.fromJson(fetchedOtherUser.data());
            FollowModel model = FollowModel(
              name: user.name,
              uId: user.uId,
              image: user.image,
              bio: user.bio,
              timestamp: Timestamp.now(),
            );
            await FirebaseFirestore.instance
                .collection('users')
                .doc(beFollower)
                .collection('following')
                .doc(user.uId)
                .set(model.toMap())
                .then((onValue) async {
              thisUser.then((fetchedAppUser) async {
                UsersModel appUser = UsersModel.fromJson(fetchedAppUser.data());
                model = FollowModel(
                  name: appUser.name,
                  uId: appUser.uId,
                  image: appUser.image,
                  bio: appUser.bio,
                  timestamp: Timestamp.now(),
                );
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uId)
                    .collection('followers')
                    .doc(appUser.uId)
                    .set(model.toMap())
                    .then((onValue2) async {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(uId)
                      .get()
                      .then((value) {
                    currentUser = UsersModel.fromJson(value.data());
                    print(currentUser);
                    uId = currentUser?.uId;
                    emit(GetUserDataSuccessState());
                  }).catchError((e) {
                    print(e.toString());
                    firebaseErrorMessage(error: e.toString());
                    emit(GetUserDataErrorState(e: e.toString()));
                  });
                  showGreenMessageOnScreen();
                  emit(AddFollowSuccessState());
                }).catchError((e) {
                  firebaseErrorMessage(error: e.code);
                  emit(AddFollowErrorState(
                    error: e.toString(),
                  ));
                });
              }).catchError((e) {
                firebaseErrorMessage(error: e.code);
                emit(AddFollowErrorState(
                  error: e.toString(),
                ));
              });
            }).catchError((e) {
              firebaseErrorMessage(error: e.code);
              emit(AddFollowErrorState(
                error: e.toString(),
              ));
            });
          }).catchError((e) {
            firebaseErrorMessage(error: e.code);
            emit(AddFollowErrorState(
              error: e.toString(),
            ));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.code);
          emit(AddFollowErrorState(
            error: e.toString(),
          ));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.code);
        emit(AddFollowErrorState(
          error: e.toString(),
        ));
      });
    }
  }

  List<TagsModel> postSelectedTags = [];
  List<String> tagsIds = [];

  void selectTagsToAdd(TagsModel tag, String id) {
    if (!tagsIds.contains(id)) {
      tagsIds.add(id);
      postSelectedTags.add(tag);
      emit(AddTagSuccessState());
    }
  }

  void selectTagsToRemove(TagsModel tag) {
    postSelectedTags.remove(tag);
    tagsIds.remove(tag.tagId);
    emit(RemoveTagSuccessState());
  }

  double? progress;
  int? downloadID;
}
//       var postIdRef = FirebaseFirestore.instance.doc('posts').id;
//https://firebasestorage.googleapis.com/v0/b/unvercity.appspot.com/o/posts%2F1000048406.jpg?alt=media&token=959e7c1a-1e40-4675-9945-ac02053d43a5
