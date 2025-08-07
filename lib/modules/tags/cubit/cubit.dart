import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/models/tags_model.dart';
import 'package:jobstags/modules/tags/cubit/state.dart';
import 'package:jobstags/modules/tags/tag_related_data.dart';
import '../../../common/components.dart';
import '../../../models/posts_model.dart';
import '../../../models/question_model.dart';

class TagsCubit extends Cubit<TagsStates> {
  TagsCubit() : super(TagsInitialState());

  static TagsCubit get(context) => BlocProvider.of(context);

  Future<bool?> firebaseErrorMessage({required String error}) =>
      showMessageOnScreen(
          backgroundColor: Colors.red, message: error, textColor: Colors.white);

  List<String> dbTags = [];

  void getAllTags() {
    emit(GetAllTagsLoadingState());
    FirebaseFirestore.instance.collection('tags').get().then((tags) {
      tags.docs.forEach((tag) {
        dbTags.add(tag.id);
      });
      emit(GetAllTagsSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetAllTagsErrorState(e: e.toString()));
    });
  }

  void checkTagAvailable({
    required String createdTag,
  }) {
    if (dbTags.contains(createdTag)) {
      emit(CheckTagAvailableErrorState(e: 'This Tag Is Already Used !!'));
    } else {
      emit(CheckTagAvailableSuccessState());
    }
  }

  File? tagImage;
  XFile? tagImageXFile;
  String? tagImagePath;
  bool isUplouding = false;

  Future getTagImageFromCamera({
    required context,
  }) async {
    try {
      File img = await pickTagImage(ImageSource.camera, context: context);
      print(tagImage);
      tagImage = img;
      print(img);
      print(tagImage);
    } catch (e) {
      emit(GetTagImageErrorState(e: e.toString()));
      print(e.toString());
    }
  }

  Future getTagImageFromGallery({
    required context,
  }) async {
    try {
      File img = await pickTagImage(ImageSource.gallery, context: context);
      print(tagImage);
      tagImage = img;
      print(img);
      print(tagImage);
    } catch (e) {
      emit(GetTagImageErrorState(e: e.toString()));
      print(e.toString());
    }
  }

  Future pickTagImage(ImageSource source, {
    required context,
  }) async {
    final ImagePicker _ImagePicker = ImagePicker();
    XFile? Files = await _ImagePicker.pickImage(source: source);
    if (Files != null) {
      print(Files.path);
      tagImageXFile = Files;
      tagImage = File(Files.path);
      print(tagImageXFile);
      print(tagImage);

      Navigator.of(context).pop();
      emit(GetTagImageSuccessState());
      return await Files.readAsBytes();
    } else {
      Navigator.of(context).pop();
      emit(GetTagImageErrorState(e: "No Image Selected"));
      print("No Image Selected");
    }
  }

  void createNewTagWithImage({
    required String tagName,
    required String tagCategory,
    required BuildContext context,
  }) {
    isUplouding = true;
    FirebaseStorage.instance
        .ref()
        .child('tags/${Uri
        .file(tagImage!.path)
        .pathSegments
        .last}')
        .putFile(tagImage!)
        .then((value) {
      value.ref.getDownloadURL().then((value) {
        tagImagePath = value.toString();
        print(value);
        createNewTag(
          tagName: tagName,
          tagCategory: tagCategory,
          image: value,
          context: context,
        );
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        print(e.toString());
      });
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      print(e.toString());
    });
  }

  Future<void> createNewTag({
    required String tagName,
    required String tagCategory,
    required String image,
    required BuildContext context,
  }) async {
    emit(CreateTagLoadingState());
    TagsModel tagsModel = TagsModel(
      tagId: tagName,
      category: tagCategory,
      tagImage: image,
      creatorUID: currentUser!.uId,
      creatorName: currentUser!.name,
      creatorImage: currentUser!.image,
      posts: [],
      questions: [],
      groups: [],
      usedTimes: 0,
    );
    await FirebaseFirestore.instance
        .collection('tags')
        .doc(tagName)
        .set(tagsModel.toMap())
        .then((onValue) {
      if (tagImage != null) {
        tagImage = null;
        tagImagePath = null;
        tagImageXFile = null;
      }
      showMessageOnScreen(
          message: ' Success upload :) ',
          backgroundColor: Colors.green,
          textColor: Colors.white);
      emit(CreateTagSuccessState());
      Navigator.of(context).pop();
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(CreateTagErrorState(e: e.toString()));
    });
  }

  void createTagOptions({
    required String tagName,
    required String tagCategory,
    required BuildContext context,
  }) {
    if (tagImage == null) {
      try {
        createNewTag(
          tagName: tagName,
          tagCategory: tagCategory,
          image: 'no image selected',
          context: context,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(CreateTagErrorState(e: e.toString()));
      }
    } else {
      try {
        createNewTagWithImage(
          tagName: tagName,
          tagCategory: tagCategory,
          context: context,
        );
      } on FirebaseException catch (e) {
        firebaseErrorMessage(error: e.toString());
        emit(CreateTagErrorState(e: e.toString()));
      }
    }
  }

  void openTagRelatedScreen({
    required String id,
    required BuildContext context,
  }) {
    emit(ShowTagRelatedData());
    getTagPosts(id: id, context: context);
  }

  void getTheTag({
    required String id,
    required BuildContext context,
  }) {
    try {
      FirebaseFirestore.instance
          .collection('tags')
          .doc(id)
          .get()
          .then((fetchedTag) {
        navigateTo(
          context,
          TagRelatedData(
            tagsModel: TagsModel.fromJson(fetchedTag.data()),
          ),
        );
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(GetTagErrorState(e: e.toString()));
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetTagErrorState(e: e.toString()));
    }
  }

  List<PostModel> posts = [];

  void getTagPosts({
    required String id,
    required BuildContext context,
  }) {
    try {
      FirebaseFirestore.instance
          .collection('posts')
          .where('tags', arrayContains: id)
          .get()
          .then((tagPosts) {
        posts = [];
        tagPosts.docs.forEach((post) {
          posts.add(PostModel.fromJson(post.data()));
        });
        emit(GetTagPostsSuccessState());
        getTagQuestions(id: id, context: context);
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(GetTagPostsErrorState(e: e.toString()));
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetTagPostsErrorState(e: e.toString()));
    }
  }

  List<QuestionsModel> questions = [];

  void getTagQuestions({
    required String id,
    required BuildContext context,
  }) {
    FirebaseFirestore.instance.collection('groups').get().then((groups) {
      questions = [];
      groups.docs.forEach((group) {
        /*
        FirebaseFirestore.instance.collection('groups').doc(group.id)
        .collection('questions')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((queses){});
         */
        group.reference
            .collection('questions')
            .where('tags', arrayContains: id)
            .orderBy('timestamp', descending: true)
            .get()
            .then((allQuestions) {
          allQuestions.docs.forEach((ques) {
            questions.add(QuestionsModel.fromJson(ques.data()));
          });
        }).catchError((e) {
          firebaseErrorMessage(error: e.toString());
          emit(GetTagQuestionsErrorState(e: e.toString()));
        });
      });
      emit(GetTagQuestionsSuccessState());
      getTheTag(id: id, context: context);
    }).catchError((e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetTagQuestionsErrorState(e: e.toString()));
    });
  }
}
