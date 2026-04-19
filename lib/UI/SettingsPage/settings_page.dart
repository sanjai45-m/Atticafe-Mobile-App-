import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pinput/pinput.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../app_imports.dart';
import '../../toasterr/toasterr/toast_service.dart';
import 'location_toggle_tile.dart';
import 'notification_toggle_tile.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? CustomerIDS;
  bool sms = false;
  bool email = false;
  int? _selectedAuthMethod;

  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadSelectedAuthMethod();
    custLoad();
  }

  void _loadSelectedAuthMethod() async {
    String? authMethod = await secureStorage.read(key: 'auth_method');
    setState(() {
      if (authMethod == 'device_lock') {
        _selectedAuthMethod = 1;
      } else if (authMethod == 'atticafe_pin') {
        _selectedAuthMethod = 0;
      } else {
        _selectedAuthMethod = null;
      }
    });
  }

  Future<void> custLoad() async {
    final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
    CustomerIDS = await _secureStorage.read(key: "customerID");
  }

  PinTheme _pinTheme(BuildContext context) => PinTheme(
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

  PinTheme _focusedPinTheme(BuildContext context) =>  PinTheme(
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
      border: Border.all(color: const Color(0xFFFFCE30), width: MediaQuery.of(context).size.width * 0.004),
    ),
  );

  Future<void> _showPinSetupBottomSheet() async {
    String enteredPin = '';
    String confirmedPin = '';
    final mediaquery = MediaQuery.of(context).size;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                height: DeviceUtils.isTablet(context)
                    ? mediaquery.height * 0.41
                    : mediaquery.height * 0.36,
                width: double.infinity,

                child: StatefulBuilder(
                  builder: (context, setState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                         SizedBox(height: mediaquery.height * 0.02),
                        Text("Set Atticafe PIN",
                          style: AppTextStyles.body(
                            fontSize: DeviceUtils.isTablet(context)
                                ? mediaquery.width * 0.03
                                : mediaquery.width * 0.04,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF000000),
                          ),),
                         SizedBox(height: mediaquery.height * 0.015),
                         Text("Enter PIN",  style: AppTextStyles.body(
                          fontSize: DeviceUtils.isTablet(context)
                              ? mediaquery.width * 0.03
                              : mediaquery.width * 0.037,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF000000),
                        ),),
                         SizedBox(height: mediaquery.height * 0.01),
                        Pinput(
                          length: 4,
                          defaultPinTheme: _pinTheme(context),
                          focusedPinTheme: _focusedPinTheme(context),
                          onChanged: (value) {
                            enteredPin = value;
                          },
                        ),
                        SizedBox(height: mediaquery.height * 0.015),
                         Text("Confirm PIN",style: AppTextStyles.body(
                           fontSize: DeviceUtils.isTablet(context)
                               ? mediaquery.width * 0.03
                               : mediaquery.width * 0.037,
                           fontWeight: FontWeight.w500,
                           color: const Color(0xFF000000),
                         ),),
                        SizedBox(height: mediaquery.height * 0.01),
                        Pinput(
                          length: 4,
                          defaultPinTheme: _pinTheme(context),
                          focusedPinTheme: _focusedPinTheme(context),
                          onChanged: (value) {
                            confirmedPin = value;
                          },
                        ),
                        SizedBox(height: mediaquery.height * 0.025),
                        Container(
                          padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:25,right: DeviceUtils.isTablet(context) ?  180:25),
                          width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                          height: mediaquery.height * 0.0474,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFCE30),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(35),
                              ),
                              padding: EdgeInsets.symmetric(
                                  vertical: DeviceUtils.isTablet(context)
                                      ? mediaquery.height * 0.01
                                      : mediaquery.height * 0.001),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              if (enteredPin == confirmedPin && enteredPin.length == 4) {
                                await secureStorage.write(key: 'auth_method', value: 'atticafe_pin');
                                await secureStorage.write(key: 'atticafe_pin_value', value: enteredPin);
                                setState(() {
                                  _selectedAuthMethod = 0;
                                });
                                Navigator.pop(context);
                                _loadSelectedAuthMethod();
                                ToastService.showSuccess(context,"PIN set successfully");
                              } else {
                                ToastService.showError(context,"PINs don't match or are too short");
                              }
                            },
                            child: Text(
                              'Confirm',
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context)
                                    ? mediaquery.width * 0.03
                                    : mediaquery.width * 0.038,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF000000),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Transform.translate(
          offset: const Offset(-10, 0),
          child: Text(
            "Settings",
            style:AppTextStyles.title(
              fontSize: mediaQuery.width * 0.050,
            ),
          ),
        ),
        backgroundColor: Colors.white,
        leading: Theme(data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
        ), child:  IconButton(
          icon:  Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        )),
      ),
      body: Container(
        color: const Color(0xffF6F6F6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: mediaQuery.height * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.06,),
              child: Text(
                'App Permissions',
                style: AppTextStyles.title(
                  fontSize: mediaQuery.width * 0.04,
                ),
              ),
            ),
            SizedBox(height: mediaQuery.height * 0.01),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.05),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: 120, // adjust as needed
                  maxWidth: mediaQuery.width * 0.97,
                ),
                child: Container(
                  padding: EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const NotificationToggleTile(),
                      SizedBox(height: mediaQuery.height * 0.001),
                      const LocationToggleTile(),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: mediaQuery.height * 0.02),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.06,),
              child: Text(
                'Security',
                style:AppTextStyles.title(
                  fontSize: mediaQuery.width * 0.04,
                ),
              ),
            ),
            SizedBox(height: mediaQuery.height * 0.008),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.05),
              child: Container(
                padding: EdgeInsets.all(mediaQuery.width * 0.03),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 0,
                      blurRadius: 0.99,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        if (_selectedAuthMethod == 1) {
                          await secureStorage.delete(key: 'auth_method');
                          setState(() {
                            _selectedAuthMethod = null;
                          });
                          ToastService.showSuccess(context,"Device lock disabled");
                        } else {
                          bool success = await authenticateWithBiometrics();
                          if (success) {
                            await secureStorage.write(key: 'auth_method', value: 'device_lock');
                            setState(() {
                              _selectedAuthMethod = 1;
                            });
                            ToastService.showSuccess(context,"Device lock enabled successfully");
                          }
                        }
                      },
                      child: Row(
                        children: [
                          Image.asset(
                            'Assets/ProfilePage/pin1.png',
                            fit: BoxFit.cover,
                            width: mediaQuery.width * 0.085,
                            height: mediaQuery.width * 0.085,
                          ),
                          SizedBox(width: mediaQuery.width * 0.03),
                          Expanded(
                            child: Text(
                              'Use your current device lock',
                              style: AppTextStyles.body(
                                fontSize: mediaQuery.width * 0.036,
                                color: Colors.black,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          Icon(
                            _selectedAuthMethod == 1
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: _selectedAuthMethod == 1
                                ? Color(0xffF36D27)
                                : Color(0xffE3E3E3),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: mediaQuery.width * 0.03),
                    GestureDetector(
                      onTap: () async {
                        if (_selectedAuthMethod == 0) {
                          await secureStorage.delete(key: 'auth_method');
                          await secureStorage.delete(key: 'atticafe_pin_value');
                          setState(() {
                            _selectedAuthMethod = null;
                          });
                        } else {
                          await _showPinSetupBottomSheet();
                        }
                      },
                      child: Row(
                        children: [
                          Image.asset(
                            'Assets/ProfilePage/pin2.png',
                            fit: BoxFit.cover,
                            width: mediaQuery.width * 0.085,
                            height: mediaQuery.width * 0.085,
                          ),
                          SizedBox(width: mediaQuery.width * 0.03),
                          Expanded(
                            child: Text(
                              'Create an Atticafe pin so that only you can access / Pay with your phone',
                              style: AppTextStyles.body(
                                fontSize: mediaQuery.width * 0.036,
                                color: Colors.black,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          SizedBox(width: mediaQuery.width * 0.014),
                          Icon(
                            _selectedAuthMethod == 0
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: _selectedAuthMethod == 0
                                ? Color(0xffF36D27)
                                : Color(0xffE3E3E3),
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: mediaQuery.height * 0.02),
            Padding(    padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.05),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
                children: [
                  Text(
                    'Policies & Support',
                    style: AppTextStyles.title(
                      fontSize: DeviceUtils
                          .isTablet(context)
                          ? mediaQuery.width *
                          0.02
                          : mediaQuery.width *
                          0.037,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: mediaQuery.height * 0.005),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.05),
              child: Container(
                padding: EdgeInsets.all(
                    mediaQuery.width * 0.02),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.1),
                      spreadRadius: 0,
                      blurRadius: 0.99,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () async {
                        final url = Uri.parse(
                            'https://leatticafe.com/atticafe/policy');
                        if (await canLaunchUrl(
                            url)) {
                          await launchUrl(url,
                              mode: LaunchMode
                                  .externalApplication);
                        } else {
                          throw 'Could not launch $url';
                        }
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: DeviceUtils.isTablet(context)
                                ? mediaQuery.width * 0.02
                                : mediaQuery.width * 0.041,
                            backgroundColor: Colors.transparent,
                            child: ClipOval(
                              child: Image.asset(
                                'Assets/policy.png',
                                fit: BoxFit.cover,
                                width: DeviceUtils.isTablet(context)
                                    ? mediaQuery.width * 0.05
                                    : mediaQuery.width * 0.08,
                                height: DeviceUtils.isTablet(context)
                                    ? mediaQuery.width * 0.05
                                    : mediaQuery.height * 0.08,
                              ),
                            ),
                          ),
                          SizedBox(
                              width: mediaQuery
                                  .width *
                                  0.03),
                          Text(
                            'Privacy Policy',
                            style:
                            AppTextStyles.body(
                              fontSize: DeviceUtils
                                  .isTablet(
                                  context)
                                  ? mediaQuery
                                  .width *
                                  0.02
                                  : mediaQuery
                                  .width *
                                  0.034,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                        height:
                        mediaQuery.height * 0.015),
                    InkWell(
                      onTap: () async {
                        final url = Uri.parse(
                            'https://leatticafe.com/atticafe/terms');
                        if (await canLaunchUrl(
                            url)) {
                          await launchUrl(url,
                              mode: LaunchMode
                                  .externalApplication);
                        } else {
                          throw 'Could not launch $url';
                        }
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: DeviceUtils
                                .isTablet(
                                context)
                                ? mediaQuery
                                .width *
                                0.02
                                : mediaQuery
                                .width *
                                0.041,
                            backgroundColor:
                            Colors.transparent,
                            child: ClipOval(
                              child: Image.asset(
                                'Assets/read.png',
                                fit: BoxFit.cover,
                                width: DeviceUtils.isTablet(context)
                                    ? mediaQuery.width * 0.05
                                    : mediaQuery.width * 0.08,
                                height: DeviceUtils.isTablet(context)
                                    ? mediaQuery.width * 0.05
                                    : mediaQuery.height * 0.08,
                              ),
                            ),
                          ),
                          SizedBox(
                              width: mediaQuery
                                  .width *
                                  0.03),
                          Text(
                            'Terms & Conditions',
                            style:
                            AppTextStyles.body(
                              fontSize: DeviceUtils
                                  .isTablet(
                                  context)
                                  ? mediaQuery
                                  .width *
                                  0.02
                                  : mediaQuery
                                  .width *
                                  0.034,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                        height:
                        mediaQuery.height * 0.015),
                    InkWell(
                      onTap: () async {
                        _showDeactivateAccountPopUp(
                            context);
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: DeviceUtils
                                .isTablet(
                                context)
                                ? mediaQuery
                                .width *
                                0.02
                                : mediaQuery
                                .width *
                                0.041,
                            backgroundColor:
                             Colors.transparent,
                            child: ClipOval(
                              child: Image.asset(
                                'Assets/deleteaccount.png',
                                fit: BoxFit.cover,
                                width: DeviceUtils.isTablet(context)
                                    ? mediaQuery.width * 0.05
                                    : mediaQuery.width * 0.08,
                                height: DeviceUtils.isTablet(context)
                                    ? mediaQuery.width * 0.05
                                    : mediaQuery.height * 0.08,
                              ),
                            ),
                          ),
                          SizedBox(
                              width: mediaQuery
                                  .width *
                                  0.03),
                          Text(
                            'Account Deletion',
                            style:
                            AppTextStyles.body(
                              fontSize: DeviceUtils
                                  .isTablet(
                                  context)
                                  ? mediaQuery
                                  .width *
                                  0.02
                                  : mediaQuery
                                  .width *
                                  0.034,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,

                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showDeactivateAccountPopUp(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: mediaquery.width,
      )
          : null,
      builder: (BuildContext context) {
        return GestureDetector(
          onTap: () {
            Navigator.of(context).pop();
          },
          behavior: HitTestBehavior.opaque,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 0,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: mediaquery.width,
                    height: DeviceUtils.isTablet(context)
                        ? mediaquery.height * 0.38
                        : mediaquery.height * 0.38,
                    padding: EdgeInsets.symmetric(
                        horizontal: mediaquery.width * 0.02,
                        vertical: mediaquery.height * 0.02),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25.0)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'Assets/ProfilePage/DAimg.png',
                          height: mediaquery.height * 0.15,
                        ),
                        SizedBox(height: mediaquery.height * 0.01),
                        Text(
                          "Delete Account",
                          style: TextStyle(
                            fontSize: DeviceUtils.isTablet(context)
                                ? mediaquery.width * 0.02
                                : mediaquery.width * 0.0405,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: mediaquery.height * 0.01),
                        SizedBox(
                          width: mediaquery.width * 0.88,
                          child: Text(
                            "Your account will be deleted . If you change your mind, you can log back in before the process is complete to cancel the request.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: DeviceUtils.isTablet(context)
                                    ? mediaquery.width * 0.02
                                    : mediaquery.width * 0.035,
                                color: Colors.black,
                                fontWeight: FontWeight.w400
                            ),
                          ),
                        ),
                        SizedBox(height: mediaquery.height * 0.015),
                        Consumer<DeleteAccountProvider>(
                          builder: (context, provider, child) {
                            return     Container(
                              padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:15,right: DeviceUtils.isTablet(context) ?  180:15),
                              width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                              height: mediaquery.height * 0.0474,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFCE30),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(35),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: mediaquery.height * 0.001),
                                  elevation: 0,
                                ),
                                onPressed: provider.isLoading
                                    ? null
                                    : () async {
                                  bool success =
                                  await provider.deleteAccount(
                                      int.parse(CustomerIDS!),context);
                                  if (success) {
                                    Navigator.pop(context);

                                    Commonmethod.reset();
                                    Provider.of<ProductCountProvider>(
                                        context,
                                        listen: false)
                                        .cleartext();
                                    final FlutterSecureStorage
                                    _secureStorage =
                                    const FlutterSecureStorage();
                                    await _secureStorage.deleteAll();
                                    await _secureStorage.write(
                                        key: 'isFirstVisit',
                                        value: false.toString());

                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => LoginPage(
                                              onCompleted: () {})),
                                          (Route<dynamic> route) => false,
                                    );
                                  }
                                },
                                child: Text(
                                  'Confirm Account Deletion',
                                  style: AppTextStyles.body(
                                    fontSize:DeviceUtils.isTablet(context) ? mediaquery.width*0.020: mediaquery.width * 0.036,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF000000),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: DeviceUtils.isTablet(context)
                    ? mediaquery.height * 0.54
                    : mediaquery.height * 0.535,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    width: DeviceUtils.isTablet(context)
                        ? mediaquery.width * 0.10
                        : mediaquery.width * 0.12,
                    height: DeviceUtils.isTablet(context)
                        ? mediaquery.height * 0.04
                        : mediaquery.height * 0.07,
                    decoration: const BoxDecoration(
                      color: Color(0xFF484640),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: DeviceUtils.isTablet(context)
                          ? mediaquery.width * 0.04
                          : mediaquery.width * 0.06,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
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
          stickyAuth: true,
        ),
      );
      return didAuthenticate;
    }
  } catch (e, stacktrace) {
    print("Stacktrace: $stacktrace");
  }
  return false;
}



