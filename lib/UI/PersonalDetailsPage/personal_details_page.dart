import 'dart:io';
import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../Model/PersonalDetailsModel/personal_details_model.dart';
import '../../Reuse/app_textstyle.dart';
import '../../app_imports.dart';
import '../LocationPage/get_allcity_page.dart';
import '../WelcomePage/quote_page.dart';


class PersonalDetailsScreen extends StatefulWidget {
 final int mobilenumber;
  const PersonalDetailsScreen({super.key, required this.mobilenumber});
  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  String selectedGender = '';
  bool isChecked = false;
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
  }

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController birthDateController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController referralCodeController = TextEditingController();
  File? _selectedImage;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
      child: Scaffold(
        body:  Stack(
          fit: StackFit.expand,
          children: [
            Container(
              child: Image.asset('Assets/back.png', fit: BoxFit.cover, width: mediaQuery.width,),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: mediaQuery.height * 0.8,
                decoration: const BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25.0),),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.05, vertical: mediaQuery.height * 0.016,),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(fit: BoxFit.fill, 'Assets/logoo.png', width: mediaQuery.width * 0.2,),
                          SizedBox(height: mediaQuery.height*0.012,),
                          SizedBox(
                            height: mediaQuery.height * 0.04,
                            width: mediaQuery.width * 0.05,
                            child: InkWell(
                              onTap: () {_showExitDialog(context);},
                              child: Icon(
                                Icons.arrow_back_ios_rounded,
                                size: mediaQuery.width * 0.05,
                              ),
                            ),
                          ),
                          SizedBox(width: mediaQuery.width*0.1,height:  mediaQuery.height*0.01,),
                          Text('Personal Details', style:   AppTextStyles.title(fontSize:DeviceUtils.isTablet(context) ?  mediaQuery.width *0.035: mediaQuery.width *0.05, ),),
                        ],
                      ),
                      SizedBox(height: mediaQuery.height*0.0001),
                      Expanded(
                        child: SingleChildScrollView(
                            padding: EdgeInsets.only(
                              bottom: mediaQuery.height*0.04
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Transform.translate(offset: const Offset(0, 10),child:  Row(
                                    children: [
                                      Expanded(
                                        child: _buildTextField(
                                          'First Name',
                                          'Enter First Name',
                                          firstNameController,
                                              (value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return 'First Name is required';
                                            }
                                            if (value.length < 2) {
                                              return 'Minimum 2 characters required';
                                            }
                                            if (value.length > 20) {
                                              return 'Max length 20';
                                            }
                                            return null;
                                          },
                                          maxLength: 20,
                                          restrictInput: true,
                                        ),
                                      ),
                                      SizedBox(width: mediaQuery.width*0.005),
                                      Expanded(
                                        child: _buildTextField(
                                          'Last Name',
                                          'Enter Last Name',
                                          lastNameController,
                                              (value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return 'Last Name is required';
                                            }
                                            if (value.length < 1) {
                                              return 'Minimum 1 character required';
                                            }
                                            if (value.length > 20) {
                                              return 'Max length 20';
                                            }
                                            return null;
                                          },
                                          maxLength: 20,
                                          restrictInput: true,
                                        ),
                                      ),
                                    ],
                                  ),),
                                  SizedBox(height: mediaQuery.height*0.01),
                                  Transform.translate(offset: const Offset(4, 5),
                                    child: Text('Gender', style: TextStyle(fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02:mediaQuery.width * 0.038,
                                      fontWeight: FontWeight.w500, color: const Color(0xFF4A505B),),),),
                                  Transform.translate(offset: const Offset(4, 3),
                                    child:  Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Radio<String>(value: 'Male',
                                              activeColor : const Color(0xFFF36D27),
                                              groupValue: selectedGender,
                                              onChanged: (value) {
                                                setState(() {selectedGender = value!;});
                                              },
                                            ),
                                            Text(
                                              'Male',
                                              style: TextStyle(fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: mediaQuery.width * 0.038, color: const Color(0xFF4A505B),),
                                            ),
                                          ],
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 9.0),
                                          child: Row(
                                            children: [
                                              Radio<String>(
                                                value: 'Female',
                                                activeColor : const Color(0xFFF36D27),
                                                groupValue: selectedGender,
                                                onChanged: (value) {
                                                  setState(() {selectedGender = value!;});
                                                },
                                              ),
                                              Text(
                                                'Female',
                                                style: TextStyle(
                                                  fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: mediaQuery.width * 0.038,
                                                  color: const Color(0xFF4A505B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),),
                                  Transform.translate(
                                    offset: const Offset(4, 1),
                                    child: Text('Birth Date',
                                      style: TextStyle(
                                        fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: mediaQuery.width * 0.035,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4A505B),
                                      ),
                                    ),
                                  ),
                                  Transform.translate(
                                    offset: const Offset(4, 5),
                                    child: GestureDetector(
                                      onTap: () async {
                                        DateTime? selectedDate = await showDatePicker(
                                          switchToInputEntryModeIcon: const Icon(Icons.notifications_on),
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(1900),
                                          lastDate: DateTime.now(),
                                          initialEntryMode: DatePickerEntryMode.calendarOnly,
                                          builder: (context, child) {
                                            return Center(
                                              child: SizedBox(
                                                height: MediaQuery.of(context).size.height * 0.6,
                                                child: Transform.scale(
                                                    scale: 0.85,
                                                  child: Theme(
                                                    data: Theme.of(context).copyWith(
                                                      dialogBackgroundColor: Colors.white,
                                                      colorScheme:  const ColorScheme.light(
                                                        primary: Color(0xFFF2CE19),
                                                        onPrimary: Colors.white,
                                                        onSurface: Colors.black,
                                                      ),
                                                      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: const Color(0xFF000000),),
                                                      ),
                                                    ),
                                                    child: child!,
                                                  )
                                                ),
                                              ),
                                            );
                                          },
                                        );

                                        if (selectedDate != null) {
                                          setState(() {
                                            birthDateController.text =
                                            '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}';
                                          });

                                          _formKey.currentState?.validate();
                                        }

                                      },
                                      child: Container(
                                        height: 42,
                                        child: AbsorbPointer(
                                          child: TextFormField(
                                            controller: birthDateController,
                                            readOnly: true,
                                            style:AppTextStyles.body(
                                              fontSize: DeviceUtils.isTablet(context)
                                                  ? mediaQuery.width * 0.03
                                                  : mediaQuery.width * 0.034,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF000000),
                                            ),
                                            decoration: InputDecoration(
                                              isDense: true,
                                              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                              hintText: 'DD/MM/YYYY',
                                              hintStyle: TextStyle(
                                                fontSize: DeviceUtils.isTablet(context)
                                                    ? mediaQuery.width * 0.02
                                                    : mediaQuery.width * 0.034,
                                                color: const Color(0xFF999999),
                                                fontWeight: FontWeight.w400,
                                              ),
                                              filled: true,
                                              fillColor: const Color(0xffF6F6F6),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(10),
                                                borderSide: BorderSide.none,
                                              ),
                                            ),



                                          ),
                                        ),
                                      ),

                                    ),
                                  ),
                                  Transform.translate(
                                    offset: const Offset(4, 12),
                                    child: Text('Email',
                                      style: TextStyle(
                                        fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: mediaQuery.width * 0.038,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF4A505B),
                                      ),
                                    ),
                                  ),
                                  Transform.translate(
                                    offset: const Offset(4, 16),
                                    child: SizedBox(
                                      height: mediaQuery.height * 0.077,
                                      child: TextFormField(
                                        controller: emailController,
                                        maxLength: 30,
                                        autovalidateMode: AutovalidateMode.onUserInteraction,
                                        style:AppTextStyles.body(
                                          fontSize: DeviceUtils.isTablet(context)
                                              ? mediaQuery.width * 0.03
                                              : mediaQuery.width * 0.034,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF000000),
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Enter Email ID',
                                          counterText: "",
                                          hintStyle: TextStyle(fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: mediaQuery.width * 0.034, color: const Color(0xFF999999),fontWeight: FontWeight.w400),
                                          filled: true,
                                          fillColor: const Color(0xffF6F6F6),
                                          contentPadding: EdgeInsets.symmetric(vertical: mediaQuery.height * 0.01, horizontal: mediaQuery.height * 0.01),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter your Email';
                                          }

                                          if (value.contains('..')) {
                                            return 'Email cannot contain consecutive dots';
                                          }

                                          int atCount = '@'.allMatches(value).length;
                                          if (atCount != 1) {
                                            return 'Email must contain exactly one "@"';
                                          }

                                          if (value.startsWith('@') || value.endsWith('@')) {
                                            return 'Email cannot start or end with "@"';
                                          }
                                          if (value.contains('.@')) {
                                            return 'Dot cannot be right before "@"';
                                          }

                                          final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+[a-zA-Z0-9]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                          if (!emailRegex.hasMatch(value)) {
                                            return 'Enter a valid email(e.g.,example@domain.com)';
                                          }

                                          // List<String> parts = value.split('@');
                                          // if (parts.length == 2) {
                                          //   String domainPart = parts[1];
                                          //   int dotAfterAt = '.'.allMatches(domainPart).length;
                                          //   if (dotAfterAt != 1) {
                                          //     return 'Only one dot (".") should be present after "@"';
                                          //   }
                                          // }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                  Visibility(
                                    visible: isChecked,
                                    child: Transform.translate(
                                      offset: const Offset(0, -7),
                                      child: Card(
                                        color: const Color(0xFF25522A),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Got a Referral Code?',
                                                style: TextStyle(
                                                  fontSize: mediaQuery.width * 0.034,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFFFFFFFF),
                                                ),
                                              ),
                                              SizedBox(height: mediaQuery.height * 0.004),
                                              Text(
                                                'If you have an Le Atti Cafe referral code, enter it here for special Rewards',
                                                style: TextStyle(
                                                  fontSize: mediaQuery.width * 0.030,
                                                  color: const Color(0xFFFFFFFF),
                                                ),
                                              ),
                                              SizedBox(height: mediaQuery.height * 0.008),
                                              SizedBox(
                                                height: 43,
                                                width: 290,
                                                child: TextField(
                                                  controller: referralCodeController,
                                                  decoration: InputDecoration(
                                                    hintText: 'Enter Referral Code',
                                                    hintStyle: TextStyle(
                                                      fontSize: mediaQuery.width * 0.038,
                                                      color: const Color(0xFFFFFFFF).withOpacity(0.8),
                                                    ),
                                                    filled: true,
                                                    fillColor: const Color(0xffF6F6F6).withOpacity(0.3),
                                                    contentPadding: EdgeInsets.symmetric(
                                                      vertical: mediaQuery.height * 0.001,
                                                      horizontal: mediaQuery.height * 0.02,
                                                    ),
                                                    border: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(10),
                                                      borderSide: BorderSide.none,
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
                              ),)
                        ),
                      ),
                      Transform.translate(
                        offset: DeviceUtils.isTablet(context)
                            ? const Offset(0, -100) // For tablets
                            : const Offset(0, -7), // For phones or non-tablet devices

                        child:  SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>  _submitDetails(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF2CE19),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding:  EdgeInsets.symmetric(vertical: mediaQuery.height*0.001),
                            elevation: 0,
                          ),
                          child: Text(
                            'Submit',
                            style: AppTextStyles.body(
                              fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: mediaQuery.width*0.041,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF000000),
                            ),
                          ),
                        ),
                      ),)
                    ],
                  ),
                ),
              ),
            ),
          ],
        )
      )
    );
  }

  Widget _buildTextField(String label, String hint,
      TextEditingController controller, String? Function(String?)? validator,
      {bool readOnly = false,int? maxLength, bool disabled = false,bool restrictInput = false}) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    return Padding(
      padding: EdgeInsets.only(left: width * 0.01, right: width * 0.01),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _labelStyle()),
          const SizedBox(height: 4),
          SizedBox(
            height: mediaQuery.height * 0.07,
            child: TextFormField(

              controller: controller,
              validator: validator,
              readOnly: readOnly,
              maxLength: maxLength,
              enabled: !disabled,
              autovalidateMode: AutovalidateMode.onUserInteraction,
                style:AppTextStyles.body(
                  fontSize: DeviceUtils.isTablet(context)
                      ? mediaQuery.width * 0.03
                      : mediaQuery.width * 0.034,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF000000),
                ),
              inputFormatters: restrictInput
                  ? [FilteringTextInputFormatter.deny(RegExp(r'[^a-zA-Z\s.]')),]
                  : [],
              autocorrect: true,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Color(0xFF999999),
                  fontSize: 12,
                    fontWeight: FontWeight.w400
                ),
                counterStyle: const TextStyle(fontSize: 10),
                filled: true,
                fillColor: const Color(0xffF6F6F6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                errorStyle: const TextStyle(
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _labelStyle() {
    final mediaQuery = MediaQuery.of(context).size;
    return  TextStyle(fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02: mediaQuery.width * 0.035,
      fontWeight: FontWeight.w600, color: const Color(0xFF4A505B),);
  }

  void _showExitDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      )
          : null, // No constraints for non-tablet
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final mediaQuery = MediaQuery.of(context).size;
        return Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                Navigator.of(context).pop();
              },
              child: Container(
                color: Colors.transparent, // Allows taps outside to dismiss
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              bottom: 0, // Ensures it sticks to the bottom
              child: Container(
                width: mediaQuery.width,
                height: mediaQuery.height * 0.31,
                decoration: const BoxDecoration(
                  color: Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: mediaQuery.width * 0.04,
                    vertical: mediaQuery.height * 0.02,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(mediaQuery.width * 0.03),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFFFF),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.03:mediaQuery.width * 0.047,
                              backgroundColor: Colors.grey[200],
                              child: ClipOval(
                                child: Image.asset(
                                  'Assets/noti.png',
                                  fit: BoxFit.cover,
                                  width:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.04 :  mediaQuery.width * 0.057,
                                  height:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.04 :  mediaQuery.width * 0.057,
                                ),
                              ),
                            ),
                            SizedBox(height: mediaQuery.height * 0.01),
                            Text(
                              'Unsaved Changes Detected',
                              style: AppTextStyles.body(
                                fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 :  mediaQuery.width * 0.037,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: mediaQuery.height * 0.01),
                            Text(
                              'You have unsaved changes in your personal details. If you Skip now, all your progress will be lost. Do you want to continue?',
                              style: AppTextStyles.body(
                                fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 :  mediaQuery.width * 0.032,
                                color: Colors.grey[700] ?? Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: mediaQuery.height * 0.015),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFEBEBEB),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20)),
                                    padding: const EdgeInsets.symmetric(horizontal: 28),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    FocusScope.of(context).unfocus();
                                    Navigator.of(context).pop();
                                  },
                                  child:  Text(
                                    'Stay on Page',
                                      style: AppTextStyles.body(
                                        fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 :  mediaQuery.width*0.038,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF000000),
                                      ),
                                  ),
                                ),
                                SizedBox(width: mediaQuery.width * 0.01),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF2CE19),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20)),
                                    padding: const EdgeInsets.symmetric(horizontal: 39),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const SelectCityScreen(isFromProfile: false),
                                      ),
                                    );
                                  },
                                  child:  Text(
                                    'Skip Now',
                                    style: AppTextStyles.body(
                                      fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 :  mediaQuery.width*0.038,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF000000),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // CLOSE ICON POSITIONED PROPERLY
            Positioned(
              bottom: mediaQuery.height * 0.33,
              left: (mediaQuery.width / 2) - 25,
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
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
        );
      },
    );
  }


  void _submitDetails(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final provider = Provider.of<Personaldetailsapi>(context, listen: false);
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final detailMod = Personaldetailsmodel(
      FirstName: firstNameController.text,
      LastName: lastNameController.text,
      Email: emailController.text,
      MobileNumber: widget.mobilenumber,
      Gender: selectedGender,
      DateOfBirth: birthDateController.text,
      IsReferal: isChecked,
      ReferCode: isChecked ? referralCodeController.text : '',
    );

    bool success = await provider.personaldetailsapi(detailMod, _selectedImage,context);
    if (success) {

      final provider = Provider.of<Quotepageprovider>(context,listen: false);
      await provider.fetchQuote(context);


      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const QuotePage()),
      );
    }
  }
}

