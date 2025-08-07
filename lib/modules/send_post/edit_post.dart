import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/models/posts_model.dart';

import '../../common/components.dart';
import '../../shared/network/local/bloc_provider/cubit.dart';
import '../../shared/network/local/bloc_provider/states.dart';

var theDateOfToday =
    "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";

class EditPostScreen extends StatelessWidget {
  const EditPostScreen({super.key, required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppHomeCubit, AppHomeStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        TextEditingController editController = TextEditingController();
        editController.text = post.text;
        var scaffoldKey = GlobalKey<ScaffoldState>();
        File? image = AppHomeCubit.get(context).post;
        var FormKey = GlobalKey<FormState>();
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new),
              onPressed: () {
                Navigator.of(context).pop();
                editController.clear();
              },
            ),
          ),
          body: Form(
            key: FormKey,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  if (AppHomeCubit.get(context).isUplouding)
                    const LinearProgressIndicator(),
                  if (AppHomeCubit.get(context).isUplouding)
                    const SizedBox(
                      height: 20,
                    ),
                  image == null
                      ? Expanded(
                          child: InkWell(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(15),
                                  bottomRight: Radius.circular(15),
                                ),
                              ),
                              clipBehavior: Clip.antiAliasWithSaveLayer,
                              child: post.postImage != "no image selected"
                                  ? Image(
                                      image: NetworkImage("${post.postImage}"),
                                      alignment: Alignment.topCenter,
                                      fit: BoxFit.cover,
                                    )
                                  : Icon(Icons.add_a_photo),
                            ),
                            onTap: () {
                              showEditOptions(
                                  scaffoldKey: scaffoldKey,
                                  openCamera: () {
                                    AppHomeCubit.get(context)
                                        .getPostImageFromCamera();
                                  },
                                  openGallery: () {
                                    AppHomeCubit.get(context)
                                        .getPostImageFromGallery();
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
                                      AppHomeCubit.get(context).post = null;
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
                                    AppHomeCubit.get(context)
                                        .getPostImageFromCamera();
                                  },
                                  openGallery: () {
                                    AppHomeCubit.get(context)
                                        .getPostImageFromGallery();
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
                                  keyboardType: TextInputType.text,
                                  textInputAction: TextInputAction.next,
                                  enableInteractiveSelection: true,
                                  controller: editController,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Question Title',
                                  ),
                                  maxLines: 1,
                                  validator: (value) {
                                    if (editController.text.isEmpty) {
                                      return "you can not send empty Post Content";
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.emoji_emotions_outlined),
                        ),
                        IconButton(
                          onPressed: () {
                            if (FormKey.currentState!.validate()) {
                              AppHomeCubit.get(context).editUserPost(
                                context,
                                editPostID: post.postID,
                                editedContent: editController.text,
                                editedImage: post.postImage,
                              );
                              // AppHomeCubit.get(context)
                              //     .updatePostIndexes(
                              //   userName: currentUser!.name,
                              //   image: currentUser!.image,
                              //   uId: currentUser!.uId,
                              //   text: editController.text,
                              //   date: theDateOfToday,
                              //   time:
                              //       TimeOfDay.now().format(context).toString(),
                              //   posImage: AppHomeCubit.get(context).postPath ??
                              //       "no image selected",
                              // )
                              //     .whenComplete(() {
                              //   Navigator.of(context).pop();
                              // });
                              editController.clear();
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
