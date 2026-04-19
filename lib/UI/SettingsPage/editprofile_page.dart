import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/CustomerModel/update_customer_details_model.dart';
import '../../Provider/CustomerDetailsProvider/customer_details_provider.dart';
import '../../Provider/CustomerDetailsProvider/update_customer_details_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../../toasterr/toasterr/toast_service.dart';

class EditProfilePage extends StatefulWidget {
  final int Customerid;

  const EditProfilePage({super.key, required this.Customerid});

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  String selectedGender = "";
  bool isLoading = true;
  File? _pickedImage;
  final bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCustomerDetails();

      firstNameController.addListener(_validateForm);
      lastNameController.addListener(_validateForm);
      emailController.addListener(_validateForm);
      mobileNumberController.addListener(_validateForm);
    });
  }

  void _validateForm() {
    setState(() {
      _isFormValid = _formKey.currentState?.validate() ?? false;
    });
  }

  Future<void> _fetchCustomerDetails() async {
    final provider = Provider.of<GetCustomerdetailsById>(context, listen: false);
    await provider.FetchCustomerDetailsById(widget.Customerid);

    if (provider.customerdetailsbyid != null) {
      final customer = provider.customerdetailsbyid!;

      setState(() {
        firstNameController.text = customer.firstName;
        lastNameController.text = customer.lastName;
        emailController.text = customer.email;
        mobileNumberController.text = customer.mobileNumber.toString();
        selectedGender = customer.gender;
        if (customer.dateOfBirth!.isNotEmpty && customer.dateOfBirth != null) {
          dobController.text = DateFormat("dd-MM-yyyy")
              .format(DateTime.parse(customer.dateOfBirth!));
        }

        isLoading = false;
      });
    }
  }
  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        File? fixedImage = await _fixImageOrientation(imageFile);

        setState(() {
          _pickedImage = fixedImage ?? imageFile;
        });
      } else {
        if (kDebugMode) {
          print("No image selected.");
        }
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print("Error picking image: ${e.message}");
      }
    }
  }

  Future<File?> _fixImageOrientation(File imageFile) async {
    String extension = imageFile.path.split('.').last.toLowerCase();
    String newPath = imageFile.path.replaceAll(".$extension", "_fixed.$extension");

    List<String> nonCompressibleFormats = ["png", "webp", "gif", "bmp", "svg"];
    if (nonCompressibleFormats.contains(extension)) {
      return imageFile;
    }

    final XFile? fixedFile = await FlutterImageCompress.compressAndGetFile(
      imageFile.path,
      newPath,
      quality: 80,
      rotate: 0,
    );

    return fixedFile != null ? File(fixedFile.path) : imageFile;
  }


  Future<void> _showImageSourceBottomSheet() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      )
          : null,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    final provider = Provider.of<UpdateCustomerDetailsProvider>(context, listen: false);
    final providers = Provider.of<GetCustomerdetailsById>(context, listen: false);

    final profileData = UpdateCustomerDetails(
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        email: emailController.text,
        mobileNumber: int.tryParse(mobileNumberController.text) ?? 0,
        gender: selectedGender,
        dateOfBirth: (dobController.text.isNotEmpty)
            ? DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(
          DateFormat("dd-MM-yyyy").parse(dobController.text),
        )
            : '',
        image: providers.customerdetailsbyid!.image);

    final image = _pickedImage != null ? File(_pickedImage!.path) : null;

    bool success = await provider.updateCustomerDetails(
        profileData, widget.Customerid, image,context);

    if (success) {
      await providers.FetchCustomerDetailsById(widget.Customerid);

      final FlutterSecureStorage _secureStorage = FlutterSecureStorage();

      await _secureStorage.write(key: 'userName', value:
      "${firstNameController.text[0].toUpperCase()}${firstNameController.text.substring(1)} "
          "${lastNameController.text[0].toUpperCase()}${lastNameController.text.substring(1)}");

      await _secureStorage.write(key: 'firstname', value:  "${firstNameController.text[0].toUpperCase()}${firstNameController.text.substring(1)} ");
      await _secureStorage.write(key: 'email', value: emailController.text);

      setState(() {
        _pickedImage = null;
      });
      Navigator.pop(context, _pickedImage?.path);
      ToastService.showSuccess(context, "Profile Updated Successfully");
    } else {
      ToastService.showError(context,'Failed to update profile');
    }
  }
  void _selectDate() async {
    DateTime initialDate;
    if (dobController.text.isNotEmpty) {
      try {
        initialDate = DateFormat("dd-MM-yyyy").parse(dobController.text);
      } catch (e) {
        initialDate = DateTime.now();
      }
    } else {
      initialDate = DateTime.now();
    }

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('en', 'IN'),
      fieldHintText: 'dd/mm/yyyy',
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) {
        return Center(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Transform.scale(
              scale: 0.85,
              child: Theme(
                data: Theme.of(context).copyWith(
                  dialogBackgroundColor: Colors.white,
                  colorScheme: const ColorScheme.light(
                    primary: Color(0xFFF2CE19),
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFF000000)),
                  ),
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
    );

    if (pickedDate != null) {
      FocusScope.of(context).requestFocus(FocusNode());
      setState(() {
        dobController.text = DateFormat("dd-MM-yyyy").format(pickedDate);
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final topPadding = MediaQuery.of(context).padding.top;

    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Transform.translate(
              offset: const Offset(-12, 0),
              child: Text(
                'Edit Profile',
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
          body: Consumer<GetCustomerdetailsById>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return  buildCustomCircularProgressIndicator();
                }
                return Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      Expanded(
                        child:SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: bottomInset),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                    child: SizedBox(
                                      height: 110,
                                      child: Stack(
                                        children: [
                                          CircleAvatar(
                                            radius: 50,
                                            backgroundImage: _pickedImage != null
                                                ? FileImage(_pickedImage!)
                                                : provider.customerdetailsbyid?.image?.isNotEmpty == true
                                                ? NetworkImage(Baseurl.Apiurl + provider.customerdetailsbyid!.image)
                                                : const AssetImage('Assets/ProfilePage/profile.png'),
                                            child: provider.customerdetailsbyid?.image?.isNotEmpty == true
                                                ? null
                                                : Image.asset('Assets/ProfilePage/profile.png'),
                                          ),
                                          Positioned(
                                            bottom: 0,
                                            left: 0,
                                            right: 0,
                                            child: InkWell(
                                              onTap: () {
                                                _showImageSourceBottomSheet();
                                              },
                                              borderRadius: BorderRadius.circular(16),
                                              child: CircleAvatar(
                                                radius: 16,
                                                backgroundColor: Colors.transparent,
                                                child: Image.asset(
                                                  'Assets/ProfilePage/pficon.png',
                                                  width: DeviceUtils.isTablet(context) ?width * 0.049: mediaQuery.width * 0.1,
                                                  height: DeviceUtils.isTablet(context) ?height * 0.04: mediaQuery.height * 0.04,
                                                  fit: BoxFit.fill,
                                                ),
                                              ),
                                            )
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                          child: _buildTextField(
                                            "First Name",
                                            "Enter First Name",
                                            firstNameController, (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'This field is required';
                                            } else if (value.length > 20) {
                                              return 'Max length 20';
                                            } else {
                                              return null;
                                            }
                                          },
                                            style: TextStyle(
                                              fontSize: mediaQuery.width * 0.036,
                                              color: Colors.black,
                                            ),
                                            maxLength: 20,
                                            restrictInput: true,)),
                                      Expanded(
                                          child: _buildTextField(
                                            "Last Name",
                                            "Enter Last Name",
                                            lastNameController, (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'This field is required';
                                            } else if (value.length > 20) {
                                              return 'Max length 20';
                                            } else {
                                              return null;
                                            }
                                          },
                                            style: TextStyle( // Apply custom style
                                              fontSize: mediaQuery.width * 0.036,
                                              color: Colors.black,
                                            ),maxLength: 20,
                                            restrictInput: true,)),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  _buildTextField(
                                    "Email ID", "Enter Your Email ", emailController, (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'This field is required';
                                    }

                                    if (value.contains('..')) {
                                      return 'Email cannot contain consecutive dots';
                                    }

                                    int atCount = '@'.allMatches(value).length;
                                    if (atCount != 1) {
                                      return 'Email must contain exactly one "@"';
                                    }

                                    List<String> parts = value.split('@');
                                    if (parts.length == 2) {
                                      String domainPart = parts[1]; // Everything after '@'
                                      int dotAfterAt = '.'.allMatches(domainPart).length;
                                      if (dotAfterAt != 1) {
                                        return 'Only one dot (".") should be present after "@"';
                                      }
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
                                  },  style: TextStyle( // Apply custom style
                                    fontSize: mediaQuery.width * 0.036,
                                    color: Colors.black,
                                  ), maxLength: 30,
                                  ),

                                  const SizedBox(height: 12),
                                  _buildTextField(
                                    "Mobile Number",
                                    "Enter Your Mobile Number",
                                    mobileNumberController, (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'This field is required';
                                    } else if (value.length > 10 ||
                                        value.length < 10 ||
                                        !RegExp(r'^[0-9]+$').hasMatch(value)) {
                                      return 'Mobile no. is not valid';
                                    } else {
                                      return null;
                                    }
                                  },   style: TextStyle( // Apply custom style
                                    fontSize: mediaQuery.width * 0.036,
                                  ), maxLength: 10,
                                    disabled: true,
                                  ),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: width * 0.04, right: width * 0.04),
                                    child: Text("Gender", style: _labelStyle(mediaQuery)),
                                  ),
                                  Row(
                                    children: [
                                      _buildRadioButton("Male"),
                                      _buildRadioButton("Female"),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: width * 0.04, right: width * 0.04),
                                    child: Text("Date of Birth", style: _labelStyle(mediaQuery)),
                                  ),
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    onTap: _selectDate,
                                    child: AbsorbPointer(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                            left: width * 0.04, right: width * 0.04),
                                        child: SizedBox(
                                          height: height * 0.055,
                                          child: TextField(
                                            controller: dobController,
                                            style:  TextStyle(color: Colors.black,fontSize: width * 0.036),
                                            decoration: InputDecoration(
                                              suffixIcon: Padding(
                                                padding: const EdgeInsets.all(7.0),
                                                child: Image.asset(
                                                  'Assets/ProfilePage/cal.png',
                                                  width: width * 0.01,
                                                  height: height * 0.01,
                                                ),
                                              ),

                                              isDense: true,
                                              contentPadding: EdgeInsets.symmetric(
                                                vertical: height * 0.015,
                                                horizontal: width * 0.025,
                                              ),
                                              filled: true,
                                              fillColor: const Color(0xffF6F6F6),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8),
                                                borderSide: BorderSide.none,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: height * 0.0011),
                                ],
                              ),
                            ),
                          ),
                        ),),
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: bottomInset > 0
                              ? (DeviceUtils.isTablet(context) ? 40 : 20)
                              : (DeviceUtils.isTablet(context) ? 400 : 20),
                        ),

                        child:Container(
                          padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:10,right: DeviceUtils.isTablet(context) ?  180:10),
                          width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                          height: mediaQuery.height * 0.0474,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFCE30),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(35),
                              ),
                              padding: EdgeInsets.symmetric(vertical: height * 0.001),
                              elevation: 0,
                            ),
                            onPressed: () {
                              if (_formKey.currentState?.validate() == true) {
                                _saveProfile();
                              }
                            },
                            child: Text(
                              'Update Changes',
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context) ?width * 0.02: width * 0.038,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF000000),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }))
    );
  }

  Widget _buildTextField(String label, String hint,
      TextEditingController controller, String? Function(String?)? validator,
      {bool readOnly = false,int? maxLength, bool disabled = false,bool restrictInput = false, TextStyle? style, }) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    return Padding(
      padding: EdgeInsets.only(left: width * 0.04, right: width * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _labelStyle(mediaQuery)),
          const SizedBox(height: 4),
          SizedBox(
            height: mediaQuery.height * 0.075,
            child: TextFormField(
              controller: controller,
              validator: validator,
              readOnly: readOnly,
              maxLength: maxLength,
              enabled: !disabled,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              style: style,
              inputFormatters: restrictInput
                  ? [FilteringTextInputFormatter.deny(RegExp(r'[^a-zA-Z\s.]')),]
                  : [],
              autocorrect: true,
              onChanged: (v) {
                setState(() {
                  _isFormValid = _formKey.currentState?.validate() ?? false;
                });
              },
              decoration: InputDecoration(
                contentPadding:  EdgeInsets.symmetric(vertical: height * 0.01, horizontal:width* 0.025),
                hintText: hint,
                hintStyle:  TextStyle(
                  color: const Color(0xFF999999),
                  fontSize: width * 0.034,
                ),
                filled: true,
                fillColor: const Color(0xffF6F6F6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioButton(String gender) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    return Padding(
      padding: EdgeInsets.only(left: width * 0.04, right: width * 0.04),
      child: Row(
        children: [
          Radio(
            value: gender,
            groupValue: selectedGender,
            activeColor: const Color(0xffF36D27),
            onChanged: (String? value) {
              setState(() {
                selectedGender = value!;
              });
            },
          ),
          Text(gender, style:  TextStyle(fontSize:width * 0.037)),
        ],
      ),
    );
  }

  TextStyle _labelStyle(Size size) {
    return  TextStyle(fontSize: size.width * 0.034, fontWeight: FontWeight.w400,color: const Color(0xff4A505B));
  }
}

