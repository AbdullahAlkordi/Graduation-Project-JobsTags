import 'package:jobstags/models/user_model.dart';

abstract class MessagingStates {}

class MessagingInitialState extends MessagingStates {}

// getting the user that will chat with

class GetSelectedUserDataLoadingState extends MessagingStates {}

class GetSelectedUserDataSuccessState extends MessagingStates {
  // UsersModel user = UsersModel(
  //     email: email,
  //     name: name,
  //     phone: phone,
  //     uId: usersId,
  //     image: image,
  //     cover: cover,
  //     bio: bio,
  //     uIdKey: uIdKey,
  //     friends: friends,
  //     followers: followers,
  //     following: following,
  //     groupList: groupList,
  //     postsList: postsList,
  //     savedList: savedList);
  // static UsersModel users = user;
  // static get user => null;
  //
  // static get name => null;
  //
  // static get phone => null;
  //
  // static get savedList => null;
  //
  // static get postsList => null;
  //
  // static get groupList => null;
  //
  // static get following => null;
  //
  // static get usersId => null;
  //
  // static get image => null;
  //
  // static get cover => null;
  //
  // static get bio => null;
  //
  // static get uIdKey => null;
  //
  // static get friends => null;
  //
  // static get followers => null;
}

class GetSelectedUserDataErrorState extends MessagingStates {
  final String error;

  GetSelectedUserDataErrorState(this.error);
}

class GetUserDataLoadingState extends MessagingStates {}

class GetUserDataSuccessState extends MessagingStates {}

class GetUserDataErrorState extends MessagingStates {
  final String e;

  GetUserDataErrorState(this.e);
}

class BackToAllChatsScreenState extends MessagingStates {}

// getting all masseges

class OpeningUserChatScreenState extends MessagingStates {}

class GettingMessagesLoadingState extends MessagingStates {}

class GettingMessagesSuccessState extends MessagingStates {}

class GettingMessagesErrorState extends MessagingStates {
  final String error;

  GettingMessagesErrorState(this.error);
}

// sending new message for specific user

class SendingMessageLoadingState extends MessagingStates {}

class SendingMessageSuccessState extends MessagingStates {}

class SendingMessageErrorState extends MessagingStates {
  final String error;

  SendingMessageErrorState(this.error);
}

// sending media with the message

class SendingMediaMessageLoadingState extends MessagingStates {}

class SendingMediaMessageSuccessState extends MessagingStates {}

class SendingMediaMessageErrorState extends MessagingStates {
  final String error;

  SendingMediaMessageErrorState({required this.error});
}

class GetImageSuccessState extends MessagingStates {}

class GetImageErrorState extends MessagingStates {
  final String e;

  GetImageErrorState(this.e);
}

// deleting a message from both sides sender and receiver within database

class DeletingMessageLoadingState extends MessagingStates {}

class DeletingMessageSuccessState extends MessagingStates {}

class DeletingMessageErrorState extends MessagingStates {
  final String error;

  DeletingMessageErrorState(this.error);
}

class TypingKnow extends MessagingStates {}

class ToggleEmojis extends MessagingStates {}

class GetAllUsersDataLoadingState extends MessagingStates {}

class GetAllUsersDataSuccessState extends MessagingStates {}

class GetAllUsersDataErrorState extends MessagingStates {
  final String e;

  GetAllUsersDataErrorState(this.e);
}
