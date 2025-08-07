// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';
import 'package:jobstags/common/thems.dart';

class privacyAndTerms extends StatelessWidget {
  const privacyAndTerms({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 30,
        vertical: 20,
      ),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(
            color: context.theme.greyColor,
            height: 1.5,
          ),
          text: "Read Our",
          children: [
            TextSpan(
              text: ' Privacy Policy ',
              style: TextStyle(
                color: context.theme.blueColor,
              ),
            ),
            const TextSpan(
              text: ' Tap "Agree and continue " to accept the ',
            ),
            TextSpan(
              text: ' Terms of Services ',
              style: TextStyle(color: context.theme.blueColor),
            ),
          ],
        ),
      ),
    );
  }
}
