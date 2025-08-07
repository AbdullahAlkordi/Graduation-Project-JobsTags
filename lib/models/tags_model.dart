class TagsModel {
  String tagId = '';
  String category = '';
  String tagImage = '';
  String creatorUID = '';
  String creatorName = '';
  String creatorImage = '';
  List posts = [];
  List questions = [];
  List groups = [];
  int usedTimes = 0;

  TagsModel({
    required this.tagId,
    required this.category,
    required this.tagImage,
    required this.creatorUID,
    required this.creatorName,
    required this.creatorImage,
    required this.posts,
    required this.questions,
    required this.groups,
    required this.usedTimes,
  });

  TagsModel.fromJson(Map<String, dynamic>? json) {
    tagId = json?['tagId'];
    category = json?['category'];
    tagImage = json?['tagImage'];
    creatorUID = json?['creatorUID'];
    creatorName = json?['creatorName'];
    creatorImage = json?['creatorImage'];
    posts = json?['posts'];
    questions = json?['questions'];
    groups = json?['groups'];
    usedTimes = json?['usedTimes'];
  }

  Map<String, dynamic> toMap() {
    return {
      'tagId': tagId,
      'category': category,
      'tagImage': tagImage,
      'creatorUID': creatorUID,
      'creatorName': creatorName,
      'creatorImage': creatorImage,
      'posts': posts,
      'questions': questions,
      'groups': groups,
      'usedTimes': usedTimes,
    };
  }
}
