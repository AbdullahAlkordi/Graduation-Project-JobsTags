import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/posts_model.dart';
import 'package:jobstags/modules/send_post/edit_post.dart';
import '../../common/constants.dart';
import '../../models/comments_model.dart';
import '../../shared/network/local/bloc_provider/cubit.dart';
import '../../shared/network/local/bloc_provider/states.dart';
import '../photo_screen_viewer.dart';
import '../tags/cubit/cubit.dart';

class PostInfoScreen extends StatelessWidget {
  const PostInfoScreen({super.key, required this.model, required this.turn});

  final PostModel model;
  final bool turn;

  @override
  Widget build(BuildContext context) {
    if (turn) {
      AppHomeCubit.get(
        context,
      ).gettingSelectedUserInfo(model.uIdKey, context, model);
    }
    return BlocConsumer<AppHomeCubit, AppHomeStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        TextEditingController commentController = TextEditingController();
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
            titleSpacing: 0,
            title: const Text('POST INFO'),
          ),
          body: ConditionalBuilder(
            condition:
                AppHomeCubit.get(context).posts.length > 0 &&
                currentUser != null,
            builder: (context) => SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Card(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    elevation: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              AppHomeCubit.get(context).gettingSelectedUserInfo(
                                model.uIdKey,
                                context,
                                model,
                              );
                            },
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 25.0,
                                  backgroundImage: NetworkImage(
                                    '${model.image} ',
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              "${model.userName} ",
                                              style: const TextStyle(
                                                overflow: TextOverflow.ellipsis,
                                                height: 1.3,
                                              ),
                                              maxLines: 1,
                                              softWrap: true,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        "${model.date} ${model.time}",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          height: 1.4,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 15),
                                if (model.uIdKey != uId &&
                                    currentUser!.following.contains(
                                          model.uIdKey,
                                        ) ==
                                        false)
                                  InkWell(
                                    onTap: () {
                                      AppHomeCubit.get(
                                        context,
                                      ).tryToAddFollow(uId, model.uIdKey);
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.all(10),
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
                                if (model.uIdKey == uId)
                                  IconButton(
                                    onPressed: () {
                                      showMenu(
                                        context: context,
                                        position: RelativeRect.fromLTRB(
                                          MediaQuery.of(context).size.width / 2,
                                          MediaQuery.of(context).size.height /
                                              2,
                                          MediaQuery.of(context).size.width / 2,
                                          MediaQuery.of(context).size.height /
                                              2,
                                        ),
                                        items: [
                                          PopupMenuItem(
                                            child: Text(
                                              'Edit This Post ',
                                              style: TextStyle(
                                                color: context.theme.langColor,
                                              ),
                                            ),
                                            onTap: () {
                                              navigateTo(
                                                context,
                                                EditPostScreen(post: model),
                                              );
                                            },
                                          ),
                                          PopupMenuItem(
                                            child: Text(
                                              'Delete This Post',
                                              style: TextStyle(
                                                color: context.theme.langColor,
                                              ),
                                            ),
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: const Text(
                                                    'Are you sure ?? ',
                                                  ),
                                                  actions: [
                                                    MaterialButton(
                                                      onPressed: () {
                                                        AppHomeCubit.get(
                                                          context,
                                                        ).deleteUserPost(
                                                          model.postID,
                                                        );
                                                        Navigator.of(
                                                          context,
                                                        ).pop();
                                                        Navigator.of(
                                                          context,
                                                        ).pop();
                                                      },
                                                      padding:
                                                          const EdgeInsets.all(
                                                            8,
                                                          ),
                                                      child: const Text(
                                                        ' Yes ',
                                                      ),
                                                    ),
                                                    MaterialButton(
                                                      onPressed: () {
                                                        Navigator.of(
                                                          context,
                                                        ).pop();
                                                      },
                                                      padding:
                                                          const EdgeInsets.all(
                                                            8,
                                                          ),
                                                      child: const Text(' No '),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                    icon: const Icon(Icons.more_vert_outlined),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Container(
                              width: double.infinity,
                              height: 1.0,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              children: [
                                if (model.text.length > 2)
                                  Text(
                                    '${model.text} ',
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (model.text.length > 2)
                            const SizedBox(height: 13.0),
                          if (model.tags.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8.0,
                                  runSpacing: 8.0,
                                  children: model.tags
                                      .map(
                                        (tag) =>
                                            tagItem(tag: tag, context: context),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                          if (model.postImage != "no image selected")
                            InkWell(
                              child: Container(
                                height: 300,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: CachedNetworkImage(
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  imageUrl: model.postImage,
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
                                  PhotoScreenViewer(image: model.postImage),
                                );
                              },
                            ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                // like the post place in here
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () {},
                                      icon: Icon(
                                        model.likes.contains(uId)
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 20,
                                        color: Colors.red,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${model.likes.length.toString()}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 15),
                                // comments place
                                SafeArea(
                                  child: InkWell(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Icon(
                                          Icons.insert_comment_sharp,
                                          size: 20,
                                          color: Colors.blue[500],
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${model.comments.length.toString() ?? 0}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      showModalBottomSheet(
                                        isScrollControlled: true,
                                        isDismissible: true,
                                        useSafeArea: true,
                                        context: context,
                                        builder: (context) {
                                          AppHomeCubit.get(
                                            context,
                                          ).getComments(postID: model.postID);
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                            child: Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Row(
                                                    children: [
                                                      const SizedBox(width: 20),
                                                      const Text(
                                                        "Comments : ",
                                                        style: TextStyle(
                                                          fontSize: 22,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      IconButton(
                                                        onPressed: () {
                                                          Navigator.pop(
                                                            context,
                                                          );
                                                        },
                                                        icon: const Icon(
                                                          Icons.close_outlined,
                                                        ),
                                                        splashColor:
                                                            Colors.transparent,
                                                        splashRadius: 22,
                                                        iconSize: 22,
                                                        padding:
                                                            EdgeInsets.zero,
                                                        constraints:
                                                            const BoxConstraints(
                                                              minWidth: 40,
                                                            ),
                                                      ),
                                                      const SizedBox(width: 20),
                                                    ],
                                                  ),
                                                  ConditionalBuilder(
                                                    condition:
                                                        model.comments.length >
                                                        0,
                                                    builder: (context) {
                                                      return Expanded(
                                                        child: ListView.separated(
                                                          shrinkWrap: true,
                                                          physics:
                                                              const BouncingScrollPhysics(),
                                                          itemBuilder: (context, index) {
                                                            var comment =
                                                                AppHomeCubit.get(
                                                                  context,
                                                                ).comments[index];
                                                            return commentsUsers(
                                                              comment,
                                                            );
                                                          },
                                                          separatorBuilder:
                                                              (
                                                                context,
                                                                index,
                                                              ) =>
                                                                  const SizedBox(
                                                                    height:
                                                                        16.0,
                                                                  ),
                                                          itemCount:
                                                              AppHomeCubit.get(
                                                                context,
                                                              ).comments.length,
                                                        ),
                                                      );
                                                    },
                                                    fallback: (context) {
                                                      return const Expanded(
                                                        child: Center(
                                                          child: Text(
                                                            'There is no comments',
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                                // end of comments
                                const SizedBox(width: 12),
                                // share button in down below
                                // if (model.postImage != "no image selected")
                                //   AppHomeCubit.get(context).progress == null
                                //       ? IconButton(
                                //           onPressed: () {
                                //             FileDownloader.downloadFile(
                                //               url: model.postImage,
                                //               downloadDestination:
                                //                   DownloadDestinations
                                //                       .publicDownloads,
                                //               onProgress: (name, progress) {
                                //                 AppHomeCubit.get(context)
                                //                     .progress = progress;
                                //               },
                                //               onDownloadRequestIdReceived:
                                //                   (int t) {
                                //                 AppHomeCubit.get(context)
                                //                     .downloadID = t;
                                //               },
                                //               onDownloadError: (error) {
                                //                 showDialog(
                                //                     context: context,
                                //                     builder: (context) =>
                                //                         AlertDialog(
                                //                           icon: const Icon(
                                //                             Icons.error_outline,
                                //                             color: Colors.red,
                                //                           ),
                                //                           title: const Text(
                                //                             'Something Went Wrong !!',
                                //                             style: TextStyle(
                                //                               color: Colors.red,
                                //                             ),
                                //                             textAlign: TextAlign
                                //                                 .center,
                                //                           ),
                                //                           content: Text(
                                //                               error.toString()),
                                //                         ));
                                //                 AppHomeCubit.get(context)
                                //                     .progress = null;
                                //               },
                                //               notificationType:
                                //                   NotificationType.all,
                                //               onDownloadCompleted: (path) {
                                //                 AppHomeCubit.get(context)
                                //                     .progress = null;
                                //               },
                                //             ).timeout(
                                //               const Duration(
                                //                 seconds: 5,
                                //               ),
                                //               onTimeout: () {
                                //                 AppHomeCubit.get(context)
                                //                     .progress = null;
                                //                 if (AppHomeCubit.get(context)
                                //                         .progress !=
                                //                     null) {
                                //                   showDialog(
                                //                       context: context,
                                //                       builder: (context) =>
                                //                           const AlertDialog(
                                //                             icon: Icon(
                                //                               Icons
                                //                                   .error_outline,
                                //                               color: Colors.red,
                                //                             ),
                                //                             title: Text(
                                //                               'Something Went Wrong !!',
                                //                               style: TextStyle(
                                //                                 color:
                                //                                     Colors.red,
                                //                               ),
                                //                             ),
                                //                             content: Text(
                                //                               'Your Connection Had TimeOut !! ',
                                //                               textAlign:
                                //                                   TextAlign
                                //                                       .center,
                                //                             ),
                                //                           ));
                                //                 }
                                //               },
                                //             );
                                //           },
                                //           icon: const Icon(
                                //             Icons.download,
                                //           ),
                                //         )
                                //       : IconButton(
                                //           onPressed: () {
                                //             FileDownloader.cancelDownload(
                                //                 AppHomeCubit.get(context)
                                //                     .downloadID!);
                                //           },
                                //           icon: const Icon(
                                //             Icons.close_outlined,
                                //           ),
                                //         ),
                                const SizedBox(width: 9),
                                const Spacer(),
                                IconButton(
                                  onPressed: () {},
                                  icon: Icon(
                                    model.saved.contains(uId)
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            fallback: (context) =>
                const Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }

  Widget tagItem({required String tag, required BuildContext context}) {
    return InkWell(
      onTap: () {
        TagsCubit.get(context).openTagRelatedScreen(id: tag, context: context);
      },
      child: Chip(
        label: Text(tag, style: const TextStyle(color: Colors.blueAccent)),
      ),
    );
  }

  Widget commentsUsers(CommentsModel model) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          radius: 20.0,
          backgroundImage: NetworkImage('${model.userImage}'),
        ),
        title: Text('${model.userName}'),
        subtitle: Text('${model.comment}'),
        trailing: Text('${model.time}'),
      ),
    );
  }
}
