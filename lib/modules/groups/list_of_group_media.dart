import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/group_members.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class AllGroupSharedMedia extends StatelessWidget {
  const AllGroupSharedMedia({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupsCubit, GroupsStates>(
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
              icon: const Icon(Icons.keyboard_arrow_left),
              iconSize: 35,
            ),
            title: Text('Shared Media'),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    return buildMediaQuestion(context, index);
                  },
                  shrinkWrap: true,
                  itemCount: GroupsCubit.get(context).mediaQuestions.length,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildMediaQuestion(BuildContext context, int index) {
    return Container(
      // height: 100,
      // width: 100,
      margin: EdgeInsets.all(10),
      color: Colors.red,
      child: InkWell(
        onTap: () {
          GroupsCubit.get(context).openQuestionAnswersScreen(
              question: GroupsCubit.get(context).mediaQuestions[index],
              context: context);
        },
        child: CachedNetworkImage(
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          imageUrl: GroupsCubit.get(context).mediaQuestions[index].image,
          placeholder: (context, url) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorWidget: (context, url, error) => const Icon(Icons.error_outline),
        ),
      ),
    );
  }
}
