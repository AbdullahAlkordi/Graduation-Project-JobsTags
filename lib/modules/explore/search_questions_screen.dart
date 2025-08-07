import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import '../groups/cubit/cubit.dart';
import '../tags/cubit/cubit.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SearchQuestionsScreen extends StatelessWidget {
  const SearchQuestionsScreen({super.key});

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
                ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return InkWell(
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
                                      ),
                                      clipBehavior: Clip.antiAliasWithSaveLayer,
                                      child: CachedNetworkImage(
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                        imageUrl: SearchCubit.get(context)
                                            .questions[index]
                                            .image,
                                        placeholder: (context, url) =>
                                            const Center(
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
                    );
                  },
                  separatorBuilder: (context, index) => const SizedBox(
                    height: 10,
                    child: Divider(),
                  ),
                  itemCount: SearchCubit.get(context).questions.length,
                ),
              ],
            ));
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
