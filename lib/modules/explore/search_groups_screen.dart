import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import '../../common/components.dart';
import '../groups/group_messaging_screan.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SearchGroupsScreen extends StatelessWidget {
  const SearchGroupsScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SearchCubit, SearchStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        return SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    navigateTo(
                        context,
                        GroupMessagingScreen(
                            model: SearchCubit.get(context).groups[index]));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: ListTile(
                      title: Text(
                        SearchCubit.get(context).groups[index].name,
                        maxLines: 1,
                        style: TextStyle(
                          color: context.theme.blueColor,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      leading: Container(
                        height: 150,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        child: CachedNetworkImage(
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          imageUrl:
                              SearchCubit.get(context).groups[index].image,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                      subtitle: Text(
                        SearchCubit.get(context).groups[index].discribtion,
                        maxLines: 2,
                        style: TextStyle(
                            color: context.theme.greyColor,
                            overflow: TextOverflow.clip),
                      ),
                    ),
                  ),
                ),
                separatorBuilder: (context, index) => SizedBox(
                  height: 10,
                ),
                itemCount: SearchCubit.get(context).groups.length,
              ),
            ],
          ),
        );
      },
    );
  }
}
