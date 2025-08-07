import 'package:flutter/material.dart';

abstract class AppLoginStates {}

class AppLoginInitialState extends AppLoginStates {}

class AppLoginLoadingState extends AppLoginStates {}

class AppLoginSuccessState extends AppLoginStates {}

class AppLoginErrorState extends AppLoginStates {
  final String error;

  AppLoginErrorState({required this.error});
}

class RestPasswordLoadingState extends AppLoginStates {}

class RestPasswordSuccessState extends AppLoginStates {}

class RestPasswordErrorState extends AppLoginStates {
  final String e;

  RestPasswordErrorState({required this.e});
}

class AppLoginPassVisibleState extends AppLoginStates {}

class AppLoginPassNotVisibleState extends AppLoginStates {}

class ChangeAppLanguageState extends AppLoginStates {}
