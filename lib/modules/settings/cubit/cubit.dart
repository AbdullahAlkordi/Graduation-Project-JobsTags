import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/login/cubit/cubit.dart';
import 'package:jobstags/modules/login/login_screan.dart';
import 'package:jobstags/modules/settings/cubit/states.dart';
import 'package:jobstags/shared/network/local/bloc_provider/cubit.dart';

import '../../../shared/network/remote/cach_helper.dart';

class SettingsCubit extends Cubit<SettingsStates> {
  SettingsCubit() : super(SettingsInatialState());

  static SettingsCubit get(context) => BlocProvider.of(context);

  Future<bool?> firebaseErrorMessage({required String error}) =>
      showMessageOnScreen(
          backgroundColor: Colors.red,
          message: error.toString(),
          textColor: Colors.white);

  void UserLogout(context) async {
    await FirebaseAuth.instance.signOut().then((value) {
      CachHelper.removeUser(key: 'uId');
      CachHelper.removeUser(key: 'userEmail');
      CachHelper.removeUser(key: 'userPassword');
      AppHomeCubit.get(context).ChangeNavBarIndex(0, context);
      currentUser = null;
      navigateAndFinish(context, LoginScreen());
    }).catchError((error) {
      print(error.toString());
    });
    emit(SettingsUserLogoutState());
  }

  void deleteAccount(context) async {
    emit(DeletingUserAccountLoadingState());
    await FirebaseAuth.instance.currentUser!.delete().then((value) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(uId)
          .delete()
          .then((onValue) {
        AppHomeCubit.get(context).ChangeNavBarIndex(0, context);
        CachHelper.removeUser(key: 'uId');
        CachHelper.removeUser(key: 'userEmail');
        CachHelper.removeUser(key: 'userPassword');
        currentUser = null;
        navigateAndFinish(context, LoginScreen());
      }).catchError((e) {
        print(e.toString());
        firebaseErrorMessage(error: e.toString());
        emit(DeletingUserAccountErrorState(e: e.toString()));
      });
    }).catchError((error) {
      print(error.toString());
      firebaseErrorMessage(error: error.toString());
      emit(DeletingUserAccountErrorState(e: error.toString()));
    });
  }

  List<String> emails = CachHelper.getListString(key: 'email') ?? [];
  List<String> passwords = CachHelper.getListString(key: "passwords") ?? [];

  void switchAccount({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    emit(SwitchingUserAccountLoadingState());
    AppLoginCubit.get(context)
        .UserLogin(email: email, password: password, context: context);
    emit(SwitchingUserAccountSuccessState());
  }
}
