abstract class GroupsStates {}

class GroupsInitialState extends GroupsStates {}

class GettingAllGroupsLoadingState extends GroupsStates {}

class GettingAllGroupsSuccessState extends GroupsStates {}

class GettingAllGroupsErrorState extends GroupsStates {
  final String e;

  GettingAllGroupsErrorState(this.e);
}

class CreatingGroupLoadingState extends GroupsStates {}

class CreatingGroupSuccessState extends GroupsStates {}

class CreatingGroupErrorState extends GroupsStates {
  final String e;

  CreatingGroupErrorState(this.e);
}

class AddingUsersToGroupLoadingState extends GroupsStates {}

class AddingUsersToGroupSuccessState extends GroupsStates {}

class AddingUsersToGroupErrorState extends GroupsStates {
  final String e;

  AddingUsersToGroupErrorState(this.e);
}

class RemoveUserSuccessState extends GroupsStates {}

class RemoveUserErrorState extends GroupsStates {
  final String e;

  RemoveUserErrorState(this.e);
}

class GetAllUsersDataLoadingState extends GroupsStates {}

class GetAllUsersDataSuccessState extends GroupsStates {}

class GetAllUsersDataErrorState extends GroupsStates {
  final String e;

  GetAllUsersDataErrorState(this.e);
}

class GetAllGroupsDataLoadingState extends GroupsStates {}

class GetAllGroupsDataSuccessState extends GroupsStates {}

class GetAllGroupsDataErrorState extends GroupsStates {
  final String e;

  GetAllGroupsDataErrorState(this.e);
}

class TypingKnow extends GroupsStates {}

class ChengeButtonKnow extends GroupsStates {}

class SendingQuestionLoadingState extends GroupsStates {}

class SendingMediaMessageLoadingState extends GroupsStates {}

class SendingMediaQuestionSuccessState extends GroupsStates {}

class SendingMediaQuestionErrorState extends GroupsStates {
  final String e;

  SendingMediaQuestionErrorState(this.e);
}

class GettingQuestionsLoadingState extends GroupsStates {}

class GettingQuestionsSuccessState extends GroupsStates {}

class GettingQuestionsErrorState extends GroupsStates {
  final String e;

  GettingQuestionsErrorState(this.e);
}

class GetSelectedUserDataLoadingState extends GroupsStates {}

class GetSelectedUserDataSuccessState extends GroupsStates {}

class GetSelectedUserDataErrorState extends GroupsStates {
  final String e;

  GetSelectedUserDataErrorState(this.e);
}

class MoveIntoAddMembersScreen extends GroupsStates {}

class GettingMembersLoadingState extends GroupsStates {}

class GettingMembersSuccessState extends GroupsStates {}

class GettingMembersErrorState extends GroupsStates {
  final String e;

  GettingMembersErrorState(this.e);
}

class GetAllMembersErrorState extends GroupsStates {
  final String e;

  GetAllMembersErrorState(this.e);
}

class SendingAnswerLoadingState extends GroupsStates {}

class SendingAnswerSuccessState extends GroupsStates {}

class SendingAnswerErrorState extends GroupsStates {
  final String e;

  SendingAnswerErrorState(this.e);
}

class AddLikeLoadingState extends GroupsStates {}

class AddLikeSuccessState extends GroupsStates {}

class AddLikeErrorState extends GroupsStates {
  final String e;

  AddLikeErrorState(this.e);
}

class GettingAnswerLoadingState extends GroupsStates {}

class GettingAnswerSuccessState extends GroupsStates {}

class GettingAnswerErrorState extends GroupsStates {
  final String e;

  GettingAnswerErrorState(this.e);
}

class GettingAnswerImageSuccessState extends GroupsStates {}

class GettingAnswerImageErrorState extends GroupsStates {
  final String e;

  GettingAnswerImageErrorState(this.e);
}

class SelectUserSuccessState extends GroupsStates {}

class DisSelectUserSuccessState extends GroupsStates {}

class SelectUserErrorState extends GroupsStates {
  final String e;

  SelectUserErrorState(this.e);
}

class OpeningGroupChattingScreen extends GroupsStates {}

class OpeningGroupQuestionScreen extends GroupsStates {}

class OpeningGroupInfoScreen extends GroupsStates {}

class GetGroupImageSuccessState extends GroupsStates {}

class GetGroupImageErrorState extends GroupsStates {
  final String e;

  GetGroupImageErrorState(this.e);
}

class AddFollowLoadingState extends GroupsStates {}

class AddFollowSuccessState extends GroupsStates {}

class AddFollowErrorState extends GroupsStates {
  final String e;

  AddFollowErrorState(this.e);
}

class SetUserAsAdminLoadingState extends GroupsStates {}

class SetUserAsAdminSuccessState extends GroupsStates {}

class SetUserAsAdminErrorState extends GroupsStates {
  final String e;

  SetUserAsAdminErrorState(this.e);
}

class AddTagSuccessState extends GroupsStates {}

class RemoveTagSuccessState extends GroupsStates {}
