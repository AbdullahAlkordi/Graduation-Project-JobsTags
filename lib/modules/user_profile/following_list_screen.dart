import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/models/user_model.dart';
import 'package:jobstags/modules/user_profile/show_selected_user_screen.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class FollowingListScreen extends StatelessWidget {
  const FollowingListScreen(
      {super.key, required this.followingList, required this.follow});

  final bool follow;
  final List<FollowModel> followingList;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileStates>(
      listener: (BuildContext context, Object? state) {},
      builder: (BuildContext context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
            title: follow ? Text('Following') : Text('Followers'),
          ),
          body: ConditionalBuilder(
            condition: followingList.isNotEmpty,
            builder: (context) =>
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return followingItem(followingList[index], context);
                          },
                          separatorBuilder: (context, index) =>
                          const SizedBox(
                            height: 16.0,
                          ),
                          itemCount: followingList.length,
                        ),
                        const SizedBox(
                          height: 16.0,
                        ),
                      ],
                    ),
                  ),
                ),
            fallback: (context) =>
            const Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }

  Widget followingItem(FollowModel model, context) =>
      InkWell(
        onTap: () {
          ProfileCubit.get(context).gettingSelectedUserInfo(model.uId, context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                6.0,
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
                              6.0,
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
                      const Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: 5.0,
                        ),
                        child: CircleAvatar(
                          radius: 6.0,
                          backgroundColor: Colors.green,
                        ),
                      )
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
                if (!currentUser!.following.contains(model.uId))
                  InkWell(
                    onTap: () {
                      ProfileCubit.get(context).tryToAddFollow(uId, model.uId);
                      // ProfileCubit.get(context).addFollow(id: model.uId);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.0,
                      ),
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
                  ),
              ],
            ),
          ),
        ),
      );
}
