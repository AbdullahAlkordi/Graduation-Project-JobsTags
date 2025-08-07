import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jobstags/models/messages_model.dart';
import 'package:jobstags/modules/chats/cubit/states.dart';
import 'package:jobstags/modules/chats/messaging_screen.dart';
import '../../../common/components.dart';
import '../../../common/constants.dart';
import '../../../models/user_model.dart';
import '../../user_profile/show_selected_user_screen.dart';
import '../send_image_screen.dart';

class MessagingCubit extends Cubit<MessagingStates> {
  MessagingCubit() : super(MessagingInitialState());

  static MessagingCubit get(context) => BlocProvider.of(context);
  final thisUser = FirebaseFirestore.instance
      .collection('users')
      .doc(uId)
      .get();
  bool isTyping = false;

  void getUserData(id) async {
    emit(GetUserDataLoadingState());
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uId)
          .get()
          .then((value) {
            currentUser = UsersModel.fromJson(value.data());
            print(currentUser);
            uId = currentUser?.uId;
            print(value.data());
          })
          .catchError((error) {
            print(error.toString());
            emit(GetUserDataErrorState(error.toString()));
          });
      // gettingInfo(uId);
      emit(GetUserDataSuccessState());
    } catch (e) {
      print(e.toString());
      emit(GetUserDataErrorState(e.toString()));
    }
  }

  void sendTheMessage({
    required String receiverId,
    required context,
    required String message,
    required String sentImage,
  }) async {
    final String currentTime = TimeOfDay.now().format(context).toString();
    emit(SendingMessageLoadingState());
    MessagesModel model = MessagesModel(
      message: message,
      time: currentTime,
      date: theDateOfToday,
      image: sentImage,
      sender: uId.toString(),
      receiver: receiverId,
      timestamp: Timestamp.now(),
    );
    if (currentUser!.chats.contains(receiverId)) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uId)
            .collection('chats')
            .doc(receiverId)
            .collection('messages')
            .add(model.toMap())
            .then((value) async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(receiverId)
                  .collection('chats')
                  .doc(uId)
                  .collection('messages')
                  .add(model.toMap())
                  .then((value) {
                    if (image != null) {
                      image = null;
                      imageFile = null;
                      imagePath = null;
                      Navigator.of(context).pop();
                    }
                    emit(SendingMessageSuccessState());
                  })
                  .catchError((e) {
                    firebaseErrorMessage(error: e.toString());
                    emit(SendingMessageErrorState(e.toString()));
                  });
            })
            .catchError((e) {
              firebaseErrorMessage(error: e.toString());
              emit(SendingMessageErrorState(e.toString()));
            });
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingMessageErrorState(e.toString()));
      }
    } else {
      try {
        DocumentReference userRef = FirebaseFirestore.instance
            .collection('users')
            .doc(uId);
        DocumentReference otherUserRef = FirebaseFirestore.instance
            .collection('users')
            .doc(receiverId);
        DocumentSnapshot snapshot = await userRef.get();
        DocumentSnapshot otherSnapshot = await otherUserRef.get();
        List<dynamic> myChatsList = snapshot.get('chats');
        List<dynamic> otherChatsList = otherSnapshot.get('chats');
        myChatsList.add(receiverId);
        otherChatsList.add(uId);
        currentUser!.chats.add(receiverId);
        await userRef
            .update({'chats': myChatsList})
            .then((onValue1) async {
              await otherUserRef
                  .update({'chats': myChatsList})
                  .then((onValue1) async {
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(uId)
                        .collection('chats')
                        .doc(receiverId)
                        .collection('messages')
                        .add(model.toMap())
                        .then((value) async {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(receiverId)
                              .collection('chats')
                              .doc(uId)
                              .collection('messages')
                              .add(model.toMap())
                              .then((value) {
                                if (image != null) {
                                  image = null;
                                  imageFile = null;
                                  imagePath = null;
                                  Navigator.of(context).pop();
                                }
                                emit(SendingMessageSuccessState());
                              })
                              .catchError((e) {
                                firebaseErrorMessage(error: e.toString());
                                emit(SendingMessageErrorState(e.toString()));
                              });
                        })
                        .catchError((e) {
                          firebaseErrorMessage(error: e.toString());
                          emit(SendingMessageErrorState(e.toString()));
                        });
                  })
                  .catchError((e) {
                    firebaseErrorMessage(error: e.toString());
                    emit(SendingMessageErrorState(e.toString()));
                  });
            })
            .catchError((e) {
              firebaseErrorMessage(error: e.toString());
              emit(SendingMessageErrorState(e.toString()));
            });
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingMessageErrorState(e.toString()));
      }
    }
  }

  XFile? imageFile;
  File? image;
  String? imagePath;

  Future getImageFromCamera({
    required String id,
    required String text,
    required context,
  }) async {
    try {
      File img = await picImage(
        ImageSource.camera,
        id: id,
        context: context,
        text: text,
      );
      image = img;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future getImageFromGallery({
    required String id,
    required context,
    required String text,
  }) async {
    try {
      File img = await picImage(
        ImageSource.gallery,
        id: id,
        context: context,
        text: text,
      );
      image = img;
      emit(GetImageSuccessState());
    } catch (e) {
      print(e.toString());
    }
  }

  Future picImage(
    ImageSource source, {
    required String id,
    required String text,
    required context,
  }) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      imageFile = Files;
      image = File(Files.path);
      navigateTo(context, SendImageScreen(id: id, text: text));
      emit(GetImageSuccessState());
      return await Files.readAsBytes();
    } else
      print("No Image Selected");
    emit(GetImageErrorState("No Image Selected"));
  }

  void sendImageMessage({
    required String receiverId,
    required context,
    required String message,
  }) {
    emit(SendingMediaMessageLoadingState());
    FirebaseStorage.instance
        .ref()
        .child('messages/${Uri.file(image!.path).pathSegments.last}')
        .putFile(image!)
        .then((value) {
          value.ref
              .getDownloadURL()
              .then((value) {
                showMessageOnScreen(
                  message: ' Success upload :) ',
                  backgroundColor: Colors.green,
                  textColor: Colors.white,
                );
                imagePath = value.toString();
                print(value);
                sendTheMessage(
                  receiverId: receiverId,
                  context: context,
                  message: message,
                  sentImage: value,
                );
              })
              .catchError((error) {
                firebaseErrorMessage(error: error.toString());
                print(error.toString());
                emit(SendingMediaMessageErrorState(error: error.toString()));
              });
        })
        .catchError((error) {
          firebaseErrorMessage(error: error.toString());
          print(error.toString());
          emit(SendingMediaMessageErrorState(error: error.toString()));
        });
  }

  List<UsersModel> userChats = [];
  List<UsersModel> users = [];

  void getAllUsers() async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .orderBy('name', descending: true)
          .get()
          .then((event) {
            users = [];
            userChats = [];
            event.docs.forEach((element) {
              users.add(UsersModel.fromJson(element.data()));
              if (currentUser!.chats.contains(element.id)) {
                userChats.add(UsersModel.fromJson(element.data()));
                //
                //   // element.reference.collection('chats').doc(element.id).collection(
                //   //     'messages').get().then((value) {
                //   //   value.docs.forEach((element1) {
                //   //     messages.add(MessagesModel.fromJson(element1.data()));
                //   //   });
                //   // });
              }
            });
            emit(GetAllUsersDataSuccessState());
          })
          .catchError((e) {
            emit(GetAllUsersDataErrorState(e.toString()));
            firebaseErrorMessage(error: e.toString());
          });
    } on FirebaseException catch (e) {
      emit(GetAllUsersDataErrorState(e.toString()));
      firebaseErrorMessage(error: e.toString());
    }
  }

  Future<void> sendMessage({
    required String receiverId,
    required context,
    required String message,
    required String sentImage,
  }) async {
    if (image == null) {
      try {
        sendTheMessage(
          receiverId: receiverId,
          context: context,
          message: message,
          sentImage: sentImage,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingMessageErrorState(e.toString()));
      }
    } else {
      try {
        sendImageMessage(
          receiverId: receiverId,
          context: context,
          message: message,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingMessageErrorState(e.toString()));
      }
    }
  }

  List<String> usersIDs = [];

  void getUserChats() async {
    try {
      FirebaseFirestore.instance
          .collection('users')
          .doc(uId)
          .collection('chats')
          .snapshots()
          .listen((onValue) async {
            onValue.docs.forEach((action) async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(action.id)
                  .get()
                  .then((value2) {
                    userChats.add(UsersModel.fromJson(value2.data()));
                  })
                  .catchError((e) {
                    firebaseErrorMessage(error: e.toString());
                    emit(GettingMessagesErrorState(e.toString()));
                  });
            });
            getAllUsers();
          });

      // DocumentReference userRef =
      //     FirebaseFirestore.instance.collection('users').doc(uId);
      // DocumentSnapshot snapshot = await userRef.get();
      // List<dynamic> myChatsList = snapshot.get('chats');
      // userChats = [];
      // myChatsList.forEach((action) async {
      //   await FirebaseFirestore.instance
      //       .collection('users')
      //       .doc(action.toString())
      //       .snapshots()
      //       .listen((value2) {
      //     userChats.add(UsersModel.fromJson(value2.data()));
      //   });
      // });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GettingMessagesErrorState(e.toString()));
    }
    // UsersModel appUser;
    // thisUser.then((value1) {
    //   appUser = UsersModel.fromJson(value1.data());
    //   userChats = [];
    //   appUser.friends.forEach((element) {
    //     usersIDs.add(element);
    //     FirebaseFirestore.instance
    //         .collection('users')
    //         .doc(element.toString())
    //         .get()
    //         .then((value2) {
    //       userChats.add(UsersModel.fromJson(value2.data()));
    //     }).catchError((e) {
    //       firebaseErrorMessage(error: e.toString());
    //       emit(GettingMessagesErrorState(e.toString()));
    //     });
    //   });
    // }).catchError((e) {
    //   firebaseErrorMessage(error: e.toString());
    //   emit(GettingMessagesErrorState(e.toString()));
    // });
  }

  var theDateOfToday =
      "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";

  UsersModel? selectedUser;

  void gettingSelectedUserInfo(id, context) async {
    emit(GetSelectedUserDataLoadingState());
    await FirebaseFirestore.instance
        .collection('users')
        .doc(id)
        .get()
        .then((value) {
          selectedUser = UsersModel.fromJson(value.data());
          navigateTo(
            context,
            UserProfileScreen(id: id, user: UsersModel.fromJson(value.data())),
          );
          emit(GetSelectedUserDataSuccessState());
        })
        .catchError((error) {
          firebaseErrorMessage(error: error.code);
          emit(GetSelectedUserDataErrorState(error.toString()));
        });
  }

  Future<bool?> firebaseErrorMessage({required String error}) =>
      showMessageOnScreen(
        backgroundColor: Colors.red,
        message: error.toString(),
        textColor: Colors.white,
      );
  List<MessagesModel> messages = [];

  void getMessages({required String receiverId}) {
    try {
      FirebaseFirestore.instance
          .collection('users')
          .doc(receiverId)
          .collection('chats')
          .doc(uId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .listen((value) {
            messages = [];
            value.docs.forEach((element) {
              messages.add(MessagesModel.fromJson(element.data()));
            });
            emit(GettingMessagesSuccessState());
          });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GettingMessagesErrorState(e.toString()));
    }
  }

  void openChattingScreen(
    BuildContext context, {
    required String receiverId,
    required UsersModel model,
  }) {
    emit(OpeningUserChatScreenState());
    getMessages(receiverId: receiverId);
    navigateTo(context, MessagingScreen(id: receiverId, model: model));
  }

  bool emojiShowing = false;

  void toggleEmojiPicker() {
    emojiShowing = !emojiShowing;
    emit(ToggleEmojis());
  }
}
