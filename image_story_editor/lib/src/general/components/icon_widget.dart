import 'package:flutter/material.dart';

import '../constants.dart';

buildIcon({
  required IconData icon,
  Function()? onTap,
}) {
  return IconButton(
    onPressed: () {
      if (onTap != null) {
        onTap();
      }
    },
    icon: Icon(icon, color: Constants.grey2, size: 26),
  );
}

undo({Function? onTap}) => IconButton(
      onPressed: (() {
        if (onTap != null) onTap();
      }),
      icon: Image.asset(
        'assets/icons/undo.png',
        fit: BoxFit.fitHeight,
      ),
    );

doneBtn({Function? onTap}) => GestureDetector(
      onTap: () {
        if (onTap != null) {
          onTap();
        }
      },
      child: Container(
        height: 30,
        width: 70,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white),
          borderRadius: BorderRadius.circular(30),
        ),
        child: const Text(
          "Done",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );

circleWidget(
        {double? radius = 50,
        Color? bgColor,
        EdgeInsetsGeometry? padding,
        Function? onTap,
        Widget? child}) =>
    InkWell(
      onTap: (() {
        if (onTap != null) onTap();
      }),
      child: Container(
          padding: padding,
          height: radius,
          width: radius,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bgColor ?? const Color.fromARGB(255, 7, 191, 139)),
          child: child),
    );
