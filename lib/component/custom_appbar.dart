import 'package:flutter/material.dart';
import 'package:keypos/component/button_drawer.dart';
import 'package:keypos/component/font_style.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String pageName;
  const MyAppBar({super.key, required this.pageName});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        alignment: Alignment.center,
        height: kToolbarHeight,
        child: Row(
          children: [
            Expanded(
                flex: 6,
                child: Container(
                  color: Colors.white,
                  child: Row(
                    children: [
                      CustomButton(
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                      ),
                      const SizedBox(width: 15),
                      Text(
                        pageName,
                        style: CustomTextStyle.titleStyle,
                      ),
                    ],
                  ),
                )),
            const Expanded(
              flex: 4,
              child: Row(),
            ),
          ],
        ),
      ),
    );
  }

  ///width doesnt matter
  @override
  Size get preferredSize => Size(200, kToolbarHeight);
}
