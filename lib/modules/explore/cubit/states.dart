abstract class SearchStates {}

class SearchInitialState extends SearchStates {}

class StartSearchLoadingState extends SearchStates {}

class GetAllUsersDataSuccessState extends SearchStates {}

class GetAllUsersDataErrorState extends SearchStates {
  final String e;

  GetAllUsersDataErrorState(this.e);
}

class GetAllGroupsDataSuccessState extends SearchStates {}

class GetAllGroupsDataErrorState extends SearchStates {
  final String e;

  GetAllGroupsDataErrorState(this.e);
}

class GetAllPostsDataLoadingState extends SearchStates {}

class GetAllPostsDataSuccessState extends SearchStates {}

class GetAllPostsDataErrorState extends SearchStates {
  final String e;

  GetAllPostsDataErrorState(this.e);
}

class GettingQuestionsLoadingState extends SearchStates {}

class GettingQuestionsSuccessState extends SearchStates {}

class GettingQuestionsErrorState extends SearchStates {
  final String e;

  GettingQuestionsErrorState(this.e);
}

class ScrollingToTheTopState extends SearchStates {}

class ScrollingToTheBottomState extends SearchStates {}
