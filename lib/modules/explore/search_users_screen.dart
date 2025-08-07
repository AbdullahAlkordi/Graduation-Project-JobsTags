import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import '../../common/components.dart';
import '../user_profile/show_selected_user_screen.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class SearchUsersScreen extends StatelessWidget {
  const SearchUsersScreen({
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
                        UserProfileScreen(
                            id: SearchCubit.get(context).users[index].uId,
                            user: SearchCubit.get(context).users[index]));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: ListTile(
                      title: Text(
                        SearchCubit.get(context).users[index].name,
                        maxLines: 1,
                        style: TextStyle(
                          color: context.theme.blueColor,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      leading: CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.blueAccent,
                        backgroundImage: NetworkImage(
                            SearchCubit.get(context).users[index].image),
                      ),
                      subtitle: Text(
                        SearchCubit.get(context).users[index].bio,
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
                itemCount: SearchCubit.get(context).users.length,
              ),
            ],
          ),
        );
      },
    );
  }
}
