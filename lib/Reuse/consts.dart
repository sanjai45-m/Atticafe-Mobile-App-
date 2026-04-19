import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';
import '../app_imports.dart';

class VerticalSpacing extends StatelessWidget {
  final double heightFactor;

  const VerticalSpacing({super.key, required this.heightFactor});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    return SizedBox(height: mediaQuery.height * heightFactor);
  }
}

void triggerVibration({int duration = 40}) async {
  if (Platform.isAndroid) {
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator ?? false) {
      Vibration.vibrate(duration: duration);
      if (kDebugMode) print("Vibration Triggered for $duration ms");
    } else {
      if (kDebugMode) print("Device does not support vibration.");
    }
  } else if (Platform.isIOS) {
    HapticFeedback.mediumImpact();

    if (kDebugMode) print("Haptic Feedback Triggered on iOS");
  }
}



class DeviceUtils {
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide >= 600;
  }
}


