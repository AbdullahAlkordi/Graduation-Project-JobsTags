import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jobstags/models/answers_model.dart';
import 'package:jobstags/models/group_members.dart';
import 'package:jobstags/models/groups_model.dart';
import 'package:jobstags/models/question_model.dart';
import 'package:jobstags/modules/groups/cubit/states.dart';
import 'package:jobstags/modules/groups/send_answers_screen.dart';
import '../../../common/components.dart';
import '../../../common/constants.dart';
import '../../../models/tags_model.dart';
import '../../../models/user_model.dart';
import '../../chats/cubit/cubit.dart';
import '../../user_profile/show_selected_user_screen.dart';
import '../group_add_new_members.dart';
import '../group_info.dart';
import '../group_messaging_screan.dart';
import '../question_answers_screen.dart';
import '../send_quistion_screen.dart';

class GroupsCubit extends Cubit<GroupsStates> {
  GroupsCubit() : super(GroupsInitialState());

  static GroupsCubit get(context) => BlocProvider.of(context);

  final thisUser =
      FirebaseFirestore.instance.collection('users').doc(uId).get();

  Future<bool?> firebaseErrorMessage({required String error}) =>
      showMessageOnScreen(
          backgroundColor: Colors.red,
          message: error.toString(),
          textColor: Colors.white);
  List<UsersModel> users = [];

