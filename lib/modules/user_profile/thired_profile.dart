import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/home/post_info.dart';
import '../../common/constants.dart';
import '../../models/groups_model.dart';
import '../groups/group_messaging_screan.dart';
import '../photo_screen_viewer.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'following_list_screen.dart';

class ThirdProfile extends StatelessWidget {
  const ThirdProfile({super.key});

  @override
  Widget build(BuildContext context) {
    ProfileCubit.get(context).showProfile(uId.toString());
    ProfileCubit.get(context).getUserData(uId.toString());
    return BlocConsumer<ProfileCubit, ProfileStates>(
      listener: (context, state) {
        if (state is UserProfileInitialState) {}
      },
      builder: (context, state) {
        return DefaultTabController(
          initialIndex: 0,
          length: 3,
          child: ConditionalBuilder(
            condition: ProfileCubit.get(context).user != null,
            builder: (context) => Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.keyboard_arrow_left),
                  iconSize: 35,
                ),
                title: Text('${currentUser?.uIdKey}'),
                actions: [
                  IconButton(
                    onPressed: () {
                      ProfileCubit.get(context)
                          .editUserProfileScreen(currentUser?.uId, context);
                    },
                    icon: const Icon(
                      Icons.edit,
                    ),
                  ),
                ],
              ),
              body: NestedScrollView(
                headerSliverBuilder:
                    (BuildContext context, bool innerBoxIsScrolled) {
                  return [
                    SliverToBoxAdapter(
                      child: Container(
                        child: Column(
                          children: [
                            Container(
                              height: 260,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Align(
                                    alignment: Alignment.topCenter,
                                    child: InkWell(
                                      onTap: () {
                                        navigateTo(
                                          context,
                                          PhotoScreenViewer(
                                            image: ProfileCubit.get(context)
                                                .user!
                                                .cover,
                                          ),
                                        );
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        height: 200,
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.only(
                                            bottomLeft: Radius.circular(15),
                                            bottomRight: Radius.circular(15),
                                          ),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                                "${ProfileCubit.get(context).user?.cover}"),
                                            alignment: Alignment.topCenter,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        clipBehavior:
                                            Clip.antiAliasWithSaveLayer,
                                        // child: const Image(
                                        //   image: AssetImage("assets/images/post5.jpg"),
                                        //   fit: BoxFit.cover,
                                        //   height: 200,
                                        //   width: double.infinity,
                                        //   matchTextDirection: true,
                                      ),
                                    ),
                                  ),
                                  CircleAvatar(
                                    radius: 66,
                                    backgroundColor: Colors.black,
                                    child: InkWell(
                                      onTap: () {
                                        navigateTo(
                                          context,
                                          PhotoScreenViewer(
                                            image: ProfileCubit.get(context)
                                                .user!
                                                .image,
                                          ),
                                        );
                                      },
                                      child: CircleAvatar(
                                        radius: 60.0,
                                        backgroundImage: NetworkImage(
                                            "${ProfileCubit.get(context).user!.image}"),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              "${ProfileCubit.get(context).user?.name}",
                              style: const TextStyle(
                                fontSize: 20,
                              ),
                            ),
                            ProfileCubit.get(context).isInRead
                                ? GestureDetector(
                                    onTap: () {
                                      ProfileCubit.get(context).readability();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        "${ProfileCubit.get(context).user?.bio}",
                                        style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      ProfileCubit.get(context).readability();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        "${ProfileCubit.get(context).user?.bio}",
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                            const SizedBox(
                              height: 10,
                            ),
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                    color: Colors.purple,
                                    width: 1,
                                  ),
                                  bottom: BorderSide(
                                    color: Colors.purple,
                                    width: 1,
                                  ),
                                  left: BorderSide(
                                    color: Colors.purple,
                                    width: 1,
                                  ),
                                  right: BorderSide(
                                    color: Colors.purple,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      child: Column(
                                        children: [
                                          Text(
                                            '${ProfileCubit.get(context).user!.following.length.toString()}',
                                            // "${userModel?.following.length.toString() ?? 0}",
                                            style:
                                                const TextStyle(fontSize: 18),
                                          ),
                                          const Text('Following'),
                                        ],
                                      ),
                                      onTap: () {
                                        ProfileCubit.get(context)
                                            .getCurrentUserFollowingData(
                                                id: uId.toString())
                                            .whenComplete(() {
                                          navigateTo(
                                              context,
                                              FollowingListScreen(
                                                followingList:
                                                    ProfileCubit.get(context)
                                                        .userFollowingModel,
                                                follow: true,
                                              ));
                                        });
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      child: Column(
                                        children: [
                                          Text(
                                            '${ProfileCubit.get(context).user!.followers.length.toString()}',
                                            // "${userModel?.followers.length.toString() ?? 0}",
                                            style:
                                                const TextStyle(fontSize: 18),
                                          ),
                                          const Text('Followers'),
                                        ],
                                      ),
                                      onTap: () {
                                        ProfileCubit.get(context)
                                            .getCurrentUserFollowingData(
                                                id: uId.toString())
                                            .whenComplete(() {
                                          navigateTo(
                                              context,
                                              FollowingListScreen(
                                                followingList:
                                                    ProfileCubit.get(context)
                                                        .userFollowersModel,
                                                follow: false,
                                              ));
                                        });
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      child: Column(
                                        children: [
                                          Text(
                                            '${ProfileCubit.get(context).user!.postsList.length.toString()}',
                                            style: TextStyle(fontSize: 18),
                                          ),
                                          Text('Posts'),
                                        ],
                                      ),
                                      onTap: () {},
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ];
                },
                body: Column(
                  children: [
                    TabBar(
                      padding: EdgeInsets.all(10),
                      unselectedLabelColor: Colors.grey,
                      labelColor: Colors.blueAccent,
                      tabs: [
                        Text('Posts'),
                        Text('Groups'),
                        Text('Saved'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 2.0,
                              mainAxisSpacing: 2.0,
                            ),
                            itemCount:
                                ProfileCubit.get(context).userPosts.length,
                            itemBuilder: (context, index) {
                              // PostModel model = PostModel.fromJson(snapshot
                              //     .data!
                              //     .docs[index] as Map<String, dynamic>?);
                              return ConditionalBuilder(
                                  condition: ProfileCubit.get(context)
                                      .userPosts
                                      .isNotEmpty,
                                  builder: (context) {
                                    return InkWell(
                                      onTap: () {
                                        navigateTo(
                                            context,
                                            PostInfoScreen(
                                              model: ProfileCubit.get(context)
                                                  .userPosts[index],
                                              turn: false,
                                            ));
                                        // showMenu(
                                        //     context: context,
                                        //     position: RelativeRect.fromLTRB(
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .width /
                                        //           3,
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .height /
                                        //           2.5,
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .width /
                                        //           2,
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .height /
                                        //           2,
                                        //     ),
                                        //     items: [
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Show Your Cover Image',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Remove Your Cover Image',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Edit Your Cover Image ',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Download Your Cover Image ',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //     ]);
                                      },
                                      child: CachedNetworkImage(
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                        imageUrl: ProfileCubit.get(context)
                                            .userPosts[index]
                                            .postImage,
                                        placeholder: (context, url) =>
                                            const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                      ),
                                    );
                                  },
                                  fallback: (context) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  });
                            },
                          ),
                          ListView.separated(
                            shrinkWrap: true,
                            itemBuilder: (context, index) => ConditionalBuilder(
                              condition: ProfileCubit.get(context)
                                  .usersGroups
                                  .isNotEmpty,
                              builder: (context) => buildGroupItem(
                                context,
                                ProfileCubit.get(context).usersGroups[index],
                              ),
                              fallback: (context) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            separatorBuilder: (context, index) =>
                                const SizedBox(
                              height: 16.0,
                            ),
                            itemCount:
                                ProfileCubit.get(context).usersGroups.length,
                          ),
                          GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 2.0,
                              mainAxisSpacing: 2.0,
                            ),
                            itemCount:
                                ProfileCubit.get(context).userSavedPosts.length,
                            itemBuilder: (context, index) {
                              // PostModel user = PostModel.fromJson(snapshot
                              //     .data!
                              //     .docs[index] as Map<String, dynamic>?);
                              return ConditionalBuilder(
                                  condition: ProfileCubit.get(context)
                                      .userSavedPosts
                                      .isNotEmpty,
                                  builder: (context) {
                                    return InkWell(
                                      onTap: () {
                                        navigateTo(
                                            context,
                                            PostInfoScreen(
                                              model: ProfileCubit.get(context)
                                                  .userSavedPosts[index],
                                              turn: false,
                                            ));
                                        // showMenu(
                                        //     context: context,
                                        //     position: RelativeRect.fromLTRB(
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .width /
                                        //           3,
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .height /
                                        //           2.5,
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .width /
                                        //           2,
                                        //       MediaQuery.of(context)
                                        //               .size
                                        //               .height /
                                        //           2,
                                        //     ),
                                        //     items: [
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Show Your Cover Image',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Remove Your Cover Image',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Edit Your Cover Image ',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //       PopupMenuItem(
                                        //         child: Text(
                                        //           'Download Your Cover Image ',
                                        //           style: TextStyle(
                                        //             color:
                                        //                 context.theme.langColor,
                                        //           ),
                                        //         ),
                                        //         onTap: () {},
                                        //       ),
                                        //     ]);
                                      },
                                      child: CachedNetworkImage(
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                        imageUrl: ProfileCubit.get(context)
                                            .userSavedPosts[index]
                                            .postImage,
                                        placeholder: (context, url) =>
                                            const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                      ),
                                    );
                                  },
                                  fallback: (context) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  });
                            },
                          ),
                        ],
                      ),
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

  Widget buildGroupItem(
    BuildContext context,
    GroupsModel model,
  ) {
    return InkWell(
      onTap: () {
        navigateTo(
            context,
            GroupMessagingScreen(
              model: model,
            ));
      },
      child: Container(
        padding: EdgeInsets.all(10),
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
                color: context.theme.backgroundColor!.withOpacity(0.5),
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
