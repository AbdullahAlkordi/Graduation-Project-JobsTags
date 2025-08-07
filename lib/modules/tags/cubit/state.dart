abstract class TagsStates {}

class TagsInitialState extends TagsStates {}

class GetAllTagsLoadingState extends TagsStates {}

class GetAllTagsSuccessState extends TagsStates {}

class GetAllTagsErrorState extends TagsStates {
  final String e;

  GetAllTagsErrorState({required this.e});
}

class CheckTagAvailableSuccessState extends TagsStates {}

class CheckTagAvailableErrorState extends TagsStates {
  final String e;

  CheckTagAvailableErrorState({required this.e});
}

class GetTagImageSuccessState extends TagsStates {}

class GetTagImageErrorState extends TagsStates {
  final String e;

  GetTagImageErrorState({required this.e});
}

class CreateTagLoadingState extends TagsStates {}

class CreateTagSuccessState extends TagsStates {}

class CreateTagErrorState extends TagsStates {
  final String e;

  CreateTagErrorState({required this.e});
}

class ShowTagRelatedData extends TagsStates {}

class GetTagLoadingState extends TagsStates {}

class GetTagSuccessState extends TagsStates {}

class GetTagErrorState extends TagsStates {
  final String e;

  GetTagErrorState({required this.e});
}

class GetTagPostsSuccessState extends TagsStates {}

class GetTagPostsErrorState extends TagsStates {
  final String e;

  GetTagPostsErrorState({required this.e});
}

class GetTagQuestionsSuccessState extends TagsStates {}

class GetTagQuestionsErrorState extends TagsStates {
  final String e;

  GetTagQuestionsErrorState({required this.e});
}
