import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/posts_model.dart';
import 'package:jobstags/modules/home/post_info.dart';
import 'package:jobstags/modules/tags/cubit/cubit.dart';
import '../../common/colors.dart';
import '../../models/comments_model.dart';
import '../../shared/network/local/bloc_provider/cubit.dart';
import '../../shared/network/local/bloc_provider/states.dart';

var formatter = DateFormat.YEAR_MONTH_DAY;
var theDateOfToday =
    "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController commentController = TextEditingController();
    return BlocConsumer<AppHomeCubit, AppHomeStates>(
      listener: (context, state) {
        if (currentUser != null) {}
      },
      builder: (context, state) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, int index) {
                  PostModel model = AppHomeCubit.get(context).posts[index];
                  return InkWell(
                    onTap: () {
                      navigateTo(
                          context,
                          PostInfoScreen(
                            model: model,
                            turn: false,
                          ));
                    },
                    child: Card(
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      elevation: 5,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                navigateTo(
                                    context,
                                    PostInfoScreen(
                                      model: model,
                                      turn: true,
                                    ));
                                // AppHomeCubit.get(context)
                                //     .gettingSelectedUserInfo(
                                //         model.uIdKey, context, model,
                                //         inHome: true);
                              },
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 25.0,
                                    backgroundColor:
                                        context.theme.greyBackground,
                                    backgroundImage: NetworkImage(model.image),
                                  ),
                                  const SizedBox(
                                    width: 15,
                                  ),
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  height: 1.3,
                                                ),
                                                maxLines: 1,
                                                softWrap: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 5,
                                        ),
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
                                  const SizedBox(
                                    width: 15,
                                  ),
                                  if (currentUser != null && uId != null)
                                    if (model.uIdKey != uId &&
                                        currentUser!.following
                                                .contains(model.uIdKey) ==
                                            false)
                                      InkWell(
                                        onTap: () {
                                          AppHomeCubit.get(context)
                                              .tryToAddFollow(
                                            uId,
                                            model.uIdKey,
                                          );
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.all(10),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: Colors.blue[700],
                                            borderRadius:
                                                BorderRadius.circular(7),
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
                              const SizedBox(
                                height: 13.0,
                              ),
                            if (model.tags.length > 0)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8.0,
                                    runSpacing: 8.0,
                                    children: model.tags
                                        .map((tag) =>
                                            tagItem(tag: tag, context: context))
                                        .toList(),
                                  ),
                                ],
                              ),
                            if (model.postImage != "no image selected")
                              Container(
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
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  // like the post place in here
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          if (model.likes.contains(uId)) {
                                            model.likes.remove(uId);
                                          } else {
                                            model.likes.add(uId);
                                          }
                                          AppHomeCubit.get(context)
                                              .tryToSetLike(
                                                  selectedPostId: model.postID,
                                                  time: TimeOfDay.now()
                                                      .format(context)
                                                      .toString(),
                                                  isLiked: model.likes
                                                      .contains(uId));
                                        },
                                        icon: Icon(
                                          model.likes.contains(uId)
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          // AppHomeCubit.get(context)
                                          //     .toggelLikeButton(index: index),
                                          size: 20,
                                          color: Colors.red,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 3,
                                      ),
                                      Text(
                                        '${model.likes.length.toString() ?? 0}',
                                        // '${AppHomeCubit.get(context).likesLength[index] ?? 0}',
                                        // "${AppHomeCubit.get(context).likes.length}",
                                        style: const TextStyle(
                                          fontSize: 13,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    width: 15,
                                  ),
                                  // comments place
                                  SafeArea(
                                    child: InkWell(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Icon(
                                            Icons.insert_comment_sharp,
                                            size: 20,
                                            color: Colors.blue[500],
                                          ),
                                          const SizedBox(
                                            width: 3,
                                          ),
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
                                              AppHomeCubit.get(context)
                                                  .getComments(
                                                      postID: model.postID);
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 10,
                                                ),
                                                child: Center(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          const SizedBox(
                                                            width: 20,
                                                          ),
                                                          const Text(
                                                            "Comments : ",
                                                            style: TextStyle(
                                                                fontSize: 22,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500),
                                                          ),
                                                          IconButton(
                                                            onPressed: () {
                                                              Navigator.pop(
                                                                  context);
                                                            },
                                                            icon: const Icon(Icons
                                                                .close_outlined),
                                                            splashColor: Colors
                                                                .transparent,
                                                            splashRadius: 22,
                                                            iconSize: 22,
                                                            padding:
                                                                EdgeInsets.zero,
                                                            constraints:
                                                                const BoxConstraints(
                                                              minWidth: 40,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 20,
                                                          ),
                                                        ],
                                                      ),
                                                      ConditionalBuilder(
                                                          condition: model
                                                                  .comments
                                                                  .length >
                                                              0,
                                                          builder: (context) {
                                                            return Expanded(
                                                              child: ListView
                                                                  .separated(
                                                                shrinkWrap:
                                                                    true,
                                                                physics:
                                                                    const BouncingScrollPhysics(),
                                                                itemBuilder:
                                                                    (context,
                                                                        index) {
                                                                  var comment =
                                                                      AppHomeCubit.get(
                                                                              context)
                                                                          .comments[index];
                                                                  return commentsUsers(
                                                                    comment,
                                                                  );
                                                                },
                                                                separatorBuilder:
                                                                    (context,
                                                                            index) =>
                                                                        const SizedBox(
                                                                  height: 16.0,
                                                                ),
                                                                itemCount:
                                                                    AppHomeCubit.get(
                                                                            context)
                                                                        .comments
                                                                        .length,
                                                              ),
                                                            );
                                                          },
                                                          fallback: (context) {
                                                            return const Expanded(
                                                              child: Center(
                                                                child: Text(
                                                                    'There is no comments'),
                                                              ),
                                                            );
                                                          }),
                                                      Padding(
                                                        padding: EdgeInsetsDirectional.only(
                                                            bottom:
                                                                MediaQuery.of(
                                                                        context)
                                                                    .viewInsets
                                                                    .bottom),
                                                        child: Container(
                                                          clipBehavior: Clip
                                                              .antiAliasWithSaveLayer,
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        20),
                                                            border: Border.all(
                                                              color:
                                                                  Colors.green,
                                                              width: 1.5,
                                                            ),
                                                          ),
                                                          child: Row(
                                                            children: [
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              CircleAvatar(
                                                                radius: 20.0,
                                                                backgroundImage:
                                                                    NetworkImage(
                                                                        '${currentUser?.image}'),
                                                              ),
                                                              const SizedBox(
                                                                width: 15,
                                                              ),
                                                              Expanded(
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsetsDirectional
                                                                          .only(
                                                                    start: 15,
                                                                    end: 15,
                                                                  ),
                                                                  child:
                                                                      TextFormField(
                                                                    maxLines: 3,
                                                                    minLines: 1,
                                                                    scribbleEnabled:
                                                                        true,
                                                                    keyboardType:
                                                                        TextInputType
                                                                            .multiline,
                                                                    textInputAction:
                                                                        TextInputAction
                                                                            .newline,
                                                                    enableInteractiveSelection:
                                                                        true,
                                                                    controller:
                                                                        commentController,
                                                                    decoration:
                                                                        const InputDecoration(
                                                                      border: InputBorder
                                                                          .none,
                                                                      hintText:
                                                                          ' Write A Comment ..... ',
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              IconButton(
                                                                onPressed: () {
                                                                  AppHomeCubit.get(
                                                                          context)
                                                                      .sendComment(
                                                                    context,
                                                                    userCommentId:
                                                                        currentUser!
                                                                            .uId,
                                                                    userName:
                                                                        currentUser!
                                                                            .name,
                                                                    userImage:
                                                                        currentUser!
                                                                            .image,
                                                                    comment: commentController
                                                                        .text
                                                                        .trim(),
                                                                    postId: model
                                                                        .postID,
                                                                    index:
                                                                        index,
                                                                  );
                                                                  commentController
                                                                      .clear();
                                                                },
                                                                icon: const Icon(
                                                                    Icons.send),
                                                              ),
                                                              // TextFormField(
                                                              //   keyboardType: TextInputType.text,
                                                              //   controller: TextEditingController(),
                                                              //   onTap: (){},
                                                              //   decoration: InputDecoration(
                                                              //     hintText: 'write a comment',
                                                              //   ),
                                                              // ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            });
                                      },
                                    ),
                                  ),
                                  // end of comments
                                  const SizedBox(
                                    width: 12,
                                  ),
                                  // // share button in down below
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
                                  //                             Icons
                                  //                                 .error_outline,
                                  //                             color: Colors.red,
                                  //                           ),
                                  //                           title: const Text(
                                  //                             'Something Went Wrong !!',
                                  //                             style: TextStyle(
                                  //                               color:
                                  //                                   Colors.red,
                                  //                             ),
                                  //                             textAlign:
                                  //                                 TextAlign
                                  //                                     .center,
                                  //                           ),
                                  //                           content: Text(error
                                  //                               .toString()),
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
                                  //                               color:
                                  //                                   Colors.red,
                                  //                             ),
                                  //                             title: Text(
                                  //                               'Something Went Wrong !!',
                                  //                               style:
                                  //                                   TextStyle(
                                  //                                 color: Colors
                                  //                                     .red,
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
                                  const SizedBox(
                                    width: 9,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    onPressed: () {
                                      AppHomeCubit.get(context)
                                          .addPostToSavedListOfUser(
                                        postID: model.postID,
                                        image: model.postImage ?? '  ',
                                        text: model.text ?? ' hi ',
                                        index: index,
                                        saverId: uId,
                                      );
                                    },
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
                            // Row(
                            //   children: [
                            //     Expanded(
                            //       child: InkWell(
                            //         child: Row(
                            //           children: [
                            //             CircleAvatar(
                            //               radius: 20.0,
                            //               backgroundImage:
                            //                   NetworkImage('${currentUser?.image}'),
                            //             ),
                            //             const SizedBox(
                            //               width: 15,
                            //             ),
                            //             Expanded(
                            //               child: Padding(
                            //                 padding: const EdgeInsetsDirectional.only(
                            //                   start: 15,
                            //                   end: 15,
                            //                 ),
                            //                 child: TextFormField(
                            //                   maxLines: 2,
                            //                   minLines: 1,
                            //                   keyboardType: TextInputType.multiline,
                            //                   textInputAction: TextInputAction.newline,
                            //                   enableInteractiveSelection: true,
                            //                   controller: commentController,
                            //                   decoration: const InputDecoration(
                            //                     border: InputBorder.none,
                            //                     hintText: ' Write A Comment ..... ',
                            //                   ),
                            //                 ),
                            //               ),
                            //             ),
                            //           ],
                            //         ),
                            //       ),
                            //     ),
                            //     IconButton(
                            //       onPressed: () {},
                            //       icon: const Icon(Icons.send),
                            //     ),
                            //     InkWell(
                            //       child: Row(
                            //         children: [
                            //           IconButton(
                            //             onPressed: () {
                            //               AppHomeCubit.get(context).optionsLikePost(
                            //                   selectedPostId: model.postID,
                            //                   time:
                            //                       TimeOfDay.now().format(context).toString());
                            //             },
                            //             icon: const Icon(Icons.favorite),
                            //             iconSize: 22,
                            //             color: Colors.red,
                            //           ),
                            //         ],
                            //       ),
                            //       onTap: () {},
                            //     ),
                            //
                            //     // TextFormField(
                            //     //   keyboardType: TextInputType.text,
                            //     //   controller: TextEditingController(),
                            //     //   onTap: (){},
                            //     //   decoration: InputDecoration(
                            //     //     hintText: 'write a comment',
                            //     //   ),
                            //     // ),
                            //   ],
                            // ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                itemCount: AppHomeCubit.get(context).posts.length,
                separatorBuilder: (context, index) => const SizedBox(
                  height: 10,
                ),
              ),
              const SizedBox(
                height: 8,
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
        label: Text(
          tag,
          style: const TextStyle(
            color: Colors.blueAccent,
          ),
        ),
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
        title: Text(
          '${model.userName}',
          style: const TextStyle(color: colors.purpleLight),
        ),
        subtitle: Text(
          '${model.comment}',
          style: const TextStyle(color: colors.greenDark),
        ),
        trailing: Text(
          '${model.time}',
          style: const TextStyle(color: colors.greyBackgroundLight),
        ),
      ),
    );
  }

// Widget buildPostItem(PostModel model, context, index) => InkWell(
//       onTap: () {
//         navigateTo(
//             context,
//             PostInfoScreen(
//               model: model,
//             ));
//       },
//       child: Card(
//         clipBehavior: Clip.antiAliasWithSaveLayer,
//         elevation: 5,
//         margin: const EdgeInsets.symmetric(
//           horizontal: 8.0,
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Column(
//             children: [
//               GestureDetector(
//                 onTap: () {
//                   AppHomeCubit.get(context)
//                       .gettingSelectedUserInfo(model.uId, context);
//                 },
//                 child: Row(
//                   children: [
//                     CircleAvatar(
//                       radius: 25.0,
//                       backgroundImage: NetworkImage('${model.image} '),
//                     ),
//                     const SizedBox(
//                       width: 15,
//                     ),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Text(
//                                 "${model.userName} ",
//                                 style: const TextStyle(
//                                   height: 1.3,
//                                 ),
//                               ),
//                               const SizedBox(
//                                 width: 5.0,
//                               ),
//                               Icon(
//                                 Icons.check_circle,
//                                 color: Colors.blue[700],
//                                 size: 16.0,
//                               ),
//                             ],
//                           ),
//                           Text(
//                             "${model.date} ${model.time}",
//                             style: const TextStyle(
//                               fontSize: 12,
//                               height: 1.4,
//                               color: Colors.grey,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(
//                       width: 15,
//                     ),
//                     IconButton(
//                       onPressed: () {},
//                       icon: const Icon(
//                         Icons.more_horiz_outlined,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//                 child: Container(
//                   width: double.infinity,
//                   height: 1.0,
//                   color: Colors.grey,
//                 ),
//               ),
//               SizedBox(
//                 width: double.infinity,
//                 child: Wrap(
//                   children: [
//                     Text(
//                       '${model.text} ',
//                       maxLines: 3,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         height: 1.4,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(
//                 height: 5.0,
//               ),
//               const SizedBox(
//                 height: 8.0,
//               ),
//               if (model.postImage != "no image selected")
//                 Container(
//                   height: 300,
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(5),
//                     image: DecorationImage(
//                       image: NetworkImage('${model.postImage} '),
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                 ),
//               Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: InkWell(
//                         child: Row(
//                           children: [
//                             const Icon(
//                               Icons.favorite,
//                               size: 18,
//                               color: Colors.red,
//                             ),
//                             Text(
//                               // "${AppHomeCubit.get(context).postLikes[index]}",
//                               "${AppHomeCubit.get(context).likes.length}",
//                               style: const TextStyle(
//                                 fontSize: 13,
//                               ),
//                             ),
//                           ],
//                         ),
//                         onTap: () {},
//                       ),
//                     ),
//                     Expanded(
//                       child: InkWell(
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.end,
//                           children: [
//                             Icon(
//                               Icons.insert_comment_sharp,
//                               size: 18,
//                               color: Colors.blue[500],
//                             ),
//                             Text(
//                               "${AppHomeCubit.get(context).posts.length}  comments",
//                               style: const TextStyle(
//                                 fontSize: 13,
//                               ),
//                             ),
//                           ],
//                         ),
//                         onTap: () {},
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//                 child: Container(
//                   width: double.infinity,
//                   height: 1.0,
//                   color: Colors.grey,
//                 ),
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                     child: InkWell(
//                       child: Row(
//                         children: [
//                           CircleAvatar(
//                             radius: 20.0,
//                             backgroundImage:
//                                 NetworkImage('${currentUser?.image}'),
//                           ),
//                           const SizedBox(
//                             width: 15,
//                           ),
//                           const Text(
//                             'write a comment ...',
//                             style: TextStyle(
//                               color: Colors.grey,
//                               fontSize: 13,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   InkWell(
//                     child: Row(
//                       children: [
//                         IconButton(
//                           onPressed: () {
//                             // AppHomeCubit.get(context).addPostLike(
//                             //     AppHomeCubit
//                             //         .get(context)
//                             //         .postsIds[index],
//                             //     context);
//                             // AppHomeCubit.get(context).optionsLikePost(
//                             //     AppHomeCubit.get(context).postsIds[index],
//                             //     context);
//                           },
//                           icon: const Icon(Icons.favorite),
//                           iconSize: 22,
//                           color: Colors.red,
//                         ),
//                       ],
//                     ),
//                     onTap: () {},
//                   ),
//                   InkWell(
//                     child: const Row(
//                       children: [
//                         Icon(Icons.share_outlined),
//                         Text(
//                           "Share",
//                         ),
//                       ],
//                     ),
//                     onTap: () {},
//                   ),
//                   // TextFormField(
//                   //   keyboardType: TextInputType.text,
//                   //   controller: TextEditingController(),
//                   //   onTap: (){},
//                   //   decoration: InputDecoration(
//                   //     hintText: 'write a comment',
//                   //   ),
//                   // ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
}
/*

SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    width: double.infinity,
                    child: Card(
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      elevation: 10,
                      margin: const EdgeInsets.all(8.0),
                      child: Stack(
                        alignment: AlignmentDirectional.bottomCenter,
                        children: [
                          const Image(
                            image: AssetImage("assets/images/post.jpg"),
                            fit: BoxFit.cover,
                            height: 200,
                            width: double.infinity,
                          ),
                          Container(
                            alignment: Alignment.topCenter,
                            padding: const EdgeInsets.all(8.0),
                            width: double.infinity,
                            color: Theme.of(context).colorScheme.onSecondary,
                            child: Text(
                              "i`ll try put inside this post",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                overflow: TextOverflow.ellipsis,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) => buildPostItem(
                      AppHomeCubit.get(context).posts[index],
                      context, index,
                      // AppHomeCubit.get(context).postsIds[index]
                    ),
                    itemCount: AppHomeCubit.get(context).posts.length,
                    separatorBuilder: (context, index) => SizedBox(
                      height: 10,
                    ),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  // StreamBuilder(
                  //     stream: AppHomeCubit.get(context).stream, builder: {}),
                ],
              ),
            );
 */
/*
 Builder(
      builder: (context) {
        AppHomeCubit.get(context).getPosts();
        return BlocConsumer<AppHomeCubit, AppHomeStates>(
          listener: (context, state) {
            // TODO: implement listener
          },
          builder: (context, state) {
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  width: double.infinity,
                  child: Card(
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    elevation: 10,
                    margin: const EdgeInsets.all(8.0),
                    child: Stack(
                      alignment: AlignmentDirectional.bottomCenter,
                      children: [
                        const Image(
                          image: AssetImage("assets/images/post.jpg"),
                          fit: BoxFit.cover,
                          height: 200,
                          width: double.infinity,
                        ),
                        Container(
                          alignment: Alignment.topCenter,
                          padding: const EdgeInsets.all(8.0),
                          width: double.infinity,
                          color: Theme
                              .of(context)
                              .colorScheme
                              .onSecondary,
                          child: Text(
                            "i`ll try put inside this post",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              overflow: TextOverflow.ellipsis,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                /*
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) => buildPostItem(
                    AppHomeCubit.get(context).posts[index],
                    context, index,
                    // AppHomeCubit.get(context).postsIds[index]
                  ),
                  itemCount: AppHomeCubit.get(context).posts.length,
                  separatorBuilder: (context, index) => SizedBox(
                    height: 10,
                  ),
                ),
                */
                Expanded(
                    child: StreamBuilder(
                        stream: FirebaseFirestore.instance
                            .collection("posts")
                            .orderBy('date', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          snapshot.data!.docs.forEach((element) {
                            AppHomeCubit
                                .get(context)
                                .posts
                                .add(PostModel.fromJson(element.data()));
                          });
                          return Expanded(
                              child: ListView.builder(

                                itemCount: AppHomeCubit
                                    .get(context)
                                    .posts
                                    .length,
                                physics: BouncingScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  return buildPostItem(
                                      AppHomeCubit
                                          .get(context)
                                          .posts[index],
                                      context,
                                      index);
                                },
                              ));
                        }
                    )),
                const SizedBox(
                  height: 8,
                ),
              ],
            );
            /*
            return ConditionalBuilder(
              condition: AppHomeCubit.get(context).posts.length > 0 &&
                  currentUser != null,
              builder: (context) => SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      width: double.infinity,
                      child: Card(
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        elevation: 10,
                        margin: const EdgeInsets.all(8.0),
                        child: Stack(
                          alignment: AlignmentDirectional.bottomCenter,
                          children: [
                            const Image(
                              image: AssetImage("assets/images/post.jpg"),
                              fit: BoxFit.cover,
                              height: 200,
                              width: double.infinity,
                            ),
                            Container(
                              alignment: Alignment.topCenter,
                              padding: const EdgeInsets.all(8.0),
                              width: double.infinity,
                              color: Theme.of(context).colorScheme.onSecondary,
                              child: Text(
                                "i`ll try put inside this post",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  overflow: TextOverflow.ellipsis,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) => buildPostItem(
                        AppHomeCubit.get(context).posts[index],
                        context, index,
                        // AppHomeCubit.get(context).postsIds[index]
                      ),
                      itemCount: AppHomeCubit.get(context).posts.length,
                      separatorBuilder: (context, index) => SizedBox(
                        height: 10,
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                  ],
                ),
              ),
              fallback: (context) => Center(child: CircularProgressIndicator()),
            );
            */
          },
        );
      },
    );
 */
// Container(
//   padding: const EdgeInsets.symmetric(horizontal: 8.0),
//   width: double.infinity,
//   child: Card(
//     clipBehavior: Clip.antiAliasWithSaveLayer,
//     elevation: 10,
//     margin: const EdgeInsets.all(8.0),
//     child: Stack(
//       alignment: AlignmentDirectional.bottomCenter,
//       children: [
//         const Image(
//           image: AssetImage("assets/images/post.jpg"),
//           fit: BoxFit.cover,
//           height: 200,
//           width: double.infinity,
//         ),
//         Container(
//           alignment: Alignment.topCenter,
//           padding: const EdgeInsets.all(8.0),
//           width: double.infinity,
//           color: Theme.of(context).colorScheme.onSecondary,
//           child: const Text(
//             "i`ll try put inside this post",
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               overflow: TextOverflow.ellipsis,
//               fontSize: 16,
//             ),
//           ),
//         ),
//       ],
//     ),
//   ),
// ),
