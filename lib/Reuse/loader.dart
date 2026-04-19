import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class LoaderWidget extends StatelessWidget {
  final double width;
  final double height;

  const LoaderWidget({Key? key, this.width = 100, this.height = 100}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Lottie.asset(
          'Assets/loading.json',
          width: width,
          height: height,
        ),
      ),
    );
  }
}
