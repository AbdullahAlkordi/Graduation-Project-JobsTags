abstract class AppHomeStates {}

class HomeLayoutInitialState extends AppHomeStates {}

class MoveToProfileSuccessState extends AppHomeStates {}

class GetUserDataLoadingState extends AppHomeStates {}

class GetUserDataSuccessState extends AppHomeStates {}

class GetUserDataErrorState extends AppHomeStates {
  final String e;

  GetUserDataErrorState({required this.e});
}

class GetAllUsersDataLoadingState extends AppHomeStates {}

class GetAllUsersDataSuccessState extends AppHomeStates {}

class GetAllUsersDataErrorState extends AppHomeStates {
  final String error;

  GetAllUsersDataErrorState({required this.error});
}

// getting posts info data
class GetPostDataLoadingState extends AppHomeStates {}

class GetPostDataSuccessState extends AppHomeStates {}

class GetPostDataErrorState extends AppHomeStates {
  final String error;

  GetPostDataErrorState({required this.error});
}

// setting post data

class SetPostDataLoadingState extends AppHomeStates {}

class SetPostDataSuccessState extends AppHomeStates {}

class SetPostDataErrorState extends AppHomeStates {
  final String error;

  SetPostDataErrorState({required this.error});
}

// getting selected user data to show profile

class GetSelectedUserDataLoadingState extends AppHomeStates {}

class GetSelectedUserDataSuccessState extends AppHomeStates {}

class GetSelectedUserDataErrorState extends AppHomeStates {
  final String error;

  GetSelectedUserDataErrorState({required this.error});
}

class GetAllPostsDataLoadingState extends AppHomeStates {}

class GetAllPostsDataSuccessState extends AppHomeStates {}

class GetAllPostsDataErrorState extends AppHomeStates {
  final String error;

  GetAllPostsDataErrorState({required this.error});
}

class ChangeNavBarState extends AppHomeStates {}

class AddNewPostState extends AppHomeStates {}

class OpenSearchState extends AppHomeStates {}

class UserProfileViewState extends AppHomeStates {}

class UserProfileEditState extends AppHomeStates {}

class ShowImageOptionsState extends AppHomeStates {}

class GetImageSuccessState extends AppHomeStates {}

class GetImageErrorState extends AppHomeStates {}

class CreatePostsLoadingState extends AppHomeStates {}

class CreatePostsSuccessState extends AppHomeStates {}

class CreatePostsErrorState extends AppHomeStates {}

class UploadPostImageSuccessState extends AppHomeStates {}

class UploadPostImageErrorState extends AppHomeStates {}

class CancelUploadPostImageState extends AppHomeStates {}

class AddFollowLoadingState extends AppHomeStates {}

class AddFollowSuccessState extends AppHomeStates {}

class AddFollowErrorState extends AppHomeStates {
  final String error;

  AddFollowErrorState({required this.error});
}

class GetFollowLoadingState extends AppHomeStates {}

class GetFollowSuccessState extends AppHomeStates {}

class GetFollowErrorState extends AppHomeStates {
  final String error;

  GetFollowErrorState({required this.error});
}

class GetCommentsLoadingState extends AppHomeStates {}

class GetCommentsSuccessState extends AppHomeStates {}

class GetCommentsErrorState extends AppHomeStates {
  final String error;

  GetCommentsErrorState({required this.error});
}

class SendCommentsLoadingState extends AppHomeStates {}

class SendCommentsSuccessState extends AppHomeStates {}

class SendCommentsErrorState extends AppHomeStates {
  final String error;

  SendCommentsErrorState({required this.error});
}

class GetLikesLoadingState extends AppHomeStates {}

class GetLikesSuccessState extends AppHomeStates {}

class GetLikesErrorState extends AppHomeStates {
  final String error;

  GetLikesErrorState({required this.error});
}

class GetAllGroupsDataLoadingState extends AppHomeStates {}

class GetAllGroupsDataSuccessState extends AppHomeStates {}

class GetAllGroupsDataErrorState extends AppHomeStates {
  final String e;

  GetAllGroupsDataErrorState({required this.e});
}

class IsReading extends AppHomeStates {}

class IsNotReading extends AppHomeStates {}

class AddPostToSavedLoadingState extends AppHomeStates {}

class AddPostToSavedSuccessState extends AppHomeStates {}

class AddPostToSavedErrorState extends AppHomeStates {
  final String e;

  AddPostToSavedErrorState({required this.e});
}

class DeletePostLoadingState extends AppHomeStates {}

class DeletePostSuccessState extends AppHomeStates {}

class DeletePostErrorState extends AppHomeStates {
  final String e;

  DeletePostErrorState({required this.e});
}

class EditPostLoadingState extends AppHomeStates {}

class EditPostSuccessState extends AppHomeStates {}

class EditPostErrorState extends AppHomeStates {
  final String e;

  EditPostErrorState({required this.e});
}

class AddTagSuccessState extends AppHomeStates {}

class RemoveTagSuccessState extends AppHomeStates {}
