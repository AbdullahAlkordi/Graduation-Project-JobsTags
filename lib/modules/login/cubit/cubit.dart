import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/layout/home_layout/home_layout.dart';
import 'package:jobstags/modules/login/cubit/states.dart';
import 'package:jobstags/common/colors.dart';
import '../../../models/user_model.dart';
import '../../../shared/network/remote/cach_helper.dart';
import '../../home/cubit/try_streem.dart';

class AppLoginCubit extends Cubit<AppLoginStates> {
  AppLoginCubit() : super(AppLoginInitialState());

  static AppLoginCubit get(context) => BlocProvider.of(context);

  IconData suffix = Icons.visibility_outlined;
  bool ishidenLoginPassField = true;

  changePassswordVisibility(bool clicked) {
    clicked = !clicked;
    if (clicked) {
      suffix = Icons.visibility_outlined;
      ishidenLoginPassField = true;
      emit(AppLoginPassVisibleState());
    } else {
      suffix = Icons.visibility_off_outlined;
      ishidenLoginPassField = false;
      emit(AppLoginPassNotVisibleState());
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

  void UserLogin(
      {required String email,
      required String password,
      required context}) async {
    emit(AppLoginLoadingState());
    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      )
          .then((value) {
        CachHelper.saveData(key: 'userEmail', value: email);
        CachHelper.saveData(key: 'userPassword', value: password);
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
        emit(AppLoginSuccessState());
        showMessageOnScreen(
          message: "Logged successfuly",
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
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
        emit(AppLoginErrorState(error: error.toString()));
      });
    } on FirebaseException catch (e) {
      showMessageOnScreen(
        message: e.toString(),
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      emit(AppLoginErrorState(error: e.toString()));
    }
  }

  void restPassword({
    required String email,
    required context,
  }) {
    emit(RestPasswordLoadingState());
    FirebaseAuth.instance.sendPasswordResetEmail(email: email).then((onValue) {
      showDialog(
          context: context,
          builder: (context) => AlertDialog(
                title: Text(
                    'Rest password Link Has Been Sent To Your Email, Check your Email Inbox '),
              ));
      emit(RestPasswordSuccessState());
    }).catchError((e) {
      showMessageOnScreen(
        message: e.toString(),
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      emit(RestPasswordErrorState(e: e.toString()));
    });
  }
}