  void getAllUsers() {
    try {
      users = [];
      usersRef.orderBy('name', descending: true).snapshots().listen((event) {
        event.docs.forEach((element) {
          if (element.data()['uId'] != uId) {
            users.add(UsersModel.fromJson(element.data()));
          }
        });
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      print(e.toString());
      emit(GetAllUsersDataErrorState(e.toString()));
    }
  }

  List<GroupsModel> groups = [];
  List<GroupsModel> userGroups = [];

  void getAllGroups() {
    try {
      groupRef
          .orderBy('timestamp', descending: true)
          .where('searchable', isEqualTo: true)
          .snapshots()
          .listen((event) {
        groups = [];
        event.docs.forEach((element) {
          groups.add(GroupsModel.fromJson(element.data()));
        });
        emit(GetAllGroupsDataSuccessState());
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.code);
      print(e.toString());
      emit(GetAllGroupsDataErrorState(e.toString()));
    }
  }

  void getUserGroups() {
    try {
      FirebaseFirestore.instance
          .collection('groups')
          .where('members', arrayContains: '0fl7Cwh1ckcX3eW439ErZ84a3Ym1')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .listen((value) {
        userGroups = [];
        value.docs.forEach((element) {
          userGroups.add(GroupsModel.fromJson(element.data()));
        });
        getAllGroups();
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      print(e.toString());
      emit(GetAllGroupsDataErrorState(e.toString()));
    }
  }

  List<MembersModel> groupMembers = [];
  bool admin = false;

  void getGroupMembers({
    required String groupId,
  }) {
    try {
      groupRef.doc(groupId).collection('members').snapshots().listen((value) {
        groupMembers = [];
        value.docs.forEach((element) {
          groupMembers.add(MembersModel.fromJson(element.data()));
          if (element.data()['userID'] == uId && element.data()['isAdmin']) {
            admin = true;
          }
        });
        getGroupMediaQuestions(groupId: groupId);
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      print(e.toString());
      emit(GetAllMembersErrorState(e.toString()));
    }
  }

  void openGroup({
    required context,
    required GroupsModel model,
  }) {
    emit(OpeningGroupChattingScreen());
    getGroupQuestions(groupId: model.groupID);
    navigateTo(
        context,
        GroupMessagingScreen(
          model: model,
        ));
  }

  void openGroupInfo({
    required context,
    required GroupsModel model,
  }) {
    emit(OpeningGroupInfoScreen());
    getGroupMembers(groupId: model.groupID);
    navigateTo(
        context,
        GroupInfoScreen(
          groupModel: model,
          memberIsAdmin: admin,
        ));
  }

  var theDateOfToday =
      "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";
  List<UsersModel> list = [];
  List<MembersModel> membersModel = [];
  List<String> members = [];

  void addMembersToTheList() {
    members.add(uId!);
    list.forEach((element) {
      members.add(element.uId);
      membersModel.add(MembersModel(
        userID: element.uId,
        userName: element.name,
        userImage: element.image,
        userBio: element.bio,
        isAdmin: false,
        isDeleted: false,
        isOwner: false,
        joinedAt: Timestamp.now(),
      ));
    });
  }

  List<UsersModel> groupOldMembers = [];

  void getGroupOldMembers({
    required String groupID,
  }) async {
    groupOldMembers = [];
    emit(GettingMembersLoadingState());
    await FirebaseFirestore.instance
        .collection('users')
        .where('groupList', arrayContains: groupID)
        .get()
        .then((oldMemberModel) {
      oldMemberModel.docs.forEach((member) {
        groupOldMembers.add(UsersModel.fromJson(member.data()));
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(GettingMembersErrorState(e.toString()));
    });
  }

  void moveIntoAddMembersScreen(
      {required String groupID, required BuildContext context}) {
    getGroupOldMembers(groupID: groupID);
    emit(MoveIntoAddMembersScreen());
    navigateTo(
        context,
        GroupAddNewMembers(
          groupID: groupID,
        ));
  }

  void selectGroupNewMembers({
    required UsersModel newMember,
    required BuildContext context,
  }) {
    if (groupOldMembers.contains(newMember)) {
      showDialog(
          context: context,
          builder: (context) => const AlertDialog(
                content: Text('This User is Already in The Group !!'),
              ));
    } else {
      if (list.contains(newMember)) {
        list.remove(newMember);
        members.remove(newMember.uId);
        print('remove');
        emit(DisSelectUserSuccessState());
      } else {
        list.add(newMember);
        members.add(newMember.uId);
        print('add');
        emit(SelectUserSuccessState());
      }
    }
  }

  void addNewMembersToModel({
    required String groupID,
    required BuildContext context,
  }) {
    list.forEach((element) {
      members.add(element.uId);
      membersModel.add(MembersModel(
        userID: element.uId,
        userName: element.name,
        userImage: element.image,
        userBio: element.bio,
        isAdmin: false,
        isDeleted: false,
        isOwner: false,
        joinedAt: Timestamp.now(),
      ));
    });
  }

  void uploadMembersListToDB({
    required String groupID,
    required context,
  }) async {
    emit(AddingUsersToGroupLoadingState());
    addNewMembersToModel(groupID: groupID, context: context);
    membersModel.forEach((element) async {
      DocumentReference updatedGroup =
          FirebaseFirestore.instance.collection('groups').doc(groupID);
      DocumentSnapshot groupSnapshot = await updatedGroup.get();
      List<dynamic> members = groupSnapshot.get('members');
      DocumentReference applicationUser =
          FirebaseFirestore.instance.collection('users').doc(element.userID);
      DocumentSnapshot applicationUserSnapshot = await applicationUser.get();
      List<dynamic> appUserGroupsList =
          applicationUserSnapshot.get('groupList');
      members.add(element.userID);
      appUserGroupsList.add(groupID);
      await updatedGroup.update({
        'members': members,
      }).then((onValue1) async {
        await applicationUser.update({
          'groupList': appUserGroupsList,
        }).then((onValue2) async {
          await groupRef
              .doc(groupID)
              .collection('members')
              .doc(element.userID)
              .set(element.toMap())
              .then((onValue3) {
            emit(AddingUsersToGroupSuccessState());
          }).catchError((e) {
            firebaseErrorMessage(error: e.toString());
            emit(AddingUsersToGroupErrorState(e.toString()));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(AddingUsersToGroupErrorState(e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(AddingUsersToGroupErrorState(e.toString()));
      });
    });
    membersModel.clear();
    list.clear();
    members.clear();
  }

  void toggleAdding({
    required UsersModel model,
  }) {
    if (list.contains(model)) {
      list.remove(model);
      print('remove');
      print(model.toMap());
      emit(DisSelectUserSuccessState());
    } else {
      list.add(model);
      print('add');
      print(model.toMap());
      emit(SelectUserSuccessState());
    }
  }

  File? imageFile;
  XFile? imageXFile;
  String? imagePath;
  bool isUplouding = false;

  Future getGroupImageFromCamera() async {
    try {
      File img = await pickGroupImage(ImageSource.camera);
      imageFile = img;
      emit(GetGroupImageSuccessState());
    } catch (e) {
      emit(GetGroupImageErrorState(e.toString()));
      print(e.toString());
    }
  }

  Future getGroupImageFromGallery() async {
    try {
      File img = await pickGroupImage(ImageSource.gallery);
      imageFile = img;
      emit(GetGroupImageSuccessState());
    } catch (e) {
      emit(GetGroupImageErrorState(e.toString()));
      print(e.toString());
    }
  }

  Future pickGroupImage(ImageSource source) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      imageXFile = Files;
      imageFile = File(Files.path);
      emit(GetGroupImageSuccessState());
      return await Files.readAsBytes();
    } else
      print("No Image Selected");
  }

// default group image =   'https://i.pinimg.com/736x/45/f3/74/45f374289fe30c963678a825e5777bd5.jpg'
  void uploadGroupImage(GroupsModel model, context) {
    FirebaseStorage.instance
        .ref()
        .child('groups/${Uri.file(imageFile!.path).pathSegments.last}')
        .putFile(imageFile!)
        .then((value) {
      value.ref.getDownloadURL().then((value) {
        showMessageOnScreen(
            message: ' Success upload :) ',
            backgroundColor: Colors.green,
            textColor: Colors.white);
        imagePath = value.toString();
        print(value);
        updateGroup(model, groupImage: value, context: context);
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(CreatingGroupErrorState(e.toString()));
        print(e.toString());
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(CreatingGroupErrorState(e.toString()));
      print(e.toString());
    });
  }

  void updateGroup(GroupsModel model,
      {required String groupImage, required context}) async {
    model.image = groupImage;
    MembersModel owner = MembersModel(
      userID: currentUser!.uId,
      userName: currentUser!.name,
      userImage: currentUser!.image,
      userBio: currentUser!.bio,
      isAdmin: true,
      isDeleted: false,
      isOwner: true,
      joinedAt: Timestamp.now(),
    );
    addMembersToTheList();
    model.members = members;
    await groupRef.doc(model.groupID).set(model.toMap()).whenComplete(() async {
      await groupRef
          .doc(model.groupID)
          .collection('members')
          .doc(owner.userID)
          .set(owner.toMap())
          .then((value) {
        usersRef
            .doc(owner.userID)
            .collection('groups')
            .doc(model.groupID)
            .set(model.toMap())
            .then((value) {
          currentUser!.groupList.add(model.groupID);
          usersRef.doc(owner.userID).set(currentUser!.toMap()).then((value) {
            usersRef
                .doc(owner.userID)
                .collection('groups')
                .doc(model.groupID)
                .set(model.toMap())
                .then((value) {
              emit(CreatingGroupSuccessState());
              showGreenMessageOnScreen();
            }).catchError((e) {
              firebaseErrorMessage(error: e.toString());
              print(e.toString());
              emit(AddingUsersToGroupErrorState(e.toString()));
            });
          }).catchError((e) {
            print(e.toString());
            firebaseErrorMessage(error: e.toString());
            emit(CreatingGroupErrorState(e.toString()));
          });
        }).catchError((e) {
          print(e.toString());
          firebaseErrorMessage(error: e.toString());
          emit(CreatingGroupErrorState(e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        print(e.toString());
        emit(CreatingGroupErrorState(e.toString()));
      });
    }).then((value) {
      uploadMembersListToDB(
        groupID: model.groupID,
        context: context,
      );
      isUplouding = false;
      imageFile = null;
      emit(CreatingGroupSuccessState());
      showGreenMessageOnScreen();
    }).catchError((e) {
      print(e.toString());
      firebaseErrorMessage(error: e.toString());
      emit(CreatingGroupErrorState(e.toString()));
    });
    getAllGroups();
    getUserGroups();
  }

  Future<bool?> showGreenMessageOnScreen() {
    return showMessageOnScreen(
      message: ' Successfully :) ',
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }

  final groupsRef = FirebaseFirestore.instance.collection('groups');

  void updateGroupIndexes({
    required String name,
    required String discribtion,
    required String groupImage,
    required String auotherUid,
    required bool visible,
    required bool searchable,
    required context,
  }) {
    emit(CreatingGroupLoadingState());
    isUplouding = true;
    GroupsModel models = GroupsModel(
      name: name,
      discribtion: discribtion,
      groupID: groupsRef.doc().id,
      image: groupImage,
      auotherUID: auotherUid,
      timestamp: Timestamp.now(),
      visible: visible,
      searchable: searchable,
      members: members,
      tags: [],
    );
    if (imageFile != null) {
      try {
        uploadGroupImage(models, context);
      } catch (e) {
        firebaseErrorMessage(error: e.toString());
        print(e.toString());
      }
    } else {
      try {
        updateGroup(groupImage: groupImage, models, context: context);
      } catch (e) {
        firebaseErrorMessage(error: e.toString());
      }
    }
  }

  bool isTyping = false;
  List<QuestionsModel> questions = [];
  List<QuestionsModel> mediaQuestions = [];
  ScrollController? groupChattingScrollController;

  void getGroupQuestions({
    required String groupId,
  }) {
    try {
      groupRef
          .doc(groupId)
          .collection('questions')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .listen((event) {
        questions = [];
        event.docs.forEach((element) {
          questions.add(QuestionsModel.fromJson(element.data()));
        });
        groupChattingScrollController = ScrollController();
        emit(GettingQuestionsSuccessState());
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.code);
      firebaseErrorMessage(error: e.toString());
      emit(GettingQuestionsErrorState(e.code));
    }
  }

  void getGroupMediaQuestions({
    required String groupId,
  }) {
    try {
      groupRef
          .doc(groupId)
          .collection('questions')
          .where('image', isNotEqualTo: 'no image selected')
          .orderBy('timestamp')
          .snapshots()
          .listen((event) {
        mediaQuestions = [];
        event.docs.forEach((element) {
          mediaQuestions.add(QuestionsModel.fromJson(element.data()));
        });
        emit(GettingQuestionsSuccessState());
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.code);
      firebaseErrorMessage(error: e.toString());
      emit(GettingQuestionsErrorState(e.code));
    }
  }

  List<AnswersModel> questionAnswers = [];

  void openQuestionAnswersScreen({
    required QuestionsModel question,
    required context,
  }) {
    emit(OpeningGroupQuestionScreen());
    getQuestionAnswers(question: question, context: context);
    navigateTo(
        context,
        ShowQuestionAnswers(
          question: question,
          answers: questionAnswers,
        ));
  }

  void getQuestionAnswers({
    required QuestionsModel question,
    required context,
  }) {
    // emit(GettingAnswerLoadingState());
    try {
      groupRef
          .doc(question.groupID)
          .collection('answers')
          .where('quesID', isEqualTo: question.quesID)
          .orderBy(
            'agreeLength',
            descending: true,
          )
          .snapshots()
          .listen((value) {
        questionAnswers = [];
        value.docs.forEach((element) {
          questionAnswers.add(AnswersModel.fromJson(element.data()));
        });
        emit(GettingAnswerSuccessState());
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GettingAnswerErrorState(e.toString()));
    }
  }

  void sendTheAnswer({
    required String groupId,
    required String questionId,
    required String content,
    required String image,
    required context,
  }) async {
    emit(SendingAnswerLoadingState());
    QuestionsModel answeredQuestion;
    final answerRef = FirebaseFirestore.instance
        .collection('groups')
        .doc(groupId)
        .collection('answers');
    await thisUser.then((value) {
      UsersModel appUser;
      appUser = UsersModel.fromJson(value.data());
      AnswersModel answer = AnswersModel(
        answerID: answerRef.doc().id,
        quesID: questionId,
        content: content,
        time: TimeOfDay.now().format(context).toString(),
        date: theDateOfToday,
        image: answerImagePath ?? image,
        senderImage: appUser.image,
        senderName: appUser.name,
        sender: appUser.uId,
        groupID: groupId,
        timestamp: Timestamp.now(),
        agree: [],
        agreeLength: 0,
      );
      questionAnswers.add(answer);
      FirebaseFirestore.instance
          .collection('groups')
          .doc(groupId)
          .collection('questions')
          .doc(questionId)
          .get()
          .then((value) async {
        answeredQuestion = QuestionsModel.fromJson(value.data());
        answeredQuestion.answers.add(answer.answerID);
        await FirebaseFirestore.instance
            .collection('groups')
            .doc(groupId)
            .collection('answers')
            .doc(answer.answerID)
            .set(answer.toMap())
            .then((value) async {
          await FirebaseFirestore.instance
              .collection('groups')
              .doc(groupId)
              .collection('questions')
              .doc(questionId)
              .set(answeredQuestion.toMap())
              .then((value) async {
            if (answerImage != null) {
              Navigator.of(context).pop();
              answerImage = null;
              answerImagePath = null;
              isUplouding = false;
            }
            getQuestionAnswers(question: answeredQuestion, context: context);
            emit(SendingAnswerSuccessState());
          }).catchError((e) {
            firebaseErrorMessage(error: e.toString());
            emit(SendingAnswerErrorState(e.toString()));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(SendingAnswerErrorState(e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingAnswerErrorState(e.toString()));
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(SendingAnswerErrorState(e.toString()));
    });
  }

  Future<void> sendTheQuestion({
    required String groupID,
    required context,
    required String message,
    required String title,
    required String image,
  }) async {
    emit(SendingQuestionLoadingState());
    final questionsRef = groupRef.doc(groupID).collection('questions');
    UsersModel appUser;
    await thisUser.then((value) async {
      appUser = UsersModel.fromJson(value.data());
      QuestionsModel question = QuestionsModel(
        quesID: questionsRef.doc().id,
        content: message,
        title: title,
        time: TimeOfDay.now().format(context).toString(),
        date: theDateOfToday,
        image: image,
        sender: appUser.uId,
        groupID: groupID,
        timestamp: Timestamp.now(),
        answers: [],
        senderImage: appUser.image,
        senderName: appUser.name,
        tags: tagsIds,
      );
      if (question.tags.isNotEmpty) {
        question.tags.forEach((tag) async {
          DocumentReference _tag =
              FirebaseFirestore.instance.collection('tags').doc(tag);
          DocumentSnapshot tagSnapshot = await _tag.get();
          List<dynamic> tagQusetion = tagSnapshot.get('questions');
          final usedTimes = tagSnapshot.get('usedTimes');
          tagQusetion.add(question.quesID);
          await _tag.update({
            'questions': tagQusetion,
            'usedTimes': usedTimes + 1,
          });
        });
      }
      await usersRef
          .doc(appUser.uId)
          .collection('groups')
          .doc(groupID)
          .collection('questions')
          .doc(question.quesID)
          .set(question.toMap())
          .then((value) async {
        await groupRef
            .doc(groupID)
            .collection('questions')
            .doc(question.quesID)
            .set(question.toMap())
            .then((value) async {
          if (questionImage != null) {
            Navigator.of(context).pop();
            questionImage = null;
            isUplouding = false;
            questionImagePath = null;
          }

          emit(SendingMediaQuestionSuccessState());
        }).catchError((e) {
          emit(SendingMediaQuestionErrorState(e.code));
          firebaseErrorMessage(error: e.toString());
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingMediaQuestionErrorState(e.code));
      });
    }).catchError((e) {});
  }

  File? questionImage;
  XFile? questionImageXFile;
  String? questionImagePath;

  Future getQuestionImageFromCamera({
    required String id,
    required context,
  }) async {
    try {
      File img = await pickQuestionImage(
        ImageSource.camera,
        id: id,
        context: context,
      );
      questionImage = img;
      emit(GetGroupImageSuccessState());
    } catch (e) {
      emit(GetGroupImageErrorState(e.toString()));
      print(e.toString());
    }
  }

  Future getQuestionImageFromGallery({
    required String id,
    required context,
  }) async {
    try {
      File img = await pickQuestionImage(
        ImageSource.gallery,
        id: id,
        context: context,
      );
      questionImage = img;
      emit(GetGroupImageSuccessState());
    } catch (e) {
      emit(GetGroupImageErrorState(e.toString()));
      print(e.toString());
    }
  }

  Future pickQuestionImage(
    ImageSource source, {
    required String id,
    required context,
  }) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      questionImageXFile = Files;
      questionImage = File(Files.path);
      emit(GetGroupImageSuccessState());
      navigateTo(
          context,
          SendQuestionScreen(
            groupId: id,
          ));
      return await Files.readAsBytes();
    } else
      print("No Image Selected");
  }

  void uploadQuestionImageMessage({
    required String groupID,
    required String title,
    required context,
    required String message,
  }) {
    // emit(SendingMediaMessageLoadingState());
    isUplouding = true;
    FirebaseStorage.instance
        .ref()
        .child('questions/${Uri.file(questionImage!.path).pathSegments.last}')
        .putFile(questionImage!)
        .then((value) {
      value.ref.getDownloadURL().then((value) {
        showMessageOnScreen(
            message: ' Success upload :) ',
            backgroundColor: Colors.green,
            textColor: Colors.white);
        questionImagePath = value.toString();
        print(value);
        sendTheQuestion(
          groupID: groupID,
          context: context,
          message: message,
          title: title,
          image: value,
        );
      }).catchError((error) {
        firebaseErrorMessage(error: error.code);
        print(error.toString());
        emit(SendingMediaQuestionErrorState(error.toString()));
      });
    }).catchError((error) {
      showMessageOnScreen(
        message: error.toString(),
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      print(error.toString());
      emit(SendingMediaQuestionErrorState(error.toString()));
    });
  }

  void sendQuestion({
    required String groupID,
    required String title,
    required context,
    required String message,
    required String image,
  }) {
    if (questionImage == null) {
      try {
        sendTheQuestion(
          groupID: groupID,
          context: context,
          message: message,
          title: title,
          image: image,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingMediaQuestionErrorState(e.toString()));
      }
    } else {
      try {
        uploadQuestionImageMessage(
          groupID: groupID,
          title: title,
          context: context,
          message: message,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingMediaQuestionErrorState(e.toString()));
      }
    }
  }

  void uploadGroupEditedImage(GroupsModel model, context) {
    final storage = FirebaseStorage.instance
        .ref()
        .child('groups/${Uri.file(imageFile!.path).pathSegments.last}')
        .putFile(imageFile!)
        .then((value) {
      value.ref.getDownloadURL().then((value) {
        showMessageOnScreen(
            message: ' Success upload :) ',
            backgroundColor: Colors.green,
            textColor: Colors.white);
        imagePath = value;
        print(value);
        editGroupSettings(groupID: model.groupID, model: model, image: value);
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(CreatingGroupErrorState(e.toString()));
        print(e.toString());
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(CreatingGroupErrorState(e.toString()));
      print(e.toString());
    });
  }

  void editGroupSettings({
    required String groupID,
    required String image,
    required GroupsModel model,
  }) {
    model.image = image;
    groupRef.doc(groupID).set(model.toMap()).then((value) {
      imageFile = null;
      updatingSettings = false;
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(CreatingGroupErrorState(e.toString()));
      print(e.toString());
    });
  }

  bool updatingSettings = false;

  void updateGroupOptions({
    required String groupID,
    required String name,
    required String discribtion,
    required String image,
    required String auotherUID,
    required Timestamp timestamp,
    required bool visible,
    required bool searchable,
    required context,
    required List oldMembers,
    required List tags,
  }) {
    updatingSettings = true;
    GroupsModel updateModel = GroupsModel(
      groupID: groupID,
      name: name,
      discribtion: discribtion,
      image: image,
      auotherUID: auotherUID,
      timestamp: timestamp,
      visible: visible,
      searchable: searchable,
      members: oldMembers,
      tags: tags,
    );
    if (imageFile != null) {
      try {
        uploadGroupEditedImage(updateModel, context);
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(CreatingGroupErrorState(e.toString()));
        print(e.toString());
      }
    } else {
      try {
        editGroupSettings(
          model: updateModel,
          image: updateModel.image,
          groupID: updateModel.groupID,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(CreatingGroupErrorState(e.toString()));
        print(e.toString());
      }
    }
  }

  void chengeButton() {
    emit(ChengeButtonKnow());
  }

  bool isJoining = false;

  void joinToGroup({
    required String groupID,
    required String memberId,
    required String memberName,
    required String memberImage,
    required String memberBio,
  }) async {
    isJoining = true;
    MembersModel member = MembersModel(
      userID: memberId,
      userName: memberName,
      userImage: memberImage,
      userBio: memberBio,
      isAdmin: false,
      isDeleted: false,
      isOwner: false,
      joinedAt: Timestamp.now(),
    );
    emit(AddingUsersToGroupLoadingState());
    DocumentReference updatedGroup =
        FirebaseFirestore.instance.collection('groups').doc(groupID);
    DocumentSnapshot groupSnapshot = await updatedGroup.get();
    List<dynamic> members = groupSnapshot.get('members');
    DocumentReference applicationUser =
        FirebaseFirestore.instance.collection('users').doc(memberId);
    DocumentSnapshot applicationUserSnapshot = await applicationUser.get();
    List<dynamic> appUserGroupsList = applicationUserSnapshot.get('groupList');
    members.add(memberId);
    appUserGroupsList.add(groupID);
    await updatedGroup.update({
      'members': members,
    }).then((onValue1) async {
      await applicationUser.update({
        'groupList': appUserGroupsList,
      }).then((onValue2) async {
        await groupRef
            .doc(groupID)
            .collection('members')
            .doc(member.userID)
            .set(member.toMap())
            .then((onValue3) {
          isJoining = false;
          showGreenMessageOnScreen();
          emit(AddingUsersToGroupSuccessState());
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(AddingUsersToGroupErrorState(e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(AddingUsersToGroupErrorState(e.toString()));
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(AddingUsersToGroupErrorState(e.toString()));
    });
  }

  bool isLeaving = false;
  final groupRef = FirebaseFirestore.instance.collection('groups');
  final usersRef = FirebaseFirestore.instance.collection('users');

  void leaveGroup({
    required String groupID,
    required String memberId,
  }) async {
    isLeaving = true;
    emit(AddingUsersToGroupLoadingState());
    DocumentReference updatedGroup =
        FirebaseFirestore.instance.collection('groups').doc(groupID);
    DocumentSnapshot groupSnapshot = await updatedGroup.get();
    List<dynamic> members = groupSnapshot.get('members');
    DocumentReference applicationUser =
        FirebaseFirestore.instance.collection('users').doc(memberId);
    DocumentSnapshot applicationUserSnapshot = await applicationUser.get();
    List<dynamic> appUserGroupsList = applicationUserSnapshot.get('groupList');
    members.remove(memberId);
    appUserGroupsList.remove(groupID);
    await updatedGroup.update({
      'members': members,
    }).then((onValue1) async {
      await applicationUser.update({
        'groupList': appUserGroupsList,
      }).then((onValue2) async {
        await groupRef
            .doc(groupID)
            .collection('members')
            .doc(memberId)
            .delete()
            .then((onValue3) async {
          await usersRef
              .doc(memberId)
              .collection('groups')
              .doc(groupID)
              .delete()
              .then((value) {
            showGreenMessageOnScreen();
            isLeaving = false;
            emit(AddingUsersToGroupSuccessState());
          }).catchError((e) {
            print(e.toString());
            firebaseErrorMessage(error: e.toString());
            emit(AddingUsersToGroupErrorState(e.toString()));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(AddingUsersToGroupErrorState(e.toString()));
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(AddingUsersToGroupErrorState(e.toString()));
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(AddingUsersToGroupErrorState(e.toString()));
    });
  }

  UsersModel? selectedUser;

  void showSelectedUserProfile(id, context) async {
    emit(GetSelectedUserDataLoadingState());
    await usersRef.doc(id).get().then((value) {
      selectedUser = UsersModel.fromJson(value.data());
      showMessageOnScreen(
          backgroundColor: Colors.green,
          message: 'get user success',
          textColor: Colors.white);
      navigateTo(
          context,
          UserProfileScreen(
            id: id,
            user: UsersModel.fromJson(value.data()),
          ));
      emit(GetSelectedUserDataSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetSelectedUserDataErrorState(e.toString()));
    });
  }

  void tryToAddFollow(beFollower, otherUser) async {
    emit(AddFollowLoadingState());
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
              emit(AddFollowSuccessState());
            }).catchError((e) {
              print(e.toString());
              firebaseErrorMessage(error: e.toString());
              emit(AddFollowErrorState(e.toString()));
            });
            showGreenMessageOnScreen();
            emit(AddFollowSuccessState());
          }).catchError((e) {
            firebaseErrorMessage(error: e.code);
            emit(AddFollowErrorState(e.toString()));
          });
          ;
        }).catchError((e) {
          firebaseErrorMessage(error: e.code);
          emit(AddFollowErrorState(e.toString()));
        });
        ;
      }).catchError((e) {
        firebaseErrorMessage(error: e.code);
        emit(AddFollowErrorState(e.toString()));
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
                    emit(AddFollowSuccessState());
                  }).catchError((e) {
                    print(e.toString());
                    firebaseErrorMessage(error: e.toString());
                    emit(AddFollowErrorState(e.toString()));

                    showGreenMessageOnScreen();
                    emit(AddFollowSuccessState());
                  }).catchError((e) {
                    firebaseErrorMessage(error: e.code);
                    emit(AddFollowErrorState(e.toString()));
                  });
                }).catchError((e) {
                  firebaseErrorMessage(error: e.code);
                  emit(AddFollowErrorState(e.toString()));
                });
              }).catchError((e) {
                firebaseErrorMessage(error: e.code);
                emit(AddFollowErrorState(e.toString()));
              });
            }).catchError((e) {
              firebaseErrorMessage(error: e.code);
              emit(AddFollowErrorState(e.toString()));
            });
          }).catchError((e) {
            firebaseErrorMessage(error: e.code);
            emit(AddFollowErrorState(e.toString()));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.code);
          emit(AddFollowErrorState(e.toString()));
        });
      });
    }
  }

  File? answerImage;
  XFile? answerImageXFile;
  String? answerImagePath;

  Future getAnswersImageFromCamera({
    required String groupId,
    required String questionId,
    required context,
  }) async {
    try {
      File img = await pickAnswersImage(
        ImageSource.camera,
        context: context,
        groupId: groupId,
        questionId: questionId,
      );
      print(answerImage);
      answerImage = img;
      print(img);
      print(answerImage);
    } catch (e) {
      emit(GettingAnswerImageErrorState(e.toString()));
      print(e.toString());
    }
  }

  Future getAnswersImageFromGallery({
    required String groupId,
    required String questionId,
    required context,
  }) async {
    try {
      File img = await pickAnswersImage(
        ImageSource.gallery,
        groupId: groupId,
        context: context,
        questionId: questionId,
      );
      print(answerImage);
      answerImage = img;
      print(img);
      print(answerImage);
    } catch (e) {
      emit(GettingAnswerImageErrorState(e.toString()));
      print(e.toString());
    }
  }

  Future pickAnswersImage(
    ImageSource source, {
    required String groupId,
    required String questionId,
    required context,
  }) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      answerImageXFile = Files;
      answerImage = File(Files.path);
      print(answerImageXFile);
      print(answerImage);
      navigateTo(
          context,
          SendAnswersScreen(
            groupId: groupId,
            questionId: questionId,
          ));
      emit(GettingAnswerImageSuccessState());
      return await Files.readAsBytes();
    } else
      print("No Image Selected");
  }

  void uploadAnswerImageMessage({
    required String groupID,
    required String questionID,
    required context,
    required String message,
  }) {
    emit(SendingMediaMessageLoadingState());
    isUplouding = true;
    FirebaseStorage.instance
        .ref()
        .child('answers/${Uri.file(answerImage!.path).pathSegments.last}')
        .putFile(answerImage!)
        .then((value) {
      value.ref.getDownloadURL().then((value) {
        emit(SendingMediaQuestionSuccessState());
        showMessageOnScreen(
            message: ' Success upload :) ',
            backgroundColor: Colors.green,
            textColor: Colors.white);
        answerImagePath = value.toString();
        print(value);
        sendTheAnswer(
          groupId: groupID,
          questionId: questionID,
          content: message,
          image: value,
          context: context,
        );
      }).catchError((error) {
        firebaseErrorMessage(error: error.toString());
        print(error.toString());
        emit(SendingMediaQuestionErrorState(error.toString()));
      });
    }).catchError((error) {
      firebaseErrorMessage(error: error.toString());
      print(error.toString());
      emit(SendingMediaQuestionErrorState(error.toString()));
    });
  }

  Future<void> sendAnswer({
    required String groupID,
    required String questionID,
    required String image,
    required context,
    required String message,
  }) async {
    if (answerImage == null) {
      try {
        sendTheAnswer(
          groupId: groupID,
          questionId: questionID,
          content: message,
          image: image,
          context: context,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingAnswerErrorState(e.toString()));
      }
    } else {
      try {
        uploadAnswerImageMessage(
          groupID: groupID,
          questionID: questionID,
          context: context,
          message: message,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(SendingAnswerErrorState(e.toString()));
      }
    }
  }

  Future<void> addLikeToAnswer({
    required String groupID,
    required String answerID,
    required String quesID,
  }) async {
    emit(AddLikeLoadingState());
    DocumentReference answerRef = FirebaseFirestore.instance
        .collection('groups')
        .doc(groupID)
        .collection('answers')
        .doc(answerID);
    DocumentSnapshot snapshot = await answerRef.get();
    List<dynamic> agreeList = snapshot.get('agree');
    var agreeLength = snapshot.get('agreeLength');
    if (agreeList.contains(uId)) {
      agreeList.remove(uId);
      agreeLength = agreeLength - 1;
      answerRef.update({
        'agree': agreeList,
        'agreeLength': agreeLength,
      }).then((onValue) {
        emit(GettingAnswerLoadingState());
        emit(AddLikeSuccessState());
      }).catchError((e) {
        emit(AddLikeErrorState(e.toString()));
      });
    } else {
      agreeList.add(uId);
      agreeLength = agreeLength + 1;
      answerRef.update({
        'agree': agreeList,
        'agreeLength': agreeLength,
      }).then((onValue) {
        emit(AddLikeSuccessState());
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(AddLikeErrorState(e.toString()));
      });
    }
  }

  void startChattingWithSelectedUser({
    required String userId,
    required BuildContext context,
  }) async {
    emit(GetSelectedUserDataLoadingState());
    await usersRef.doc(userId).get().then((value) {
      selectedUser = UsersModel.fromJson(value.data());
      showMessageOnScreen(
          backgroundColor: Colors.green,
          message: 'get user success',
          textColor: Colors.white);
      MessagingCubit.get(context).openChattingScreen(
        context,
        receiverId: userId,
        model: UsersModel.fromJson(value.data()),
      );
      emit(GetSelectedUserDataSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetSelectedUserDataErrorState(e.toString()));
    });
  }

  List<TagsModel> questionSelectedTags = [];
  List<String> tagsIds = [];

  void selectTagsToAdd(TagsModel tag, String id) {
    if (!tagsIds.contains(id)) {
      tagsIds.add(id);
      questionSelectedTags.add(tag);
      emit(AddTagSuccessState());
    }
  }

  void selectTagsToRemove(TagsModel tag) {
    questionSelectedTags.remove(tag);
    tagsIds.remove(tag.tagId);
    emit(RemoveTagSuccessState());
  }

  void setAsAdmin({
    required MembersModel member,
    required String groupID,
  }) {
    member.isAdmin = true;
    emit(SetUserAsAdminLoadingState());
    FirebaseFirestore.instance
        .collection('groups')
        .doc(groupID)
        .collection('members')
        .doc(member.userID)
        .set(member.toMap())
        .then((onValue) {
      emit(SetUserAsAdminSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(SetUserAsAdminErrorState(e.toString()));
    });
  }

  void setAsNotAdmin({
    required MembersModel member,
    required String groupID,
  }) {
    member.isAdmin = false;
    emit(SetUserAsAdminLoadingState());
    FirebaseFirestore.instance
        .collection('groups')
        .doc(groupID)
        .collection('members')
        .doc(member.userID)
        .set(member.toMap())
        .then((onValue) {
      emit(SetUserAsAdminSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(SetUserAsAdminErrorState(e.toString()));
    });
  }
}
