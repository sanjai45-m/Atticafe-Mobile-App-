import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../CommonMethods/common_methods.dart';
import '../../Model/ContactusModel/contactus_model.dart';
import '../../Provider/ContactUsProvider/contactus_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../toasterr/toasterr/toast_service.dart';

class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String? Contact;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loaddetails();
    });
  }

  Future<void> _loaddetails() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    String? storedPhoneNumber = await _secureStorage.read(key: "contactNumber");
    setState(() {
      Contact = storedPhoneNumber ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Transform.translate(
          offset: const Offset(-12, 0),
          child: Text(
            "Contact Us",
            style: AppTextStyles.title(
              fontSize:DeviceUtils.isTablet(context) ?width * 0.035: width * 0.048,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.03),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            iconSize: width * 0.063,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(),
            Transform.translate(
              offset: DeviceUtils.isTablet(context)
                  ? const Offset(0, -60)
                  : const Offset(0, -25),
              child: Image.asset(
                'Assets/ProfilePage/contactus.png',
                height:DeviceUtils.isTablet(context) ? height * 0.2 :height * 0.31,
                width:DeviceUtils.isTablet(context) ?width * 0.6 :width * 0.71,
                fit: BoxFit.contain,
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -55),
              child: Text(
                'Got a craving or a question?',
                style: TextStyle(
                  fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: width * 0.041,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -50),
              child: SizedBox(
                width: width * 0.8,
                child: Text(
                  "We’d love to hear from you! Whether you're looking to book our food, or just want to say hello, we're here to help.",
                  style: TextStyle(
                      fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: width * 0.036, color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
             const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding:  EdgeInsets.only(bottom: height * 0.026),
                  child: InkWell(
                    onTap: () => _EnterPhone(context),
                    borderRadius: BorderRadius.circular(35),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.13, vertical: mediaQuery.width *0.027),
                      decoration: BoxDecoration(
                        color:  const Color(0xFFEBEBEB),
                        borderRadius: BorderRadius.circular(35),
                      ),
                      child: Text(
                        'Phone',
                        style: AppTextStyles.body(
                          color: Colors.black,
                          fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: width * 0.038,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  ),
                ),
                SizedBox(width: mediaQuery.width * 0.09),
                Padding(
                  padding:  EdgeInsets.only(bottom: height * 0.026),
                  child: InkWell(
                    onTap: () async => _EnterEmail(context),
                    borderRadius: BorderRadius.circular(35),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.11, vertical: mediaQuery.width *0.028),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCE30),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        'Email Us',
                        style: AppTextStyles.body(
                          color: Colors.black,
                          fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: width * 0.038,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )

          ],
        ),
      ),
    );
  }

  void _EnterEmail(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      isDismissible: true,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: mediaQuery.width,
      )
          : null, // No constraints for non-tablet
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async {
            _clearFields();
            return true;
          },
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.05,
                  vertical: height * 0.02,
                ),
                child: Form(
                  key: formKey, // Assign form key
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          "Email Us",
                          style: TextStyle(
                            fontSize:DeviceUtils.isTablet(context) ?width * 0.02 : width * 0.04,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.01),
                      Text(
                        'Name',
                        style: AppTextStyles.body(
                          color: Colors.black,
                          fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: width * 0.036,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: height * 0.006),
                      SizedBox(
                        width: mediaQuery.width * 0.88,
                        height: mediaQuery.height * 0.075,
                        child: TextFormField(
                          controller: _nameController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          style: TextStyle(
                              fontSize:  mediaQuery.width * 0.035,
                              color: Colors.black,
                              fontWeight: FontWeight.w400
                          ),
                          decoration: InputDecoration(
                            hintText: "Enter your name",
                            hintStyle: TextStyle(
                              fontSize:  mediaQuery.width * 0.032,
                              color: Colors.grey,
                                fontWeight: FontWeight.w400
                            ),
                            filled: true,
                            fillColor: const Color(0xffF6F6F6),
                            contentPadding: EdgeInsets.symmetric(
                              vertical: mediaQuery.height * 0.003,
                              horizontal: mediaQuery.width * 0.03,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          maxLength: 20,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Name is required';
                            }
                            if (value.length > 20) {
                              return 'Name should not exceed 20 characters';
                            }
                            if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                              return 'Only alphabets are allowed';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: height * 0.0008),
                       Text("Email ID",style: AppTextStyles.body(
                        color: Colors.black,
                        fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: width * 0.036,
                        fontWeight: FontWeight.w500,
                      ),),
                      SizedBox(height: height * 0.006),
                      SizedBox(
                        width: mediaQuery.width * 0.88,
                        height: mediaQuery.height * 0.075,
                        child: TextFormField(
                          controller: _emailController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          style: TextStyle(
                              fontSize:  mediaQuery.width * 0.035,
                              color: Colors.black,
                              fontWeight: FontWeight.w400
                          ),
                          decoration: InputDecoration(
                            hintText: "Enter your email",
                            hintStyle: TextStyle(
                              fontSize:  mediaQuery.width * 0.032,
                              color: Colors.grey,
                                fontWeight: FontWeight.w400
                            ),
                            filled: true,
                            fillColor: const Color(0xffF6F6F6),
                            contentPadding: EdgeInsets.symmetric(
                              vertical: mediaQuery.height * 0.003,
                              horizontal: mediaQuery.width * 0.03,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          maxLength: 30,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'This field is required';
                            }
                            int atCount = '@'.allMatches(value).length;
                            int dotCount = '.'.allMatches(value).length;
                            if (atCount != 1 && dotCount != 1) {
                              return 'Email must contain one "@" and at least one "."';
                            }  else if (dotCount < 1) {
                              return 'Email must contain at least one "."';
                            }else if (atCount != 1) {
                              return 'Email must contain exactly one "@"';
                            }
                            final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,3}$');
                            if (!emailRegex.hasMatch(value)) {
                              return 'Enter a valid email (e.g., example@domain.com)';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: height * 0.008),
                      Text("Message", style: AppTextStyles.body(
                        color: Colors.black,
                        fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: width * 0.036,
                        fontWeight: FontWeight.w500,
                      ),),
                      SizedBox(height: height * 0.006),
                      SizedBox(
                        width: mediaQuery.width * 0.88,
                        child: TextFormField(
                          controller: _messageController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          style: TextStyle(
                              fontSize:  mediaQuery.width * 0.035,
                              color: Colors.black,
                              fontWeight: FontWeight.w400
                          ),
                          maxLines: 3,
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: "Enter your message",
                            hintStyle: TextStyle(
                              fontSize:  mediaQuery.width * 0.032,
                              color: Colors.grey,
                                fontWeight: FontWeight.w400
                            ),
                            filled: true,
                            fillColor: const Color(0xffF6F6F6),
                            contentPadding: EdgeInsets.symmetric(
                              vertical: mediaQuery.height * 0.009,
                              horizontal: mediaQuery.width * 0.03,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          maxLength: 150,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Message is required';
                            }
                            if (value.length > 150) {
                              return 'Message should not exceed 150 characters';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: height * 0.01),
                      Container(
                        padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:10,right: DeviceUtils.isTablet(context) ?  180:10),
                        width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                        height: mediaQuery.height * 0.0474,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFCE30),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(35),
                            ),
                            padding: EdgeInsets.symmetric(
                                vertical: mediaQuery.height * 0.001),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              bool success = await _submitContact(context);
                              if (success) {
                                _clearFields();
                              }
                            }
                          },
                          child: Text(
                            'Submit',
                            style: TextStyle(
                              fontSize:DeviceUtils.isTablet(context)? width * 0.02 :  width * 0.038,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {
      _clearFields();
    });
  }

  void _clearFields() {
    _nameController.clear();
    _emailController.clear();
    _messageController.clear();
  }

  Future<bool> _submitContact(BuildContext context) async {
    final provider = Provider.of<Contactusprovider>(context, listen: false);

    ContactusModel newContact = ContactusModel(
      name: _nameController.text,
      email: _emailController.text,
      message: _messageController.text,
    );

    bool success = await provider.createContact(newContact,context);

    if (success) {
      ToastService.showSuccess(context,'Message sent successfully');
      Navigator.pop(context);
    }
    return success;
  }

  void _EnterPhone(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      isDismissible: true,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      )
          : null, // No constraints for non-tablet
      builder: (BuildContext context) {
        final mediaQuery = MediaQuery.of(context).size;
        final width = mediaQuery.width;
        final height = mediaQuery.height;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                color: Colors.transparent,
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () {},
                        child: Container(
                          width: mediaQuery.width,
                          height:DeviceUtils.isTablet(context) ?mediaQuery.height * 0.19 : mediaQuery.height * 0.19,
                          padding:  EdgeInsets.symmetric(
                              horizontal:mediaQuery.width * 0.06, vertical:mediaQuery.height * 0.020),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                                top: Radius.circular(25.0)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                               Text(
                                "Call Us",
                                style: TextStyle(
                                  fontSize: mediaQuery.width * 0.04,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: height * 0.01),
                              SizedBox( width: mediaQuery.width * 0.83,

                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical:mediaQuery.height * 0.01),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'Assets/phone.png',
                                        width:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.03: mediaQuery.width * 0.055,
                                        height:DeviceUtils.isTablet(context) ? mediaQuery.height * 0.02:mediaQuery.height * 0.03,
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          final Uri phoneUri = Uri.parse("tel:$Contact");
                                          if (await canLaunchUrl(phoneUri)) {
                                            await launchUrl(phoneUri);
                                          } else {
                                            ToastService.showError(context,"Could not launch dialer");
                                          }
                                        },
                                        child: Text(
                                          "+91 $Contact",
                                          style:  TextStyle(
                                            fontSize: mediaQuery.width *0.0355,
                                            color: Color(0xff307DFF),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: height * 0.01),
                              Container(
                                padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:5,right: DeviceUtils.isTablet(context) ?  180:5),
                                width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                                height: mediaQuery.height * 0.0474,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: const Color(0xFFFFCE30),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(35),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize:DeviceUtils.isTablet(context) ? width * 0.02:width * 0.038,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top:DeviceUtils.isTablet(context) ?mediaQuery.height * 0.73 : mediaQuery.height * 0.725,
                      left: (mediaQuery.width / 2) - 25,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          width: 42,
                          height: 42,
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
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
