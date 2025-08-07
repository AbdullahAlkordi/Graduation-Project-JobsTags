import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/question_model.dart';
import 'package:jobstags/modules/groups/group_add_new_members.dart';
import 'package:jobstags/modules/groups/list_of_group_media.dart';
import 'package:jobstags/modules/groups/members_popup_menu.dart';
import 'package:jobstags/modules/groups/question_answers_screen.dart';
import 'package:popover/popover.dart';

import '../../common/constants.dart';
import '../../models/group_members.dart';
import '../../models/groups_model.dart';
import '../../models/user_model.dart';
import '../photo_screen_viewer.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'groups_settings.dart';
import 'list_of_group_users.dart';

class GroupInfoScreen extends StatelessWidget {
  const GroupInfoScreen({
    super.key,
    required this.groupModel,
    required this.memberIsAdmin,
  });

  final GroupsModel groupModel;
  final bool memberIsAdmin;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
            title: const Text('Group Info'),
            actions: const [
              Icon(Icons.more_vert_outlined),
              SizedBox(
                height: 10,
                width: 10,
              ),
            ],
          ),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            shrinkWrap: true,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      InkWell(
                        child: Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(15)),
                            color: context.theme.greyBackground,
                          ),
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          child: CachedNetworkImage(
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            imageUrl: groupModel.image,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                        onTap: () {
                          navigateTo(
                            context,
                            PhotoScreenViewer(
                              image: groupModel.image,
                            ),
                          );
                        },
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${groupModel.name}',
                                maxLines: 1,
                                softWrap: true,
                                textAlign: TextAlign.start,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: context.theme.greenColor,
                                ),
                              ),
                              Text(
                                '${groupModel.discribtion}',
                                maxLines: 3,
                                softWrap: true,
                                textAlign: TextAlign.start,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () {
                              GroupsCubit.get(context).openGroup(
                                  context: context, model: groupModel);
                            },
                            icon: Icon(
                              Icons.mark_unread_chat_alt_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (GroupsCubit.get(context).mediaQuestions.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Text(
                          'Shared Media',
                          style: TextStyle(
                              fontSize: 18, color: context.theme.greenColor),
                        ),
                        if (GroupsCubit.get(context).mediaQuestions.length > 5)
                          Spacer(),
                        if (GroupsCubit.get(context).mediaQuestions.length > 5)
                          TextButton(
                            onPressed: () {
                              navigateTo(context, AllGroupSharedMedia());
                            },
                            child: Text('See all...'),
                          ),
                      ],
                    ),
                  ),
                ),
              if (GroupsCubit.get(context).mediaQuestions.isNotEmpty)
                SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    childCount: GroupsCubit.get(context).mediaQuestions.length,
                    (context, index) {
                      var message =
                          GroupsCubit.get(context).mediaQuestions[index];
                      // if (message.image == 'no image selected') {
                      //   index = index - 2;
                      //   return Container();
                      // }
                      return buildMediaQuestion(context, index);
                    },
                    semanticIndexOffset: 40,
                  ),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    crossAxisSpacing: 2.0,
                    mainAxisSpacing: 2.0,
                    maxCrossAxisExtent: 110,
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Text(
                        'Group Members ${GroupsCubit.get(context).groupMembers.length}',
                        style: TextStyle(
                            fontSize: 18, color: context.theme.greenColor),
                      ),
                      if (GroupsCubit.get(context).groupMembers.length > 5)
                        Spacer(),
                      if (GroupsCubit.get(context).groupMembers.length > 5)
                        TextButton(
                          onPressed: () {
                            navigateTo(
                                context,
                                AllGroupUsers(
                                  groupModel: groupModel,
                                  memberIsAdmin: memberIsAdmin,
                                ));
                          },
                          child: Text('See all...'),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: InkWell(
                    onTap: () {
                      GroupsCubit.get(context).moveIntoAddMembersScreen(
                        groupID: groupModel.groupID,
                        context: context,
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          20,
                        ),
                      ),
                      child: const Row(
                        children: [
                          CircleAvatar(
                            child: Icon(Icons.person_add_alt_1),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text('Add Members ...'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return memberListItem(
                      context: context,
                      model: GroupsCubit.get(context).groupMembers[index],
                      index: index,
                    );
                  },
                  addRepaintBoundaries: false,
                  addSemanticIndexes: false,
                  addAutomaticKeepAlives: false,
                  semanticIndexOffset: 5,
                  childCount: GroupsCubit.get(context).groupMembers.length > 5
                      ? 5
                      : GroupsCubit.get(context).groupMembers.length,
                ),
              ),
              if (groupModel.visible)
                SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: EdgeInsets.all(15),
                      width: double.infinity,
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      decoration: BoxDecoration(
                        color: context.theme.greenColor,
                        borderRadius: BorderRadiusDirectional.circular(22),
                      ),
                      child: MaterialButton(
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        onPressed: () {
                          navigateTo(
                              context,
                              GroupsSettings(
                                model: groupModel,
                              ));
                        },
                        child: Row(
                          children: [
                            SizedBox(
                              width: 15,
                            ),
                            Icon(Icons.settings),
                            SizedBox(
                              width: 15,
                            ),
                            Text(
                              'Settings',
                              style: TextStyle(
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else if (groupModel.members.contains(currentUser!.uId))
                for (final id in GroupsCubit.get(context).groupMembers)
                  if (id.userID == uId && id.isAdmin)
                    SliverToBoxAdapter(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: EdgeInsets.all(15),
                          width: double.infinity,
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          decoration: BoxDecoration(
                            color: context.theme.greenColor,
                            borderRadius: BorderRadiusDirectional.circular(22),
                          ),
                          child: MaterialButton(
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            onPressed: () {
                              navigateTo(
                                  context,
                                  GroupsSettings(
                                    model: groupModel,
                                  ));
                            },
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 15,
                                ),
                                Icon(Icons.settings),
                                SizedBox(
                                  width: 15,
                                ),
                                Text(
                                  'Settings',
                                  style: TextStyle(
                                    fontSize: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

              // else
              //   if ()
              //     SliverToBoxAdapter(
              //       child: Align(
              //         alignment: Alignment.bottomCenter,
              //         child: Container(
              //           margin: EdgeInsets.all(15),
              //           width: double.infinity,
              //           clipBehavior: Clip.antiAliasWithSaveLayer,
              //           decoration: BoxDecoration(
              //             color: context.theme.greenColor,
              //             borderRadius: BorderRadiusDirectional.circular(22),
              //           ),
              //           child: MaterialButton(
              //             clipBehavior: Clip.antiAliasWithSaveLayer,
              //             onPressed: () {
              //               navigateTo(
              //                   context,
              //                   GroupsSettings(
              //                     model: groupModel,
              //                   ));
              //             },
              //             child: Row(
              //               children: [
              //                 SizedBox(
              //                   width: 15,
              //                 ),
              //                 Icon(Icons.settings),
              //                 SizedBox(
              //                   width: 15,
              //                 ),
              //                 Text(
              //                   'Settings',
              //                   style: TextStyle(
              //                     fontSize: 22,
              //                   ),
              //                 ),
              //               ],
              //             ),
              //           ),
              //         ),
              //       ),
              //     ),

              SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: EdgeInsets.all(15),
                    width: double.infinity,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    decoration: BoxDecoration(
                      color: context.theme.greenColor,
                      borderRadius: BorderRadiusDirectional.circular(22),
                    ),
                    child: MaterialButton(
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      onPressed: () {},
                      child: Row(
                        children: [
                          SizedBox(
                            width: 15,
                          ),
                          Icon(Icons.output),
                          SizedBox(
                            width: 15,
                          ),
                          groupModel.members.contains(currentUser!.uId)
                              ? InkWell(
                                  child: const Text(
                                    'Leave Group',
                                    style: TextStyle(
                                      fontSize: 22,
                                    ),
                                  ),
                                  onTap: () {
                                    showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                              title: const Text(
                                                  'Are you sure ?? '),
                                              actions: [
                                                MaterialButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                    groupModel.members.remove(
                                                        currentUser!.uId);
                                                    GroupsCubit.get(context)
                                                        .leaveGroup(
                                                            groupID: groupModel
                                                                .groupID,
                                                            memberId:
                                                                uId.toString());
                                                  },
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  child: const Text(' Yes '),
                                                ),
                                                MaterialButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  child: const Text(' No '),
                                                ),
                                              ],
                                            ));
                                  },
                                )
                              : InkWell(
                                  child: const Text(
                                    'Join Group',
                                    style: TextStyle(
                                      fontSize: 22,
                                    ),
                                  ),
                                  onTap: () {
                                    GroupsCubit.get(context).getGroupMembers(
                                        groupId: groupModel.groupID);
                                    groupModel.members.add(uId);
                                    GroupsCubit.get(context).joinToGroup(
                                      groupID: groupModel.groupID,
                                      memberId: currentUser!.uId,
                                      memberName: currentUser!.name,
                                      memberImage: currentUser!.image,
                                      memberBio: currentUser!.bio,
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildMediaQuestion(BuildContext context, int index) {
    return Container(
      // height: 100,
      // width: 100,
      margin: EdgeInsets.all(10),
      color: Colors.red,
      child: InkWell(
        onTap: () {
          GroupsCubit.get(context).openQuestionAnswersScreen(
              question: GroupsCubit.get(context).mediaQuestions[index],
              context: context);
        },
        child: CachedNetworkImage(
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          imageUrl: GroupsCubit.get(context).mediaQuestions[index].image,
          placeholder: (context, url) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorWidget: (context, url, error) => const Icon(Icons.error_outline),
        ),
      ),
    );
  }

/*
CustomScrollView(
            physics: BouncingScrollPhysics(),
            shrinkWrap: true,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      InkWell(
                        child: Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Icon(Icons.add_a_photo),
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                        ),
                        onTap: () {},
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      Text(
                        'Group Name',
                        maxLines: 1,
                        softWrap: true,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Group NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboGroup NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboGroup NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboGroup NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboard_arrow_left),iconSize: 35,))',
                        maxLines: 3,
                        softWrap: true,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Text('Shared Media'),
              ),
              SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  childCount: 10,
                  (context, index) {
                    return Container(
                      height: 100,
                      width: 100,
                      color: Colors.red,
                    );
                  },
                  semanticIndexOffset: 30,
                ),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  crossAxisSpacing: 2.0,
                  mainAxisSpacing: 2.0,
                  maxCrossAxisExtent: 90,
                ),
              ),
              SliverToBoxAdapter(
                child: Text('Group Members'),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return selectUsersToAdd(
                      context: context,
                      model: GroupsCubit.get(context).users[index],
                      index: index,
                    );
                  },
                  childCount: GroupsCubit.get(context).users.length,
                ),
              ),
              // SliverFillRemaining(child: ),
            ],
          ),



BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
            title: const Text('Group Info'),
            actions: const [
              Icon(Icons.more_vert_outlined),
              SizedBox(
                height: 10,
                width: 10,
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    InkWell(
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Icon(Icons.add_a_photo),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                      ),
                      onTap: () {},
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    Text(
                      'Group Name',
                      maxLines: 1,
                      softWrap: true,
                      textAlign: TextAlign.start,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Group NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboGroup NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboGroup NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboGroup NameAppBar(leading: IconButton(onPressed: () {},icon: const Icon(Icons.keyboard_arrow_left),iconSize: 35,))',
                      maxLines: 3,
                      softWrap: true,
                      textAlign: TextAlign.start,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: GridView.builder(
                  itemCount: 10,
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    return Container(
                      height: 100,
                      width: 100,
                      color: Colors.red,
                    );
                  },
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    crossAxisSpacing: 2.0,
                    mainAxisSpacing: 2.0,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    return selectUsersToAdd(
                      context: context,
                      model: GroupsCubit.get(context).users[index],
                      index: index,
                    );
                  },
                  separatorBuilder: (context, index) => const SizedBox(
                    height: 10,
                  ),
                  itemCount: GroupsCubit.get(context).users.length,
                ),
              ),
            ],
          ),
        );
      },
    )
 */
  Widget memberListItem({
    required MembersModel model,
    required index,
    required BuildContext context,
  }) {
    // GroupsCubit.get(context).showSelectedUserProfile(model.userID, context);
    return InkWell(
      onTap: () {
        showMenu(
            context: context,
            position: RelativeRect.fromLTRB(
              MediaQuery.of(context).size.width / 3,
              MediaQuery.of(context).size.height / 2.5,
              MediaQuery.of(context).size.width / 2,
              MediaQuery.of(context).size.height / 2,
            ),
            items: [
              if (groupModel.auotherUID != model.userID)
                if (memberIsAdmin)
                  for (final id in GroupsCubit.get(context).groupMembers)
                    if (id.userID == uId && id.isAdmin)
                      PopupMenuItem(
                        child: Text(
                          'Set ${model.userName} As Admin',
                          style: TextStyle(color: context.theme.greyColor),
                        ),
                        onTap: () {
                          GroupsCubit.get(context).setAsAdmin(
                              member: model, groupID: groupModel.groupID);
                        },
                      ),
              if (groupModel.auotherUID != model.userID)
                if (memberIsAdmin)
                  for (final id in GroupsCubit.get(context).groupMembers)
                    if (id.userID == uId && id.isAdmin)
                      PopupMenuItem(
                        child: Text(
                          'Set ${model.userName} As Not Admin',
                          style: TextStyle(color: context.theme.greyColor),
                        ),
                        onTap: () {
                          GroupsCubit.get(context).setAsNotAdmin(
                              member: model, groupID: groupModel.groupID);
                        },
                      ),
              PopupMenuItem(
                child: Text(
                  'Show ${model.userName} Profile ',
                  style: TextStyle(color: context.theme.greyColor),
                ),
                onTap: () {
                  GroupsCubit.get(context)
                      .showSelectedUserProfile(model.userID, context);
                },
              ),
              if (model.userID != uId)
                if (!currentUser!.following.contains(model.userID))
                  PopupMenuItem(
                    child: Text(
                      'Follow ${model.userName} ',
                      style: TextStyle(color: context.theme.greyColor),
                    ),
                    onTap: () {
                      // if (currentUser!.following.contains(model.userID)) {
                      //   currentUser!.following.remove(model.userID);
                      // } else {
                      //   currentUser!.following.add(model.userID);
                      // }
                      GroupsCubit.get(context)
                          .tryToAddFollow(uId, model.userID);
                    },
                  ),
              if (model.userID != uId)
                if (currentUser!.following.contains(model.userID))
                  PopupMenuItem(
                    child: Text(
                      'UnFollow ${model.userName} ',
                      style: TextStyle(color: context.theme.greyColor),
                    ),
                    onTap: () {
                      // if (currentUser!.following.contains(model.userID)) {
                      //   currentUser!.following.remove(model.userID);
                      // } else {
                      //   currentUser!.following.add(model.userID);
                      // }
                      GroupsCubit.get(context)
                          .tryToAddFollow(uId, model.userID);
                    },
                  ),
              PopupMenuItem(
                child: Text(
                  'Start Chatting with ${model.userName}',
                  style: TextStyle(color: context.theme.greyColor),
                ),
                onTap: () {
                  GroupsCubit.get(context).startChattingWithSelectedUser(
                      userId: model.userID, context: context);
                },
              ),
              for (final id in GroupsCubit.get(context).groupMembers)
                if (id.userID == uId && id.isAdmin)
                  PopupMenuItem(
                    child: Text(
                      'Remove ${model.userName} From Group',
                      style: TextStyle(color: context.theme.greyColor),
                    ),
                    onTap: () {
                      showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                                title: const Text('Are you sure ?? '),
                                actions: [
                                  MaterialButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      groupModel.members.remove(model);
                                      GroupsCubit.get(context).leaveGroup(
                                          groupID: groupModel.groupID,
                                          memberId: model.userID);
                                    },
                                    padding: const EdgeInsets.all(8),
                                    child: const Text(' Yes '),
                                  ),
                                  MaterialButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    padding: const EdgeInsets.all(8),
                                    child: const Text(' No '),
                                  ),
                                ],
                              ));
                    },
                  ),
            ]);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              20,
            ),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: 5.0,
                      ),
                      child: Container(
                        width: 70.0,
                        height: 70.0,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            40,
                          ),
                          image: DecorationImage(
                            image: NetworkImage(
                              model.userImage,
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                width: 20.0,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(
                      height: 10.0,
                    ),
                    Text(
                      model.userBio,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (model.userID != uId)
                if (!currentUser!.following.contains(model.userID))
                  InkWell(
                    onTap: () {
                      // currentUser!.following.add(model.userID);
                      // GroupsCubit.get(context).addFollow(id: model.userID);
                      GroupsCubit.get(context)
                          .tryToAddFollow(uId, model.userID);
                    },
                    child: Container(
                      margin: EdgeInsets.all(10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.blue[700],
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: Colors.grey,
                          width: 1.5,
                        ),
                      ),
                      child: const Text('   Follow   '),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
