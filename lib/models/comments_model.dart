import 'package:cloud_firestore/cloud_firestore.dart';

class CommentsModel {
  String commentID = '';
  String uId = '';
  String userName = '';
  String userImage = '';
  String comment = '';
  String date = '';
  String time = '';
  Timestamp timestamp = Timestamp.now();

  CommentsModel({
    required this.commentID,
    required this.uId,
    required this.userName,
    required this.userImage,
    required this.comment,
    required this.date,
    required this.time,
    required this.timestamp,
  });

  CommentsModel.fromJson(Map<String, dynamic>? json) {
    commentID = json?['commentID'];
    uId = json?['uId'];
    userName = json?['userName'];
    userImage = json?['userImage'];
    comment = json?['comment'];
    date = json?['date'];
    time = json?['time'];
    timestamp = json?['timestamp'];
  }

  Map<String, dynamic> toMap() {
    return {
      'commentID': commentID,
      'uId': uId,
      'userName': userName,
      'userImage': userImage,
      'comment': comment,
      'time': time,
      'date': date,
      'timestamp': timestamp,
    };
  }
}
