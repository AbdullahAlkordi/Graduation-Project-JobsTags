import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/explore/search_all_screen.dart';
import 'package:jobstags/modules/explore/search_groups_screen.dart';
import 'package:jobstags/modules/explore/search_posts_screen.dart';
import 'package:jobstags/modules/explore/search_users_screen.dart';

import '../tags/search_for_tag.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'search_questions_screen.dart';

class SearchScreen extends StatelessWidget {
  SearchScreen({super.key});

  final ScrollController scrollController = ScrollController();

  late bool isExpanded = false;

  void handleScroll() {
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    if (currentScroll > 0 && maxScroll - currentScroll < 100 && !isExpanded) {
      isExpanded = true;
    } else if (currentScroll == 0 && isExpanded) {
      isExpanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    var ScaffoldKey = GlobalKey<ScaffoldState>();
    TextEditingController _searchController = TextEditingController();

    return BlocConsumer<SearchCubit, SearchStates>(
      listener: (context, state) {
        scrollController.addListener(handleScroll);
        SearchCubit.get(context).isExpanded = isExpanded;
      },
      builder: (context, state) {
        double initHeight = MediaQuery.of(context).size.height / 3;
        double maxHeight = MediaQuery.of(context).size.height;

        return DefaultTabController(
          length: 5,
          initialIndex: 0,
          child: Scaffold(
            key: ScaffoldKey,
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  SearchCubit.get(context).questions = [];
                  SearchCubit.get(context).users = [];
                  SearchCubit.get(context).groups = [];
                  SearchCubit.get(context).posts = [];
                },
                icon: const Icon(
                  Icons.keyboard_arrow_left,
                ),
                iconSize: 35,
              ),
              title: TextFormField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: ' Type To Search ...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  if (_searchController.text.isNotEmpty) {
                    if (_searchController.text.endsWith('#')) {
                      showModalBottomSheet(
                          isScrollControlled: true,
                          useSafeArea: true,
                          context: context,
                          builder: (context) => SearchForTag());
                    }
                    SearchCubit.get(context).empty = false;
                    SearchCubit.get(context).getAllUsers(searchValue: value);
                    SearchCubit.get(context).getAllGroups(searchValue: value);
                    SearchCubit.get(context).getPosts(searchValue: value);
                    SearchCubit.get(context).getQuestions(searchValue: value);
                  }
                  if (_searchController.text.isEmpty) {
                    SearchCubit.get(context).empty = true;
                  }
                },
                onFieldSubmitted: (value) {
                  SearchCubit.get(context).getAllUsers(searchValue: value);
                  SearchCubit.get(context).getAllGroups(searchValue: value);
                  SearchCubit.get(context).getPosts(searchValue: value);
                  SearchCubit.get(context).getQuestions(searchValue: value);
                },
              ),
              actions: [
                if (SearchCubit.get(context).empty == false)
                  IconButton(
                    onPressed: () {
                      SearchCubit.get(context).empty = true;
                      _searchController.clear();
                    },
                    icon: Icon(Icons.clear),
                  ),
              ],
              titleSpacing: 0,
              bottom: TabBar(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 15,
                ),
                isScrollable: true,
                unselectedLabelStyle: TextStyle(
                  color: context.theme.greyColor,
                ),
                tabs: [
                  Tab(
                    text: 'All',
                  ),
                  Tab(
                    text: 'Users',
                  ),
                  Tab(
                    text: 'Groups',
                  ),
                  Tab(
                    text: 'Posts',
                  ),
                  Tab(
                    text: 'Questions',
                  ),
                ],
              ),

              // actions: [
              //   TextFormField(
              //     controller: _searchController,
              //     decoration: InputDecoration(
              //       hintText: ' Type something To search for ...',
              //     ),
              //   ),
              //   IconButton(
              //     onPressed: () {},
              //     icon: const Icon(
              //       Icons.search_rounded,
              //     ),
              //   ),
              // ],
            ),
            body: TabBarView(
              children: [
                SearchAllScreen(),
                SearchUsersScreen(),
                SearchGroupsScreen(),
                SearchPostsScreen(),
                SearchQuestionsScreen(),
              ],
            ),
          ),
        );
      },
    );
  }
}
/*
          body: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                // ListView.separated(
                //   itemBuilder: (context, index) => Container(
                //     width: 200,
                //     height: 200,
                //     decoration: const BoxDecoration(
                //       color: Colors.red,
                //       shape: BoxShape.circle,
                //     ),
                //   ),
                //   separatorBuilder: (context, index) => const SizedBox(
                //     height: 10,
                //   ),
                //   itemCount: 10,
                // ),
              ],
            ),
          ),

 */
