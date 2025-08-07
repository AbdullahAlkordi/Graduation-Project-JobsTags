import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/modules/user_profile/cubit/states.dart';
import '../../../common/constants.dart';
import '../../../models/groups_model.dart';
import '../../../models/posts_model.dart';
import '../../../models/user_model.dart';
import '../edit_profile.dart';
import '../show_selected_user_screen.dart';

class ProfileCubit extends Cubit<ProfileStates> {
  ProfileCubit() : super(UserProfileInitialState());

  static ProfileCubit get(context) => BlocProvider.of(context);
  final thisUser =
  FirebaseFirestore.instance.collection('users').doc(uId).get();
  UsersModel? user;

  void getUserData(id) async {
    emit(GetUserDataLoadingState());
    try {
      await thisUser.then((value) {
        currentUser = UsersModel.fromJson(value.data());
        user = UsersModel.fromJson(value.data());
        currentUser = UsersModel.fromJson(value.data());
        print(currentUser);
        uId = currentUser?.uId;
        print(value.data());
      }).catchError((error) {
        firebaseErrorMessage(error: error.toString());
        print(error.toString());
      });
      emit(GetUserDataSuccessState());
      getCurrentUserFollowingData(id: id);
    } catch (e) {
      firebaseErrorMessage(error: e.toString());
      print(e.toString());
      emit(GetUserDataErrorState(e: e.toString()));
    }
  }

  Future<bool?> firebaseErrorMessage({required String error}) =>
      showMessageOnScreen(
          backgroundColor: Colors.red,
          message: error.toString(),
          textColor: Colors.white);

  List<PostModel> userPosts = [];
  List<PostModel> userSavedPosts = [];

