import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/models/tags_model.dart';
import '../../common/components.dart';
import '../../shared/network/local/bloc_provider/cubit.dart';
import '../../shared/network/local/bloc_provider/states.dart';
import '../tags/add_tag_to_posts.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var theDateOfToday =
        "${DateTime.now().year} - ${DateTime.now().month} - ${DateTime.now().day}";
    var postText = TextEditingController();
    return BlocConsumer<AppHomeCubit, AppHomeStates>(
      listener: (context, state) {},
      builder: (context, state) {
        File? postImage = AppHomeCubit.get(context).post;
        var scaffoldKey = GlobalKey<ScaffoldState>();
        AppHomeCubit cubit = AppHomeCubit.get(context);
        var FormKey = GlobalKey<FormState>();
        FocusNode node = FocusNode();
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            titleSpacing: 0,
            title: const Text('Add New Post'),
            actions: [
              ConditionalBuilder(
                condition: !cubit.addingPost,
                builder: (BuildContext context) {
                  return TextButton(
                    onPressed: () {
                      if (FormKey.currentState!.validate() &&
                          AppHomeCubit.get(context).post != null) {
                        AppHomeCubit.get(context)
                            .updatePostIndexes(
                          userName: currentUser!.name,
                          image: currentUser!.image,
                          uId: currentUser!.uId,
                          text: postText.text,
                          date: theDateOfToday,
                          time: TimeOfDay.now().format(context).toString(),
                          posImage: AppHomeCubit.get(context).postPath ??
                              "no image selected",
                        )
                            .whenComplete(() {
                          Navigator.of(context).pop();
                        });
                      }
                      if (AppHomeCubit.get(context).post == null) {
                        showDialog(
                            context: context,
                            builder: (context) => const AlertDialog(
                                  title:
                                      Text('You Should Pic an Image to Send'),
                                ));
                      }
                    },
                    child: const Text("POST"),
                  );
                },
                fallback: (BuildContext context) {
                  return const CircularProgressIndicator();
                },
              ),
              const SizedBox(
                width: 10,
              ),
            ],
            leading: IconButton(
              onPressed: () {
                if (!cubit.addingPost) {
                  Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
          ),
          body: Form(
            key: FormKey,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  if (cubit.addingPost) const LinearProgressIndicator(),
                  if (cubit.addingPost)
                    const SizedBox(
                      height: 20,
                    ),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 25.0,
                        backgroundImage: NetworkImage('${currentUser!.image}'),
                      ),
                      const SizedBox(
                        width: 15,
                      ),
                      Text('${currentUser!.name}'),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  TextFormField(
                    controller: postText,
                    maxLines: 5,
                    minLines: 1,
                    decoration: const InputDecoration(
                      hintText: ' Write your ideas to share with Others .... ',
                      border: InputBorder.none,
                    ),
                    validator: (value) {
                      if (postText.text.isEmpty) {
                        return "You Can Not Send Empty Post";
                      } else if (postText.text.length < 5) {
                        return "Your Post Content Is Too Short";
                      }
                      return null;
                    },
                    onChanged: (value) {
                      // if (postText.text.endsWith('#')) {
                      //   showModalBottomSheet(
                      //       isScrollControlled: true,
                      //       useSafeArea: true,
                      //       context: context,
                      //       builder: (context) => AddTagToPosts());
                      // }
                    },
                  ),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: AppHomeCubit.get(context)
                        .postSelectedTags
                        .map((tag) => tagItem(
                            onDelete: () {
                              AppHomeCubit.get(context).selectTagsToRemove(tag);
                            },
                            tag: tag))
                        .toList(),
                  ),
                  postImage == null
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
                              if (FocusScope.of(context).hasFocus) {
                                FocusScope.of(context).unfocus();
                                node.unfocus();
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
                              } else {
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
                              }
                            },
                          ),
                        )
                      : Expanded(
                          child: InkWell(
                            onTap: () {
                              if (FocusScope.of(context).hasFocus) {
                                FocusScope.of(context).unfocus();
                                node.unfocus();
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
                              } else {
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
                              }
                            },
                            child: Image(
                              image: FileImage(postImage!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                  InkWell(
                    child: Container(
                      padding: EdgeInsets.all(10),
                      child: Text('Add Tags    # '),
                    ),
                    onTap: () {
                      showModalBottomSheet(
                          isScrollControlled: true,
                          useSafeArea: true,
                          context: context,
                          builder: (context) => AddTagToPosts());
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget tagItem({
    required VoidCallback? onDelete,
    required TagsModel tag,
  }) {
    return Chip(
      deleteIconColor: Colors.red,
      label: Text(
        tag.tagId,
        style: TextStyle(
          color: Colors.blueAccent,
        ),
      ),
      deleteIcon: Icon(Icons.close_outlined),
      onDeleted: onDelete,
    );
  }
}

// class TagItems extends StatelessWidget {
//   final TagsModel tag;
//
//   const TagItems({super.key, required this.tag});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(16.0),
//       child: Row(
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(50.0),
//             child: tag.tagImage != 'no image selected'
//                 ? CachedNetworkImage(
//                     imageUrl: tag.tagImage,
//                     placeholder: (context, url) => CircularProgressIndicator(),
//                     errorWidget: (context, url, error) => Icon(Icons.error),
//                   )
//                 : Icon(Icons.person),
//           ),
//           SizedBox(width: 16.0),
//           Text(tag.tagId, style: TextStyle(fontSize: 16.0)),
//           Spacer(),
//           IconButton(
//             icon: Icon(Icons.close),
//             onPressed: () {
//               // Handle tag removal logic (optional)
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }

/*
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          child: Row(
                            children: [
                              Icon(Icons.photo),
                              SizedBox(
                                width: 10,
                              ),
                              Text('Add Some photos '),
                            ],
                            mainAxisAlignment: MainAxisAlignment.center,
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
                      Expanded(
                        child: InkWell(
                          child: Row(
                            children: [
                              Icon(Icons.numbers_sharp),
                              SizedBox(
                                width: 10,
                              ),
                              Text('Add Tags '),
                            ],
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                          ),
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),

 */
