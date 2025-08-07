import 'package:cloud_firestore/cloud_firestore.dart';

class MessagesModel {
  String message = '';
  String date = '';
  String time = '';
  String image = '';
  String sender = '';
  String receiver = '';
  Timestamp? timestamp;

  MessagesModel({
    required this.message,
    required this.time,
    required this.date,
    required this.image,
    required this.sender,
    required this.receiver,
    required this.timestamp,
  });

  MessagesModel.fromJson(Map<String, dynamic>? json) {
    message = json?['message'];
    sender = json?['sender'];
    receiver = json?['receiver'];
    image = json?['image'];
    time = json?['time'];
    date = json?['date'];
    timestamp = json?['timestamp'];
  }

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'sender': sender,
      'receiver': receiver,
      'image': image,
      'time': time,
      'date': date,
      'timestamp': timestamp,
    };
  }
}
