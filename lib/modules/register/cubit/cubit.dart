import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/layout/home_layout/home_layout.dart';
import 'package:jobstags/models/user_model.dart';
import 'package:jobstags/modules/register/cubit/states.dart';
import 'package:jobstags/modules/register/register_screan.dart';
import 'package:jobstags/common/colors.dart';
import 'package:jobstags/shared/network/remote/cach_helper.dart';

class AppRegisterCubit extends Cubit<AppRegisterStates> {
  AppRegisterCubit() : super(AppRegisterInatialState());

  static AppRegisterCubit get(context) => BlocProvider.of(context);

  IconData suffix = Icons.visibility_outlined;
  IconData suffixConfirm = Icons.visibility_outlined;
  bool ishidenRegisterPassField = true;
  bool ishidenRegisterCofirmPassField = true;

  void changePassswordVisibility(bool clicked) {
    clicked = !clicked;
    if (clicked) {
      suffix = Icons.visibility_outlined;
      ishidenRegisterPassField = true;
      emit(AppRegisterPassVisibleState());
    } else {
      suffix = Icons.visibility_off_outlined;
      ishidenRegisterPassField = false;
      emit(AppRegisterPassNotVisibleState());
    }
  }

  void changeConfirmPassswordVisibility(bool clicked) {
    clicked = !clicked;
    if (clicked) {
      suffixConfirm = Icons.visibility_outlined;
      ishidenRegisterCofirmPassField = true;
      emit(AppRegisterPassVisibleState());
    } else {
      suffixConfirm = Icons.visibility_off_outlined;
      ishidenRegisterCofirmPassField = false;
      emit(AppRegisterPassNotVisibleState());
    }
  }

  void userRegister(
    context, {
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    emit(AppRegisterLoadingState());
    try {
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email.toLowerCase().trim(),
        password: password.trim(),
      )
          .then((value) {
        CachHelper.saveData(key: 'userEmail', value: email);
        CachHelper.saveData(key: 'userPassword', value: password);
        print(value.user?.uid);
        userCreate(
          context,
          name: name,
          password: password,
          email: email,
          uId: value.user!.uid,
          phone: phone,
        );
        CachHelper.saveData(key: 'uId', value: value.user!.uid);
        uId = CachHelper.getData(key: 'uId').toString();
      }).catchError((error) {
        showMessageOnScreen(
            message: error.toString(),
            backgroundColor: Colors.red,
            textColor: Colors.white);
        print(error.toString());
        emit(AppRegisterErrorState(error: error.toString()));
      });
    } on FirebaseException catch (e) {
      showMessageOnScreen(
          message: e.code,
          backgroundColor: Colors.red,
          textColor: Colors.white);
      print(e.code);
      emit(AppRegisterErrorState(error: e.code));
    }
  }

  void userCreate(
    context, {
    required String name,
    required String email,
    required String uId,
    required String phone,
    required String password,
  }) async {
    UsersModel model = UsersModel(
      name: name,
      email: email,
      uId: uId,
      phone: phone,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLXgohJzoAQS5iWBBJ8C4LiXtnR8zoY0lzgQ&usqp=CAU",
      cover:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLXgohJzoAQS5iWBBJ8C4LiXtnR8zoY0lzgQ&usqp=CAU",
      bio: "Write your Bio .....",
      uIdKey: '@new_user_001 ',
      followers: [],
      following: [],
      groupList: [],
      postsList: [],
      savedList: [],
      friends: [],
      chats: [],
    );
    currentUser = UsersModel(
      name: name,
      email: email,
      uId: uId,
      phone: phone,
      image:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLXgohJzoAQS5iWBBJ8C4LiXtnR8zoY0lzgQ&usqp=CAU",
      cover:
          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLXgohJzoAQS5iWBBJ8C4LiXtnR8zoY0lzgQ&usqp=CAU",
      bio: "Write your Bio .....",
      uIdKey: '@new_user_001 ',
      followers: [],
      following: [],
      groupList: [],
      postsList: [],
      savedList: [],
      friends: [],
      chats: [],
    );
    //  i don`t know what is the problem
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uId)
          .set(model.toMap())
          .then((value) async {
        emit(AppRegisterLoadingState());
        // UserLogin_fallback();
        await FirebaseAuth.instance
            .signInWithEmailAndPassword(
          email: email.trim(),
          password: password.trim(),
        )
            .then((value) {
          CachHelper.saveList(key: 'email', value: email);
          CachHelper.saveList(key: 'passwords', value: password);
          currentUser?.uId = value.user!.uid;
          print(value.user?.email);
          print(value.user?.uid);
          userId = value.user!.uid;
          uId = value.user!.uid;
          gettingInfo(uId);
          CachHelper.saveData(
            key: 'uId',
            value: value.user?.uid,
          ).then((value) {
            gettingInfo(userId);
            var cach = CachHelper.getData(key: "uId");
            print(cach);
          }).catchError((error) {
            showMessageOnScreen(
                message: error.toString(),
                backgroundColor: Colors.red,
                textColor: Colors.white);
          });
          emit(AppRegisterSuccessState());
          showMessageOnScreen(
              message: "Logied successfuly",
              backgroundColor: Colors.green,
              textColor: Colors.white);
          navigateAndFinish(
              context,
              AppHomeLayout(
                user: value.user!.uid,
              ));
        }).catchError((error) {
          showMessageOnScreen(
              message: error.toString(),
              backgroundColor: Colors.red,
              textColor: Colors.white);
          emit(AppRegisterErrorState(error: error.toString()));
        });
      }).catchError((error) {
        showMessageOnScreen(
            message: error.toString(),
            backgroundColor: Colors.red,
            textColor: Colors.white);
        print(error.toString());
        emit(AppCreateUserErrorState(error: error.toString()));
      });
    } on FirebaseException catch (e) {
      showMessageOnScreen(
          message: e.code,
          backgroundColor: Colors.red,
          textColor: Colors.white);
      emit(AppCreateUserErrorState(error: e.code));
    }
  }

  changeAppLoginLanguage(context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 1,
                decoration: BoxDecoration(
                  color: context.theme.greyColor,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  const SizedBox(
                    width: 20,
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close_outlined),
                    splashColor: Colors.transparent,
                    splashRadius: 22,
                    iconSize: 22,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                    ),
                  ),
                  const SizedBox(
                    width: 20,
                  ),
                  const Text(
                    "App Languages",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Divider(
                color: context.theme.greyColor!.withOpacity(0.3),
                thickness: 0.5,
              ),
              RadioListTile(
                value: true,
                groupValue: true,
                onChanged: (value) {},
                activeColor: colors.greenDark,
                title: const Text('English'),
                subtitle: Text(
                  "phone`s language",
                  style: TextStyle(color: context.theme.greyColor),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool isBootomSheetShown = false;

  void showBottomSheetLang(context) {
    isBootomSheetShown = true;

    changeAppLoginLanguage(context);
    emit(ChangeAppLanguageState());
  }
}
