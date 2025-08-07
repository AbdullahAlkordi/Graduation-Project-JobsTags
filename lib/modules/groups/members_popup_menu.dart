import 'package:flutter/material.dart';
import 'package:jobstags/common/thems.dart';

class MembersPopupMenu extends StatelessWidget {
  const MembersPopupMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 50,
          color: context.theme.greyColor,
          child: Card(
            child: InkWell(
              child: Text('this is menu item '),
              onTap: () {},
            ),
          ),
        ),
        Container(
          height: 50,
          color: context.theme.greyColor,
          child: Card(
            child: InkWell(
              child: Text('this is menu item '),
              onTap: () {},
            ),
          ),
        ),
        Container(
          height: 50,
          color: context.theme.greyColor,
          child: Card(
            child: InkWell(
              child: Text('this is menu item '),
              onTap: () {},
            ),
          ),
        ),
        Container(
          height: 50,
          color: context.theme.greyColor,
          child: Card(
            child: InkWell(
              child: Text('this is menu item '),
              onTap: () {},
            ),
          ),
        ),
      ],
    );
  }
}
