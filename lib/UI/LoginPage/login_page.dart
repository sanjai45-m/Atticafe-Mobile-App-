import 'dart:io';

import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/Reuse/app_textstyle.dart';
import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Provider/Loginprovider/otp_verification_provider.dart';
import '../../Provider/Loginprovider/send_otp_provider.dart';
import '../../app_imports.dart';
import '../../toasterr/toasterr/toast_service.dart';
import 'otp_verification_page.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onCompleted;

  const LoginPage({super.key, required this.onCompleted});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController mobileno = TextEditingController();


  @override
  void initState() {
    super.initState();
    if(Platform.isAndroid) {
      mobileno.addListener(() {
        if (mobileno.text.length == 10) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      });
    }

  }

  @override
  void dispose() {
    mobileno.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    return  GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
      child: MediaQuery( data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: Scaffold(
              backgroundColor:  const Color(0xFFF2CE19),
              resizeToAvoidBottomInset: false,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'Assets/back.png',
                        fit: BoxFit.cover,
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
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFF2CE19),
                                    blurRadius: 10.0,
                                    offset: Offset(0, -5),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding:  EdgeInsets.symmetric(horizontal:mediaQuery.width*0.05, vertical: mediaQuery.height*0.023),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: mediaQuery.height*0.001),
                                    Image.asset(
                                      fit: BoxFit.fill,
                                      'Assets/logoo.png',
                                      width: mediaQuery.width*0.21,
                                    ),
                                    SizedBox(height:mediaQuery.height*0.03),
                                    // Title
                                    Text(
                                      'Login to Continue',
                                      style: AppTextStyles.title(
                                        fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width*0.03:  mediaQuery.width*0.055,
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.height*0.002),
                                    // Subtitle
                                    Text(
                                      'Enter your WhatsApp mobile number to receive a verification code.',
                                      style: AppTextStyles.body(
                                        fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.025:mediaQuery.width*0.03,
                                        color: Color(0xff7C7E8C),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.height*0.028),
                                    Text(
                                      'WhatsApp Number',
                                      style: AppTextStyles.body(
                                        fontSize: DeviceUtils.isTablet(context) ? mediaQuery.width*0.025: mediaQuery.width*0.0345,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF4A505B),
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.height*0.002),
                                    Row(
                                      children: [
                                        Container(
                                          height:DeviceUtils.isTablet(context) ?  mediaQuery.height*0.045:mediaQuery.height*0.048,
                                          width:DeviceUtils.isTablet(context) ? mediaQuery.width*0.15: mediaQuery.width*0.19,
                                          padding: EdgeInsets.symmetric(horizontal: mediaQuery.width*0.01),
                                          decoration: BoxDecoration(
                                            color: Color(0xffF6F6F6),
                                            borderRadius: BorderRadius.circular(8.0),
                                          ),
                                          child: Row(
                                            children: [
                                              SizedBox(width: mediaQuery.width*0.01),
                                              Text(
                                                '+91',
                                                style: AppTextStyles.body(
                                                  fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.020 : mediaQuery.width*0.037,
                                                  color:  const Color(0xFF999999),
                                                  fontWeight: FontWeight.w400
                                                ),
                                              ),
                                              SizedBox(width: mediaQuery.width*0.01),
                                              Image.asset(
                                                'Assets/india.png',
                                                height: mediaQuery.height*0.075,
                                                width: mediaQuery.width*0.062,
                                              ),
                                            ],
                                          ),

                                        ),
                                        SizedBox(width:mediaQuery.width*0.02),

                                        Expanded(
                                          child: SizedBox(
                                            height:DeviceUtils.isTablet(context) ?  mediaQuery.height*0.045:mediaQuery.height*0.05,
                                            child: TextField(
                                              controller: mobileno,
                                              keyboardType: TextInputType.phone,
                                              cursorHeight: 19,
                                              cursorWidth: 1.7,
                                              style: AppTextStyles.body(
                                                fontSize: DeviceUtils.isTablet(context)
                                                    ? mediaQuery.width * 0.023
                                                    : mediaQuery.width * 0.037,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              inputFormatters: [
                                                FilteringTextInputFormatter.digitsOnly,
                                                LengthLimitingTextInputFormatter(10),],
                                              textInputAction: TextInputAction.done,
                                              onEditingComplete: () => FocusScope.of(context).unfocus(),
                                              textAlign: TextAlign.start,
                                              decoration: InputDecoration(
                                                hintText: 'Enter Mobile Number',
                                                hintStyle: AppTextStyles.body(color: Color(0xFF999999),fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.025: mediaQuery.width * 0.034,fontWeight: FontWeight.w400),
                                                filled: true,
                                                fillColor:  Color(0xffF6F6F6),
                                                contentPadding: EdgeInsets.symmetric(vertical: mediaQuery.height*0.004, horizontal: mediaQuery.width * 0.02),
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8.0),
                                                  borderSide: BorderSide.none,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: mediaQuery.height*0.03),
                                    Container(
                                      padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:0,right: DeviceUtils.isTablet(context) ?  180:0),
                                      width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                                      height: mediaQuery.height * 0.0474,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          FocusScope.of(context).unfocus();
                                          if(mobileno.text.trim().length==10){
                                            final provider = Provider.of<VerificationProvider>(context, listen: false);
                                            bool status = await provider.postPhoneNumber(mobileno.text.trim(),context);
                                            if (status) {
                                              widget.onCompleted();
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => ChangeNotifierProvider(
                                                    create: (_) => VerifyOtpProvider(),
                                                    child:  OTPVerificationScreen(
                                                      Mobilenumber: mobileno.text.trim(),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }
                                          }else{
                                            ToastService.showError(context,"Please Enter Valid Number");
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFFFFCE30),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(30),),
                                          padding: EdgeInsets.symmetric(vertical: mediaQuery.height * 0.004),
                                          elevation: 0,
                                        ),
                                        child: Text(
                                          'Continue',
                                          style: AppTextStyles.body(
                                            fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.020: mediaQuery.width * 0.04,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF000000),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Center(
                                      child: Padding(
                                        padding: EdgeInsets.only(top: mediaQuery.height * 0.01,right: mediaQuery.width *0.01),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: () async {
                                              FocusScope.of(context).requestFocus(FocusNode());
                                              final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
                                              String? locationName = await _secureStorage.read(key: "Location") ?? "";
                                              widget.onCompleted();
                                              final provider = Provider.of<AuthProvider>(context, listen: false);
                                              if (await provider.Skipuser()) {
                                                if (locationName.isEmpty) {
                                                  final quoteProvider = Provider.of<Quotepageprovider>(context, listen: false);
                                                  await quoteProvider.fetchQuote(context);
                                                  Navigator.pushNamed(context, '/quotePage');
                                                } else {
                                                  Navigator.pushNamed(context, '/quotenavigatePage');
                                                }
                                              }
                                            },
                                            splashColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            borderRadius: BorderRadius.circular(8),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(vertical: mediaQuery.height *0.02, horizontal: mediaQuery.width *0.064),
                                              child: Text(
                                                "Skip",
                                                style: AppTextStyles.body(
                                                  fontSize: DeviceUtils.isTablet(context)
                                                      ? mediaQuery.width * 0.020
                                                      : mediaQuery.width * 0.04,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    Spacer(),
                                    Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'By continuing, you agree to our ',
                                            style: AppTextStyles.body(
                                              fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.020: mediaQuery.width*0.028,
                                              color: Color(0xff7C7E8C),
                                              fontWeight: FontWeight.w400
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          Text.rich(
                                            TextSpan(
                                              style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.020: mediaQuery.width*0.025,    color: Colors.grey[600] ?? Colors.grey,),
                                              children: [
                                                TextSpan(
                                                  text: 'Terms and Conditions',
                                                  style: AppTextStyles.body(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey[800] ?? Colors.grey,
                                                    decoration: TextDecoration.underline,
                                                  ),
                                                  recognizer: TapGestureRecognizer()
                                                    ..onTap = () async {
                                                      const url = 'https://leatticafe.com/atticafe/terms';
                                                      if (await canLaunch(url)) {
                                                        await launch(url);
                                                      } else {
                                                        throw 'Could not launch $url';
                                                      }
                                                    },
                                                ),
                                                 TextSpan(text: ' and ', style: AppTextStyles.body(
                                                    fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.020: mediaQuery.width*0.028,
                                                    color: Color(0xff7C7E8C),
                                                    fontWeight: FontWeight.w400
                                                ),),
                                                TextSpan(
                                                  text: 'Privacy Policy',
                                                  style: AppTextStyles.body(
                                                    fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width*0.020: mediaQuery.width*0.026,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.grey[800] ?? Colors.grey,
                                                    decoration: TextDecoration.underline,
                                                  ),
                                                  recognizer: TapGestureRecognizer()
                                                    ..onTap = () async {
                                                      const url = 'https://leatticafe.com/atticafe/policy';
                                                      if (await canLaunch(url)) {
                                                        await launch(url);
                                                      } else {
                                                        throw 'Could not launch $url';
                                                      }
                                                    },
                                                ),
                                              ],
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                      ),
                    ],
                  ),
            Consumer<VerificationProvider>(
              builder: (context, provider, child) {
                return provider.isLoading
                    ? Container(
                  color: Colors.black.withOpacity(0.5),
                )
                    : const SizedBox.shrink();
              },
            )
            ],
              )
          ))
    );
  }
}


