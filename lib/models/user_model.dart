import 'package:cloud_firestore/cloud_firestore.dart';

class UsersModel {
  String name = '';
  String email = '';
  String phone = ' ';
  String uId = '';
  String image = '';
  String cover = '';
  String bio = '';
  String uIdKey = '';
  List friends = [];
  List chats = [];
  List followers = [];
  List following = [];
  List groupList = [];
  List postsList = [];
  List savedList = [];

  UsersModel({
    required this.email,
    required this.name,
    required this.phone,
    required this.uId,
    required this.image,
    required this.cover,
    required this.bio,
    required this.uIdKey,
    required this.chats,
    required this.friends,
    required this.followers,
    required this.following,
    required this.groupList,
    required this.postsList,
    required this.savedList,
  });

  UsersModel.fromJson(Map<String, dynamic>? json) {
    email = json?['email'];
    name = json?['name'];
    phone = json?['phone'];
    uId = json?['uId'];
    image = json?['image'];
    cover = json?['cover'];
    bio = json?['bio'];
    uIdKey = json?['uIdKey'];
    friends = json?['friends'];
    chats = json?['chats'];
    following = json?['following'];
    followers = json?['followers'];
    groupList = json?['groupList'];
    postsList = json?['postsList'];
    savedList = json?['savedList'];
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'uId': uId,
      'image': image,
      'cover': cover,
      'bio': bio,
      'uIdKey': uIdKey,
      'friends': friends,
      'chats': chats,
      'followers': followers,
      'following': following,
      'groupList': groupList,
      'postsList': postsList,
      'savedList': savedList,
    };
  }
}

class FollowModel {
  String name = '';
  String uId = '';
  String image = '';
  String bio = '';
  Timestamp? timestamp;

  FollowModel({
    required this.name,
    required this.uId,
    required this.image,
    required this.bio,
    required this.timestamp,
  });

  FollowModel.fromJson(Map<String, dynamic>? json) {
    name = json?['name'];
    uId = json?['uId'];
    image = json?['image'];
    bio = json?['bio'];
    timestamp = json?['timestamp'];
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'uId': uId,
      'image': image,
      'bio': bio,
      'timestamp': timestamp,
    };
  }
}

class SavedModel {
  String postID = '';
  String image = '';
  String text = '';
  Timestamp timestamp = Timestamp.now();

  SavedModel({
    required this.postID,
    required this.image,
    required this.text,
    required this.timestamp,
  });

  SavedModel.fromJson(Map<String, dynamic>? json) {
    postID = json?['postID'];
    image = json?['image'];
    text = json?['text'];
    timestamp = json?['timestamp'];
  }

  Map<String, dynamic> toMap() {
    return {
      'postID': postID,
      'image': image,
      'text': text,
      'timestamp': timestamp,
    };
  }
}

class UserGroupsModel {
  String groupID = '';
  String name = '';
  String image = '';
  String discribtion = '';
  Timestamp? timestamp;

  UserGroupsModel({
    required this.groupID,
    required this.name,
    required this.image,
    required this.discribtion,
    required this.timestamp,
  });

  UserGroupsModel.fromJson(Map<String, dynamic>? json) {
    groupID = json?['groupID'];
    name = json?['name'];
    image = json?['image'];
    discribtion = json?['discribtion'];
    timestamp = json?['timestamp'];
  }

  Map<String, dynamic> toMap() {
    return {
      'groupID': groupID,
      'name': name,
      'image': image,
      'discribtion': discribtion,
      'timestamp': timestamp,
    };
  }
}
