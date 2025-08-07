import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/messages_model.dart';
import 'package:jobstags/models/user_model.dart';
import '../../common/components.dart';
import '../photo_screen_viewer.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'package:flutter/foundation.dart' as foundation;

class MessagingScreen extends StatelessWidget {
  const MessagingScreen({super.key, required this.id, required this.model});

  final String id;
  final UsersModel model;

  @override
  Widget build(BuildContext context) {
    ScrollController? scrollController;
    TextEditingController messageController = TextEditingController();
    FocusNode focusNode = FocusNode();

    return BlocConsumer<MessagingCubit, MessagingStates>(
      listener: (context, state) {
        if (state is OpeningUserChatScreenState) {
          MessagingCubit.get(context).getMessages(receiverId: id);
          scrollController = ScrollController();
        }
      },
      builder: (context, state) {
        ScrollController scrollController = ScrollController();
        var scaffoldKey = GlobalKey<ScaffoldState>();
        var FormKey = GlobalKey<FormState>();
        final _scrollController = ScrollController();
        focusNode.addListener(() {
          if (focusNode.hasFocus) {
            MessagingCubit.get(context).emojiShowing = false;
          }
        });
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            titleSpacing: 0,
            title: GestureDetector(
              onTap: () {
                MessagingCubit.get(context)
                    .gettingSelectedUserInfo(model.uId, context);
                focusNode.unfocus();
              },
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22.0,
                    backgroundColor: context.theme.greyBackground,
                    backgroundImage: NetworkImage(model.image),
                  ),
                  const SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              model.name,
                              style: const TextStyle(
                                height: 1.3,
                                fontSize: 18,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(
                              width: 5.0,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.more_vert_outlined),
                iconSize: 35,
              ),
              const SizedBox(
                width: 10,
              ),
            ],
            leading: IconButton(
              onPressed: () {
                if (messageController.text.isNotEmpty) {
                  messageController.clear();
                  FocusScope.of(context).unfocus();
                  Navigator.pop(context);
                  focusNode.unfocus();
                } else {
                  FocusScope.of(context).unfocus();
                  Navigator.pop(context);
                  focusNode.unfocus();
                }
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
          ),
          body: Form(
            key: FormKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ConditionalBuilder(
                  condition: MessagingCubit.get(context).messages.isNotEmpty,
                  fallback: (context) => const Expanded(
                    child: Center(
                        child: Text(
                      "There are no messages yet",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    )),
                  ),
                  builder: (context) => Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        var message =
                            MessagingCubit.get(context).messages[index];
                        if (uId == message.sender) {
                          return buildSentMessage(message, context);
                        }
                        return buildReceivedMessage(message, context);
                      },
                      itemCount: MessagingCubit.get(context).messages.length,
                    ),
                  ),
                ),
                Container(
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.green,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          focusNode.unfocus();

                          showEditOptions(
                              scaffoldKey: scaffoldKey,
                              openCamera: () {
                                MessagingCubit.get(context).getImageFromCamera(
                                  id: id,
                                  context: context,
                                  text: messageController.text,
                                );
                              },
                              openGallery: () {
                                MessagingCubit.get(context).getImageFromGallery(
                                  id: id,
                                  context: context,
                                  text: messageController.text,
                                );
                              })?.closed;
                        },
                        icon: const Icon(Icons.camera),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 15,
                            end: 15,
                          ),
                          child: TextFormField(
                            focusNode: focusNode,
                            scribbleEnabled: true,
                            maxLines: 3,
                            minLines: 1,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            enableInteractiveSelection: true,
                            controller: messageController,
                            scrollPhysics: const ScrollPhysics(),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Send Message',
                            ),
                            validator: (value) {
                              if (messageController.text.isEmpty) {
                                return "you can not send empty message";
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      // IconButton(
                      //   onPressed: () {
                      //     if (MessagingCubit.get(context).emojiShowing) {
                      //     } else {
                      //       focusNode.requestFocus();
                      //     }
                      //     MessagingCubit.get(context).toggleEmojiPicker();
                      //     focusNode.canRequestFocus = false;
                      //   },
                      //   icon: MessagingCubit.get(context).emojiShowing
                      //       ? Icon(Icons.keyboard_alt_outlined)
                      //       : Icon(Icons.emoji_emotions_outlined),
                      // ),
                      IconButton(
                        onPressed: () {
                          if (FormKey.currentState!.validate()) {
                            if (MessagingCubit.get(context)
                                    .userChats
                                    .contains(model) ==
                                false) {
                              MessagingCubit.get(context).userChats.add(model);
                            }
                            MessagingCubit.get(context).sendMessage(
                              receiverId: id,
                              context: context,
                              message: messageController.text,
                              sentImage: 'no image selected',
                            );
                            focusNode.requestFocus();
                            messageController.clear();
                          }
                        },
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
                Offstage(
                  offstage: !MessagingCubit.get(context).emojiShowing,
                  child: EmojiPicker(
                    onEmojiSelected: (category, emoji) {
                      messageController.text =
                          '${messageController.text}' + '${emoji.emoji}';
                    },
                    textEditingController: messageController,
                    scrollController: _scrollController,
                    config: Config(
                      height: 256,
                      checkPlatformCompatibility: true,
                      emojiViewConfig: EmojiViewConfig(
                        columns: 7,
                        backgroundColor: Colors.grey,
                        recentsLimit: 20,
                        replaceEmojiOnLimitExceed: true,
                        // Issue: https://github.com/flutter/flutter/issues/28894
                        emojiSizeMax: 28 *
                            (foundation.defaultTargetPlatform ==
                                    TargetPlatform.android
                                ? 1.2
                                : 1.0),
                      ),
                      // swapCategoryAndBottomBar: true,
                      skinToneConfig: const SkinToneConfig(),
                      categoryViewConfig: const CategoryViewConfig(),
                      bottomActionBarConfig: const BottomActionBarConfig(),
                      searchViewConfig: const SearchViewConfig(),
                    ),
                  ),
                ),
                // Container(
                //   clipBehavior: Clip.antiAliasWithSaveLayer,
                //   decoration: BoxDecoration(
                //     borderRadius: BorderRadius.circular(20),
                //     border: Border.all(
                //       color: Colors.green,
                //       width: 1.5,
                //     ),
                //   ),
                //   child: Row(
                //     children: [
                //       IconButton(
                //         onPressed: () {
                //           focusNode.unfocus();
                //           showEditOptions(
                //               scaffoldKey: scaffoldKey,
                //               openCamera: () {
                //                 MessagingCubit.get(context)
                //                     .getImageFromCamera(
                //                   id: id,
                //                   context: context,
                //                   text: messageController.text,
                //                 );
                //               },
                //               openGallery: () {
                //                 MessagingCubit.get(context)
                //                     .getImageFromGallery(
                //                   id: id,
                //                   context: context,
                //                   text: messageController.text,
                //                 );
                //               })?.closed;
                //         },
                //         icon: const Icon(Icons.camera),
                //       ),
                //       Expanded(
                //         child: Padding(
                //           padding: const EdgeInsetsDirectional.only(
                //             start: 15,
                //             end: 15,
                //           ),
                //           child: TextFormField(
                //             autofocus: false,
                //             focusNode: focusNode,
                //             scribbleEnabled: true,
                //             maxLines: 3,
                //             minLines: 1,
                //             keyboardType: TextInputType.multiline,
                //             textInputAction: TextInputAction.newline,
                //             enableInteractiveSelection: true,
                //             controller: messageController,
                //             scrollPhysics: const ScrollPhysics(),
                //             decoration: const InputDecoration(
                //               border: InputBorder.none,
                //               hintText: 'Send Message',
                //             ),
                //             validator: (value) {
                //               if (messageController.text.isEmpty) {
                //                 return "you can not send empty message";
                //               }
                //               return null;
                //             },
                //           ),
                //         ),
                //       ),
                //       IconButton(
                //         onPressed: () {
                //           _emojiShowing = !_emojiShowing;
                //         },
                //         icon: const Icon(Icons.emoji_emotions_outlined),
                //       ),
                //       IconButton(
                //         onPressed: () {
                //           if (FormKey.currentState!.validate()) {
                //             if (MessagingCubit.get(context)
                //                     .userChats
                //                     .contains(model) ==
                //                 false) {
                //               MessagingCubit.get(context)
                //                   .userChats
                //                   .add(model);
                //             }
                //             MessagingCubit.get(context).sendMessage(
                //               receiverId: id,
                //               context: context,
                //               message: messageController.text,
                //               sentImage: 'no image selected',
                //             );
                //             focusNode.requestFocus();
                //             messageController.clear();
                //           }
                //         },
                //         icon: const Icon(Icons.send),
                //       ),
                //     ],
                //   ),
                // ),
                // if (_emojiShowing)
                //   Offstage(
                //     offstage: _emojiShowing,
                //     child: EmojiPicker(
                //       onEmojiSelected: (category, emoji) {
                //         messageController.text =
                //             '${messageController.text}' + '$emoji';
                //       },
                //       textEditingController: messageController,
                //       scrollController: _scrollController,
                //       config: Config(
                //         height: 256,
                //         checkPlatformCompatibility: true,
                //         emojiViewConfig: EmojiViewConfig(
                //           columns: 7,
                //           backgroundColor: Colors.grey,
                //           recentsLimit: 20,
                //           replaceEmojiOnLimitExceed: true,
                //           // Issue: https://github.com/flutter/flutter/issues/28894
                //           emojiSizeMax: 28 *
                //               (foundation.defaultTargetPlatform ==
                //                       TargetPlatform.android
                //                   ? 1.2
                //                   : 1.0),
                //         ),
                //         swapCategoryAndBottomBar: true,
                //         skinToneConfig: const SkinToneConfig(),
                //         categoryViewConfig: const CategoryViewConfig(),
                //         bottomActionBarConfig:
                //             const BottomActionBarConfig(),
                //         searchViewConfig: const SearchViewConfig(),
                //       ),
                //     ),
                //   ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget showEmojiPicker() {
    return EmojiPicker(
      onEmojiSelected: (emoji, categogy) {
        print(emoji);
      },
    );
  }

  Widget buildReceivedMessage(MessagesModel message, context) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: 5.0,
              horizontal: 10.0,
            ),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: const BorderRadiusDirectional.only(
                bottomEnd: Radius.circular(15.0),
                topEnd: Radius.circular(15.0),
                topStart: Radius.circular(15.0),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (message.image != 'no image selected')
                  InkWell(
                    onTap: () {
                      navigateTo(
                        context,
                        PhotoScreenViewer(
                          image: message.image,
                        ),
                      );
                    },
                    child: CachedNetworkImage(
                      width: double.infinity,
                      height: 400,
                      imageUrl: message.image,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                  ),
                SizedBox(
                  height: 10,
                ),
                Text(
                  message.message,
                  softWrap: true,
                  style: const TextStyle(
                      overflow: TextOverflow.clip, color: Colors.black),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  softWrap: true,
                  textAlign: TextAlign.start,
                  message.time,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.normal,
                    color: Colors.black26,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget buildSentMessage(MessagesModel message, context) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: 5.0,
              horizontal: 10.0,
            ),
            decoration: BoxDecoration(
              color: Colors.green[600],
              borderRadius: const BorderRadiusDirectional.only(
                bottomStart: Radius.circular(15.0),
                topEnd: Radius.circular(15.0),
                topStart: Radius.circular(15.0),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                if (message.image != 'no image selected')
                  InkWell(
                    onTap: () {
                      navigateTo(
                        context,
                        PhotoScreenViewer(
                          image: message.image,
                        ),
                      );
                    },
                    child: CachedNetworkImage(
                      width: double.infinity,
                      height: 400,
                      imageUrl: message.image,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.error),
                    ),
                  ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  message.message,
                  softWrap: true,
                  style: const TextStyle(
                      overflow: TextOverflow.clip, color: Colors.black),
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  softWrap: true,
                  textAlign: TextAlign.start,
                  message.time,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.normal,
                    color: Colors.black26,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
