import 'package:atticafe/Reuse/consts.dart';
import 'package:atticafe/app_imports.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_confetti/flutter_confetti.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:number_to_words/number_to_words.dart';
import 'package:provider/provider.dart';
import '../../Model/FranchiseEnquiryModel/franchise_enquiry_model.dart';
import '../../Provider/FranchiseEnquiryProvider/create_franchise_enquiry_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../toasterr/toasterr/toast_service.dart';

class FranchiseEnquiryForm extends StatefulWidget {
  const FranchiseEnquiryForm({super.key});

  @override
  State<FranchiseEnquiryForm> createState() => _FranchiseEnquiryFormState();
}

class _FranchiseEnquiryFormState extends State<FranchiseEnquiryForm> {
  final _formKey = GlobalKey<FormState>();
  String? username;
  String? email;
  String? phonenumber;
  String _amountInWords = '';
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _preferredLocationController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _investmentController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loaddetails();
    });
  }

  Future<void> _loaddetails() async {
    final FlutterSecureStorage secureStorage = FlutterSecureStorage();

    String? storedUsername = await secureStorage.read(key: "userName");
    String? storedEmail = await secureStorage.read(key: "email");
    String? storedPhoneNumber = await secureStorage.read(key: "mobileNumber");

    setState(() {
      username = storedUsername ?? "";
      email = storedEmail ?? "";
      phonenumber = storedPhoneNumber ?? "";
      _fullNameController.text = username ?? "";
      _emailController.text = email ?? "";
      _phoneNumberController.text = phonenumber ?? "";
    });
  }

  @override
  void dispose() {
    _occupationController.dispose();
    _daysController.dispose();
    _preferredLocationController.dispose();
    _experienceController.dispose();
    _investmentController.dispose();
    _fullNameController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final height = mediaquery.height;
    final width = mediaquery.width;
  final deviceUtilsCheck = DeviceUtils.isTablet(context);
    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
      child: Scaffold(
        body: Container(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: height * 0.155,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F1DE),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        "Assets/FranchiseEnquiryPage/FE.png",
                        fit: BoxFit.cover,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding:  EdgeInsets.only(top: height * 0.041,left: width *0.02),
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back, color: Colors.black),
                          ),
                        ),
                        SizedBox(width: width * 0.01),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Transform.translate(
                                offset: const Offset(0, 12),
                                child: Text(
                                  'Franchise Enquiry',
                                  style: AppTextStyles.title(
                                    fontSize:deviceUtilsCheck ?width * 0.028 : width * 0.052,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(height: height * 0.005),
                              Transform.translate(
                                offset: const Offset(0, 13),
                                child: SizedBox(
                                  width: width * 0.6,
                                  child: Text(
                                    'Please fill in the details below to start your franchise journey with Le Atti Cafe.',
                                    style: AppTextStyles.body(
                                      fontSize:deviceUtilsCheck ?width * 0.018: width * 0.027,
                                      color: const Color(0xff6B6F73),
                                      fontWeight: FontWeight.w500
                                    ),
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: height * 0.02),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.053),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFormField(
                          '1. Full Name',
                          'Enter your full name',
                          _fullNameController,
                          mediaquery,
                          maxLength: 30,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        _buildFormField(
                          '2. Phone Number',
                          'Enter your phone number',
                          _phoneNumberController,
                          mediaquery,
                          isNumeric: true,
                          maxLength: 10,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your phone number';
                            } else if (value.length != 10) {
                              return 'Phone number must be exactly 10 digits';
                            }
                            return null;
                          },
                        ),
                        _buildFormField(
                          '3. Email',
                          'Enter your email',
                          _emailController,
                          mediaquery,
                          maxLength: 30,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z0-9@.\s]*$')),
                          ],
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
                            return null;
                          },
                        ),
                        _buildFormField(
                          '4. Occupation',
                          'Eg: Entrepreneur',
                          _occupationController,
                          mediaquery,
                          maxLength: 30,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please specify Occupation';
                            }
                            return null;
                          },
                        ),
                        _buildFormField(
                          '5. Preferred Location for Business?',
                          'Enter your Business location',
                          _preferredLocationController,
                          mediaquery,
                          maxLength: 30,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your preferred location';
                            }
                            return null;
                          },
                        ),
                        _buildFormField(
                          '6. How soon do you want to start the business?',
                          'Eg: 30 days',
                          _daysController,
                          mediaquery,
                          maxLength: 30,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]'))],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please specify when you want to start the business';
                            }
                            return null;
                          },
                        ),
                        _buildFormField(
                          '7. Investment Capacity?',
                          'Enter the amount',
                          _investmentController,
                          mediaquery,
                          isNumeric: true,
                          maxLength: 9,
                          showAmountInWords: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please specify your Investment Capacity';
                            }
                            return null;
                          },
                        ),
                        _buildFormField(
                          '8. Any previous Business experience?',
                          'Eg: 5 Years',
                          _experienceController,
                          mediaquery,
                          maxLength: 30,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]'))],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please mention your Business experience';
                            }
                            return null;
                          },
                        )
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: height * 0.01),
              Transform.translate(
                offset: DeviceUtils.isTablet(context)
                    ? const Offset(210, -40)
                    : const Offset(18, -7),
                child: SizedBox(
                  width:deviceUtilsCheck ?width * 0.5:  width * 0.9,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFCE30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(35),
                      ),
                      padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.0001),
                      elevation: 0,
                      minimumSize: const Size(0, 38),
                    ),
                    child: Text(
                      'Submit',
                      style: AppTextStyles.body(
                        fontSize:deviceUtilsCheck ?mediaquery.width * 0.016: mediaquery.width * 0.038,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF000000),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      )
    );
  }

  Widget _buildFormField(
      String label,
      String hintText,
      TextEditingController controller,
      Size mediaquery, {
        bool isNumeric = false,
        int? maxLength,
        List<TextInputFormatter>? inputFormatters,
        String? Function(String?)? validator,
        bool showAmountInWords = false,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: mediaquery.height * 0.02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:  EdgeInsets.only(left: mediaquery.width * 0.01),
            child: Text(
              label,
              style: AppTextStyles.body(
                color: const Color(0xFF4A505B),
                fontWeight: FontWeight.w500,
                fontSize: mediaquery.width * 0.034
              ),
            ),
          ),
          SizedBox(height: mediaquery.height * 0.005),
          SizedBox(
            height: mediaquery.height * 0.055,
            child: TextFormField(
              controller: controller,
              keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
              inputFormatters: inputFormatters ??
                  (isNumeric
                      ? [FilteringTextInputFormatter.digitsOnly]
                      : [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))]),
              maxLength: maxLength,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              style: AppTextStyles.body(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: mediaquery.width * 0.035
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: AppTextStyles.body(
                  fontSize: mediaquery.width * 0.031,
                  color: const Color(0xFF9D9D9D),
                    fontWeight: FontWeight.w400
                ),
                filled: true,
                fillColor: const Color(0xFFF6F6F6).withOpacity(0.9),
                contentPadding: EdgeInsets.symmetric(
                  vertical: mediaquery.height * 0.01,
                  horizontal: mediaquery.width * 0.03,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                counterText: "",
              ),
              validator: validator,
              onChanged: (value) {
                if (showAmountInWords && value.isNotEmpty) {
                  int amount = int.tryParse(value) ?? 0;
                  _amountInWords = NumberToWord().convert('en-in',amount);
                } else if (showAmountInWords) {
                  _amountInWords = '';
                }

                (controller as TextEditingController).notifyListeners();
              },
            ),
          ),
          if (showAmountInWords)
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, TextEditingValue value, _) {
              return _amountInWords.isNotEmpty
                  ? Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  _amountInWords[0].toUpperCase() + _amountInWords.substring(1),
                  style: TextStyle(color: Colors.grey[700], fontStyle: FontStyle.italic,fontSize: mediaquery.width * 0.035,),
                ),
              )
                  : SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  void _submitForm() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      final enquiry = FranchiseEnquiryModels(
        occupation: _occupationController.text,
        days: _daysController.text,
        preferredLocation: _preferredLocationController.text,
        experience: _experienceController.text,
        investmentAmount: _investmentController.text,
        fullName: _fullNameController.text,
        phoneNumber: _phoneNumberController.text,
        emailId: _emailController.text,
      );

      final provider = Provider.of<CreateFranchiseEnquiry>(context, listen: false);
      final success = await provider.CreateEnquiry(enquiry,context);

      if (success) {
        _showSuccessDialog();
      } else {
        ToastService.showError(context,'Failed to Create Franchise Enquiry');
      }
    }
  }

  void _showSuccessDialog() {
    Confetti.launch(
      context,
      options: const ConfettiOptions(
        particleCount: 100,
        spread: 70,
        y: 0.4,
      ),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 40),
                const SizedBox(height: 10),
                Text(
                  'Success!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Franchise Enquiry Successfully Created.',
                  style: TextStyle(fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('OK', style: TextStyle(fontSize: 13, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}

