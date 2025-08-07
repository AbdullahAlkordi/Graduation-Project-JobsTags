import 'package:cloud_firestore/cloud_firestore.dart';

class AnswersModel {
  String answerID = '';
  String quesID = '';
  String content = '';
  String date = '';
  String time = '';
  String image = '';
  String sender = '';
  String senderImage = '';
  String senderName = '';
  String groupID = '';
  List agree = [];
  int agreeLength = 0;
  Timestamp timestamp = Timestamp.now();

  AnswersModel({
    required this.answerID,
    required this.quesID,
    required this.content,
    required this.time,
    required this.date,
    required this.image,
    required this.senderImage,
    required this.senderName,
    required this.sender,
    required this.groupID,
    required this.timestamp,
    required this.agree,
    required this.agreeLength,
  });

  AnswersModel.fromJson(Map<String, dynamic>? json) {
    answerID = json?['answerID'];
    quesID = json?['quesID'];
    content = json?['content'];
    sender = json?['sender'];
    senderImage = json?['senderImage'];
    senderName = json?['senderName'];
    groupID = json?['groupID'];
    image = json?['image'];
    time = json?['time'];
    date = json?['date'];
    timestamp = json?['timestamp'];
    agree = json?['agree'];
    agreeLength = json?['agreeLength'];
  }

  Map<String, dynamic> toMap() {
    return {
      'answerID': answerID,
      'quesID': quesID,
      'content': content,
      'sender': sender,
      'senderImage': senderImage,
      'senderName': senderName,
      'groupID': groupID,
      'image': image,
      'time': time,
      'date': date,
      'timestamp': timestamp,
      'agree': agree,
      'agreeLength': agreeLength,
    };
  }
}
