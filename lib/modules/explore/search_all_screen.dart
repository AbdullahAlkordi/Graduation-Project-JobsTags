import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/groups/cubit/cubit.dart';
import 'package:jobstags/modules/groups/group_messaging_screan.dart';
import 'package:jobstags/modules/groups/question_answers_screen.dart';
import 'package:jobstags/modules/home/post_info.dart';
import 'package:jobstags/modules/user_profile/show_selected_user_screen.dart';
import '../tags/cubit/cubit.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SearchAllScreen extends StatelessWidget {
  const SearchAllScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SearchCubit, SearchStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (SearchCubit.get(context).users.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 15),
                  child: Text(
                    'Users',
                  ),
                ),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    navigateTo(
                        context,
                        UserProfileScreen(
                            id: SearchCubit.get(context).users[index].uId,
                            user: SearchCubit.get(context).users[index]));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: ListTile(
                      title: Text(
                        SearchCubit.get(context).users[index].name,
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
                            SearchCubit.get(context).users[index].image),
                      ),
                      subtitle: Text(
                        SearchCubit.get(context).users[index].bio,
                        maxLines: 2,
                        style: TextStyle(
                            color: context.theme.greyColor,
                            overflow: TextOverflow.clip),
                      ),
                    ),
                  ),
                ),
                separatorBuilder: (context, index) => SizedBox(
                  height: 10,
                ),
                itemCount: SearchCubit.get(context).users.length > 5
                    ? 5
                    : SearchCubit.get(context).users.length,
              ),
              if (SearchCubit.get(context).groups.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 15),
                  child: Text(
                    'Groups',
                  ),
                ),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    navigateTo(
                        context,
                        GroupMessagingScreen(
                            model: SearchCubit.get(context).groups[index]));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: ListTile(
                      title: Text(
                        SearchCubit.get(context).groups[index].name,
                        maxLines: 1,
                        style: TextStyle(
                          color: context.theme.blueColor,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      leading: Container(
                        height: 150,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        child: CachedNetworkImage(
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          imageUrl:
                              SearchCubit.get(context).groups[index].image,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                      subtitle: Text(
                        SearchCubit.get(context).groups[index].discribtion,
                        maxLines: 2,
                        style: TextStyle(
                            color: context.theme.greyColor,
                            overflow: TextOverflow.clip),
                      ),
                    ),
                  ),
                ),
                separatorBuilder: (context, index) => SizedBox(
                  height: 10,
                ),
                itemCount: SearchCubit.get(context).groups.length > 5
                    ? 5
                    : SearchCubit.get(context).groups.length,
              ),
              if (SearchCubit.get(context).posts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 15),
                  child: Text(
                    'Posts',
                  ),
                ),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    navigateTo(
                        context,
                        PostInfoScreen(
                            model: SearchCubit.get(context).posts[index],
                            turn: false));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(
                            SearchCubit.get(context).posts[index].userName,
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
                                SearchCubit.get(context).posts[index].image),
                          ),
                          subtitle: Text(
                            SearchCubit.get(context)
                                .posts[index]
                                .timestamp
                                .toDate()
                                .toString(),
                            maxLines: 1,
                            style: TextStyle(
                                color: context.theme.greyColor,
                                overflow: TextOverflow.clip),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                SearchCubit.get(context).posts[index].text,
                                maxLines: 7,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: context.theme.greyColor,
                                    overflow: TextOverflow.clip),
                              ),
                              if (SearchCubit.get(context)
                                  .posts[index]
                                  .tags
                                  .isNotEmpty)
                                const SizedBox(
                                  height: 10,
                                ),
                              if (SearchCubit.get(context)
                                  .posts[index]
                                  .tags
                                  .isNotEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8.0,
                                      runSpacing: 8.0,
                                      children: SearchCubit.get(context)
                                          .posts[index]
                                          .tags
                                          .map((tag) => quesTagItem(
                                              tag: tag, context: context))
                                          .toList(),
                                    ),
                                  ],
                                ),
                              if (SearchCubit.get(context)
                                      .posts[index]
                                      .postImage !=
                                  'no image selected')
                                Container(
                                  width: double.maxFinite,
                                  height: 350,
                                  decoration: BoxDecoration(
                                    color: Colors.purple,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  clipBehavior: Clip.antiAliasWithSaveLayer,
                                  child: CachedNetworkImage(
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    imageUrl: SearchCubit.get(context)
                                        .posts[index]
                                        .postImage,
                                    placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        const Icon(Icons.error),
                                  ),
                                ),
                              SizedBox(
                                height: 15,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                separatorBuilder: (context, index) => SizedBox(
                  height: 10,
                ),
                itemCount: SearchCubit.get(context).posts.length > 5
                    ? 5
                    : SearchCubit.get(context).posts.length,
              ),
              if (SearchCubit.get(context).questions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 20, top: 15),
                  child: Text(
                    'Questions',
                  ),
                ),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    GroupsCubit.get(context).openQuestionAnswersScreen(
                        question: SearchCubit.get(context).questions[index],
                        context: context);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(
                            SearchCubit.get(context)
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
                                SearchCubit.get(context)
                                    .questions[index]
                                    .senderImage),
                          ),
                          subtitle: Text(
                            SearchCubit.get(context).questions[index].title,
                            maxLines: 1,
                            style: TextStyle(
                                color: context.theme.greyColor,
                                overflow: TextOverflow.clip),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                SearchCubit.get(context)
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
                              if (SearchCubit.get(context)
                                      .questions[index]
                                      .image !=
                                  'no image selected')
                                Container(
                                  width: 150,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.purple,
                                    borderRadius: BorderRadius.circular(15),
                                    image: DecorationImage(
                                      fit: BoxFit.cover,
                                      image: NetworkImage(
                                        SearchCubit.get(context)
                                            .questions[index]
                                            .image,
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(
                                width: 15,
                              ),
                              Expanded(
                                child: Text(
                                  SearchCubit.get(context)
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
                        const SizedBox(
                          height: 10,
                        ),
                        if (SearchCubit.get(context)
                            .questions[index]
                            .tags
                            .isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8.0,
                                runSpacing: 8.0,
                                children: SearchCubit.get(context)
                                    .questions[index]
                                    .tags
                                    .map((tag) => quesTagItem(
                                          tag: tag,
                                          context: context,
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                separatorBuilder: (context, index) => const SizedBox(
                  height: 10,
                  child: Divider(),
                ),
                itemCount: SearchCubit.get(context).questions.length > 5
                    ? 5
                    : SearchCubit.get(context).questions.length,
              ),
            ],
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
