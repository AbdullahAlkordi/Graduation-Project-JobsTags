import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/modules/welcomeing/cubit/states.dart';
import '../../login/login_screan.dart';
import '../welcome.dart';

class AppCubit extends Cubit<AppStates> {
  AppCubit() : super(WelcomeInitialState());

  static AppCubit get(context) => BlocProvider.of(context);

  List<BoardigModel> boardig = [
    BoardigModel(
      image: "assets/images/CollaborationSocieties.jpg",
      title: "cooperative societies",
      body:
          "Collaborative societies in different disciplines from around the world to exchange information, learn, questions and answers, and evaluate the solutions offered.",
    ),
    BoardigModel(
      image: 'assets/images/ChatRoom.jpg',
      title: 'Chat Rooms',
      body:
          'Make chats with all the people on the platform while keeping conversations in the cloud, and you can ask for their friendship or just follow them or chat with them.',
    ),
    BoardigModel(
      image: 'assets/images/SharePlatform.jpg',
      title: 'Share Platform',
      body:
          'Your arena to shine and share the posts you want to publish to everyone on the platform, with the possibility of customizing with whomever you want to share, as well as sharing temporary stories.',
    ),
    BoardigModel(
      image: 'assets/images/EvaluateAndTagging.png',
      title: "Tagging and Evaluate",
      body:
          'Distinguish posts, communities, as well as users by tags, making it easier for users to access and search for the content they want, to express their opinion and to rate their quality.',
    ),
    BoardigModel(
      image: 'assets/images/businessGallery.png',
      title: 'Business  Gallery',
      body:
          'You can appear in the work arena by sharing your work at the work fair, and you can also evaluate the work of others and receive an evaluation from them.',
    ),
  ];
  bool islast = false;
  var pagecontroller = PageController();

  Widget buildBoardingItem(
    BoardigModel model,
  ) {
    emit(WelcomeOnBoardingState());
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 50,
                vertical: 10,
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  "${model.image}",
                  fit: BoxFit.cover,

                  // color: Color(0x00400DAE),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 30.0,
        ),
        Expanded(
            child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                '${model.title}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 30,
                ),
                child: Text(
                  '${model.body}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  void onBoardingSkip(context) {
    navigateTo(context, WelcomePage());
    emit(WelcomePageState());
  }

  void nextOnBoarding() {
    pagecontroller.nextPage(
        duration: const Duration(milliseconds: 750),
        curve: Curves.fastEaseInToSlowEaseOut);
    emit(WelcomeOnBoardingState());
  }

  void welcomeAgreeButton(BuildContext context) {
    navigateTo(context, LoginScreen());
    emit(WelcomeLoginState());
  }
}

class BoardigModel {
  final String image;
  final String title;
  final String body;

  BoardigModel({required this.image, required this.title, required this.body});
}
