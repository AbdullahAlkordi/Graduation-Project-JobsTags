import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/models/user_model.dart';

import '../../common/components.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class CreateGroupScreen extends StatelessWidget {
  CreateGroupScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (context) {
      return BlocConsumer<GroupsCubit, GroupsStates>(
        listener: (context, state) {
          if (GroupsCubit.get(context).isUplouding) {}
        },
        builder: (context, state) {
          var scaffoldKey = GlobalKey<ScaffoldState>();
          TextEditingController groupNameController = TextEditingController();
          TextEditingController groupDescController = TextEditingController();
          var FormKey = GlobalKey<FormState>();
          File? image = GroupsCubit.get(context).imageFile;
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.keyboard_arrow_left),
                iconSize: 35,
              ),
            ),
            body: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: FormKey,
                      child: Column(
                        children: [
                          InkWell(
                            child: image == null
                                ? Container(
                                    width: double.infinity,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(15)),
                                    ),
                                    child: Icon(Icons.add_a_photo),
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                  )
                                : Container(
                                    width: double.infinity,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(15)),
                                      image: DecorationImage(
                                        image: FileImage(image),
                                        alignment: Alignment.topCenter,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAliasWithSaveLayer,
                                  ),
                            onTap: () {
                              if (FocusScope.of(context).hasFocus) {
                                FocusScope.of(context).unfocus();
                              }
                              showEditOptions(
                                  scaffoldKey: scaffoldKey,
                                  openGallery: () {
                                    GroupsCubit.get(context)
                                        .getGroupImageFromGallery();
                                  },
                                  openCamera: () {
                                    GroupsCubit.get(context)
                                        .getGroupImageFromCamera();
                                  });
                            },
                          ),
                          Container(
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.green,
                                width: 1.5,
                              ),
                            ),
                            child: TextFormField(
                              autofocus: true,
                              scribbleEnabled: true,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              enableInteractiveSelection: true,
                              enableSuggestions: false,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              controller: groupNameController,
                              scrollPhysics: const ScrollPhysics(),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Group Name',
                              ),
                              validator: (value) {
                                if (groupNameController.text.isEmpty) {
                                  return "you should fil Group Name to continue";
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(
                            height: 15,
                          ),
                          Container(
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.green,
                                width: 1.5,
                              ),
                            ),
                            child: TextFormField(
                              minLines: 1,
                              maxLines: 3,
                              scribbleEnabled: true,
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              enableInteractiveSelection: true,
                              enableSuggestions: false,
                              controller: groupDescController,
                              textAlign: TextAlign.center,
                              scrollPhysics: const ScrollPhysics(),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Group Describtion',
                              ),
                              style: TextStyle(overflow: TextOverflow.ellipsis),
                              validator: (value) {
                                if (groupDescController.text.isEmpty ||
                                    groupDescController.text.length < 10) {
                                  return "you should fil Group Disc to continue";
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: EdgeInsets.all(15),
                          width: double.infinity,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadiusDirectional.circular(22),
                          ),
                          child: GroupsCubit.get(context).isUplouding
                              ? const Center(child: CircularProgressIndicator())
                              : MaterialButton(
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  onPressed: () {
                                    if (FormKey.currentState!.validate()) {
                                      GroupsCubit.get(context)
                                          .updateGroupIndexes(
                                        name: groupNameController.text.trim(),
                                        discribtion:
                                            groupDescController.text.trim(),
                                        groupImage:
                                            "https://i.pinimg.com/736x/45/f3/74/45f374289fe30c963678a825e5777bd5.jpg",
                                        auotherUid: currentUser!.uId,
                                        visible: true,
                                        searchable: true,
                                        context: context,
                                      );
                                      FocusScope.of(context).unfocus();
                                      Navigator.of(context).pop();
                                      Navigator.of(context).pop();
                                    }
                                  },
                                  child: const Text(
                                    'Create',
                                    style: TextStyle(
                                      fontSize: 22,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      );
    });
    ;
  }
}
/*
import 'package:flutter/material.dart';

class WhatsAppGroup {
  final String groupName;
  final List<String> members;

  WhatsAppGroup({required this.groupName, required this.members});
}

class WhatsAppGroupScreen extends StatefulWidget {
  @override
  _WhatsAppGroupScreenState createState() => _WhatsAppGroupScreenState();
}

class _WhatsAppGroupScreenState extends State<WhatsAppGroupScreen> {
  List<WhatsAppGroup> groups = [
    WhatsAppGroup(
      groupName: 'Group 1',
      members: ['User A', 'User B', 'User C'],
    ),
    WhatsAppGroup(
      groupName: 'Group 2',
      members: ['User D', 'User E', 'User F'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('WhatsApp Groups'),
      ),
      body: ListView.builder(
        itemCount: groups.length,
        itemBuilder: (context, index) {
          final group = groups[index];
          return ListTile(
            title: Text(group.groupName),
            subtitle: Text('Members: ${group.members.length}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupChatScreen(group: group),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddGroupDialog(
              onGroupCreated: (groupName, members) {
                setState(() {
                  groups.add(WhatsAppGroup(
                    groupName: groupName,
                    members: members,
                  ));
                });
              },
            ),
          );
        },
      ),
    );
  }
}

class GroupChatScreen extends StatelessWidget {
  final WhatsAppGroup group;

  GroupChatScreen({required this.group});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(group.groupName),
      ),
      body: Center(
        child: Text('Group Chat Screen'),
      ),
    );
  }
}

class AddGroupDialog extends StatefulWidget {
  final Function(String, List<String>) onGroupCreated;

  AddGroupDialog({required this.onGroupCreated});

  @override
  _AddGroupDialogState createState() => _AddGroupDialogState();
}

class _AddGroupDialogState extends State<AddGroupDialog> {
  String groupName = '';
  List<String> members = [];

  void addMember(String memberName) {
    setState(() {
      members.add(memberName);
    });
  }

  void removeMember(String memberName) {
    setState(() {
      members.remove(memberName);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Create Group'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            decoration: InputDecoration(
              labelText: 'Group Name',
            ),
            onChanged: (value) {
              setState(() {
                groupName = value;
              });
            },
          ),
          SizedBox(height: 16.0),
          Text('Members:'),
          SizedBox(height: 8.0),
          ListView.builder(
            shrinkWrap: true,
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              return ListTile(
                title: Text(member),
                trailing: IconButton(
                  icon: Icon(Icons.remove),
                  onPressed: () {
                    removeMember(member);
                  },
                ),
              );
            },
          ),
          SizedBox(height: 8.0),
          TextField(
            decoration: InputDecoration(
              labelText: 'Add Member',
            ),
            onSubmitted: (value) {
              addMember(value);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          child: Text('Cancel'),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        TextButton(
          child: Text('Create'),
          onPressed: () {
            widget.onGroupCreated(groupName, members);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: WhatsAppGroupScreen(),
  ));
}
 */
