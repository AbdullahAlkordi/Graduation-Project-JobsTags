import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/constants.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/send_post/send_post_screan.dart';
import '../../modules/explore/search_screen.dart';
import '../../shared/network/local/bloc_provider/cubit.dart';
import '../../shared/network/local/bloc_provider/states.dart';
import '../../shared/network/remote/cach_helper.dart';

class AppHomeLayout extends StatelessWidget {
  const AppHomeLayout({super.key, required this.user});

  final String user;

  @override
  Widget build(BuildContext context) {
    gettingInfo(user);
    var email = CachHelper.getData(key: 'userEmail');
    var password = CachHelper.getData(key: 'userPassword');
    FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    return BlocConsumer<AppHomeCubit, AppHomeStates>(
      listener: (context, state) {
        if (state == AddNewPostState) {
          navigateTo(context, const PostsScreen());
        }

        // AppHomeCubit.get(context).getUserData(context);
      },
      builder: (context, state) {
        var scaffoldKey = GlobalKey<ScaffoldState>();
        AppHomeCubit cubit = AppHomeCubit.get(context);
        return ConditionalBuilder(
          condition: state is HomeLayoutInitialState,
          builder: (BuildContext context) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          },
          fallback: (BuildContext context) {
            return Scaffold(
              key: scaffoldKey,
              appBar: AppBar(
                titleSpacing: 5,
                title: const Text('Job Tags'),
                leading: IconButton(
                  onPressed: () {
                    print(trying);
                    print(user);
                    cubit.displayUserProfileScreen(context, user);
                  },
                  icon: const Icon(Icons.person_outline_outlined),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      // showSearch(context: context, delegate: CustomSearch());
                      navigateTo(context, SearchScreen());
                    },
                    icon: const Icon(Icons.search_sharp),
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                ],
              ),
              bottomNavigationBar: BottomNavigationBar(
                  currentIndex: cubit.currentIndex,
                  selectedItemColor: context.theme.blueColor,
                  unselectedItemColor: context.theme.greyColor,
                  onTap: (value) {
                    cubit.ChangeNavBarIndex(value, context);
                    print(value);
                    // setState(() {
                    //   current = value;
                    // });
                  },
                  items: [
                    BottomNavigationBarItem(
                      backgroundColor: context.theme.backgroundColor,
                      icon: const Icon(Icons.home),
                      label: 'Home',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.mark_unread_chat_alt),
                      label: 'Chats',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.camera_alt_outlined),
                      label: 'Post',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.people_alt_outlined),
                      label: 'Groups',
                    ),
                    const BottomNavigationBarItem(
                      icon: Icon(Icons.person_pin_outlined),
                      label: 'Settings',
                    ),
                  ]),
              body: cubit.Screans[cubit.currentIndex],
            );
          },
        );
      },
    );
  }
}

class CustomSearch extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) {
    // TODO: implement buildActions
    throw UnimplementedError();
  }

  @override
  Widget? buildLeading(BuildContext context) {
    // TODO: implement buildLeading
    throw UnimplementedError();
  }

  @override
  Widget buildResults(BuildContext context) {
    // TODO: implement buildResults
    throw UnimplementedError();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // TODO: implement buildSuggestions
    throw UnimplementedError();
  }
}
