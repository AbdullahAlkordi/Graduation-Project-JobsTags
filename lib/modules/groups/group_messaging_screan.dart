import 'dart:io';
import 'package:jobstags/common/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/groups_model.dart';
import 'package:jobstags/models/question_model.dart';
import 'package:jobstags/modules/tags/add_tag_to_questions.dart';
import '../../common/components.dart';
import '../../models/tags_model.dart';
import '../photo_screen_viewer.dart';
import '../tags/cubit/cubit.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class GroupMessagingScreen extends StatelessWidget {
  GroupMessagingScreen({
    super.key,
    required this.model,
  });

  final GroupsModel model;

  @override
  Widget build(BuildContext context) {
    var theDateOfToday =
        "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";
    TextEditingController questionController = TextEditingController();
    TextEditingController titleController = TextEditingController();
    FocusNode focusNode = FocusNode();
    return BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {
        if (state == OpeningGroupChattingScreen) {
          GroupsCubit.get(context).getGroupQuestions(groupId: model.groupID);
        }
      },
      builder: (context, state) {
        var FormKey = GlobalKey<FormState>();
        var scaffoldKey = GlobalKey<ScaffoldState>();
        File? image = GroupsCubit.get(context).questionImage;

        // GroupsCubit.get(context).groupChattingScrollController!.addListener(() {
        //   if (GroupsCubit.get(context)
        //           .groupChattingScrollController!
        //           .hasClients &&
        //       GroupsCubit.get(context).questions.isNotEmpty) {
        //     GroupsCubit.get(context).groupChattingScrollController?.animateTo(
        //           GroupsCubit.get(context)
        //               .groupChattingScrollController!
        //               .position
        //               .maxScrollExtent,
        //           duration: const Duration(milliseconds: 500),
        //           curve: Curves.ease,
        //         );
        //   }
        // });

        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            titleSpacing: 1,
            title: GestureDetector(
              onTap: () {
                GroupsCubit.get(context)
                    .openGroupInfo(context: context, model: model);
              },
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25.0,
                    // backgroundImage: NetworkImage(model.image),
                    child: CachedNetworkImage(
                      width: double.infinity,
                      height: double.infinity,
                      imageUrl: model.image,
                      fit: BoxFit.cover,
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
                        Text(
                          model.discribtion,
                          style: const TextStyle(
                            height: 1.3,
                            fontSize: 12,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(
                          width: 5.0,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // actions: [
            //   IconButton(
            //     onPressed: () {},
            //     icon: const Icon(Icons.more_vert_outlined),
            //     iconSize: 35,
            //   ),
            //   const SizedBox(
            //     width: 10,
            //   ),
            // ],
            leading: IconButton(
              onPressed: () {
                if (questionController.text.isEmpty ||
                    titleController.text.isEmpty) {
                  questionController.clear();
                  titleController.clear();
                  FocusScope.of(context).unfocus();
                  Navigator.of(context).pop(context);
                } else {
                  FocusScope.of(context).unfocus();
                  Navigator.of(context).pop();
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
                  condition: GroupsCubit.get(context).questions.isNotEmpty &&
                      currentUser != null,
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
                  builder: (context) {
                    return Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        controller: GroupsCubit.get(context)
                            .groupChattingScrollController,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          if (uId ==
                              GroupsCubit.get(context)
                                  .questions[index]
                                  .sender) {
                            return buildSentMessage(
                              GroupsCubit.get(context).questions[index],
                              context,
                              scaffoldKey,
                            );
                          }
                          return buildReceivedMessage(
                            GroupsCubit.get(context).questions[index],
                            context,
                            scaffoldKey,
                          );
                        },
                        itemCount: GroupsCubit.get(context).questions.length,
                      ),
                    );
                  },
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
                  child: model.members.contains(uId)
                      ? Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                showEditOptions(
                                    scaffoldKey: scaffoldKey,
                                    openGallery: () {
                                      GroupsCubit.get(context)
                                          .getQuestionImageFromGallery(
                                        id: model.groupID,
                                        context: context,
                                      );
                                    },
                                    openCamera: () {
                                      GroupsCubit.get(context)
                                          .getQuestionImageFromCamera(
                                        id: model.groupID,
                                        context: context,
                                      );
                                    });
                              },
                              icon: const Icon(Icons.camera_alt_outlined),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 15,
                                  end: 15,
                                ),
                                child: Column(
                                  children: [
                                    TextFormField(
                                      autofocus: false,
                                      focusNode: focusNode,
                                      scribbleEnabled: true,
                                      keyboardType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                      enableInteractiveSelection: true,
                                      controller: titleController,
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        hintText: 'Title',
                                      ),
                                      maxLines: 1,
                                      validator: (value) {
                                        if (titleController.text.isEmpty) {
                                          return "you can not send empty Title";
                                        }
                                        return null;
                                      },
                                    ),
                                    Divider(),
                                    TextFormField(
                                      autofocus: false,
                                      scribbleEnabled: true,
                                      maxLines: 3,
                                      minLines: 1,
                                      keyboardType: TextInputType.multiline,
                                      textInputAction: TextInputAction.newline,
                                      enableInteractiveSelection: true,
                                      controller: questionController,
                                      scrollPhysics: const ScrollPhysics(),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        hintText: 'Question',
                                      ),
                                      validator: (value) {
                                        if (questionController.text.isEmpty) {
                                          return "you can not send empty Question";
                                        }
                                        return null;
                                      },
                                      onChanged: (val) {
                                        if (val.endsWith('#')) {
                                          questionController.text =
                                              questionController.text.substring(
                                                  0,
                                                  questionController
                                                          .text.length -
                                                      1);
                                          showModalBottomSheet(
                                              isScrollControlled: true,
                                              useSafeArea: true,
                                              context: context,
                                              builder: (context) =>
                                                  AddTagToQuestions());
                                        }
                                      },
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Wrap(
                                      spacing: 8.0,
                                      runSpacing: 8.0,
                                      children: GroupsCubit.get(context)
                                          .questionSelectedTags
                                          .map((tag) => tagItem(
                                              onDelete: () {
                                                GroupsCubit.get(context)
                                                    .selectTagsToRemove(tag);
                                              },
                                              tag: tag))
                                          .toList(),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                if (FormKey.currentState!.validate()) {
                                  focusNode.requestFocus();
                                  GroupsCubit.get(context).sendQuestion(
                                    groupID: model.groupID,
                                    context: context,
                                    message: questionController.text,
                                    title: titleController.text,
                                    image: GroupsCubit.get(context)
                                            .questionImagePath ??
                                        'no image selected',
                                  );
                                  questionController.clear();
                                  titleController.clear();
                                }
                              },
                              icon: const Icon(Icons.send),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!GroupsCubit.get(context).isJoining)
                              InkWell(
                                child: const Center(
                                    child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text('Join To Group'),
                                )),
                                onTap: () {
                                  model.members.add(uId);
                                  GroupsCubit.get(context).joinToGroup(
                                    groupID: model.groupID,
                                    memberId: currentUser!.uId,
                                    memberName: currentUser!.name,
                                    memberImage: currentUser!.image,
                                    memberBio: currentUser!.bio,
                                  );
                                },
                              ),
                            if (GroupsCubit.get(context).isJoining)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text('Join To Group Loading'),
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget tagItem({
    VoidCallback? onDelete,
    required TagsModel tag,
  }) {
    return Chip(
      deleteIconColor: Colors.red,
      label: Text(
        tag.tagId,
        style: const TextStyle(
          color: Colors.blueAccent,
        ),
      ),
      deleteIcon: const Icon(Icons.close_outlined),
      onDeleted: onDelete,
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

  Widget buildReceivedMessage(
          QuestionsModel message, BuildContext contxt, scaffoldKey) =>
      Padding(
        padding: const EdgeInsets.all(20.0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: 5.0,
              horizontal: 10.0,
            ),
            decoration: BoxDecoration(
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: contxt.theme.greyBackground,
                      backgroundImage: NetworkImage(message.senderImage),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      message.senderName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.blueAccent,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 5,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5.0,
                    horizontal: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: colors.purpleLight,
                    borderRadius: const BorderRadiusDirectional.only(
                      bottomEnd: Radius.circular(15.0),
                      topEnd: Radius.circular(15.0),
                      topStart: Radius.circular(15.0),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.image != 'no image selected')
                        InkWell(
                          onTap: () {
                            navigateTo(contxt,
                                PhotoScreenViewer(image: message.image));
                          },
                          child: Container(
                            width: double.infinity,
                            height: 400,
                            decoration: const BoxDecoration(
                              color: Colors.blueAccent,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15)),
                            ),
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            child: CachedNetworkImage(
                              width: double.infinity,
                              height: double.infinity,
                              imageUrl: message.image,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                        ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        message.title,
                        softWrap: true,
                        style: const TextStyle(
                          fontSize: 20,
                          overflow: TextOverflow.clip,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        message.content,
                        softWrap: true,
                        style: const TextStyle(
                          overflow: TextOverflow.clip,
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: message.tags
                            .map((tag) => quesTagItem(
                                  tag: tag,
                                  context: contxt,
                                ))
                            .toList(),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Align(
                        alignment: AlignmentDirectional.bottomStart,
                        child: Text(
                          softWrap: true,
                          textAlign: TextAlign.start,
                          message.time,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.normal,
                            color: contxt.theme.backgroundColor,
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      InkWell(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                              bottom: MediaQuery.of(contxt).viewInsets.bottom),
                          child: Container(
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.green,
                                width: 1.5,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: message.answers.isNotEmpty
                                  ? Text(
                                      '${message.answers.length.toString()} Answers ,See All ... ',
                                      style: TextStyle(color: Colors.blue[300]),
                                    )
                                  : Text(
                                      ' Give an Answer ',
                                      style: TextStyle(color: Colors.blue[300]),
                                    ),
                            ),
                          ),
                        ),
                        onTap: () {
                          GroupsCubit.get(contxt).openQuestionAnswersScreen(
                              question: message, context: contxt);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget buildSentMessage(
    QuestionsModel message,
    BuildContext contxt,
    scaffoldKey,
  ) =>
      Padding(
        padding: const EdgeInsets.all(20.0),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    message.senderName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: contxt.theme.greyBackground,
                    backgroundImage: NetworkImage(message.senderImage),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 5.0,
                  horizontal: 10.0,
                ),
                decoration: BoxDecoration(
                  color: contxt.theme.greenColor,
                  borderRadius: const BorderRadiusDirectional.only(
                    bottomStart: Radius.circular(15.0),
                    topEnd: Radius.circular(15.0),
                    topStart: Radius.circular(15.0),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (message.image != 'no image selected')
                      InkWell(
                        onTap: () {
                          navigateTo(
                              contxt, PhotoScreenViewer(image: message.image));
                        },
                        child: Container(
                          width: double.infinity,
                          height: 400,
                          decoration: const BoxDecoration(
                            color: Colors.blueAccent,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          child: CachedNetworkImage(
                            width: double.infinity,
                            height: double.infinity,
                            imageUrl: message.image,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                        ),
                      ),
                    const SizedBox(
                      height: 10,
                    ),
                    Text(
                      message.title,
                      softWrap: true,
                      style: const TextStyle(
                        fontSize: 20,
                        overflow: TextOverflow.clip,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(
                      message.content,
                      softWrap: true,
                      overflow: TextOverflow.clip,
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: message.tags
                          .map((tag) => quesTagItem(
                                tag: tag,
                                context: contxt,
                              ))
                          .toList(),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: Text(
                        softWrap: true,
                        textAlign: TextAlign.start,
                        message.time,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.normal,
                          color: contxt.theme.backgroundColor,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    InkWell(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                            bottom: MediaQuery.of(contxt).viewInsets.bottom),
                        child: Container(
                          clipBehavior: Clip.antiAliasWithSaveLayer,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.green,
                              width: 1.5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: message.answers.isNotEmpty
                                ? Text(
                                    '${message.answers.length.toString()} Answers ,See All ... ',
                                    style: TextStyle(color: Colors.blue[300]),
                                  )
                                : Text(
                                    ' Give an Answer ',
                                    style: TextStyle(color: Colors.blue[300]),
                                  ),
                          ),
                        ),
                      ),
                      onTap: () {
                        GroupsCubit.get(contxt).openQuestionAnswersScreen(
                            question: message, context: contxt);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget buildAnswersItem(
    QuestionsModel answer,
    BuildContext contxt, {
    bool focused = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 10.0,
          horizontal: 10.0,
        ),
        decoration: BoxDecoration(
          color: contxt.theme.backgroundColor,
          borderRadius:
              const BorderRadiusDirectional.all(Radius.circular(20.0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 5,
            ),
            Row(
              children: [
                CircleAvatar(
                  radius: 20.0,
                  backgroundImage: NetworkImage('${answer.senderImage}'),
                ),
                SizedBox(
                  width: 15,
                ),
                Text('${answer.senderName}'),
                Spacer(),
                Column(
                  children: [
                    IconButton(
                        onPressed: () {}, icon: Icon(Icons.handshake_outlined)),
                    Text('0'),
                  ],
                ),
                Column(
                  children: [
                    IconButton(
                        onPressed: () {}, icon: Icon(Icons.handshake_outlined)),
                    Text('0'),
                  ],
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Row(
              children: [
                Text(
                  '   The Best Answer   ',
                  style: TextStyle(
                    color: Colors.blue[700],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.check,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.all(Radius.circular(15)),
                image: DecorationImage(
                  image: NetworkImage(answer.senderImage),
                  alignment: Alignment.topCenter,
                  fit: BoxFit.cover,
                ),
              ),
              clipBehavior: Clip.antiAliasWithSaveLayer,
            ),
            SizedBox(
              height: 10,
            ),
            if (focused)
              Text(
                answer.content,
                overflow: TextOverflow.clip,
                textAlign: TextAlign.start,
              ),
            if (!focused)
              Text(
                answer.content,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
                maxLines: 5,
              ),
            const SizedBox(
              height: 5,
            ),
            if (answer.content.length > 150)
              if (!focused)
                Align(
                    alignment: Alignment.bottomLeft,
                    child: TextButton(
                      onPressed: () {
                        showModalBottomSheet(
                            isScrollControlled: true,
                            isDismissible: true,
                            useSafeArea: true,
                            context: contxt,
                            builder: (context) {
                              return SingleChildScrollView(
                                child: Padding(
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
                                            const SizedBox(
                                              width: 20,
                                            ),
                                            const Text(
                                              "Answer : ",
                                              style: TextStyle(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                focused = false;
                                              },
                                              icon: const Icon(
                                                  Icons.close_outlined),
                                              splashColor: Colors.transparent,
                                              splashRadius: 22,
                                              iconSize: 22,
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                minWidth: 40,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 20,
                                            ),
                                          ],
                                        ),
                                        buildAnswersItem(answer, contxt,
                                            focused: true),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            });
                      },
                      child: Text('read more ...'),
                    )),
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Text(
                softWrap: true,
                textAlign: TextAlign.start,
                answer.time,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.normal,
                  color: contxt.theme.langColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

/*
SizedBox(
              width: 10,
            ),
            CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(message.senderImage),
            ),
 */
  Widget buildPostItem() => InkWell(
        onTap: () {
          // navigateTo(
          //     context,
          //     PostInfoScreen(
          //       model: model,
          //     ));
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
                    // AppHomeCubit.get(context)
                    //     .viewUsersProfile(model.uId, context);
                  },
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 25.0,
                        backgroundImage: NetworkImage('${model.image} '),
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
                                  "question ",
                                  style: const TextStyle(
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(
                                  width: 5.0,
                                ),
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.blue[700],
                                  size: 16.0,
                                ),
                              ],
                            ),
                            Text(
                              "today",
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
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.more_horiz_outlined,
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
                      Text(
                        'dicription ',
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
                const SizedBox(
                  height: 5.0,
                ),
                const SizedBox(
                  height: 8.0,
                ),
                // if (model.postImage != "no image selected")
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    image: DecorationImage(
                      image: AssetImage(
                          "assets/images/CollaborationSocieties.jpg"),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.favorite,
                                size: 18,
                                color: Colors.red,
                              ),
                              Text(
                                // "${AppHomeCubit.get(context).postLikes[index]}",
                                "10",
                                style: const TextStyle(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          onTap: () {},
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Icon(
                                Icons.insert_comment_sharp,
                                size: 18,
                                color: Colors.blue[500],
                              ),
                              Text(
                                "0  comments",
                                style: const TextStyle(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          onTap: () {},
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
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20.0,
                              backgroundImage:
                                  NetworkImage('${currentUser?.image}'),
                            ),
                            const SizedBox(
                              width: 15,
                            ),
                            const Text(
                              'write a comment ...',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              // AppHomeCubit.get(context).addPostLike(
                              //     AppHomeCubit
                              //         .get(context)
                              //         .postsIds[index],
                              //     context);
                              // AppHomeCubit.get(context).optionsLikePost(
                              //     AppHomeCubit.get(context).postsIds[index],
                              //     context);
                            },
                            icon: const Icon(Icons.favorite),
                            iconSize: 22,
                            color: Colors.red,
                          ),
                        ],
                      ),
                      onTap: () {},
                    ),
                    InkWell(
                      child: const Row(
                        children: [
                          Icon(Icons.share_outlined),
                          Text(
                            "Share",
                          ),
                        ],
                      ),
                      onTap: () {},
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
              ],
            ),
          ),
        ),
      );

  Widget buildMessage(
    String message,
  ) =>
      Row(
        children: [
          const SizedBox(
            width: 10,
          ),
          CircleAvatar(
            radius: 18.0,
            backgroundImage: NetworkImage(model.image),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.green[900],
                  ),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  padding: const EdgeInsets.all(15),
                  margin: const EdgeInsets.all(15),
                  child: Text(
                    message,
                    style: const TextStyle(
                      fontSize: 15,
                      wordSpacing: 1,
                      color: Colors.white,
                      letterSpacing: 1.3,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            width: 15,
          )
        ],
      );
}
/*
* Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.green[900],
                            ),
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.all(15),
                            child: const Text(
                              ' try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try  try ',
                              style: TextStyle(
                                fontSize: 15,
                                wordSpacing: 1,
                                color: Colors.white,
                                letterSpacing: 1.3,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      )

*/
/*
                      child: StreamBuilder(
                        stream: FirebaseFirestore.instance
                            .collection('collectionPath')
                            .orderBy('timestamp', descending: false)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return ListView.builder(
                              itemBuilder: (context, index) {
                                // get posts from database
                                final post = snapshot.data!.docs[index];
                                return buildMessage(context,messageController,theDateOfToday);
                              }, itemCount: snapshot.data!.docs.length,
                            );
                          }
                          else {
                            return const Text('No messages yet');
                          }
                        },
                      ),

 */
