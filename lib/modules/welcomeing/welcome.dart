import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/components.dart';
import 'package:jobstags/modules/welcomeing/widgets/privacy_and_terms.dart';
import 'package:jobstags/shared/network/remote/cach_helper.dart';

import 'cubit/cubit.dart';
import 'cubit/states.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AppCubit(),
      child: BlocConsumer<AppCubit, AppStates>(
        listener: (context, state) {},
        builder: (context, state) {
          return Scaffold(
            body: Column(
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
                          "assets/images/interact.png",
                          fit: BoxFit.cover,

                          // color: Color(0x00400DAE),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 40,
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        "Welcome To Job Tags ",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const privacyAndTerms(),
                      customElvatedBtn(
                        text: '"AGREE AND CONTINUE"',
                        onPressed: () {
                          CachHelper.saveData(
                            key: 'AgreeToUse',
                            value: true,
                          );
                          AppCubit.get(context).welcomeAgreeButton(context);
                        },
                      ),
                      const SizedBox(
                        height: 50,
                      ),

                      //LanguageButtonWidget(context: context, function: function),
                      const SizedBox(
                        height: 20.0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
