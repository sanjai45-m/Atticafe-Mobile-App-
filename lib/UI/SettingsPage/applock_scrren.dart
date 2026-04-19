
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pinput/pinput.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../app_imports.dart';
import '../../toasterr/toasterr/toast_service.dart';

class AppLockScreen extends StatefulWidget {
  final Widget child;
  const AppLockScreen({required this.child, super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  bool _isAuthenticated = false;
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    String? method = await secureStorage.read(key: 'auth_method');

    if (method == 'device_lock') {
      bool success = await authenticateWithBiometrics();
      setState(() {
        _isAuthenticated = success;
      });
    } else if (method == 'atticafe_pin') {
      String? storedPin = await secureStorage.read(key: 'atticafe_pin_value');
      await _showPinUnlockBottomSheet(storedPin);
    } else {
      setState(() {
        _isAuthenticated = true;
      });
    }
  }

  PinTheme _pinTheme(BuildContext context) =>
      PinTheme(
        width:DeviceUtils.isTablet(context) ?  MediaQuery.of(context).size.width * 0.08:MediaQuery.of(context).size.width * 0.119,
        height:DeviceUtils.isTablet(context) ? 60: MediaQuery.of(context).size.height * 0.055,
        textStyle:  TextStyle(
          fontSize: MediaQuery.of(context).size.width * 0.04,
          color: Colors.black,
          fontWeight: FontWeight.w500,
        ),
        decoration: BoxDecoration(
          color:Color(0xffF6F6F6),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.white,
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      );

  PinTheme _focusedPinTheme(BuildContext context) =>
      PinTheme(
        width:DeviceUtils.isTablet(context) ?  MediaQuery.of(context).size.width * 0.08:MediaQuery.of(context).size.width * 0.119,
        height:DeviceUtils.isTablet(context) ? 60: MediaQuery.of(context).size.height * 0.055,
        textStyle:  TextStyle(
          fontSize: MediaQuery.of(context).size.width * 0.04,
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
        decoration: BoxDecoration(
          color:Color(0xffF6F6F6),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(color: const Color(0xFFFFCE30).withOpacity(0.01),
            ),
          ],
          border: Border.all(color: const Color(0xFFFFCE30), width:MediaQuery.of(context).size.width * 0.004),
        ),
      );

  Future<void> _showPinUnlockBottomSheet(String? correctPin) async {
    String enteredPin = '';
    bool isCorrect = false;

    await showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return WillPopScope( onWillPop: () async {
          Navigator.pop(context);
          _showLockedOptionsSheet();
          return false;
        },child: Padding(padding: MediaQuery.of(context).viewInsets,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                height: DeviceUtils.isTablet(context)
                    ? MediaQuery.of(context).size.height * 0.41
                    : MediaQuery.of(context).size.height * 0.16,
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      "Enter Atticafe PIN",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Pinput(
                      length: 4,
                      defaultPinTheme: _pinTheme(context),
                      focusedPinTheme: _focusedPinTheme(context),
                      onCompleted: (value) {
                        enteredPin = value;
                        if (enteredPin == correctPin) {
                          isCorrect = true;
                          Navigator.pop(context);
                        } else {
                          ToastService.showError(context,"Incorrect PIN");
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),
        ),);
      },
    );

    setState(() {
      _isAuthenticated = isCorrect;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;
    return Stack(
      children: [
        widget.child,
        if (!_isAuthenticated)
          Container(
            color: Colors.black.withOpacity(0.5),
          ),
      ],
    );
  }
  final LocalAuthentication auth = LocalAuthentication();

  Future<bool> authenticateWithBiometrics() async {
    try {
      bool hasBiometrics = await auth.canCheckBiometrics;
      bool isSupported = await auth.isDeviceSupported();

      if (hasBiometrics || isSupported) {
        bool didAuthenticate = await auth.authenticate(
          localizedReason: 'Please authenticate to secure the app',
          options: const AuthenticationOptions(
            biometricOnly: false,
            stickyAuth: false,
          ),
        );

        if (!didAuthenticate && mounted) {
          _showLockedOptionsSheet();
        }

        return didAuthenticate;
      }
    } catch (e) {
      if (mounted) {
        _showLockedOptionsSheet();
      }
    }

    return false;
  }

  void _showLockedOptionsSheet() {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return WillPopScope(onWillPop:() async {
          _exitApp();
          return false;
        },
            child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "App Locked",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _checkAuth();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEDEDED),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: EdgeInsets.symmetric(vertical: height * 0.0135),
                          elevation: 0,
                        ),
                        child: Text(
                          'Reauthenticate',
                          style: AppTextStyles.body(
                            fontSize: DeviceUtils.isTablet(context)
                                ? width * 0.027 : width * 0.038,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: width * 0.04),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          {Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginPage(onCompleted: () {},),
                          ),(route) => false,);}
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF2CE19),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: EdgeInsets.symmetric(vertical: height * 0.0135),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: width * 0.01),
                            Text(
                              'Login',
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context)
                                    ? width * 0.027 : width * 0.038,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ));
      },
    );
  }

}

void _exitApp() {
  if (Platform.isAndroid) {
    SystemNavigator.pop();
  } else if (Platform.isIOS) {
    exit(0);
  }
}