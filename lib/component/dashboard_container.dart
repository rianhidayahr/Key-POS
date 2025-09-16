import 'package:flutter/material.dart';

class DashboardContainer extends StatelessWidget {
  final double height;
  // final double width;
  final Widget child;
  const DashboardContainer({
    super.key,
    required this.height,
    // required this.width,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: Colors.white,
        border: Border.all(color: Colors.black26),
      ),
      height: height,
      // width: width,
      padding: const EdgeInsets.all(15),
      child: child,
    );
  }
}
