// ignore_for_file: non_constant_identifier_names, prefer_final_fields, duplicate_ignore, prefer_interpolation_to_compose_strings, avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/modules/home/home_screen.dart';
import 'package:jobstags/modules/login/login_screan.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

// ignore: must_be_immutable
class RegisterScrean extends StatelessWidget {
  RegisterScrean({super.key});

  var FormKey = GlobalKey<FormState>();
  bool isClicked = false;
  Color Clicked = Colors.black;
  Color notClicked = Colors.white;

  // ignore: prefer_final_fields
  TextEditingController _emailcontroller = TextEditingController();
  TextEditingController _phonecotroller = TextEditingController();
  TextEditingController _passcontroller = TextEditingController();
  TextEditingController _namecontroller = TextEditingController();
  TextEditingController _passconfirmcontroller = TextEditingController();
  bool ishiden = true;
  IconData suffix = Icons.visibility_outlined;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AppRegisterCubit(),
      child: BlocConsumer<AppRegisterCubit, AppRegisterStates>(
        listener: (context, state) {
          if (state is AppCreateUserSuccessState) {
            navigateAndFinish(context, HomeScreen());
          }
          if (state is AppRegisterErrorState) {
            showMessageOnScreen(
                message: state.error,
                backgroundColor: Colors.red,
                textColor: Colors.white);
          }
        },
        builder: (context, state) {
          var cubit = AppRegisterCubit.get(context);
          return Scaffold(
            body: Container(
              alignment: Alignment.center,
              child: Form(
                key: FormKey,
                child: SingleChildScrollView(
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
                                color: context.theme.backgroundColor,
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              child: MaterialButton(
                                onPressed: () {
                                  navigateTo(context, LoginScreen());
                                  // Navigator.pushAndRemoveUntil(
                                  //     context,
                                  //     MaterialPageRoute(
                                  //         builder: (context) => LoginScrean(
                                  //               context: context,
                                  //             )),
                                  //     (route) => false);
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
                                color: context.theme.blueColor,
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              child: MaterialButton(
                                onPressed: () {
                                  cubit.userRegister(
                                    context,
                                    email: _emailcontroller.toString(),
                                    password: _passconfirmcontroller.toString(),
                                    name: _namecontroller.toString(),
                                    phone: _phonecotroller.toString(),
                                  );
                                  if (FormKey.currentState!.validate()) {
                                    print(_emailcontroller.text);
                                    print(_passcontroller.text);
                                  }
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
                      Container(
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          children: [
                            const SizedBox(
                              height: 40.0,
                            ),
                            DefaultTextFormField(
                              controller: _namecontroller,
                              prefix: Icons.person_rounded,
                              label: 'Your Name',
                              type: TextInputType.text,
                              action: TextInputAction.next,
                              validator: (value) {
                                if (_emailcontroller.text.isEmpty) {
                                  return "you should fil your Name to continue";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 20.0,
                            ),
                            DefaultTextFormField(
                              controller: _emailcontroller,
                              prefix: Icons.email_rounded,
                              label: 'Email Address',
                              action: TextInputAction.next,
                              type: TextInputType.emailAddress,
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
                              type: TextInputType.text,
                              label: "Password",
                              action: TextInputAction.next,
                              isPassword: cubit.ishidenRegisterPassField,
                              prefix: Icons.lock_outline_rounded,
                              onPressedSuffix: () {
                                cubit.changePassswordVisibility(
                                    cubit.ishidenRegisterPassField);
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
                                  print(_emailcontroller.text);
                                  print(_passcontroller.text);
                                }
                              },
                              suffix: cubit.suffix,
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
                            DefaultTextFormField(
                              controller: _phonecotroller,
                              type: TextInputType.text,
                              label: "Your Phone Number ",
                              action: TextInputAction.done,
                              isPassword: cubit.ishidenRegisterCofirmPassField,
                              prefix: Icons.numbers_sharp,
                              onFieldSubmitted: () {
                                if (FormKey.currentState!.validate()) {
                                  print(_emailcontroller.text);
                                  print(_passcontroller.text);
                                  cubit.userRegister(
                                    context,
                                    email: _emailcontroller.text,
                                    password: _passcontroller.text,
                                    name: _namecontroller.text,
                                    phone: _phonecotroller.text,
                                  );
                                  FocusScope.of(context).unfocus();
                                  // navigateAndFinish(
                                  //     context, AppHomeLayout());
                                }
                              },
                              validator: (value) {
                                if (_phonecotroller.text.isEmpty) {
                                  return "your Phone is too Short !!";
                                }
                                // else if (_passcontroller !=_passconfirmcontroller) {
                                //   return "There is no mach between your entry !!";
                                // }
                                return null;
                              },
                            ),
                            const SizedBox(
                              height: 20.0,
                            ),
                            state is AppRegisterLoadingState
                                ? Center(child: CircularProgressIndicator())
                                : customElvatedBtn(
                                    onPressed: () {
                                      if (FormKey.currentState!.validate()) {
                                        print(_emailcontroller.text);
                                        print(_passcontroller.text);
                                        cubit.userRegister(
                                          context,
                                          email: _emailcontroller.text,
                                          password: _passcontroller.text,
                                          name: _namecontroller.text,
                                          phone: _phonecotroller.text,
                                        );
                                        FocusScope.of(context).unfocus();
                                        // navigateAndFinish(
                                        //     context, AppHomeLayout());
                                      }
                                    },
                                    text: 'Register',
                                  ),
                            // ConditionalBuilder(
                            //   // condition: false,
                            //   condition: state is! AppRegisterLoadingState,
                            //   builder: (context) =>
                            //   fallback: (context) =>
                            //       Center(child: CircularProgressIndicator()),
                            // ),
                            const SizedBox(
                              height: 30.0,
                            ),
                            Material(
                              color: context.theme.greenColor,
                              borderRadius: BorderRadius.circular(20.0),
                              child: InkWell(
                                onTap: () {
                                  cubit.isBootomSheetShown =
                                      !cubit.isBootomSheetShown;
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
