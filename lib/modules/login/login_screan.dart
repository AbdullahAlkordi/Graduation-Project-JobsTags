// ignore_for_file: non_constant_identifier_names, prefer_final_fields, duplicate_ignore, prefer_interpolation_to_compose_strings, avoid_print
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import '../register/register_screan.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';
import 'forget_password.dart';

// ignore: must_be_immutable
class LoginScreen extends StatelessWidget {
  LoginScreen({
    super.key,
  });

  var FormKey = GlobalKey<FormState>();
  bool isClicked = true;
  TextEditingController _emailcontroller = TextEditingController();
  TextEditingController _passcontroller = TextEditingController();
  var ScaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AppLoginCubit(),
      child: BlocConsumer<AppLoginCubit, AppLoginStates>(
        listener: (context, state) {},
        builder: (context, state) {
          var cubit = AppLoginCubit.get(context);
          return Scaffold(
            key: ScaffoldKey,
            body: Container(
              alignment: Alignment.center,
              child: SingleChildScrollView(
                child: Form(
                  key: FormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 30.0,
                          horizontal: 50,
                        ),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30.0)),
                        child: const Text(
                          "JOBS TAGS",
                          style: TextStyle(
                            fontSize: 30.0,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(20.0),
                        margin: const EdgeInsets.symmetric(horizontal: 20.0),
                        decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(40.0)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: context.theme.blueColor,
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              child: MaterialButton(
                                onPressed: () {
                                  if (FormKey.currentState!.validate()) {
                                    cubit.UserLogin(
                                        context: context,
                                        email: _emailcontroller.text,
                                        password: _passcontroller.text);
                                    print(_emailcontroller.text);
                                    print(_passcontroller.text);
                                    FocusScope.of(context).unfocus();
                                    print(_emailcontroller.text);
                                    print(_passcontroller.text);
                                  }
                                },
                                child: Text(
                                  " LOGIN ",
                                  style: TextStyle(
                                    color: context.theme.greyColor,
                                    fontSize: 15.0,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 10.0,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: context.theme.backgroundColor,
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              child: MaterialButton(
                                onPressed: () {
                                  navigateTo(context, RegisterScrean());

                                  // setState(() {
                                  //   Clicked = Colors.white;
                                  //   Navigator.pushAndRemoveUntil(
                                  //       context,
                                  //       MaterialPageRoute(
                                  //           builder: (context) =>
                                  //               const RegisterScrean()),
                                  //       (route) => false);
                                  // });
                                },
                                child: Text(
                                  "SIGNUP",
                                  style: TextStyle(
                                    color: context.theme.greyColor,
                                    fontSize: 15.0,
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 40.0,
                      ),
                      DefaultTextFormField(
                        controller: _emailcontroller,
                        prefix: Icons.email_rounded,
                        label: 'Email Address',
                        type: TextInputType.emailAddress,
                        action: TextInputAction.next,
                        validator: (value) {
                          if (_emailcontroller.text.isEmpty) {
                            return "you should fil your Email to continue";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      DefaultTextFormField(
                        controller: _passcontroller,
                        type: TextInputType.visiblePassword,
                        label: "Password",
                        isPassword: cubit.ishidenLoginPassField,
                        prefix: Icons.lock_outline_rounded,
                        suffix: cubit.suffix,
                        action: TextInputAction.done,
                        onPressedSuffix: () {
                          cubit.changePassswordVisibility(
                              cubit.ishidenLoginPassField);

                          // setState(() {
                          //   if (ishiden) {
                          //     suffix = Icons.visibility_off_outlined;
                          //     ishiden = false;
                          //   } else {
                          //     suffix = Icons.visibility_outlined;
                          //     ishiden = true;
                          //   }
                          // });
                        },
                        onFieldSubmitted: () {
                          if (FormKey.currentState!.validate()) {
                            cubit.UserLogin(
                                context: context,
                                email: _emailcontroller.text,
                                password: _passcontroller.text);
                            print(_emailcontroller.text);
                            print(_passcontroller.text);
                            FocusScope.of(context).unfocus();
                            print(_emailcontroller.text);
                            print(_passcontroller.text);
                          }
                        },
                        validator: (value) {
                          if (_passcontroller.text.isEmpty ||
                              _passcontroller.text.length < 8) {
                            return "your password should be more than 8 char";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      TextButton(
                          onPressed: () {
                            navigateTo(context, ForgetPasswordScreen());
                          },
                          child: const Text('Forget your password?')),
                      const SizedBox(
                        height: 20.0,
                      ),
                      state is AppLoginLoadingState
                          ? Center(child: CircularProgressIndicator())
                          : customElvatedBtn(
                              onPressed: () {
                                if (FormKey.currentState!.validate()) {
                                  //To login to the app by using Login Screen
                                  cubit.UserLogin(
                                      context: context,
                                      email: _emailcontroller.text,
                                      password: _passcontroller.text);
                                  print(_emailcontroller.text);
                                  print(_passcontroller.text);
                                  FocusScope.of(context).unfocus();
                                  // navigateAndFinish(
                                  //     context, AppHomeLayout());
                                }
                              },
                              text: 'LOGIN',
                            ),
                      const SizedBox(
                        height: 30.0,
                      ),
                      Material(
                        color: context.theme.greenColor,
                        borderRadius: BorderRadius.circular(20.0),
                        child: InkWell(
                          onTap: () {
                            cubit.changeAppLoginLanguage(context);
                          },
                          borderRadius: BorderRadius.circular(20),
                          splashFactory: NoSplash.splashFactory,
                          highlightColor: context.theme.langColor,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.language,
                                  color: context.theme.langColor,
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                const Text(
                                  "English",
                                  style: TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  color: context.theme.langColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
