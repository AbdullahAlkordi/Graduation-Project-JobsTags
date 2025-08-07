import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/components.dart';
import '../../models/groups_model.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class GroupsSettings extends StatelessWidget {
  const GroupsSettings({super.key, required this.model});

  final GroupsModel model;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        TextEditingController groupNameController = TextEditingController();
        TextEditingController groupDescController = TextEditingController();
        groupNameController.text = model.name;
        groupDescController.text = model.discribtion;
        bool searchable = model.searchable;
        bool editable = model.visible;
        var scaffoldKey = GlobalKey<ScaffoldState>();
        File? image = GroupsCubit.get(context).imageFile;

        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
            title: const Text('Group Setting'),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      InkWell(
                        child: image == null
                            ? Container(
                                width: double.infinity,
                                height: 200,
                                decoration: const BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(15)),
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: Image(
                                  image: NetworkImage('${model.image}'),
                                  fit: BoxFit.cover,
                                ),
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
                      SizedBox(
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
                          autofocus: false,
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
                          autofocus: false,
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
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            'visible on search',
                            style: TextStyle(
                              fontSize: 15,
                            ),
                          ),
                          Spacer(),
                          Switch(
                            autofocus: false,
                            value: model.searchable,
                            inactiveTrackColor: Colors.grey,
                            onChanged: (bool value) {
                              GroupsCubit.get(context).chengeButton();
                              searchable = value;
                              model.searchable = value;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            'can users chenge settings',
                            style: TextStyle(
                              fontSize: 15,
                            ),
                          ),
                          Spacer(),
                          Switch(
                            autofocus: false,
                            value: model.visible,
                            inactiveTrackColor: Colors.grey,
                            onChanged: (bool value) {
                              GroupsCubit.get(context).chengeButton();
                              editable = value;
                              model.visible = value;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  Container(
                    alignment: Alignment.bottomCenter,
                    margin: EdgeInsets.all(15),
                    width: double.infinity,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadiusDirectional.circular(22),
                    ),
                    child: GroupsCubit.get(context).updatingSettings
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              Text('updating'),
                            ],
                          )
                        : MaterialButton(
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            onPressed: () {
                              Navigator.of(context).pop();
                              GroupsCubit.get(context).updateGroupOptions(
                                context: context,
                                groupID: model.groupID,
                                image: model.image,
                                name: groupNameController.text.trim(),
                                auotherUID: model.auotherUID,
                                discribtion: groupDescController.text.trim(),
                                searchable: model.searchable,
                                timestamp: model.timestamp,
                                visible: model.visible,
                                oldMembers: model.members,
                                tags: model.tags,
                              );
                            },
                            child: Text(
                              'Save Settings',
                              style: TextStyle(
                                fontSize: 22,
                              ),
                            ),
                          ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
