import 'package:flutter/material.dart';

Widget buildCustomCircularProgressIndicator() {
  return Container(
    color: Colors.white,
    alignment: Alignment.center,
    child: SizedBox(
      width: 26.0,
      height: 26.0,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xffF36D27)),
        backgroundColor: Colors.grey.shade300,
      ),
    ),
  );
}
