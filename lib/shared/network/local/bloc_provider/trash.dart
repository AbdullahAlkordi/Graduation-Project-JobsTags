/*
thisUser.then((fetchedAppUser) async {
      UsersModel appUser = UsersModel.fromJson(fetchedAppUser.data());
      await FirebaseFirestore.instance
          .collection('users')
          .doc(otherUser)
          .get()
          .then((fetchedOtherUser) async {
        UsersModel user = UsersModel.fromJson(fetchedOtherUser.data());
        if (appUser.following.contains(otherUser)) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(beFollower)
              .update({'following': FieldValue.arrayRemove(otherUser)}).then(
                  (value) async {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(otherUser)
                .update({'followers': FieldValue.arrayRemove(beFollower)}).then(
                    (value) async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(beFollower)
                  .collection('following')
                  .doc(otherUser)
                  .delete()
                  .then((value) async {
                if (appUser.friends.contains(otherUser)) {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(beFollower)
                      .update({
                    'friends': FieldValue.arrayRemove(otherUser)
                  }).then((hh) async {
                    if (user.friends.contains(beFollower)) {
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(otherUser)
                          .update(
                              {'friends': FieldValue.arrayRemove(beFollower)})
                          .then((onValue) {})
                          .catchError((e) {
                            print(e.toString());
                            firebaseErrorMessage(error: e.toString());
                            emit(GetUserDataErrorState(e: e.toString()));
                          });
                    }
                  }).catchError((e) {
                    print(e.toString());
                    firebaseErrorMessage(error: e.toString());
                    emit(GetUserDataErrorState(e: e.toString()));
                  });
                }
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(otherUser)
                    .collection('followers')
                    .doc(beFollower)
                    .delete()
                    .then((value) async {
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
                  print(e.toString());
                  firebaseErrorMessage(error: e.toString());
                  emit(GetUserDataErrorState(e: e.toString()));
                });
              }).catchError((e) {
                print(e.toString());
                firebaseErrorMessage(error: e.toString());
                emit(GetUserDataErrorState(e: e.toString()));
              });
            }).catchError((e) {
              print(e.toString());
              firebaseErrorMessage(error: e.toString());
              emit(GetUserDataErrorState(e: e.toString()));
            });
          }).catchError((e) {
            print(e.toString());
            firebaseErrorMessage(error: e.toString());
            emit(GetUserDataErrorState(e: e.toString()));
          });
        } else {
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
              .update({'following': FieldValue.arrayUnion(otherUser)}).then(
                  (value) async {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(otherUser)
                .update({'followers': FieldValue.arrayUnion(beFollower)}).then(
                    (value) async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(appUser.uId)
                  .collection('following')
                  .doc(user.uId)
                  .set(model.toMap())
                  .then((onValue2) async {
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
                    .then((onValue3) async {
                  if (!appUser.friends.contains(otherUser)) {
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(beFollower)
                        .update({
                      'friends': FieldValue.arrayUnion(otherUser)
                    }).then((hh) async {
                      if (!user.friends.contains(beFollower)) {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(otherUser)
                            .update(
                                {'friends': FieldValue.arrayUnion(beFollower)})
                            .then((onValue) {})
                            .catchError((e) {
                              print(e.toString());
                              firebaseErrorMessage(error: e.toString());
                              emit(GetUserDataErrorState(e: e.toString()));
                            });
                      }
                    }).catchError((e) {
                      print(e.toString());
                      firebaseErrorMessage(error: e.toString());
                      emit(GetUserDataErrorState(e: e.toString()));
                    });
                  }
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(otherUser)
                      .collection('followers')
                      .doc(beFollower)
                      .delete()
                      .then((value) async {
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
                    print(e.toString());
                    firebaseErrorMessage(error: e.toString());
                    emit(GetUserDataErrorState(e: e.toString()));
                  });
                }).catchError((e) {
                  print(e.toString());
                  firebaseErrorMessage(error: e.toString());
                  emit(GetUserDataErrorState(e: e.toString()));
                });
              }).catchError((e) {
                print(e.toString());
                firebaseErrorMessage(error: e.toString());
                emit(GetUserDataErrorState(e: e.toString()));
              });
            }).catchError((e) {
              print(e.toString());
              firebaseErrorMessage(error: e.toString());
              emit(GetUserDataErrorState(e: e.toString()));
            });
          }).catchError((e) {
            print(e.toString());
            firebaseErrorMessage(error: e.toString());
            emit(GetUserDataErrorState(e: e.toString()));
          });
        }
      }).catchError((e) {
        print(e.toString());
        firebaseErrorMessage(error: e.toString());
        emit(GetUserDataErrorState(e: e.toString()));
      });
    }).catchError((e) {
      print(e.toString());
      firebaseErrorMessage(error: e.toString());
      emit(GetUserDataErrorState(e: e.toString()));
    });
 */
/*
  void haha() {
    emit(GetAllUsersDataLoadingState());
    try {
      FirebaseFirestore.instance
          .collection("users")
          .orderBy('name', descending: true)
          .snapshots()
          .listen((event) {
        event.docs.forEach((element) {
          users.add(UsersModel.fromJson(element.data()));
          element.reference.collection('messages').snapshots().listen((value) {
            value.docs.forEach((element) {
              userMessages.add(MessagesModel.fromJson(element.data()));
            });
          });
        });
      });
      emit(GetAllUsersDataSuccessState());
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetAllUsersDataErrorState(error: e.toString()));
    }
  }

 */
