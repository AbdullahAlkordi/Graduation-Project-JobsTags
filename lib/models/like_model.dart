import 'package:cloud_firestore/cloud_firestore.dart';

class LikeModel {
  String uId = '';
  String date = '';
  String time = '';
  Timestamp timestamp = Timestamp.now();

  LikeModel({
    required this.uId,
    required this.date,
    required this.time,
    required this.timestamp,
  });

  LikeModel.fromJson(Map<String, dynamic>? json) {
    uId = json?['uIdKey'];
    date = json?['date'];
    time = json?['time'];
    timestamp = json?['timestamp'];
  }

  Map<String, dynamic> toMap() {
    return {
      'uIdKey': uId,
      'time': time,
      'date': date,
      'timestamp': timestamp,
    };
  }
}
