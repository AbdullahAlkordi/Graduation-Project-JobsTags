import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/modules/explore/cubit/states.dart';

import '../../../common/components.dart';
import '../../../models/groups_model.dart';
import '../../../models/like_model.dart';
import '../../../models/posts_model.dart';
import '../../../models/question_model.dart';
import '../../../models/user_model.dart';

class SearchCubit extends Cubit<SearchStates> {
  SearchCubit() : super(SearchInitialState());

  static SearchCubit get(context) => BlocProvider.of(context);
  bool empty = true;

  Future<bool?> firebaseErrorMessage({required String error}) =>
      showMessageOnScreen(
          backgroundColor: Colors.red,
          message: error.toString(),
          textColor: Colors.white);

  void startSearchAll() {}

  List<UsersModel> userChats = [];
  List<UsersModel> users = [];

  void getAllUsers({required String searchValue}) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .orderBy('name', descending: true)
          .where('name', isLessThanOrEqualTo: '$searchValue\uffff')
          .where('name', isGreaterThanOrEqualTo: '$searchValue')
          .get()
          .then((event) {
        users = [];
        event.docs.forEach((element) {
          users.add(UsersModel.fromJson(element.data()));
          // if (currentUser!.chats.contains(element.id)) {
          //   userChats.add(UsersModel.fromJson(element.data()));
          //
          //   // element.reference.collection('chats').doc(element.id).collection(
          //   //     'messages').get().then((value) {
          //   //   value.docs.forEach((element1) {
          //   //     messages.add(MessagesModel.fromJson(element1.data()));
          //   //   });
          //   // });
          // }
        });
        emit(GetAllUsersDataSuccessState());
      }).catchError((e) {
        emit(GetAllUsersDataErrorState(e.toString()));
        firebaseErrorMessage(error: e.toString());
      });
    } on FirebaseException catch (e) {
      emit(GetAllUsersDataErrorState(e.toString()));
      firebaseErrorMessage(error: e.toString());
    }
  }

  List<GroupsModel> groups = [];
  List<GroupsModel> userGroups = [];

  void getAllGroups({required String searchValue}) {
    FirebaseFirestore.instance
        .collection('groups')
        .orderBy('timestamp', descending: true)
        .where('name', isGreaterThanOrEqualTo: '$searchValue\u{1D11E}')
        .where('name', isLessThanOrEqualTo: '$searchValue\uf8ff')
        .get()
        .then((event) {
      groups = [];
      event.docs.forEach((element) {
        if (element.data()['searchable'] == true) {
          groups.add(GroupsModel.fromJson(element.data()));
        }
      });
      emit(GetAllGroupsDataSuccessState());
    }).catchError((e) {
      firebaseErrorMessage(error: e.code);
      print(e.toString());
      emit(GetAllGroupsDataErrorState(e.toString()));
    });
  }

  List<PostModel> posts = [];

  void getPosts({required String searchValue}) {
    emit(GetAllPostsDataLoadingState());
    try {
      posts = [];
      FirebaseFirestore.instance
          .collection("posts")
          .orderBy('timestamp', descending: true)
          .where('text', isGreaterThanOrEqualTo: searchValue)
          .where('text', isLessThanOrEqualTo: '$searchValue\uf8ff')
          .get()
          .then((value) {
        posts = [];
        value.docs.forEach((element) {
          posts.add(PostModel.fromJson(element.data()));
          // getPostsLikes(postID: element.id);
        });
        emit(GetAllPostsDataSuccessState());
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GetAllPostsDataErrorState(e.toString()));
    }
  }

  List<QuestionsModel> questions = [];

  void getQuestions({required String searchValue}) {
    try {
      FirebaseFirestore.instance.collection("groups").get().then((onValue) {
        onValue.docs.forEach((group) {
          FirebaseFirestore.instance
              .collection("groups")
              .doc(group.id)
              .collection('questions')
              .orderBy('timestamp')
              // .where('content', isGreaterThanOrEqualTo: searchValue)
              .where('content', isLessThanOrEqualTo: '$searchValue\u{1D11E}')
              .get()
              .then((event) {
            questions = [];
            event.docs.forEach((element) {
              questions.add(QuestionsModel.fromJson(element.data()));
            });
            emit(GettingQuestionsSuccessState());
          });
        });
      }).catchError((e) {
        firebaseErrorMessage(error: e.toString());
        emit(GettingQuestionsErrorState(e.toString()));
      });
    } on FirebaseException catch (e) {
      firebaseErrorMessage(error: e.toString());
      emit(GettingQuestionsErrorState(e.toString()));
    }
  }

  bool isExpanded = false;

  handleScroll({
    required ScrollController scrollController,
  }) {
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    if (currentScroll > 0 && maxScroll - currentScroll < 100 && !isExpanded) {
      isExpanded = true;
      emit(ScrollingToTheBottomState());
    } else if (currentScroll == 0 && isExpanded) {
      isExpanded = false;
      emit(ScrollingToTheTopState());
    }
  }
}

