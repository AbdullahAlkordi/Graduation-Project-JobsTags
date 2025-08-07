// ignore_for_file: camel_case_types, unnecessary_string_interpolations

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import 'package:jobstags/shared/network/remote/cach_helper.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'cubit/cubit.dart';
import 'cubit/states.dart';

class onBoardingScrean extends StatelessWidget {
  const onBoardingScrean({super.key});

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit();
    return BlocProvider(
      create: (context) => AppCubit(),
      child: BlocConsumer<AppCubit, AppStates>(
        listener: (context, state) {},
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: context.theme.backgroundColor,
              actions: [
                TextButton(
                  onPressed: () {
                    CachHelper.saveData(
                      key: 'onBoarding',
                      value: true,
                    );
                    cubit.onBoardingSkip(context);
                  },
                  child: const Text('SKIP'),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                children: [
                  Expanded(
                    child: PageView.builder(
                      itemBuilder: (context, index) => cubit.buildBoardingItem(
                        cubit.boardig[index],
                      ),
                      itemCount: cubit.boardig.length,
                      controller: cubit.pagecontroller,
                      // ignore: prefer_const_constructors
                      physics: ClampingScrollPhysics(),
                      onPageChanged: (int index) {
                        if (index == cubit.boardig.length - 1) {
                          cubit.islast = true;
                        } else {
                          cubit.islast = false;
                        }
                      },
                    ),
                  ),
                  const SizedBox(
                    height: 40.0,
                  ),
                  Row(
                    children: [
                      SmoothPageIndicator(
                        controller: cubit.pagecontroller,
                        count: cubit.boardig.length,
                        effect: const ExpandingDotsEffect(
                          dotColor: Colors.grey,
                          dotHeight: 10.0,
                          expansionFactor: 4,
                          dotWidth: 10,
                          spacing: 5,
                        ),
                      ),
                      const Spacer(),
                      FloatingActionButton(
                        onPressed: () {
                          if (cubit.islast) {
                            CachHelper.saveData(
                              key: 'onBoarding',
                              value: true,
                            );
                            cubit.onBoardingSkip(context);
                          } else {
                            cubit.nextOnBoarding();
                          }
                        },
                        child: const Icon(Icons.arrow_forward_ios),
                      )
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
