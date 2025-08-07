import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../common/components.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SendAnswersScreen extends StatelessWidget {
  const SendAnswersScreen(
      {super.key, required this.groupId, required this.questionId});

  final String groupId;
  final String questionId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        TextEditingController answersController = TextEditingController();
        var scaffoldKey = GlobalKey<ScaffoldState>();
        File? image = GroupsCubit.get(context).answerImage;
        var FormKey = GlobalKey<FormState>();
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new),
              onPressed: () {
                Navigator.of(context).pop();
                answersController.clear();
                // GroupsCubit
                //     .get(context)
                //     .answerImage = null;
              },
            ),
          ),
          body: Form(
            key: FormKey,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  if (GroupsCubit.get(context).isUplouding)
                    const LinearProgressIndicator(),
                  if (GroupsCubit.get(context).isUplouding)
                    const SizedBox(
                      height: 20,
                    ),
                  image == null
                      ? Expanded(
                          child: InkWell(
                            child: const SizedBox(
                              width: double.infinity,
                              child: Icon(
                                Icons.add_a_photo,
                                size: 50,
                              ),
                              // child: Image( image: AssetImage('assets/images/post2.jpg'),fit: BoxFit.cover,) ,
                            ),
                            onTap: () {
                              showEditOptions(
                                  scaffoldKey: scaffoldKey,
                                  openCamera: () {
                                    GroupsCubit.get(context)
                                        .getAnswersImageFromCamera(
                                      context: context,
                                      groupId: groupId,
                                      questionId: questionId,
                                    );
                                  },
                                  openGallery: () {
                                    GroupsCubit.get(context)
                                        .getAnswersImageFromGallery(
                                      context: context,
                                      groupId: groupId,
                                      questionId: questionId,
                                    );
                                  })?.closed;
                            },
                          ),
                        )
                      : Expanded(
                          child: InkWell(
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: [
                                Image(
                                  image: FileImage(image),
                                  fit: BoxFit.cover,
                                ),
                                CircleAvatar(
                                  backgroundColor: Colors.black,
                                  child: IconButton(
                                    onPressed: () {
                                      GroupsCubit.get(context).answerImage =
                                          null;
                                      Navigator.of(context).pop();
                                    },
                                    icon: Icon(
                                      color: Colors.white,
                                      Icons.close_outlined,
                                    ),
                                  ),
                                )
                              ],
                            ),
                            onTap: () {
                              showEditOptions(
                                  scaffoldKey: scaffoldKey,
                                  openCamera: () {
                                    GroupsCubit.get(context)
                                        .getAnswersImageFromCamera(
                                      context: context,
                                      groupId: groupId,
                                      questionId: questionId,
                                    );
                                  },
                                  openGallery: () {
                                    GroupsCubit.get(context)
                                        .getAnswersImageFromGallery(
                                      context: context,
                                      groupId: groupId,
                                      questionId: questionId,
                                    );
                                  })?.closed;
                            },
                          ),
                        ),
                  SizedBox(
                    height: 15,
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
                                  scribbleEnabled: true,
                                  maxLines: 3,
                                  minLines: 1,
                                  keyboardType: TextInputType.multiline,
                                  textInputAction: TextInputAction.newline,
                                  enableInteractiveSelection: true,
                                  controller: answersController,
                                  scrollPhysics: const ScrollPhysics(),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Answers ',
                                  ),
                                  validator: (value) {
                                    if (answersController.text.isEmpty) {
                                      return "you can not send empty Answer ...";
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            if (FormKey.currentState!.validate()) {
                              GroupsCubit.get(context)
                                  .sendAnswer(
                                groupID: groupId,
                                context: context,
                                message: answersController.text.trim(),
                                questionID: questionId,
                                image:
                                    GroupsCubit.get(context).answerImagePath ??
                                        'no image selected',
                              )
                                  .whenComplete(() {
                                answersController.clear();
                              });
                            }
                          },
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
