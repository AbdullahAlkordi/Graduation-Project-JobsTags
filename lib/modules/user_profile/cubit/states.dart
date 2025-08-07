abstract class ProfileStates {}

class UserProfileInitialState extends ProfileStates {}

class UserProfileViewState extends ProfileStates {}

class UserProfileEditState extends ProfileStates {}

class IsNotReading extends ProfileStates {}

class IsReading extends ProfileStates {}

class GetAllPostsDataLoadingState extends ProfileStates {}

class GetAllPostsDataSuccessState extends ProfileStates {}

class GetAllPostsDataErrorState extends ProfileStates {
  final String e;

  GetAllPostsDataErrorState({required this.e});
}

class GetFollowLoadingState extends ProfileStates {}

class GetFollowSuccessState extends ProfileStates {}

class GetFollowErrorState extends ProfileStates {
  final String e;

  GetFollowErrorState({required this.e});
}

class GetUserDataLoadingState extends ProfileStates {}

class GetUserDataSuccessState extends ProfileStates {}

class GetUserDataErrorState extends ProfileStates {
  final String e;

  GetUserDataErrorState({required this.e});
}

class UpdateUserInfoLoadingState extends ProfileStates {}

class UpdateUserInfoSuccessState extends ProfileStates {}

class UpdateUserInfoErrorState extends ProfileStates {
  final String e;

  UpdateUserInfoErrorState({required this.e});
}

class UploadProfileImageLoadingState extends ProfileStates {}

class UploadProfileImageSuccessState extends ProfileStates {}

class UploadProfileImageErrorState extends ProfileStates {
  final String e;

  UploadProfileImageErrorState({required this.e});
}

class UploadCoverImageLoadingState extends ProfileStates {}

class UploadCoverImageSuccessState extends ProfileStates {}

class UploadCoverImageErrorState extends ProfileStates {
  final String e;

  UploadCoverImageErrorState({required this.e});
}

class GetImageSuccessState extends ProfileStates {}

class GetImageErrorState extends ProfileStates {
  final String e;

  GetImageErrorState({required this.e});
}

class AddFollowLoadingState extends ProfileStates {}

class AddFollowSuccessState extends ProfileStates {}

class AddFollowErrorState extends ProfileStates {
  final String e;

  AddFollowErrorState({required this.e});
}

class GetSelectedUserDataLoadingState extends ProfileStates {}

class GetSelectedUserDataSuccessState extends ProfileStates {}

class GetSelectedUserDataErrorState extends ProfileStates {
  final String e;

  GetSelectedUserDataErrorState({required this.e});
}

class GetAllGroupsDataLoadingState extends ProfileStates {}

class GetAllGroupsDataSuccessState extends ProfileStates {}

class GetAllGroupsDataErrorState extends ProfileStates {
  final String e;

  GetAllGroupsDataErrorState(this.e);
}
