import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:jobstags/models/messages_model.dart';

class ChatServices {
  // get instance of firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // get users streams
  Stream<List<Map<String, dynamic>>> getUsersStream() {
    return _firestore.collection('users').snapshots().map((snapshots) {
      return snapshots.docs.map((doc) {
        // go through each individual user
        final user = doc.data();
        // return user
        return user;
      }).toList();
    });
  }

  var theDateOfToday =
      "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";

  // send a message
  Future<void> sendMessage(String receiverID, message, context) async {
    final String currentUserID = _auth.currentUser!.uid;
    final String currentTime = TimeOfDay.now().format(context).toString();

    // create a new message
    MessagesModel messages = MessagesModel(
      message: message,
      time: currentTime,
      date: theDateOfToday,
      image: "",
      sender: currentUserID,
      receiver: receiverID,
      timestamp: Timestamp.now(),
    );

    // construct chat room id for the two users ( sorted to ensure uniqueness )

    List<String> ids = [currentUserID, receiverID];

    ids.sort();

    String chatRoomID = ids.join('_');

    // add a new message to database

    await _firestore
        .collection('Chat_Rooms')
        .doc(chatRoomID)
        .collection('messages')
        .add(messages.toMap());
  }

  // get all messages for the specific two users

  Stream<QuerySnapshot> getMessages(String userID, String otherUserID) {
    List<String> ids = [userID, otherUserID];
    ids.sort();
    String chatRoomID = ids.join('_');

    return _firestore
        .collection('Chat_Rooms')
        .doc(chatRoomID)
        .collection('messages')
        .orderBy(
          'timestamp',
          descending: false,
        )
        .snapshots();
  }
}
