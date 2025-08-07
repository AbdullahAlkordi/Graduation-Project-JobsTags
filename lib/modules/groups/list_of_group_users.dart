import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import '../../common/constants.dart';
import '../../models/group_members.dart';
import '../../models/groups_model.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class AllGroupUsers extends StatelessWidget {
  const AllGroupUsers(
      {super.key, required this.groupModel, required this.memberIsAdmin});

  final GroupsModel groupModel;
  final bool memberIsAdmin;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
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
            title: TextFormField(
              decoration: InputDecoration(
                hintText: 'search',
                suffixIcon: IconButton(
                  icon: Icon(Icons.search_rounded),
                  onPressed: () {},
                ),
              ),
            ),
          ),
          body: CustomScrollView(
            physics: BouncingScrollPhysics(),
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return selectUsersToAdd(
                      context: context,
                      model: GroupsCubit.get(context).groupMembers[index],
                      index: index,
                    );
                  },
                  addRepaintBoundaries: false,
                  addSemanticIndexes: false,
                  addAutomaticKeepAlives: false,
                  semanticIndexOffset: 5,
                  childCount: GroupsCubit.get(context).groupMembers.length,
                ),
              ),
              // SliverToBoxAdapter(
              //   child: Column(
              //     children: [
              //       Expanded(
              //         child: ListView.builder(
              //           physics: const BouncingScrollPhysics(),
              //           itemBuilder: (context, index) {
              //             return selectUsersToAdd(
              //               context: context,
              //               model: GroupsCubit.get(context).groupMembers[index],
              //               index: index,
              //             );
              //           },
              //           shrinkWrap: true,
              //           itemCount: GroupsCubit.get(context).groupMembers.length,
              //         ),
              //       ),
              //     ],
              //   ),
              // )
            ],
          ),
        );
      },
    );
  }

  Widget selectUsersToAdd({
    required MembersModel model,
    required index,
    required BuildContext context,
  }) {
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