  void getUserSentPosts({
    required String userID,
  }) async {
    // emit(GetAllPostsDataLoadingState());
    FirebaseFirestore.instance
        .collection('posts')
        .where('uIdKey', isEqualTo: userID)
        .get()
        .then((value) {
      userPosts = [];
      value.docs.forEach((postElement) {
        userPosts.add(PostModel.fromJson(postElement.data()));
      });
      emit(GetAllPostsDataSuccessState());
      getUserGroups(userID: userID);
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetAllPostsDataErrorState(e: e.toString()));
    });
  }

  List<GroupsModel> userGroups = [];
  List<FollowModel> userFollowingModel = [];
  List<FollowModel> userFollowersModel = [];

  Future<void> getCurrentUserFollowingData({required String id}) async {
    emit(GetFollowLoadingState());
    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .collection('following')
        .get()
        .then((value) async {
      userFollowingModel = [];
      value.docs.forEach((element) {
        userFollowingModel.add(FollowModel.fromJson(element.data()));
      });
      await FirebaseFirestore.instance
          .collection('users')
          .doc(id)
          .collection('followers')
          .get()
          .then((value) {
        userFollowersModel = [];
        value.docs.forEach((element) {
          userFollowersModel.add(FollowModel.fromJson(element.data()));
        });
        emit(GetFollowSuccessState());
      }).catchError((e) {
        print(e.toString());
        firebaseErrorMessage(error: e.toString());
        emit(GetFollowErrorState(e: e.toString()));
      });
    }).catchError((e) {
      print(e.toString());
      firebaseErrorMessage(error: e.toString());
      emit(GetFollowErrorState(e: e.toString()));
    });
  }

  void editUserProfileScreen(id, context) {
    getUserData(id);
    navigateTo(context, const EditProfile());
    emit(UserProfileEditState());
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

  XFile? profileFile;
  XFile? coverFile;

  File? EditedProfile;
  File? EditedCover;

  bool notSelectedCover = false;
  bool notSelectedProfile = false;
  String? coverPath;

  String? profilePath;

  Future getCoverImageFromGallery() async {
    try {
      File img = await pickCoverImage(ImageSource.gallery);
      EditedCover = img;
      notSelectedCover = true;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future getCoverImageFromCamera() async {
    try {
      File img = await pickCoverImage(ImageSource.camera);
      EditedCover = img;
      notSelectedCover = true;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future getProfileImageFromGallery() async {
    try {
      File img = await pickProfileImage(ImageSource.gallery);
      EditedProfile = img;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future getProfileImageFromCamera() async {
    try {
      File img = await pickProfileImage(ImageSource.camera);
      EditedProfile = img;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future pickProfileImage(ImageSource source) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      profileFile = Files;
      EditedProfile = File(Files.path);
      notSelectedProfile = true;
      emit(GetImageSuccessState());
      return await Files.readAsBytes();
    } else
      print("No Image Selected");
    firebaseErrorMessage(error: "No Image Selected");
    emit(GetImageErrorState(e: "No Image Selected"));
  }

  Future pickCoverImage(ImageSource source) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      coverFile = Files;
      EditedCover = File(Files.path);
      notSelectedCover = true;
      emit(GetImageSuccessState());
      return await Files.readAsBytes();
    } else
      print("No Image Selected");
    firebaseErrorMessage(error: "No Image Selected");
    emit(GetImageErrorState(e: "No Image Selected"));
  }

  void uploadProfileImage(model, id) {
    emit(UpdateUserInfoLoadingState());
    UsersModel appUser;
    thisUser.then((value) {
      appUser = UsersModel.fromJson(value.data());
      FirebaseStorage.instance
          .ref()
          .child('users/${Uri
          .file(EditedProfile!.path)
          .pathSegments
          .last}')
          .putFile(EditedProfile!)
          .then((value) {
        value.ref.getDownloadURL().then((value) async {
          profilePath = value;
          appUser.image = value;
          currentUser!.image = value;
          user!.image = value;
          print(value);
          EditedProfile = null;
          update(model, id, cover: appUser.cover, profile: value);
        }).catchError((e) {
          print(e.toString());
          firebaseErrorMessage(error: e.toString());
          emit(UploadProfileImageErrorState(e: e.toString()));
        });
      }).catchError((e) {
        print(e.toString());
        firebaseErrorMessage(error: e.toString());
        emit(UploadProfileImageErrorState(e: e.toString()));
      });
    }).catchError((e) {
      print(e.toString());
      firebaseErrorMessage(error: e.toString());
      emit(UploadProfileImageErrorState(e: e.toString()));
    });
  }

  void uploadBothCoverAndProfile(model, id) async {
    emit(UpdateUserInfoLoadingState());
    UsersModel appUser;
    thisUser.then((appUsers) async {
      appUser = UsersModel.fromJson(appUsers.data());
      await FirebaseStorage.instance
          .ref()
          .child('users/${Uri
          .file(EditedCover!.path)
          .pathSegments
          .last}')
          .putFile(EditedCover!)
          .then((storage) {
        storage.ref.getDownloadURL().then((coverValue) async {
          coverPath = coverValue;
          appUser.cover = coverValue;
          currentUser!.cover = coverValue;
          user!.cover = coverValue;
          print(coverValue);
          await FirebaseStorage.instance
              .ref()
              .child('users/${Uri
              .file(EditedProfile!.path)
              .pathSegments
              .last}')
              .putFile(EditedProfile!)
              .then((value) {
            value.ref.getDownloadURL().then((profileValue) {
              profilePath = profileValue;
              appUser.image = profileValue;
              currentUser!.image = profileValue;
              user!.image = profileValue;
              print(profileValue);
              EditedProfile = null;
              EditedCover = null;
              update(model, id, cover: coverValue, profile: profileValue);
            }).catchError((e) {
              print(e.toString());
              firebaseErrorMessage(error: e.toString());
              emit(UploadProfileImageErrorState(e: e.toString()));
            });
          }).catchError((e) {
            print(e.toString());
            firebaseErrorMessage(error: e.toString());
            emit(UploadProfileImageErrorState(e: e.toString()));
          });
        }).catchError((e) {
          print(e.toString());
          firebaseErrorMessage(error: e.toString());
          emit(UploadCoverImageErrorState(e: e.toString()));
        });
      }).catchError((e) {
        print(e.toString());
        firebaseErrorMessage(error: e.toString());
        emit(UploadCoverImageErrorState(e: e.toString()));
      }).whenComplete(() {
        update(model, id, cover: coverPath, profile: profilePath);
      });
    }).catchError((e) {
      print(e.toString());
      firebaseErrorMessage(error: e.toString());
      emit(UploadCoverImageErrorState(e: e.toString()));
    });
  }

  void uploadCoverImage(model, id) {
    emit(UpdateUserInfoLoadingState());
    UsersModel appUser;
    thisUser.then((value) {
      appUser = UsersModel.fromJson(value.data());
      FirebaseStorage.instance
          .ref()
          .child('users/${Uri
          .file(coverFile!.path)
          .pathSegments
          .last}')
          .putFile(EditedCover!)
          .then((value) {
        // value.ref.getDownloadURL().then((value) {}).catchError((e){});
        value.ref.getDownloadURL().then((value) async {
          coverPath = value;
          appUser.cover = value;
          currentUser!.cover = value;
          user!.cover = value;
          update(model, id, cover: value, profile: appUser.image);
          print(value);
          EditedCover = null;
        }).catchError((e) {
          print(e.toString());
          firebaseErrorMessage(error: e.toString());
          emit(UpdateUserInfoErrorState(e: e.toString()));
        });
      }).catchError((e) {
        print(e.toString());
        firebaseErrorMessage(error: e.toString());
        emit(UpdateUserInfoErrorState(e: e.toString()));
      });
    }).catchError((e) {
      print(e.toString());
      firebaseErrorMessage(error: e.toString());
      emit(UpdateUserInfoErrorState(e: e.toString()));
    });
  }

  bool isUpdatting = false;

  Future<void> updateIndexes({
    required String name,
    required String email,
    required String uIdKey,
    required String phone,
    required String bio,
    required String image,
    required String cover,
    required List groupList,
    required List postsList,
  }) async {
    isUpdatting = true;
    emit(UpdateUserInfoLoadingState());
    UsersModel appUser;
    await thisUser.then((value) async {
      appUser = UsersModel.fromJson(value.data());
      UsersModel model = UsersModel(
        name: name,
        email: appUser.email,
        uId: appUser.uId,
        phone: phone,
        image: image,
        cover: cover,
        bio: bio,
        uIdKey: uIdKey,
        followers: appUser.followers,
        following: appUser.following,
        groupList: appUser.groupList,
        postsList: appUser.postsList,
        savedList: appUser.savedList,
        friends: appUser.friends,
        chats: appUser.chats,
      );
      if (EditedProfile != null && EditedCover != null) {
        try {
          emit(UpdateUserInfoLoadingState());
          uploadBothCoverAndProfile(model, appUser.uId);
        } catch (e) {
          firebaseErrorMessage(error: e.toString());
          print(e.toString());
          emit(UpdateUserInfoErrorState(e: e.toString()));
        }
      } else if (EditedCover != null) {
        try {
          emit(UpdateUserInfoLoadingState());
          uploadCoverImage(model, appUser.uId);
        } catch (e) {
          firebaseErrorMessage(error: e.toString());
          emit(UpdateUserInfoErrorState(e: e.toString()));
        }
      } else if (EditedProfile != null) {
        try {
          emit(UpdateUserInfoLoadingState());
          uploadProfileImage(model, appUser.uId);
        } catch (e) {
          firebaseErrorMessage(error: e.toString());
          emit(UpdateUserInfoErrorState(e: e.toString()));
        }
      } else {
        try {
          emit(UpdateUserInfoLoadingState());
          update(
            model,
            appUser.uId,
            profile: appUser.image,
            cover: appUser.cover,
          );
        } catch (e) {
          firebaseErrorMessage(error: e.toString());
          emit(UpdateUserInfoErrorState(e: e.toString()));
        }
      }
      getUserData(appUser.uId);
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(UpdateUserInfoErrorState(e: e.toString()));
    });
  }

  void update(UsersModel model,
      id, {
        String? profile,
        String? cover,
      }) async {
    model.image = profile!;
    model.cover = cover!;
    currentUser!.cover = cover;
    currentUser!.image = profile;
    emit(UpdateUserInfoLoadingState());
    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .set(model.toMap())
        .then((value) async {
      await thisUser.then((value) {
        currentUser = UsersModel.fromJson(value.data());
        user = UsersModel.fromJson(value.data());
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(UpdateUserInfoErrorState(e: e.toString()));
      });
      showMessageOnScreen(
          message: ' Success update :) ',
          backgroundColor: Colors.green,
          textColor: Colors.white);
      isUpdatting = false;
      notSelectedProfile = false;
      notSelectedCover = false;
      EditedCover = null;
      EditedProfile = null;
      emit(UpdateUserInfoSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(UpdateUserInfoErrorState(e: e.toString()));
    });
  }

  bool follow = false;

  Future<bool?> showGreenMessageOnScreen() {
    return showMessageOnScreen(
      message: ' Successfully :) ',
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  void tryToAddFollow(beFollower, otherUser) async {
    DocumentReference appUserRef =
    FirebaseFirestore.instance.collection('users').doc(uId);
    DocumentReference otherUserRef =
    FirebaseFirestore.instance.collection('users').doc(otherUser);
    DocumentSnapshot snapshot = await appUserRef.get();
    DocumentSnapshot otherSnapshot = await otherUserRef.get();
    List<dynamic> myFollowingList = snapshot.get('following');
    List<dynamic> myFriendsList = snapshot.get('friends');
    List<dynamic> otherFollowersList = otherSnapshot.get('followers');
    List<dynamic> otherFriendsList = otherSnapshot.get('friends');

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
        await otherUserRef.update({
          'friends': otherFriendsList,
          'followers': otherFollowersList,
        }).then((onValue33) async {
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
              firebaseErrorMessage(error: e.toString());
              emit(AddFollowErrorState(
                e: e.toString(),
              ));
            });
          }).catchError((e) {
            firebaseErrorMessage(error: e.toString());
            emit(AddFollowErrorState(
              e: e.toString(),
            ));
          });
        }).catchError((e) {});
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(AddFollowErrorState(
          e: e.toString(),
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
                  firebaseErrorMessage(error: e.toString());
                  emit(AddFollowErrorState(
                    e: e.toString(),
                  ));
                });
              }).catchError((e) {
                firebaseErrorMessage(error: e.toString());
                emit(AddFollowErrorState(
                  e: e.toString(),
                ));
              });
            }).catchError((e) {
              firebaseErrorMessage(error: e.toString());
              emit(AddFollowErrorState(
                e: e.toString(),
              ));
            });
          }).catchError((e) {
            firebaseErrorMessage(error: e.toString());
            emit(AddFollowErrorState(
              e: e.toString(),
            ));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(AddFollowErrorState(
            e: e.toString(),
          ));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(AddFollowErrorState(
          e: e.toString(),
        ));
      });
    }
  }

  List<PostModel> selectedUserPosts = [];

  void getSelectedUserPosts({
    required String id,
  }) {
    emit(GetAllPostsDataLoadingState());
    FirebaseFirestore.instance
        .collection('posts')
        .where('uIdKey', isEqualTo: id)
        .snapshots()
        .listen((event) {
      selectedUserPosts = [];
      event.docs.forEach((element) {
        if (element.data().containsValue(id)) {
          selectedUserPosts.add(PostModel.fromJson(element.data()));
        }
      });
      emit(GetAllPostsDataSuccessState());
    });
  }

  List<GroupsModel> usersGroups = [];

  void getUserGroups({
    required String userID,
  }) async {
    // emit(GetAllGroupsDataLoadingState());
    FirebaseFirestore.instance
        .collection('groups')
        .where('members', arrayContains: userID)
        .get()
        .then((value) {
      usersGroups = [];
      value.docs.forEach((groupElement) {
        usersGroups.add(GroupsModel.fromJson(groupElement.data()));
      });
      emit(GetAllGroupsDataSuccessState());
      getUserSavedPosts(userID: userID);
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      print(e.toString());
      emit(GetAllGroupsDataErrorState(e.toString()));
    });
  }

  void checkUserFriendsList({
    required String friendId,
  }) {
    UsersModel appUser;
    UsersModel friend;
    thisUser.then((value1) {
      appUser = UsersModel.fromJson(value1.data());
      FirebaseFirestore.instance
          .collection('users')
          .doc(friendId)
          .get()
          .then((value) {
        friend = UsersModel.fromJson(value.data());
        if (appUser.friends.contains(friend.uId)) {
          appUser.friends.remove(friend.uId);
          friend.friends.remove(appUser.uId);
          FirebaseFirestore.instance
              .collection('users')
              .doc(appUser.uId)
              .set(appUser.toMap())
              .then((value) {
            FirebaseFirestore.instance
                .collection('users')
                .doc(friendId)
                .set(friend.toMap())
                .then((value) {})
                .catchError((e) {});
          }).catchError((e) {});
        } else {
          appUser.friends.add(friend.uId);
          friend.friends.add(appUser.uId);
          FirebaseFirestore.instance
              .collection('users')
              .doc(appUser.uId)
              .set(appUser.toMap())
              .then((value) {
            FirebaseFirestore.instance
                .collection('users')
                .doc(friendId)
                .set(friend.toMap())
                .then((value) {})
                .catchError((e) {});
          }).catchError((e) {});
        }
      }).catchError((e) {});
    }).catchError((e) {});
  }

  void getUserSavedPosts({
    required String userID,
  }) async {
    // emit(GetAllPostsDataLoadingState());
    FirebaseFirestore.instance
        .collection('posts')
        .where('saved', arrayContains: userID)
        .get()
        .then((value) {
      userSavedPosts = [];
      value.docs.forEach((savedPost) {
        userSavedPosts.add(PostModel.fromJson(savedPost.data()));
        emit(GetAllPostsDataSuccessState());
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetAllPostsDataErrorState(e: e.toString()));
    });
  }

  void gettingSelectedUserInfo(id, context) async {
    emit(GetSelectedUserDataLoadingState());
    UsersModel _user;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .get()
        .then((value) {
      _user = UsersModel.fromJson(value.data());
      navigateTo(
          context,
          UserProfileScreen(
            id: id,
            user: _user,
          ));
      emit(GetSelectedUserDataSuccessState());
    }).catchError((error) {
      firebaseErrorMessage(error: error.toString());
      emit(GetSelectedUserDataErrorState(e: error.toString()));
    });
  }

  void showProfile(String userID) async {
    emit(GetSelectedUserDataLoadingState());
    getUserSentPosts(userID: userID);
    emit(GetSelectedUserDataSuccessState());
  }

  void downloadSelectedImage() {}

  void openSelectedImage() {}

  // void openSelectedUserProfile(
  //     {required BuildContext context, required String id}) {
  //   navigateTo(
  //       context,
  //       UserProfileScreen(
  //         id: id,
  //       ));
  // }

  void removeSelectedImage() {}

  void openGroup() {}

  void openGroupInfo() {}

  void leaveGroup() {}

  void openPostInfoScreen() {}

  void openEditPostScreen() {}

  void deleteUserPost() {}

  void deleteUserSavedPost() {}

  void openChattingScreen() {}
}
