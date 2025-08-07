abstract class AppRegisterStates {}

class AppRegisterInatialState extends AppRegisterStates {}

class AppRegisterLoadingState extends AppRegisterStates {}

class AppRegisterSuccessState extends AppRegisterStates {}

class AppRegisterErrorState extends AppRegisterStates {
  final String error;

  AppRegisterErrorState({required this.error});
}

class AppCreateUserSuccessState extends AppRegisterStates {}

class AppCreateUserErrorState extends AppRegisterStates {
  final String error;

  AppCreateUserErrorState({required this.error});
}

class AppRegisterPassVisibleState extends AppRegisterStates {}

class AppRegisterPassNotVisibleState extends AppRegisterStates {}

class ChangeAppLanguageState extends AppRegisterStates{}
