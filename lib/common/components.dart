import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:jobstags/common/thems.dart';

// ignore: camel_case_types
class customElvatedBtn extends StatelessWidget {
  final double? buttonWidth;
  final VoidCallback onPressed;
  final String text;
  ButtonStyle? style;

  customElvatedBtn(
      {super.key,
      this.buttonWidth,
      required this.onPressed,
      required this.text,
      this.style});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 45,
      width: buttonWidth ?? MediaQuery.of(context).size.width - 100,
      child: ElevatedButton(
        onPressed: onPressed,
        child: Text(text),
        style: ButtonStyle(),
      ),
    );
  }
}

Widget LanguageButtonWidget({
  required context,
  required VoidCallback function,
}) =>
    Material(
      color: context.theme.greenColor,
      borderRadius: BorderRadius.circular(20.0),
      child: InkWell(
        onTap: function,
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
    );

void navigateTo(context, widget) =>
    Navigator.push(context, MaterialPageRoute(builder: (context) => widget));

void closeNavigate(context) => Navigator.of(context).pop();

void navigateAndFinish(context, widget) => Navigator.pushAndRemoveUntil(
    context, MaterialPageRoute(builder: (context) => widget), (route) => false);
// ignore: non_constant_identifier_names
Widget DefaultTextFormField({
  required TextEditingController controller,
  bool isPassword = false,
  required TextInputType type,
  String? label,
  String? hintText,
  required IconData prefix,
  IconData? suffix,
  VoidCallback? onPressedSuffix,
  VoidCallback? onFieldSubmitted,
  String? Function(String?)? onChange,
  String? Function(String?)? validator,
  int maxLines = 1,
  int minLines = 1,
  TextInputAction? action,
  // String? Function(String?)? onFieldSubmitted,
}) =>
    Container(
      padding: const EdgeInsets.only(
        right: 20.0,
        left: 20.0,
      ),
      child: TextFormField(
        textInputAction: action,
        controller: controller,
        obscureText: isPassword,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          labelStyle: TextStyle(color: Colors.green),
          hintStyle: TextStyle(color: Colors.green),
          prefixIcon: Icon(
            prefix,
            color: Color(0x4C556CFF),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              suffix,
              color: Color(0x4C556CFF),
            ),
            onPressed: onPressedSuffix,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Color(0xFFD349FF),
              width: 2.0,
            ),
          ),
        ),
        onChanged: onChange,
        onFieldSubmitted: (value) => onFieldSubmitted,
        validator: validator,
        maxLines: maxLines,
        minLines: minLines,
      ),
    );

Future<bool?> showMessageOnScreen({
  required String message,
  required Color backgroundColor,
  required Color textColor,
}) async =>
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 5,
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: 16.0,
    );
//    flutter pub add fluttertoast
Widget customAlertDialog(
    {required String dialogTitle,
    required String firstData,
    required void Function()? onPressed}) {
  return AlertDialog(
    title: Text(dialogTitle),
    actions: [
      TextButton(
        onPressed: onPressed,
        child: Text(firstData),
      ),
    ],
  );
}

Future customShowDialog(
    {required String dialogTitle,
    required String firstData,
    required context,
    required void Function()? onPressed}) {
  return showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(dialogTitle),
        actions: [
          TextButton(
            onPressed: onPressed,
            child: Text(firstData),
          ),
        ],
      );
    },
  );
}

PersistentBottomSheetController? showEditOptions({
  required GlobalKey<ScaffoldState> scaffoldKey,
  VoidCallback? openCamera,
  VoidCallback? openGallery,
}) {
  return scaffoldKey.currentState?.showBottomSheet((context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 4,
            width: 1,
            decoration: BoxDecoration(
              color: context.theme.greyColor,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Row(
            children: [
              const SizedBox(
                width: 20,
              ),
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.close_outlined),
                splashColor: Colors.transparent,
                splashRadius: 22,
                iconSize: 22,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 40,
                ),
              ),
              const SizedBox(
                width: 20,
              ),
              const Text(
                "Options to Put Image",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Divider(
            color: context.theme.greyColor!.withOpacity(0.3),
            thickness: 0.5,
          ),
          InkWell(
            onTap: openCamera,
            child: const Padding(
              padding: EdgeInsets.all(10.0),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                  ),
                  Icon(Icons.photo_camera),
                  SizedBox(
                    width: 40,
                  ),
                  Text(
                    "Open camera",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: openGallery,
            child: const Padding(
              padding: EdgeInsets.all(10.0),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                  ),
                  Icon(Icons.photo),
                  SizedBox(
                    width: 40,
                  ),
                  Text(
                    "Open Gallery",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  });
}
