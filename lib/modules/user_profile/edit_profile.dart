import 'dart:io';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import '../../common/components.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class EditProfile extends StatelessWidget {
  const EditProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        ProfileCubit cubit = ProfileCubit.get(context);
        var userModel = currentUser;
        File? coverImage = cubit.EditedCover;
        File? profileImage = cubit.EditedProfile;
        var scaffoldKey = GlobalKey<ScaffoldState>();

        // declearing fields controllers
        var nameController = TextEditingController();
        var bioController = TextEditingController();
        var phoneController = TextEditingController();
        var uIdKeyController = TextEditingController();

        // assigning fields controllers
        nameController.text = currentUser!.name;
        bioController.text = currentUser!.bio;
        phoneController.text = currentUser!.phone;
        uIdKeyController.text = currentUser!.uIdKey;
        String? cover = cubit.coverPath;
        String? profile = cubit.profilePath;
        return Scaffold(
          key: scaffoldKey,
          appBar: AppBar(
            title: const Text(
              "Edit Profile",
            ),
            leading: ConditionalBuilder(
              condition: !cubit.isUpdatting,
              builder: (BuildContext context) {
                return IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                    cubit.EditedProfile = null;
                    cubit.EditedCover = null;
                  },
                  icon: const Icon(Icons.keyboard_arrow_left),
                  iconSize: 35,
                );
              },
              fallback: (BuildContext context) {
                return IconButton(
                  onPressed: () {
                    showMessageOnScreen(
                      message:
                          " You cant`t rollback while update !! if out from the app manually the update will be canceled ",
                      backgroundColor: Colors.black12,
                      textColor: Colors.white,
                    );
                  },
                  icon: const Icon(Icons.keyboard_arrow_left),
                  iconSize: 35,
                );
              },
            ),
            actions: [
              ConditionalBuilder(
                condition: !cubit.isUpdatting,
                builder: (BuildContext context) {
                  return TextButton(
                    onPressed: () async {
                      await cubit.updateIndexes(
                        bio: bioController.text,
                        phone: phoneController.text,
                        name: nameController.text,
                        uIdKey: uIdKeyController.text,
                        email: currentUser!.email,
                        cover: ProfileCubit.get(context).coverPath ??
                            currentUser!.cover,
                        image: ProfileCubit.get(context).profilePath ??
                            currentUser!.image,
                        groupList: currentUser!.groupList,
                        postsList: currentUser!.postsList,
                      );
                    },
                    child: Text("UPDATE"),
                  );
                },
                fallback: (BuildContext context) {
                  return CircularProgressIndicator();
                },
              ),
              SizedBox(
                width: 10,
              ),
            ],
            titleSpacing: 0.0,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  height: 260,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            // Cover Image
                            coverImage == null
                                ? InkWell(
                                    child: Container(
                                      width: double.infinity,
                                      height: 200,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.only(
                                          bottomLeft: Radius.circular(15),
                                          bottomRight: Radius.circular(15),
                                        ),
                                        image: DecorationImage(
                                          image: NetworkImage(
                                              "${ProfileCubit.get(context).user?.cover}"),
                                          alignment: Alignment.topCenter,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAliasWithSaveLayer,
                                    ),
                                    onTap: () {
                                      showEditOptions(
                                          scaffoldKey: scaffoldKey,
                                          openCamera: () {
                                            cubit.getCoverImageFromCamera();
                                          },
                                          openGallery: () {
                                            cubit.getCoverImageFromGallery();
                                          })?.closed;
                                    },
                                  )
                                : InkWell(
                                    child: Container(
                                      width: double.infinity,
                                      height: 200,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.only(
                                          bottomLeft: Radius.circular(15),
                                          bottomRight: Radius.circular(15),
                                        ),
                                        image: DecorationImage(
                                          image: FileImage(coverImage),
                                          alignment: Alignment.topCenter,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAliasWithSaveLayer,
                                    ),
                                    onTap: () {
                                      showEditOptions(
                                          scaffoldKey: scaffoldKey,
                                          openCamera: () {
                                            cubit.getCoverImageFromCamera();
                                          },
                                          openGallery: () {
                                            cubit.getCoverImageFromGallery();
                                          })?.closed;
                                    },
                                  ),
                            IconButton(
                              onPressed: () {
                                showEditOptions(
                                    scaffoldKey: scaffoldKey,
                                    openCamera: () {
                                      cubit.getCoverImageFromCamera();
                                    },
                                    openGallery: () {
                                      cubit.getCoverImageFromGallery();
                                    })?.closed;
                              },
                              icon: CircleAvatar(
                                  radius: 18,
                                  child: Icon(
                                    Icons.camera_alt_outlined,
                                    size: 17,
                                  )),
                              color: context.theme.backgroundColor,
                            ),
                          ],
                        ),
                      ),
                      // Profile Image
                      profileImage == null
                          ? InkWell(
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  CircleAvatar(
                                    radius: 66,
                                    backgroundColor:
                                        context.theme.backgroundColor,
                                    child: CircleAvatar(
                                      radius: 60.0,
                                      backgroundImage: NetworkImage(
                                          "${ProfileCubit.get(context).user?.image}"),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      showEditOptions(
                                          scaffoldKey: scaffoldKey,
                                          openCamera: () {
                                            cubit.getProfileImageFromCamera();
                                          },
                                          openGallery: () {
                                            cubit.getProfileImageFromGallery();
                                          })?.closed;
                                    },
                                    icon: CircleAvatar(
                                        radius: 18,
                                        child: Icon(
                                          Icons.camera_alt_outlined,
                                          size: 17,
                                        )),
                                    color: context.theme.backgroundColor,
                                  ),
                                ],
                              ),
                              onTap: () {
                                showEditOptions(
                                    scaffoldKey: scaffoldKey,
                                    openCamera: () {
                                      cubit.getProfileImageFromCamera();
                                    },
                                    openGallery: () {
                                      cubit.getProfileImageFromGallery();
                                    })?.closed;
                              },
                            )
                          : InkWell(
                              child: Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  CircleAvatar(
                                    radius: 66,
                                    backgroundColor:
                                        context.theme.backgroundColor,
                                    child: CircleAvatar(
                                      radius: 60.0,
                                      backgroundImage: FileImage(profileImage),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      showEditOptions(
                                          scaffoldKey: scaffoldKey,
                                          openCamera: () {
                                            cubit.getProfileImageFromCamera();
                                          },
                                          openGallery: () {
                                            cubit.getProfileImageFromGallery();
                                          })?.closed;
                                    },
                                    icon: CircleAvatar(
                                        radius: 18,
                                        child: Icon(
                                          Icons.camera_alt_outlined,
                                          size: 17,
                                        )),
                                    color: context.theme.backgroundColor,
                                  ),
                                ],
                              ),
                              onTap: () {
                                showEditOptions(
                                    scaffoldKey: scaffoldKey,
                                    openCamera: () {
                                      cubit.getProfileImageFromCamera();
                                    },
                                    openGallery: () {
                                      cubit.getProfileImageFromGallery();
                                    })?.closed;
                              },
                            )
                    ],
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                DefaultTextFormField(
                    action: TextInputAction.next,
                    controller: nameController,
                    type: TextInputType.name,
                    label: '  your name  ',
                    prefix: Icons.person_2_outlined,
                    onChange: (value) {
                      currentUser?.name = value!;
                    }),
                SizedBox(
                  height: 20,
                ),
                DefaultTextFormField(
                    action: TextInputAction.next,
                    controller: uIdKeyController,
                    type: TextInputType.name,
                    label: '  your Id Key  ',
                    prefix: Icons.account_tree,
                    onChange: (value) {
                      currentUser?.uIdKey = value!;
                    }),
                SizedBox(
                  height: 20,
                ),
                DefaultTextFormField(
                    action: TextInputAction.next,
                    controller: bioController,
                    type: TextInputType.text,
                    label: '  your Bio ..  ',
                    prefix: Icons.receipt_sharp,
                    maxLines: 3,
                    onChange: (value) {
                      currentUser?.bio = value!;
                    }),
                SizedBox(
                  height: 20,
                ),
                DefaultTextFormField(
                    action: TextInputAction.done,
                    controller: phoneController,
                    type: TextInputType.phone,
                    label: '  your phone  ',
                    prefix: Icons.numbers,
                    onChange: (value) {
                      currentUser?.phone = value!;
                    }),
              ],
            ),
          ),
        );
      },
    );
  }
}
