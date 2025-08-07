import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/settings/cubit/cubit.dart';
import 'package:jobstags/modules/settings/cubit/states.dart';
import 'package:jobstags/shared/network/remote/cach_helper.dart';

import '../../common/components.dart';
import '../photo_screen_viewer.dart';
import '../user_profile/thired_profile.dart';
import 'account_manage.dart';

class SettingsScrean extends StatelessWidget {
  const SettingsScrean({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsStates>(
      builder: (context, state) {
        return BlocConsumer<SettingsCubit, SettingsStates>(
          listener: (context, state) {
            // TODO: implement listener
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        navigateTo(
                          context,
                          ThirdProfile(),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 5),
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: double.infinity,
                                height: 200,
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(15)),
                                  image: DecorationImage(
                                    image: NetworkImage(currentUser!.cover),
                                    alignment: Alignment.topCenter,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                // child: const Image(
                                //   image: AssetImage("assets/images/post5.jpg"),
                                //   fit: BoxFit.cover,
                                //   height: 200,
                                //   width: double.infinity,
                                //   matchTextDirection: true,
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(15)),
                                color: context.theme.backgroundColor!
                                    .withOpacity(0.7),
                                border: Border.all(color: Colors.grey),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 66,
                                          backgroundColor: Colors.black,
                                          child: InkWell(
                                            onTap: () {
                                              navigateTo(
                                                context,
                                                PhotoScreenViewer(
                                                  image: currentUser!.image,
                                                ),
                                              );
                                            },
                                            child: CircleAvatar(
                                              radius: 60.0,
                                              backgroundImage: NetworkImage(
                                                  "${currentUser!.image}"),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "${currentUser!.name}",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 20,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            "${currentUser!.bio}",
                                            maxLines: 2,
                                            overflow: TextOverflow.clip,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              overflow: TextOverflow.clip,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    InkWell(
                      onTap: () {
                        // CachHelper.saveList(
                        //     key: 'email', value: 'test@gmail.com');
                        // CachHelper.saveList(
                        //     key: 'passwords', value: '123456789');
                      },
                      child: Card(
                        child: ListTile(
                          title: Text(
                            'Privacy',
                            style: TextStyle(
                              color: context.theme.greyColor,
                            ),
                          ),
                          leading: Icon(
                            Icons.lock_person,
                            color: context.theme.greyColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    InkWell(
                      onTap: () {
                        // var emails = CachHelper.getListString(key: 'email');
                        // var pass = CachHelper.getListString(key: 'passwords');
                        // print(emails);
                        // print(pass);
                      },
                      child: Card(
                        child: ListTile(
                          title: Text(
                            'Language',
                            style: TextStyle(
                              color: context.theme.greyColor,
                            ),
                          ),
                          leading: Icon(
                            Icons.language_outlined,
                            color: context.theme.greyColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Card(
                      child: ListTile(
                        title: Text(
                          'Help',
                          style: TextStyle(
                            color: context.theme.greyColor,
                          ),
                        ),
                        leading: Icon(
                          Icons.help_outline,
                          color: context.theme.greyColor,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Card(
                      child: ListTile(
                        title: Text(
                          'About',
                          style: TextStyle(
                            color: context.theme.greyColor,
                          ),
                        ),
                        leading: Icon(
                          Icons.info_outline,
                          color: context.theme.greyColor,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    InkWell(
                      onTap: () {
                        navigateTo(context, AccountManage());
                      },
                      child: Card(
                        child: ListTile(
                          title: Text(
                            'Account Management',
                            style: TextStyle(
                              color: context.theme.greyColor,
                            ),
                          ),
                          leading: Icon(
                            Icons.settings,
                            color: context.theme.greyColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
