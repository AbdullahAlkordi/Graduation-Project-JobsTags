import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/answers_model.dart';
import 'package:jobstags/modules/photo_screen_viewer.dart';
import '../../common/components.dart';
import '../../common/constants.dart';
import '../../models/question_model.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class ShowQuestionAnswers extends StatelessWidget {
  const ShowQuestionAnswers(
      {super.key, required this.question, required this.answers});

  final QuestionsModel question;
  final List<AnswersModel> answers;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(listener: (context, state) {
      if (state is OpeningGroupQuestionScreen) {
        GroupsCubit.get(context)
            .getQuestionAnswers(question: question, context: context);
      }
      if (state is SendingAnswerSuccessState) {
        GroupsCubit.get(context)
            .getQuestionAnswers(question: question, context: context);
      }
    }, builder: (context, state) {
      var scaffoldKey = GlobalKey<ScaffoldState>();
      TextEditingController answerController = TextEditingController();
      var FormKey = GlobalKey<FormState>();
      return Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              answerController.clear();
              FocusScope.of(context).unfocus();
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.keyboard_arrow_left),
            iconSize: 35,
          ),
          title: const Text('Question Answers'),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    buildReceivedMessage(
                      question,
                      context,
                      scaffoldKey,
                    ),
                    GroupsCubit.get(context).questionAnswers.isNotEmpty
                        ? ListView.separated(
                            shrinkWrap: true,
                            clipBehavior: Clip.antiAliasWithSaveLayer,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              return buildAnswersItem(
                                  GroupsCubit.get(context)
                                      .questionAnswers[index],
                                  context,
                                  index);
                            },
                            separatorBuilder: (context, index) {
                              return SizedBox(
                                width: 10,
                              );
                            },
                            itemCount:
                                GroupsCubit.get(context).questionAnswers.length,
                          )
                        : const Center(
                            child: Text('be the first who answer'),
                          ),
                  ],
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
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 8,
                  ),
                  CircleAvatar(
                    radius: 20.0,
                    backgroundColor: context.theme.greyBackground,
                    backgroundImage: NetworkImage(currentUser!.image),
                  ),
                  const SizedBox(
                    width: 15,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 15,
                        end: 15,
                      ),
                      child: TextFormField(
                        maxLines: 3,
                        minLines: 1,
                        scribbleEnabled: true,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        enableInteractiveSelection: true,
                        controller: answerController,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: ' Write An Answer... ',
                        ),
                        validator: (value) {
                          if (answerController.text.isEmpty) {
                            return "you can not send empty Answer";
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      showEditOptions(
                          scaffoldKey: scaffoldKey,
                          openCamera: () {
                            GroupsCubit.get(context).getAnswersImageFromCamera(
                              context: context,
                              groupId: question.groupID,
                              questionId: question.quesID,
                            );
                          },
                          openGallery: () {
                            GroupsCubit.get(context).getAnswersImageFromGallery(
                              context: context,
                              groupId: question.groupID,
                              questionId: question.quesID,
                            );
                          })?.closed;
                    },
                    icon: const Icon(Icons.camera_alt_outlined),
                  ),
                  IconButton(
                    onPressed: () {
                      // if (FormKey.currentState!.validate()) {
                      //   GroupsCubit.get(context).sendAnswer(
                      //     image: GroupsCubit.get(context).answerImagePath ??
                      //         'no image selected',
                      //     context: context,
                      //     groupID: question.groupID,
                      //     questionID: question.quesID,
                      //     message: answerController.text,
                      //   );
                      // }
                      GroupsCubit.get(context).sendAnswer(
                        image: GroupsCubit.get(context).answerImagePath ??
                            'no image selected',
                        context: context,
                        groupID: question.groupID,
                        questionID: question.quesID,
                        message: answerController.text,
                      );
                    },
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget buildAnswersItem(
      AnswersModel answer, BuildContext context, int index) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Container(
        decoration: BoxDecoration(
          color: context.theme.backgroundColor,
          borderRadius:
              const BorderRadiusDirectional.all(Radius.circular(20.0)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 5,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 20.0,
                  backgroundColor: context.theme.greyBackground,
                  backgroundImage: NetworkImage(answer.senderImage),
                ),
                SizedBox(
                  width: 15,
                ),
                Text('${answer.senderName}'),
                Spacer(),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (answer.agree.contains(uId)) {
                          answer.agree.remove(uId);
                          GroupsCubit.get(context)
                              .questionAnswers[index]
                              .agree
                              .remove(uId);
                        } else {
                          answer.agree.add(uId);
                          GroupsCubit.get(context)
                              .questionAnswers[index]
                              .agree
                              .add(uId);
                        }
                        GroupsCubit.get(context).addLikeToAnswer(
                          groupID: answer.groupID,
                          answerID: answer.answerID,
                          quesID: answer.quesID,
                        );
                      },
                      icon: answer.agree.contains(uId)
                          ? Icon(
                              Icons.favorite,
                              color: Colors.blue,
                            )
                          : Icon(
                              Icons.favorite_border,
                              color: Colors.grey,
                            ),
                    ),
                    Text('${answer.agreeLength.toString()}'),
                  ],
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '   The Best Answer   ',
                  style: TextStyle(
                    color: Colors.blue[700],
                  ),
                ),
                const Icon(
                  Icons.check,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            if (answer.image != 'no image selected')
              InkWell(
                onTap: () {
                  navigateTo(context, PhotoScreenViewer(image: answer.image));
                },
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: const BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.all(Radius.circular(15)),
                  ),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  child: CachedNetworkImage(
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    imageUrl: answer.image,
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
              answer.content,
              overflow: TextOverflow.clip,
              textAlign: TextAlign.start,
            ),
            const SizedBox(
              height: 5,
            ),
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Text(
                softWrap: true,
                textAlign: TextAlign.start,
                answer.time,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.normal,
                  color: context.theme.langColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildReceivedMessage(
    QuestionsModel message,
    BuildContext contxt,
    scaffoldKey,
  ) =>
      Padding(
        padding: const EdgeInsets.all(20.0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadiusDirectional.only(
                bottomEnd: Radius.circular(15.0),
                topEnd: Radius.circular(15.0),
                topStart: Radius.circular(15.0),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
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
                  height: 10,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5.0,
                    horizontal: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: contxt.theme.greenColor,
                    borderRadius: const BorderRadiusDirectional.all(
                      Radius.circular(15.0),
                    ),
                  ),
                  clipBehavior: Clip.antiAliasWithSaveLayer,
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
                        height: 5,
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
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