/*
Sure, I can help you with that. Here's an example of how you can implement a small bottomsheet that adapts its size as the user scrolls in a Flutter app while displaying a list of items fetched from Firebase:

This code creates a small bottom sheet that expands when the user starts scrolling and the list of items inside the bottom sheet exceeds the initial height. The bottom sheet will expand to a maximum of 90% of the screen height.

Here's how you can implement this in a Flutter app:

1. Create a `BottomSheet` widget that contains a `ListView` with the list of items fetched from Firebase.
2. Set the initial height of the `BottomSheet` to a small value, e.g., 50 or 100.
3. Add a `ScrollController` to the `ListView` and listen for the `scroll` event.
4. When the user starts scrolling and the list height exceeds the initial `BottomSheet` height, expand the `BottomSheet` to a larger height (e.g., 90% of the screen height).
5. When the user reaches the top of the list, collapse the `BottomSheet` back to the initial height.

Here's an example of how you can implement this in Flutter:

```dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdaptiveBottomSheetPage extends StatefulWidget {
  @override
  _AdaptiveBottomSheetPageState createState() => _AdaptiveBottomSheetPageState();
}

class _AdaptiveBottomSheetPageState extends State<AdaptiveBottomSheetPage> {
  final _firestore = FirebaseFirestore.instance;
  final _scrollController = ScrollController();
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll > 0 && maxScroll - currentScroll < 100 && !_isExpanded) {
      setState(() {
        _isExpanded = true;
      });
    } else if (currentScroll == 0 && _isExpanded) {
      setState(() {
        _isExpanded = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Adaptive Bottom Sheet'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('items').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final items = snapshot.data!.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
            return Stack(
              children: [
                ListView.builder(
                  controller: _scrollController,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(items[index]['name']),
                      subtitle: Text(items[index]['description']),
                    );
                  },
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    height: _isExpanded ? 0.9 * MediaQuery.of(context).size.height : 100,
                    child: BottomSheet(
                      onClosing: () {},
                      builder: (context) {
                        return ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              title: Text(items[index]['name']),
                              subtitle: Text(items[index]['description']),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
```

In this example, we use a `StreamBuilder` to fetch the items from Firebase and display them in a `ListView`. We also have a `BottomSheet` that initially takes up a small portion of the screen height (100 pixels). When the user scrolls and the list height exceeds the initial `BottomSheet` height, the `BottomSheet` expands to 90% of the screen height. When the user reaches the top of the list, the `BottomSheet` collapses back to the initial height.

The key elements are:

1. Using a `ScrollController` to listen for the `scroll` event and track the user's scrolling.
2. Expanding the `BottomSheet` when the user scrolls and the list height exceeds the initial `BottomSheet` height.
3. Collapsing the `BottomSheet` when the user reaches the top of the list.
4. Animating the height changes of the `BottomSheet` using the `AnimatedContainer` widget.

This approach should give you a good starting point for implementing an adaptive bottom sheet in your Flutter app while displaying a list of items fetched from Firebase.
 */
