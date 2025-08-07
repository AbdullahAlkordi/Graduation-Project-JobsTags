import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/group_members.dart';
import 'package:jobstags/modules/groups/cubit/cubit.dart';
import '../../models/user_model.dart';
import 'create_group.dart';
import 'cubit/states.dart';

class GroupAddNewMembers extends StatelessWidget {
  const GroupAddNewMembers({
    super.key,
    required this.groupID,
  });

  final String groupID;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              if (GroupsCubit.get(context).list.isNotEmpty) {
                Navigator.of(context).pop();
                GroupsCubit.get(context)
                    .uploadMembersListToDB(groupID: groupID, context: context);
              }
            },
            child: const Icon(Icons.arrow_forward_ios),
          ),
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
                GroupsCubit.get(context).membersModel = [];
                GroupsCubit.get(context).list = [];
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
            title: const Text('Add Users'),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.search_rounded),
                iconSize: 35,
              ),
              const SizedBox(
                width: 10,
              ),
            ],
          ),
          body: Column(
            children: [
              ConditionalBuilder(
                condition: GroupsCubit.get(context).list.isNotEmpty,
                builder: (context) => Expanded(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      var selected = GroupsCubit.get(context).list[index];
                      return selectedUsers(
                          model: selected, index: index, context: context);
                    },
                    separatorBuilder: (context, index) => const SizedBox(
                      width: 10,
                    ),
                    itemCount: GroupsCubit.get(context).list.length,
                  ),
                ),
                fallback: (context) => Container(),
              ),
              Container(
                height: 1,
                color: Colors.blue,
              ),
              Expanded(
                flex: 5,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    var user = GroupsCubit.get(context).users[index];
                    return InkWell(
                      onTap: () {
                        GroupsCubit.get(context).selectGroupNewMembers(
                          newMember: user,
                          context: context,
                        );
                        // GroupsCubit.get(context).selectNewMembersToAdd(
                        //   memberId: user.uId,
                        //   memberName: user.name,
                        //   memberImage: user.image,
                        //   memberBio: user.bio,
                        // );
                      },
                      child: selectUsersToAdd(
                        context: context,
                        model: user,
                        index: index,
                      ),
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
    );
  }

  Widget selectUsersToAdd({
    required UsersModel model,
    required index,
    required context,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            20,
          ),
          color: GroupsCubit.get(context).list.contains(model)
              ? Colors.blue[800]?.withOpacity(0.6)
              : null,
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
                            model.image,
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
                    model.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(
                    height: 10.0,
                  ),
                  Text(
                    model.bio,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget selectedUsers({
    required UsersModel model,
    required index,
    required BuildContext context,
  }) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Container(
        width: 60,
        height: 60,
        child: Column(
          children: [
            Expanded(
              child: CircleAvatar(
                radius: 35,
                backgroundImage: NetworkImage(model.image),
              ),
            ),
            SizedBox(
              height: 8,
            ),
            Expanded(
              child: Text(
                model.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
