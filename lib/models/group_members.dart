import 'package:cloud_firestore/cloud_firestore.dart';

class MembersModel {
  String userID = '';
  String userName = '';
  String userImage = '';
  String userBio = '';
  bool isAdmin = false;
  bool isDeleted = false;
  bool isOwner = false;
  Timestamp joinedAt = Timestamp.now();

  MembersModel({
    required this.userID,
    required this.userName,
    required this.userImage,
    required this.userBio,
    required this.isAdmin,
    required this.isDeleted,
    required this.isOwner,
    required this.joinedAt,
  });

  MembersModel.fromJson(Map<String, dynamic>? json) {
    userID = json?['userID'];
    userName = json?['userName'];
    userImage = json?['userImage'];
    userBio = json?['userBio'];
    isAdmin = json?['isAdmin'];
    isDeleted = json?['isDeleted'];
    isOwner = json?['isOwner'];
    joinedAt = json?['joinedAt'];
  }

  Map<String, dynamic> toMap() {
    return {
      'userID': userID,
      'userName': userName,
      'userImage': userImage,
      'userBio': userBio,
      'isAdmin': isAdmin,
      'isDeleted': isDeleted,
      'isOwner': isOwner,
      'joinedAt': joinedAt,
    };
  }
}
