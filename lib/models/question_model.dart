import 'package:cloud_firestore/cloud_firestore.dart';

class QuestionsModel {
  String quesID = '';
  String content = '';
  String title = '';
  String date = '';
  String time = '';
  String image = '';
  String sender = '';
  String senderImage = '';
  String senderName = '';
  String groupID = '';
  List answers = [];
  List tags = [];
  Timestamp timestamp = Timestamp.now();

  QuestionsModel({
    required this.quesID,
    required this.content,
    required this.title,
    required this.time,
    required this.date,
    required this.image,
    required this.senderImage,
    required this.senderName,
    required this.sender,
    required this.groupID,
    required this.timestamp,
    required this.answers,
    required this.tags,
  });

  QuestionsModel.fromJson(Map<String, dynamic>? json) {
    quesID = json?['quesID'];
    content = json?['content'];
    title = json?['title'];
    sender = json?['sender'];
    senderImage = json?['senderImage'];
    senderName = json?['senderName'];
    groupID = json?['groupID'];
    image = json?['image'];
    time = json?['time'];
    date = json?['date'];
    timestamp = json?['timestamp'];
    answers = json?['answers'];
    tags = json?['tags'];
  }

  Map<String, dynamic> toMap() {
    return {
      'quesID': quesID,
      'content': content,
      'title': title,
      'sender': sender,
      'senderImage': senderImage,
      'senderName': senderName,
      'groupID': groupID,
      'image': image,
      'time': time,
      'date': date,
      'timestamp': timestamp,
      'answers': answers,
      'tags': tags,
    };
  }
}
