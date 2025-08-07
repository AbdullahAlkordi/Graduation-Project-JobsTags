import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/settings/cubit/cubit.dart';
import 'package:jobstags/modules/settings/cubit/states.dart';
import 'package:jobstags/shared/network/remote/cach_helper.dart';

class AccountManage extends StatelessWidget {
  const AccountManage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsCubit, SettingsStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.arrow_back_ios_new)),
            title: const Text('Account Management'),
            titleSpacing: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                // InkWell(
                //   onTap: () {
                //     // showModalBottomSheet(
                //     //   context: context,
                //     //   isScrollControlled: true,
                //     //   builder: (context) {
                //     //     return Padding(
                //     //       padding: EdgeInsets.all(20),
                //     //       child: Column(
                //     //         children: [
                //     //           Row(
                //     //             children: [
                //     //               const SizedBox(
                //     //                 width: 20,
                //     //               ),
                //     //               const Text(
                //     //                 "Your Accounts : ",
                //     //                 style: TextStyle(
                //     //                     fontSize: 22,
                //     //                     fontWeight: FontWeight.w500),
                //     //               ),
                //     //               IconButton(
                //     //                 onPressed: () {
                //     //                   Navigator.pop(context);
                //     //                 },
                //     //                 icon: const Icon(Icons.close_outlined),
                //     //                 splashColor: Colors.transparent,
                //     //                 splashRadius: 22,
                //     //                 iconSize: 22,
                //     //                 padding: EdgeInsets.zero,
                //     //                 constraints: const BoxConstraints(
                //     //                   minWidth: 40,
                //     //                 ),
                //     //               ),
                //     //               const SizedBox(
                //     //                 width: 20,
                //     //               ),
                //     //             ],
                //     //           ),
                //     //           ConditionalBuilder(
                //     //             condition: SettingsCubit.get(context)
                //     //                     .emails
                //     //                     .isNotEmpty &&
                //     //                 SettingsCubit.get(context)
                //     //                     .passwords
                //     //                     .isNotEmpty,
                //     //             builder: (context) {
                //     //               return Expanded(
                //     //                 child: ListView.separated(
                //     //                   itemBuilder: (context, index) {
                //     //                     return InkWell(
                //     //                       onTap: () {
                //     //                         if (SettingsCubit.get(context)
                //     //                                 .emails[index] !=
                //     //                             currentUser!.email) {
                //     //                           showDialog(
                //     //                               context: context,
                //     //                               builder: (context) =>
                //     //                                   AlertDialog(
                //     //                                     title: Text(
                //     //                                         'Are you sure ? You are going to signin with :  '),
                //     //                                     content: Text(
                //     //                                         '${SettingsCubit.get(context).emails[index]}'),
                //     //                                     actions: [
                //     //                                       MaterialButton(
                //     //                                         onPressed: () {
                //     //                                           SettingsCubit.get(
                //     //                                                   context)
                //     //                                               .switchAccount(
                //     //                                             email: SettingsCubit
                //     //                                                     .get(
                //     //                                                         context)
                //     //                                                 .emails[index],
                //     //                                             password: SettingsCubit
                //     //                                                     .get(
                //     //                                                         context)
                //     //                                                 .passwords[index],
                //     //                                             context:
                //     //                                                 context,
                //     //                                           );
                //     //                                         },
                //     //                                         child:
                //     //                                             Text(' Yes '),
                //     //                                         padding:
                //     //                                             EdgeInsets.all(
                //     //                                                 8),
                //     //                                       ),
                //     //                                       MaterialButton(
                //     //                                         onPressed: () {
                //     //                                           Navigator.of(
                //     //                                                   context)
                //     //                                               .pop();
                //     //                                         },
                //     //                                         child: Text(' No '),
                //     //                                         padding:
                //     //                                             EdgeInsets.all(
                //     //                                                 8),
                //     //                                       ),
                //     //                                     ],
                //     //                                   ));
                //     //                         } else {
                //     //                           showDialog(
                //     //                               context: context,
                //     //                               builder: (context) =>
                //     //                                   AlertDialog(
                //     //                                     title: Text(
                //     //                                         'You are Already using This Email ?? '),
                //     //                                     content: Text(
                //     //                                         '${SettingsCubit.get(context).emails[index]}'),
                //     //                                   ));
                //     //                         }
                //     //
                //     //                         var email = CachHelper.getData(
                //     //                             key: 'email');
                //     //                         var pass = CachHelper.getData(
                //     //                             key: 'password');
                //     //                         print(pass);
                //     //                         print(email);
                //     //                       },
                //     //                       child: Card(
                //     //                         child: ListTile(
                //     //                           title: Text(
                //     //                             'email : ',
                //     //                             style: TextStyle(
                //     //                               color:
                //     //                                   context.theme.greyColor,
                //     //                             ),
                //     //                           ),
                //     //                           subtitle: Text(
                //     //                             ' ${SettingsCubit.get(context).emails[index]}',
                //     //                             style: TextStyle(
                //     //                               color:
                //     //                                   context.theme.greyColor,
                //     //                             ),
                //     //                           ),
                //     //                           trailing: IconButton(
                //     //                             onPressed: () {},
                //     //                             icon: Icon(
                //     //                               Icons.delete,
                //     //                               color: Colors.red,
                //     //                             ),
                //     //                           ),
                //     //                         ),
                //     //                       ),
                //     //                     );
                //     //                   },
                //     //                   separatorBuilder: (context, index) {
                //     //                     return const SizedBox(
                //     //                       height: 10,
                //     //                     );
                //     //                   },
                //     //                   itemCount: SettingsCubit.get(context)
                //     //                       .emails
                //     //                       .length,
                //     //                 ),
                //     //               );
                //     //             },
                //     //             fallback: (context) {
                //     //               return const Expanded(
                //     //                   child: Center(
                //     //                 child: Text('No Emails were Saved !!'),
                //     //               ));
                //     //             },
                //     //           ),
                //     //         ],
                //     //       ),
                //     //     );
                //     //   },
                //     // );
                //   },
                //   child: Card(
                //     child: ListTile(
                //       title: Text(
                //         'Switch Account',
                //         style: TextStyle(
                //           color: context.theme.greyColor,
                //         ),
                //       ),
                //       leading: Icon(
                //         Icons.switch_account,
                //         color: context.theme.greyColor,
                //       ),
                //     ),
                //   ),
                // ),
                const SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                              title: const Text('Are you sure ?? '),
                              actions: [
                                MaterialButton(
                                  onPressed: () {
                                    var email =
                                        CachHelper.getData(key: 'userEmail');
                                    var password =
                                        CachHelper.getData(key: 'userPassword');
                                    SettingsCubit.get(context)
                                        .deleteAccount(context);
                                  },
                                  padding: const EdgeInsets.all(8),
                                  child: const Text(' Yes '),
                                ),
                                MaterialButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  padding: const EdgeInsets.all(8),
                                  child: const Text(' No '),
                                ),
                              ],
                            ));
                  },
                  child: Card(
                    child: ListTile(
                      title: Text(
                        'Delete Account',
                        style: TextStyle(
                          color: context.theme.greyColor,
                        ),
                      ),
                      leading: Icon(
                        Icons.no_accounts_outlined,
                        color: context.theme.greyColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                InkWell(
                  onTap: () {
                    showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                              title: const Text('Are you sure ?? '),
                              actions: [
                                MaterialButton(
                                  onPressed: () {
                                    SettingsCubit.get(context)
                                        .UserLogout(context);
                                  },
                                  child: const Text(' Yes '),
                                  padding: const EdgeInsets.all(8),
                                ),
                                MaterialButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text(' No '),
                                  padding: const EdgeInsets.all(8),
                                ),
                              ],
                            ));
                  },
                  child: Card(
                    child: ListTile(
                      title: Text(
                        'Logout',
                        style: TextStyle(
                          color: context.theme.greyColor,
                        ),
                      ),
                      leading: Icon(
                        Icons.logout,
                        color: context.theme.greyColor,
                      ),
                    ),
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
}
