import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/tags/cubit/state.dart';

import '../../common/components.dart';
import 'cubit/cubit.dart';

class CreateNewTag extends StatelessWidget {
  const CreateNewTag({super.key});

  @override
  Widget build(BuildContext context) {
    var scaffoldKey = GlobalKey<ScaffoldState>();
    var formKey = GlobalKey<FormState>();
    TextEditingController tagNameController = TextEditingController();
    TextEditingController tagCategoryController = TextEditingController();
    TagsCubit.get(context).getAllTags();
    return BlocConsumer<TagsCubit, TagsStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        File? image = TagsCubit.get(context).tagImage;
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.arrow_back_ios_new),
            ),
            title: const Text('Create New Tag'),
            titleSpacing: 0,
            actions: [
              TextButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    TagsCubit.get(context).createTagOptions(
                      tagName: tagNameController.text.startsWith('#')
                          ? tagNameController.text
                          : '#${tagNameController.text}',
                      tagCategory: tagCategoryController.text,
                      context: context,
                    );
                  }
                  FocusScope.of(context).unfocus();
                },
                child: const Text('Create'),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Row(
                      //   children: [
                      //
                      //   ],
                      // ),

                      InkWell(
                        child: image == null
                            ? Container(
                                width: double.infinity,
                                height: 350,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: const Icon(Icons.add_a_photo_outlined),
                              )
                            : Container(
                                width: double.infinity,
                                height: 350,
                                decoration: BoxDecoration(
                                  color: Colors.purple,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: Image(
                                  image: FileImage(image),
                                  fit: BoxFit.cover,
                                ),
                              ),
                        onTap: () {
                          // scaffoldKey.currentState?.showBottomSheet((context) {
                          //   return Padding(
                          //     padding: const EdgeInsets.symmetric(
                          //       vertical: 10,
                          //     ),
                          //     child: Column(
                          //       mainAxisSize: MainAxisSize.min,
                          //       children: [
                          //         Container(
                          //           height: 4,
                          //           width: 1,
                          //           decoration: BoxDecoration(
                          //             color: context.theme.greyColor,
                          //             borderRadius: BorderRadius.circular(5),
                          //           ),
                          //         ),
                          //         const SizedBox(
                          //           height: 20,
                          //         ),
                          //         Row(
                          //           children: [
                          //             const SizedBox(
                          //               width: 20,
                          //             ),
                          //             IconButton(
                          //               onPressed: () {
                          //                 Navigator.pop(context);
                          //               },
                          //               icon: const Icon(Icons.close_outlined),
                          //               splashColor: Colors.transparent,
                          //               splashRadius: 22,
                          //               iconSize: 22,
                          //               padding: EdgeInsets.zero,
                          //               constraints: const BoxConstraints(
                          //                 minWidth: 40,
                          //               ),
                          //             ),
                          //             const SizedBox(
                          //               width: 20,
                          //             ),
                          //             const Text(
                          //               "Options to Put Image",
                          //               style: TextStyle(
                          //                   fontSize: 22,
                          //                   fontWeight: FontWeight.w500),
                          //             ),
                          //           ],
                          //         ),
                          //         const SizedBox(
                          //           height: 20,
                          //         ),
                          //         Divider(
                          //           color: context.theme.greyColor!
                          //               .withOpacity(0.3),
                          //           thickness: 0.5,
                          //         ),
                          //         InkWell(
                          //           onTap: () {
                          //             TagsCubit.get(context)
                          //                 .getTagImageFromCamera(
                          //                     context: context);
                          //           },
                          //           child: const Padding(
                          //             padding: EdgeInsets.all(10.0),
                          //             child: Row(
                          //               children: [
                          //                 SizedBox(
                          //                   width: 30,
                          //                 ),
                          //                 Icon(Icons.photo_camera),
                          //                 SizedBox(
                          //                   width: 40,
                          //                 ),
                          //                 Text(
                          //                   "Open camera",
                          //                   style: TextStyle(
                          //                     fontSize: 22,
                          //                     fontWeight: FontWeight.bold,
                          //                   ),
                          //                 ),
                          //               ],
                          //             ),
                          //           ),
                          //         ),
                          //         InkWell(
                          //           onTap: () {
                          //             TagsCubit.get(context)
                          //                 .getTagImageFromGallery(
                          //                     context: context);
                          //           },
                          //           child: const Padding(
                          //             padding: EdgeInsets.all(10.0),
                          //             child: Row(
                          //               children: [
                          //                 SizedBox(
                          //                   width: 30,
                          //                 ),
                          //                 Icon(Icons.photo),
                          //                 SizedBox(
                          //                   width: 40,
                          //                 ),
                          //                 Text(
                          //                   "Open Gallery",
                          //                   style: TextStyle(
                          //                     fontSize: 22,
                          //                     fontWeight: FontWeight.bold,
                          //                   ),
                          //                 ),
                          //               ],
                          //             ),
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   );
                          // }).closed;

                          showEditOptions(
                              scaffoldKey: scaffoldKey,
                              openCamera: () {
                                TagsCubit.get(context)
                                    .getTagImageFromCamera(context: context);
                              },
                              openGallery: () {
                                TagsCubit.get(context)
                                    .getTagImageFromGallery(context: context);
                              })?.closed;
                        },
                      ),
                      const SizedBox(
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
                        child: TextFormField(
                          selectionControls: MaterialTextSelectionControls(),
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enableInteractiveSelection: true,
                          enableSuggestions: true,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          controller: tagNameController,
                          scrollPhysics: const ScrollPhysics(),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Tag Name',
                          ),
                          onChanged: (val) {
                            TagsCubit.get(context)
                                .checkTagAvailable(createdTag: val);
                          },
                          validator: (value) {
                            if (tagNameController.text.isEmpty) {
                              return "you should fil Tag Name to continue";
                            }
                            if (tagNameController.text.length < 5) {
                              return " Tag Name too Short";
                            }
                            if (state is CheckTagAvailableErrorState) {
                              return state.e;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(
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
                        child: TextFormField(
                          autofocus: false,
                          scribbleEnabled: true,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          enableInteractiveSelection: true,
                          enableSuggestions: false,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          controller: tagCategoryController,
                          scrollPhysics: const ScrollPhysics(),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Tag Category',
                          ),
                          validator: (value) {
                            if (tagCategoryController.text.isEmpty) {
                              return "you should fil Tag Category to continue";
                            }
                            if (tagCategoryController.text.length < 5) {
                              return " Tag Category too Short";
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(
                        height: 15,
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
