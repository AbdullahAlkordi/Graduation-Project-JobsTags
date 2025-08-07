import 'package:cloud_firestore/cloud_firestore.dart';

class GroupsModel {
  String groupID = '';
  String name = '';
  String discribtion = '';
  String image = '';
  String auotherUID = '';
  List members = [];
  List tags = [];
  Timestamp timestamp = Timestamp.now();
  bool visible = true;
  bool searchable = true;

  GroupsModel({
    required this.groupID,
    required this.name,
    required this.discribtion,
    required this.image,
    required this.auotherUID,
    required this.timestamp,
    required this.visible,
    required this.searchable,
    required this.members,
    required this.tags,
  });

  GroupsModel.fromJson(Map<String, dynamic>? json) {
    groupID = json?['groupID'];
    name = json?['name'];
    discribtion = json?['discribtion'];
    image = json?['image'];
    auotherUID = json?['auotherUID'];
    timestamp = json?['timestamp'];
    visible = json?['visible'];
    searchable = json?['searchable'];
    members = json?['members'];
    tags = json?['tags'];
  }

  Map<String, dynamic> toMap() {
    return {
      'groupID': groupID,
      'name': name,
      'discribtion': discribtion,
      'image': image,
      'auotherUID': auotherUID,
      'timestamp': timestamp,
      'visible': visible,
      'searchable': searchable,
      'members': members,
      'tags': tags,
    };
  }
}
