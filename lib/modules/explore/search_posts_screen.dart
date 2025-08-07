import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import '../../common/components.dart';
import '../home/post_info.dart';
import '../tags/cubit/cubit.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SearchPostsScreen extends StatelessWidget {
  const SearchPostsScreen({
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
            children: [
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
                                          .map((tag) => tagItem(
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
                itemCount: SearchCubit.get(context).posts.length,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget tagItem({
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
