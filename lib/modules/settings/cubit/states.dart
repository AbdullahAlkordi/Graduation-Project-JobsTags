abstract class SettingsStates {}

class SettingsInatialState extends SettingsStates {}

class SettingsUserLogoutState extends SettingsStates {}

class SwitchingUserAccountLoadingState extends SettingsStates {}

class SwitchingUserAccountSuccessState extends SettingsStates {}

class SwitchingUserAccountErrorState extends SettingsStates {
  final String e;

  SwitchingUserAccountErrorState({required this.e});
}

class DeletingUserAccountLoadingState extends SettingsStates {}

class DeletingUserAccountSuccessState extends SettingsStates {}

class DeletingUserAccountErrorState extends SettingsStates {
  final String e;

  DeletingUserAccountErrorState({required this.e});
}
