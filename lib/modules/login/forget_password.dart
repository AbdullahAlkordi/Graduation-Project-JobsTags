import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jobstags/common/thems.dart';
import '../../common/components.dart';
import 'cubit/cubit.dart';
import 'cubit/states.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppLoginCubit, AppLoginStates>(
      listener: (context, state) {
        // TODO: implement listener
      },
      builder: (context, state) {
        TextEditingController emailController = TextEditingController();
        var formKey = GlobalKey<FormState>();
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(onPressed: () {
              Navigator.of(context).pop();
              FocusScope.of(context).unfocus();
            },
              icon: Icon(Icons.arrow_back_ios_new),),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  //explanation text
                  const Text(
                    'We Will Rest Your password and  Send To Your Email The Link',
                    textAlign: TextAlign.center,
                  ),
                  // email entry to rest password
                  Form(
                    key: formKey,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40.0),
                      child: DefaultTextFormField(
                        controller: emailController,
                        type: TextInputType.emailAddress,
                        hintText: 'Enter Your Email ',
                        prefix: Icons.alternate_email,
                        action: TextInputAction.done,
                        maxLines: 1,
                        onFieldSubmitted: () {
                          if (formKey.currentState!.validate()) {
                            AppLoginCubit.get(context).restPassword(
                                email: emailController.text, context: context);
                            FocusScope.of(context).unfocus();
                          }
                        },
                      ),
                    ),
                  ),
                  // submit to firebase to rest the password and send it to the email
                  //
                  state is RestPasswordLoadingState
                      ? const Center(child: CircularProgressIndicator())
                      : customElvatedBtn(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        AppLoginCubit.get(context).restPassword(
                            email: emailController.text, context: context);
                        FocusScope.of(context).unfocus();
                      }
                    },
                    text: 'Rest Password ',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
/*
 TextFormField(
                      controller: emailController,
                      maxLines: 1,
                      decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.alternate_email,
                            color: context.theme.greyColor,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          hintText: 'Enter Your Email '),
                    ),
 */
// if (emailController.text.isEmpty) {
//   showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//             content: const Text(
//                 'We Will Rest Your password and  Send To Your Email The Link '),
//             title: const Text(' Are You Sure ?? '),
//             icon: const Icon(
//                 Icons.warning_amber_outlined),
//             actions: [
//               MaterialButton(
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                 },
//                 child: const Text('Cancel'),
//               ),
//               MaterialButton(
//                 onPressed: () {
//                   AppLoginCubit.get(context)
//                       .restPassword(
//                           email: emailController
//                               .text
//                               .trim(),
//                           context: context);
//                   Navigator.of(context).pop();
//                   Navigator.of(context).pop();
//                 },
//                 child: const Text('Rest'),
//               ),
//             ],
//           ));
// }
