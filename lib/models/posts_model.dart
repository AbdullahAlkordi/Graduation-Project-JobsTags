import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  String postID = '';
  String userName = '';
  String image = '';
  String uIdKey = '';
  String text = '';
  String postImage = '';
  String date = '';
  String time = '';
  List likes = [];
  List saved = [];
  List comments = [];
  List tags = [];
  Timestamp timestamp = Timestamp.now();

  PostModel({
    required this.postID,
    required this.userName,
    required this.image,
    required this.uIdKey,
    required this.text,
    required this.postImage,
    required this.date,
    required this.time,
    required this.likes,
    required this.saved,
    required this.tags,
    required this.comments,
    required this.timestamp,
  });

  PostModel.fromJson(Map<String, dynamic>? json) {
    postID = json?['postID'];
    userName = json?['userName'];
    image = json?['image'];
    uIdKey = json?['uIdKey'];
    postImage = json?['postImage'];
    text = json?['text'];
    date = json?['date'];
    time = json?['time'];
    timestamp = json?['timestamp'];
    likes = json?['likes'];
    saved = json?['saved'];
    tags = json?['tags'];
    comments = json?['comments'];
  }

  Map<String, dynamic> toMap() {
    return {
      'postID': postID,
      'userName': userName,
      'image': image,
      'uIdKey': uIdKey,
      'postImage': postImage,
      'text': text,
      'time': time,
      'date': date,
      'likes': likes,
      'saved': saved,
      'comments': comments,
      'timestamp': timestamp,
      'tags': tags,
    };
  }
}
