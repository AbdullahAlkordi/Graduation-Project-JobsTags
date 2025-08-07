import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/models/user_model.dart';
import 'package:jobstags/modules/chats/new_chat_screen.dart';
import '../../shared/network/local/bloc_provider/cubit.dart';
import '../../shared/network/local/bloc_provider/states.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'messaging_screen.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    MessagingCubit.get(context).getAllUsers();
    return BlocConsumer<MessagingCubit, MessagingStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        // MessagingCubit.get(context).getUserChats();

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              MessagingCubit.get(context).getAllUsers();
              navigateTo(context, const NewChatScreen());
            },
            child: const Icon(Icons.add),
          ),
          body: ConditionalBuilder(
            condition: MessagingCubit.get(context).userChats.isNotEmpty,
            builder: (context) => SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) => chatItem(
                              MessagingCubit.get(context).userChats[index],
                              context,
                              MessagingCubit.get(context).userChats[index].uId),
                          separatorBuilder: (context, index) => const SizedBox(
                            height: 16.0,
                          ),
                          itemCount:
                              MessagingCubit.get(context).userChats.length,
                        ),
                        const SizedBox(
                          height: 16.0,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            fallback: (context) => Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          navigateTo(context, const NewChatScreen());
                        },
                        icon: const Icon(Icons.mark_unread_chat_alt_outlined),
                        iconSize: 40,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'You don`t have chats ',
                            style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          const Icon(Icons.credit_card_off_outlined),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        'Start new Chat  ',
                        style: TextStyle(
                          color: context.theme.greyColor,
                          fontSize: 18,
                        ),
                      ),
                    ],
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

Widget chatItem(UsersModel model, context, String id) => InkWell(
      onTap: () {
        MessagingCubit.get(context).openChattingScreen(
          context,
          receiverId: id,
          model: model,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16.0,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              6.0,
            ),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: 5.0,
                      ),
                      child: Container(
                        width: 70.0,
                        height: 70.0,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6.0),
                          image: DecorationImage(
                            image: NetworkImage(
                              model.image,
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: 5.0,
                      ),
                      child: CircleAvatar(
                        radius: 6.0,
                        backgroundColor: Colors.green,
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(
                width: 20.0,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(
                      height: 10.0,
                    ),
                    Text(
                      '${model.bio}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // const Padding(
              //   padding: EdgeInsets.symmetric(
              //     horizontal: 20.0,
              //   ),
              //   child: Column(
              //     children: [
              //       Text(
              //         'Mon',
              //       ),
              //       SizedBox(
              //         height: 10.0,
              //       ),
              //       Icon(
              //         Icons.check,
              //         size: 16.0,
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
