import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/firebase_options.dart';
import 'package:jobstags/modules/login/login_screan.dart';
import 'package:jobstags/modules/settings/cubit/cubit.dart';
import 'package:jobstags/shared/network/local/bloc_observer.dart';
import 'package:jobstags/shared/network/local/bloc_provider/cubit.dart';
import 'package:jobstags/shared/network/remote/cach_helper.dart';
import 'common/constants.dart';
import 'layout/home_layout/home_layout.dart';
import 'modules/chats/cubit/cubit.dart';
import 'modules/explore/cubit/cubit.dart';
import 'modules/groups/cubit/cubit.dart';
import 'modules/home/cubit/cubit.dart';
import 'modules/login/cubit/cubit.dart';
import 'modules/register/cubit/cubit.dart';
import 'modules/tags/cubit/cubit.dart';
import 'modules/user_profile/cubit/cubit.dart';
import 'modules/welcomeing/cubit/cubit.dart';
import 'modules/welcomeing/on_boarding_screan.dart';
import 'modules/welcomeing/welcome.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // await FirebaseAuth.instance.
  await FirebaseFirestore.setLoggingEnabled(true);
  await FirebaseAppCheck.instance.activate(
    webProvider: ReCaptchaV3Provider('recaptcha-v3-site-key'),
  );
  // await FirebaseAppCheck.instance.activate(androidProvider: AndroidProvider.playIntegrity);
  await CachHelper.init();
  Bloc.observer = MyBlocObserver();
  uId = CachHelper.getData(key: 'uId');
  var onBoarding = CachHelper.getData(key: 'onBoarding');
  var AgreeToUse = CachHelper.getData(key: 'AgreeToUse');
  Widget startWidget;

  if (onBoarding != null) {
    if (AgreeToUse != null) {
      if (uId != null) {
        startWidget = AppHomeLayout(
          user: uId.toString(),
        );
        gettingInfo(uId.toString());
      } else {
        startWidget = LoginScreen();
      }
    } else {
      startWidget = const WelcomePage();
    }
  } else {
    startWidget = const onBoardingScrean();
  }
  // flutterfire configure --project=whatsapp-me-b67c7
  runApp(MyApp(
    startWidget: startWidget,
  ));
}

class MyApp extends StatelessWidget {
  MyApp({super.key, required this.startWidget});

  final Widget startWidget;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AppLoginCubit()),
        BlocProvider(create: (context) => AppCubit()),
        BlocProvider(create: (context) => TagsCubit()),
        BlocProvider(create: (context) => AppRegisterCubit()),
        BlocProvider(
            create: (context) => AppHomeCubit()..getUserData(uId.toString())),
        BlocProvider(create: (context) => SettingsCubit()),
        BlocProvider(create: (context) => HomeCubit()),
        BlocProvider(create: (context) => MessagingCubit()..getAllUsers()),
        BlocProvider(create: (context) => SearchCubit()),
        BlocProvider(create: (context) => ProfileCubit()..getUserData(uId)),
        BlocProvider(
            create: (context) => GroupsCubit()
              ..getUserGroups()
              ..getAllUsers()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: lightTheme(),
        darkTheme: darkTheme(),
        themeMode: ThemeMode.system,
        title: 'Job Tags',
        home: startWidget,
      ),
    );
  }
}
