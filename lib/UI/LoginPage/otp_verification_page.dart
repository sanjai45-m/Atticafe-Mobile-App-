import 'dart:async';
import 'dart:convert';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/Reuse/consts.dart';
import 'package:atticafe/UI/WelcomePage/quote_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../../Provider/Loginprovider/otp_verification_provider.dart';
import '../../Provider/Loginprovider/send_otp_provider.dart';
import '../../Provider/QuoteProvider/quote_page_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../PersonalDetailsPage/personal_details_page.dart';
import 'login_page.dart';
import 'package:flutter/services.dart';

class OTPVerificationScreen extends StatefulWidget {
  String Mobilenumber;
  OTPVerificationScreen({super.key, required this.Mobilenumber});

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  int _remainingTime = 30;
  late Timer _timer;
  bool _isResendEnabled = false;
  String otpValue = "";

  final List<TextEditingController> controllers =
  List.generate(6, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTimer();
    });
  }

  @override
  void dispose() {
    for (var controller in controllers) {
      controller.dispose();
    }
    for (var focusNode in focusNodes) {
      focusNode.dispose();
    }
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isResendEnabled = false;
      _remainingTime = 30;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          _isResendEnabled = true;
          _timer.cancel();
        }
      });
    });
  }

  String _formatTime(int remainingTime) {
    int minutes = remainingTime ~/ 60;
    int seconds = remainingTime % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _resendOTP() async {
    setState(() {
      _isResendEnabled = false;
    });

    final provider = Provider.of<VerificationProvider>(context, listen: false);
    bool status = await provider.postPhoneNumber(widget.Mobilenumber,context);

    if (status) {
      _startTimer();
    } else {
      setState(() {
        _isResendEnabled = true;
      });
    }
  }

  void _verifyOTP() async {
    if (otpValue.length == 6) {
      String otpstatus = await Provider.of<VerifyOtpProvider>(context, listen: false).verifyOtp(widget.Mobilenumber, otpValue.toString(),context);
      if (otpstatus == "verifyed") {
        final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
        final provider = Provider.of<Quotepageprovider>(context, listen: false);
        await provider.fetchQuote(context);
        String? storeAddressesJson = await _secureStorage.read(key: "storeAddresses");

        if (storeAddressesJson != null) {
          List<dynamic> jsonList = jsonDecode(storeAddressesJson);
          Commonmethod.initializeAddresses(jsonList);
          int? storeids = int.tryParse(await _secureStorage.read(key: 'storeID') ?? '');

          String? customid =  await _secureStorage.read(key: "customerID");
          Commonmethod.storeidvalue = storeids!;
          Commonmethod.CustomerId = customid!;
        }

        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const QuotePage(),),(route) => false,);
      } else if (otpstatus == "404") {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => PersonalDetailsScreen(mobilenumber: int.parse(widget.Mobilenumber),),),(route) => false,
        );
      } else {
        ToastService.showError(context,otpstatus);
        final provider = Provider.of<VerificationProvider>(context, listen: false);
        provider.resetLoading();
        // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage(onCompleted: () {}),
        // ),
        // );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    return WillPopScope(
        child: GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
          child: Scaffold(
            backgroundColor:  const Color(0xFF000000),
            resizeToAvoidBottomInset: false,
            body: Stack(
              fit: StackFit.expand,
              children: [
                Stack( fit: StackFit.expand,
                  children: [
                    Container(
                      child: Image.asset(
                        fit: BoxFit.cover,
                        'Assets/back.png',
                        width: mediaQuery.width / 1,
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: SingleChildScrollView(
                        child: Container(
                          height: mediaQuery.height * 0.8,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(25.0),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.055, vertical: mediaQuery.height * 0.01),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: mediaQuery.height * 0.018),
                                Image.asset(
                                  fit: BoxFit.fill,
                                  'Assets/logoo.png',
                                  width: mediaQuery.width / 5,
                                ),
                                SizedBox(height: mediaQuery.height * 0.03),
                                SizedBox(
                                  height: mediaQuery.height * 0.03,
                                  width: mediaQuery.width * 0.05,
                                  child: InkWell(
                                    onTap: () {
                                      final provider = Provider.of<VerificationProvider>(context, listen: false);
                                      provider.resetLoading();
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LoginPage(onCompleted: () {}),
                                        ),
                                      );
                                    },
                                    child:Container(
                                      alignment: Alignment.center,
                                      child: InkWell(
                                        onTap: () {
                                          final provider = Provider.of<VerificationProvider>(context, listen: false);
                                          provider.resetLoading();
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => LoginPage(onCompleted: () {}),
                                            ),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(4),
                                        child: Transform(
                                          alignment: Alignment.center,
                                          transform: Matrix4.identity()..scale(-1.0, 1.0),
                                          child: Image.asset(
                                            fit: BoxFit.contain,
                                            'Assets/arrow.png',
                                            width: mediaQuery.width * 0.04,
                                            height: mediaQuery.height * 0.017,
                                          ),
                                        ),
                                      ),
                                    ),

                                  ),
                                ),
                                SizedBox(height: mediaQuery.height * 0.028),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'OTP Verification',
                                      style: AppTextStyles.title(
                                        fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width*0.03:  mediaQuery.width*0.055,
                                      ),
                                    ),
                                    Transform.translate(
                                      offset: const Offset(0, -3),
                                      child: Row(
                                        children: [
                                          Text( 'OTP was sent to ',
                                            style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 :mediaQuery.width * 0.032, color: Color(0xff7C7E8C),
                                              fontWeight: FontWeight.w500,),
                                          ),
                                          Text('+91 ${widget.Mobilenumber}',
                                            style: AppTextStyles.body(
                                                fontSize: DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 :mediaQuery.width * 0.0325,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          const Spacer(),
                                          InkWell(
                                            onTap: () {
                                              Navigator.pushAndRemoveUntil(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => LoginPage(onCompleted: () {}),
                                                ),
                                                    (route) => false,
                                              );
                                            },
                                            child: Container(
                                              child: Image.asset(
                                                'Assets/edit.png',
                                                fit: BoxFit.fill,
                                                width: DeviceUtils.isTablet(context)
                                                    ? mediaQuery.width * 0.04
                                                    : mediaQuery.width * 0.06,
                                              ),
                                            ),
                                          ),

                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: mediaQuery.height * 0.02),
                                Transform.translate(
                                  offset: DeviceUtils.isTablet(context)
                                      ? const Offset(150, -8)  // for tablets
                                      : const Offset(10, -8),
                                  child: Pinput(
                                    length: 6,
                                    defaultPinTheme: PinTheme(
                                      width:DeviceUtils.isTablet(context) ?  MediaQuery.of(context).size.width * 0.08:MediaQuery.of(context).size.width * 0.119,
                                      height:DeviceUtils.isTablet(context) ? 60: mediaQuery.height * 0.055,
                                      textStyle:  TextStyle(
                                        fontSize: mediaQuery.width * 0.04,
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
                                    ),
                                    focusedPinTheme: PinTheme(
                                      width:DeviceUtils.isTablet(context) ?  MediaQuery.of(context).size.width * 0.08:MediaQuery.of(context).size.width * 0.119,
                                      height:DeviceUtils.isTablet(context) ? 60: mediaQuery.height * 0.055,
                                      textStyle:  TextStyle(
                                        fontSize: mediaQuery.width * 0.04,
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
                                        border: Border.all(color: const Color(0xFFFFCE30), width: mediaQuery.width * 0.004),
                                      ),
                                    ),
                                    onCompleted: (String code) {},
                                    onChanged: (String code) {otpValue = code;
                                    _verifyOTP();},
                                  ),
                                ),
                                SizedBox(height: mediaQuery.height * 0.002),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text('Time Remaining ',
                                          style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.02: mediaQuery.width * 0.03, color: const Color(0xFF000000),fontWeight: FontWeight.w400),),
                                        Text(
                                          _formatTime(_remainingTime),
                                          style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.02:  mediaQuery.width * 0.03, color: const Color(0xFFEC6D26),fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          'Didn\'t receive OTP?',
                                          style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.02:  mediaQuery.width * 0.03, color: const Color(0xFF000000),fontWeight: FontWeight.w500,),
                                        ),
                                        SizedBox(width: mediaQuery.width * 0.01),
                                        GestureDetector(
                                          onTap: _isResendEnabled
                                              ? _resendOTP : null,
                                          child: Text('Resend',
                                            style: AppTextStyles.body(
                                              fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.02:  mediaQuery.width * 0.032,
                                              color: _isResendEnabled
                                                  ? const Color(0xFFEC6D26) : Colors.grey,
                                                fontWeight: FontWeight.w500
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],

                                ),
                                SizedBox(height: mediaQuery.height * 0.03),
                                Container(
                                  padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:0,right: DeviceUtils.isTablet(context) ?  180:0),
                                  width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                                  height: mediaQuery.height * 0.0474,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      if (otpValue.length < 6) {
                                        ToastService.showError(context,"Please enter a 6-digit OTP");
                                      } else {
                                        _verifyOTP();
                                      }
                                    },

                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFCE30),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30),
                                      ),
                                      padding: EdgeInsets.symmetric(vertical: mediaQuery.height * 0.01),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      'Verify OTP',
                                      style: AppTextStyles.body(
                                        fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.020:  mediaQuery.width * 0.039,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF000000),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
                Consumer<VerifyOtpProvider>(
                  builder: (context, provider, child) {
                    return provider.isLoading
                        ? Container(
                      color: Colors.black.withOpacity(0.5),
                      child: Container(
                        color: Colors.black.withOpacity(0.5),
                      )
                    )
                        : const SizedBox.shrink();
                  },
                ),
              ],
            ),
          )
        ),
        onWillPop: () async {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => LoginPage(onCompleted: () {})),
                (route) => false,
          );
          return true;
        });
  }
}

class OTPInputField extends StatelessWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;

  const OTPInputField({
    super.key,
    required this.controllers,
    required this.focusNodes,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6,
            (index) => RawKeyboardListener(focusNode: FocusNode(),
          onKey: (event) {
            if (event.isKeyPressed(LogicalKeyboardKey.backspace) &&
                controllers[index].text.isEmpty && index > 0) {
              FocusScope.of(context).requestFocus(focusNodes[index - 1]);
              controllers[index - 1].clear();
            }
          },
          child: Container(width: 45, height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: controllers[index],
              focusNode: focusNodes[index],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              autofocus: false,
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
              ),
              style: const TextStyle(fontSize: 20),
              onChanged: (value) {
                if (value.isNotEmpty) {
                  if (index < 5) {
                    FocusScope.of(context).requestFocus(focusNodes[index + 1]);
                  } else {
                    focusNodes[index].unfocus();
                  }
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
