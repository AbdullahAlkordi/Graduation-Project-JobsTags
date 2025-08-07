import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/tags_model.dart';
import 'package:jobstags/modules/groups/cubit/cubit.dart';
import 'package:jobstags/modules/tags/cubit/cubit.dart';
import 'package:jobstags/modules/tags/cubit/state.dart';

import '../../common/components.dart';
import '../home/post_info.dart';

class TagRelatedData extends StatelessWidget {
  const TagRelatedData({super.key, required this.tagsModel});

  final TagsModel tagsModel;

// tab bar 3 posts groups questions

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TagsCubit, TagsStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                ),
              ),
              title: const Text('Tag Related Data'),
            ),
            body: NestedScrollView(
              headerSliverBuilder:
                  (BuildContext context, bool innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (tagsModel.tagImage != 'no image selected')
                            Container(
                              width: 150,
                              height: 200,
                              decoration: BoxDecoration(
                                color: Colors.purple,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              child: CachedNetworkImage(
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                imageUrl: tagsModel.tagImage,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              ),
                            ),
                          const SizedBox(
                            width: 15,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      tagsModel.tagId,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 22,
                                        color: context.theme.greyColor,
                                        overflow: TextOverflow.clip,
                                      ),
                                    ),
                                    Text(
                                      tagsModel.category,
                                      maxLines: 2,
                                      style: TextStyle(
                                        color: context.theme.greyColor,
                                        overflow: TextOverflow.clip,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 40,
                                ),
                                Card(
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 22,
                                      backgroundColor: context.theme.greyColor,
                                      backgroundImage:
                                          NetworkImage(tagsModel.creatorImage),
                                    ),
                                    title: Text(
                                      tagsModel.creatorName,
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: context.theme.greyColor,
                                        overflow: TextOverflow.clip,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Used For ${tagsModel.usedTimes.toString()}, Times',
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: context.theme.greyColor,
                                        overflow: TextOverflow.clip,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ];
              },
              body: Column(
                children: [
                  TabBar(
                      padding: const EdgeInsets.all(10),
                      unselectedLabelColor: context.theme.greyColor,
                      tabs: const [
                        Tab(
                          text: 'Posts',
                        ),
                        Tab(
                          text: 'Questions',
                        ),
                      ]),
                  Expanded(
                    child: TabBarView(children: [
                      GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 2.0,
                          mainAxisSpacing: 2.0,
                        ),
                        itemBuilder: (context, index) {
                          return ConditionalBuilder(
                              condition:
                                  TagsCubit.get(context).posts.isNotEmpty,
                              builder: (context) {
                                return InkWell(
                                  onTap: () {
                                    navigateTo(
                                        context,
                                        PostInfoScreen(
                                          model: TagsCubit.get(context)
                                              .posts[index],
                                          turn: false,
                                        ));
                                  },
                                  child: CachedNetworkImage(
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    imageUrl: TagsCubit.get(context)
                                        .posts[index]
                                        .postImage,
                                    placeholder: (context, url) => const Center(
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
                        itemCount: TagsCubit.get(context).posts.length,
                      ),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) => InkWell(
                          onTap: () {
                            GroupsCubit.get(context).openQuestionAnswersScreen(
                              question: TagsCubit.get(context).questions[index],
                              context: context,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20.0),
                            child: Column(
                              children: [
                                ListTile(
                                  title: Text(
                                    TagsCubit.get(context)
                                        .questions[index]
                                        .senderName,
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: context.theme.blueColor,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  leading: CircleAvatar(
                                    radius: 22,
                                    backgroundColor: Colors.blueAccent,
                                    backgroundImage: NetworkImage(
                                        TagsCubit.get(context)
                                            .questions[index]
                                            .senderImage),
                                  ),
                                  subtitle: Text(
                                    TagsCubit.get(context)
                                        .questions[index]
                                        .title,
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: context.theme.greyColor,
                                        overflow: TextOverflow.clip),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        TagsCubit.get(context)
                                            .questions[index]
                                            .answers
                                            .length
                                            .toString(),
                                        style: TextStyle(
                                          color: context.theme.greyColor,
                                          overflow: TextOverflow.clip,
                                        ),
                                      ),
                                      Text(
                                        'Answers',
                                        style: TextStyle(
                                          color: context.theme.greyColor,
                                          overflow: TextOverflow.clip,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      if (TagsCubit.get(context)
                                              .questions[index]
                                              .image !=
                                          'no image selected')
                                        Container(
                                          width: 150,
                                          height: 200,
                                          decoration: BoxDecoration(
                                            color: Colors.purple,
                                            borderRadius:
                                                BorderRadius.circular(15),
                                          ),
                                          clipBehavior:
                                              Clip.antiAliasWithSaveLayer,
                                          child: CachedNetworkImage(
                                            width: double.infinity,
                                            height: double.infinity,
                                            fit: BoxFit.cover,
                                            imageUrl: TagsCubit.get(context)
                                                .questions[index]
                                                .image,
                                            placeholder: (context, url) =>
                                                const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                        ),
                                      const SizedBox(
                                        width: 15,
                                      ),
                                      Expanded(
                                        child: Text(
                                          TagsCubit.get(context)
                                              .questions[index]
                                              .content,
                                          maxLines: 7,
                                          style: TextStyle(
                                              color: context.theme.greyColor,
                                              overflow: TextOverflow.clip),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(),
                                const SizedBox(
                                  height: 10,
                                ),
                                Wrap(
                                  spacing: 8.0,
                                  runSpacing: 8.0,
                                  children: TagsCubit.get(context)
                                      .questions[index]
                                      .tags
                                      .map((tag) => quesTagItem(
                                            tag: tag,
                                            context: context,
                                          ))
                                      .toList(),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                        separatorBuilder: (context, index) => const SizedBox(
                          height: 10,
                        ),
                        itemCount: TagsCubit.get(context).questions.length,
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget quesTagItem({
    required String tag,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: () {
        TagsCubit.get(context).openTagRelatedScreen(id: tag, context: context);
      },
      child: Chip(
        deleteIconColor: Colors.red,
        label: Text(
          tag,
          style: const TextStyle(
            color: Colors.blueAccent,
          ),
        ),
      ),
    );
  }
}
