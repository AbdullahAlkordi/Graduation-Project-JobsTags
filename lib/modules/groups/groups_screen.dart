import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/groups_model.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'new_group_select_members.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              navigateTo(context, const NewGroupSelectMembers());
            },
            child: const Icon(Icons.add),
          ),
          body: DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  unselectedLabelColor: Colors.grey,
                  splashFactory: NoSplash.splashFactory,
                  padding: EdgeInsets.all(5),
                  tabs: [
                    Text('Groups'),
                    Text('Discover'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) =>
                                  buildGroupItem(
                                    context,
                                    GroupsCubit
                                        .get(context)
                                        .userGroups[index],
                                  ),
                              separatorBuilder: (context, index) =>
                              const SizedBox(
                                height: 16.0,
                              ),
                              itemCount:
                              GroupsCubit
                                  .get(context)
                                  .userGroups
                                  .length,
                            ),
                            const SizedBox(
                              height: 16.0,
                            ),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return buildGroupItem(
                                  context,
                                  GroupsCubit
                                      .get(context)
                                      .groups[index],
                                );
                              },
                              separatorBuilder: (context, index) =>
                              const SizedBox(
                                height: 16.0,
                              ),
                              itemCount: GroupsCubit
                                  .get(context)
                                  .groups
                                  .length,
                            ),
                            const SizedBox(
                              height: 16.0,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  InkWell buildGroupItem(BuildContext context,
      GroupsModel model,) {
    return InkWell(
      onTap: () {
        GroupsCubit.get(context).openGroup(context: context, model: model);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 5),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                  image: DecorationImage(
                    image: NetworkImage(model.image),
                    alignment: Alignment.topCenter,
                    fit: BoxFit.cover,
                  ),
                ),
                clipBehavior: Clip.antiAliasWithSaveLayer,
                // child: const Image(
                //   image: AssetImage("assets/images/post5.jpg"),
                //   fit: BoxFit.cover,
                //   height: 200,
                //   width: double.infinity,
                //   matchTextDirection: true,
              ),
            ),
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15)),
                color: context.theme.backgroundColor!.withOpacity(0.7),
                border: Border.all(color: Colors.grey),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Text(
                        '${model.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          overflow: TextOverflow.ellipsis,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${model.discribtion}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          overflow: TextOverflow.ellipsis,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      '${model.members.length.toString()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        overflow: TextOverflow.ellipsis,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
