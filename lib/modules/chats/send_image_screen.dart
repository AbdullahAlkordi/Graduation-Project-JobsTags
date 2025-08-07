import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../common/components.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SendImageScreen extends StatelessWidget {
  const SendImageScreen({super.key, required this.id, required this.text});

  final String id;
  final String text;

  @override
  Widget build(BuildContext context) {
    TextEditingController messageController = TextEditingController();
    if (text.isNotEmpty) {
      messageController.text = text;
    }
    return BlocConsumer<MessagingCubit, MessagingStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        var scaffoldKey = GlobalKey<ScaffoldState>();
        File? image = MessagingCubit
            .get(context)
            .image;
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new),
              onPressed: () {
                FocusScope.of(context).unfocus();
                messageController.clear();
                MessagingCubit
                    .get(context)
                    .image = null;
                Navigator.pop(context);
              },
            ),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                  MessagingCubit
                      .get(context)
                      .image = null;
                },
                icon: const Icon(Icons.close_outlined),
                iconSize: 35,
              ),
              const SizedBox(
                width: 10,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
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
                            MessagingCubit.get(context)
                                .getImageFromCamera(
                              id: id,
                              context: context,
                              text: messageController.text,);
                          },
                          openGallery: () {
                            MessagingCubit.get(context)
                                .getImageFromGallery(
                              id: id,
                              context: context,
                              text: messageController.text,);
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
                              MessagingCubit
                                  .get(context)
                                  .image = null;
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
                            MessagingCubit.get(context)
                                .getImageFromCamera(
                              id: id,
                              context: context,
                              text: messageController.text,);
                          },
                          openGallery: () {
                            MessagingCubit.get(context)
                                .getImageFromGallery(
                              id: id,
                              context: context,
                              text: messageController.text,);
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
                          child: TextFormField(
                            autofocus: false,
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
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.emoji_emotions_outlined),
                      ),
                      IconButton(
                        onPressed: () {
                          MessagingCubit.get(context).sendMessage(
                            receiverId: id,
                            context: context,
                            message: messageController.text.trim(),
                            sentImage: MessagingCubit
                                .get(context)
                                .imagePath ??
                                'no image selected',
                          );
                          messageController.clear();
                          FocusScope.of(context).unfocus();
                        },
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
