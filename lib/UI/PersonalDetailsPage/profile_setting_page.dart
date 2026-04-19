import 'dart:io';
import 'package:atticafe/UI/LoginPage/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Provider/AccountDeletionProvider/delete_account_provider.dart';
import '../../Provider/CustomerDetailsProvider/customer_details_provider.dart';
import '../../Provider/OrderDetailsProvider/order_history_provider.dart';
import '../../Provider/ProductProvider/product_count_provider.dart';
import '../../Provider/WifiProvider/get_wifi_details_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../UrlConfig/baseurl.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../EventPage/event_home_page.dart';
import '../LandingPage/landing_page.dart';
import '../LocationPage/get_allcity_page.dart';
import '../NavbarPage/globalnavbar_page.dart';
import '../OrderHistoryPage/orderhistory_page.dart';
import '../SettingsPage/contactus_page.dart';
import '../SettingsPage/editprofile_page.dart';
import '../SettingsPage/faq_page.dart';
import '../SettingsPage/settings_page.dart';

class ProfilepageScreen extends StatefulWidget {
  const ProfilepageScreen({super.key});

  @override
  State<ProfilepageScreen> createState() => _ProfilepageScreenState();
}

class _ProfilepageScreenState extends State<ProfilepageScreen> {
  bool isChecked = false;
  final int currentIndex = 4;
  String? CustomerIDS;
  String? username;
  String? email;
  String? phonenumber;
  String? profileImageUrl;
  int? storeid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initialLoad();
    });
  }

  Future<void> initialLoad() async {
    final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
    CustomerIDS = await _secureStorage.read(key: "customerID");
    if (CustomerIDS != null) {
      await Provider.of<GetCustomerdetailsById>(context, listen: false)
          .FetchCustomerDetailsById(int.parse(CustomerIDS!));
    }
    storeid = int.tryParse(await _secureStorage.read(key: 'storeID') ?? "");

    await _loaddetails();
  }

  Future<void> _loaddetails() async {
    final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
    String? storedUsername = await _secureStorage.read(key: "userName");
    String? storedEmail = await _secureStorage.read(key: "email");
    String? storedPhoneNumber = await _secureStorage.read(key: "mobileNumber");
    setState(() {
      username = storedUsername ?? "Guest";
      email = storedEmail ?? '';
      phonenumber = storedPhoneNumber ?? '';
    });
  }

  String _capitalize(String? text) {
    if (text == null || text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1);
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
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final customerProvider = Provider.of<GetCustomerdetailsById>(context);
    profileImageUrl = customerProvider.customerdetailsbyid?.image;
    return GlobalNavbarWrapper(
        currentIndex: currentIndex,
        child: PopScope(
            canPop: false,
            onPopInvoked: (didPop) {
              if (!didPop) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LandingPage()),
                      (route) => false,
                );
              }
            },
            child: Column(
              children: [
                Container(
                  color:  Color(0xFFF2CE19),
                  padding: EdgeInsets.symmetric(
                    horizontal: mediaQuery.width * 0.035, vertical: mediaQuery.height * 0.045,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: ()  {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (context) => const LandingPage()),
                                (route) => false,
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.03,vertical: mediaQuery.height * 0.01),
                          child: Icon(Icons.arrow_back, color: Colors.black,size:  mediaQuery.width * 0.063,),
                        ),
                      ),
                      SizedBox(width: mediaQuery.width * 0.03),
                      Text(
                        "My Profile",
                        style: AppTextStyles.title(
                          fontSize: DeviceUtils.isTablet(context)
                              ? mediaQuery.width * 0.025
                              : mediaQuery.width * 0.048,
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(child:  Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: const Color(0xFFF2CE19),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: DeviceUtils.isTablet(context)
                                  ? mediaQuery.height * 0.80
                                  : mediaQuery.height * 0.8,
                              decoration: const BoxDecoration(
                                color: Color(0XFFF6F6F6),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(25.0),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: mediaQuery.width * 0.05,
                                  vertical: mediaQuery.height * 0.016,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                        height: DeviceUtils.isTablet(context)
                                            ? mediaQuery.height * 0.03
                                            : mediaQuery.height * 0.043),
                                    SizedBox(
                                      width: mediaQuery.width * 0.9,
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Hi, ${_capitalize(customerProvider.customerdetailsbyid?.firstName ?? '')} ${_capitalize(customerProvider.customerdetailsbyid?.lastName ?? '')}',
                                          style: AppTextStyles.title(
                                            fontSize:
                                            DeviceUtils.isTablet(context)
                                                ? mediaQuery.width * 0.03
                                                : mediaQuery.width * 0.045,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.height * 0.001),
                                    Align(
                                      alignment: Alignment.center,
                                      child: Text(
                                        '+91 ${customerProvider.customerdetailsbyid?.mobileNumber ?? 'Not Available'}',
                                        style: AppTextStyles.body(
                                          fontSize:
                                          DeviceUtils.isTablet(context)
                                              ? mediaQuery.width * 0.02
                                              : mediaQuery.width * 0.034,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.height * 0.001),
                                    Align(
                                      alignment: Alignment.center,
                                      child: Text(
                                        ' ${customerProvider.customerdetailsbyid?.email ?? 'Not Available'}',
                                        style: AppTextStyles.body(
                                          fontSize:
                                          DeviceUtils.isTablet(context)
                                              ? mediaQuery.width * 0.02
                                              : mediaQuery.width * 0.034,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.height * 0.001),
                                    Padding(
                                      padding: EdgeInsets.only(top: mediaQuery.height * 0.005),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: TextButton(
                                          onPressed: () {
                                            if (Commonmethod.CustomerId.isNotEmpty) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => EditProfilePage(
                                                    Customerid: int.parse(CustomerIDS!),
                                                  ),
                                                ),
                                              );
                                            } else {
                                              Navigator.pushReplacementNamed(context, '/Login');
                                            }
                                          },
                                          style: TextButton.styleFrom(
                                            foregroundColor: const Color(0xFF00AA5B),
                                            padding: EdgeInsets.zero,
                                            minimumSize: Size(0, 0),
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ).copyWith(
                                            overlayColor: MaterialStateProperty.all(Colors.transparent),
                                          ),
                                          child: Text(
                                            'Edit Profile',
                                            style: AppTextStyles.body(
                                              fontSize: mediaQuery.width * 0.034,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF00AA5B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.height * 0.015),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        padding: EdgeInsets.only(
                                          bottom: 65 + bottomPadding,
                                        ),
                                        child: Column(
                                          children: [
                                            Padding(
                                              padding:  EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.004),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Rewards & Events',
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
                                            Container(
                                              padding: EdgeInsets.all(
                                                  DeviceUtils.isTablet(context)
                                                      ? mediaQuery.width * 0.01
                                                      : mediaQuery.width * 0.018),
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
                                                  InkWell(
                                                    onTap: () {
                                                      if (Commonmethod
                                                          .CustomerId
                                                          .isNotEmpty) {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                            const EventsHomeScreen(),
                                                          ),
                                                        );
                                                      } else {
                                                        Navigator.pushReplacementNamed(context, '/Login');}
                                                    },
                                                    child: Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius: DeviceUtils.isTablet(context)
                                                              ? mediaQuery.width * 0.02
                                                              : mediaQuery.width * 0.041,
                                                          backgroundColor: Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/cal.png',
                                                              fit: BoxFit.contain,
                                                              width: DeviceUtils.isTablet(context)
                                                                  ? mediaQuery.width * 0.05
                                                                  : mediaQuery.width * 0.08,
                                                              height: DeviceUtils.isTablet(context)
                                                                  ? mediaQuery.width * 0.05
                                                                  : mediaQuery.height * 0.08,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(width: mediaQuery.width * 0.03),
                                                        Text(
                                                          'Events & Offers',
                                                          style:
                                                          AppTextStyles.body(
                                                              fontSize: DeviceUtils.isTablet(context)
                                                                  ? mediaQuery.width * 0.02
                                                                  : mediaQuery.width * 0.034,
                                                              color: Colors.black,
                                                              fontWeight: FontWeight.w400
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: mediaQuery.height * 0.019),
                                            Padding(
                                              padding:
                                              EdgeInsets.symmetric(
                                                  horizontal: mediaQuery.width * 0.004),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Store & Orders',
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
                                            Container(
                                              padding: EdgeInsets.all(
                                                  DeviceUtils.isTablet(context)
                                                      ? mediaQuery.width * 0.01
                                                      : mediaQuery.width * 0.03),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                BorderRadius.circular(8),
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
                                                  InkWell(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                          const SelectCityScreen(
                                                              isFromProfile:
                                                              true),
                                                        ),
                                                      );
                                                    },
                                                    child: Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius: DeviceUtils.isTablet(context)
                                                              ? mediaQuery.width * 0.02
                                                              :  mediaQuery.width * 0.041,
                                                          backgroundColor:  Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/store.png',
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
                                                        SizedBox(width: mediaQuery.width * 0.03),
                                                        Text(
                                                          'Store Location',
                                                          style:
                                                          AppTextStyles.body(
                                                              fontSize: DeviceUtils.isTablet(context)
                                                                  ? mediaQuery.width * 0.02
                                                                  : mediaQuery.width * 0.034,
                                                              color: Colors.black,
                                                              fontWeight: FontWeight.w400
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                      height:
                                                      mediaQuery.height * 0.015),
                                                  InkWell(
                                                    onTap: () {
                                                      if (Commonmethod
                                                          .CustomerId
                                                          .isNotEmpty) {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                                ChangeNotifierProvider(
                                                                  create: (_) =>
                                                                      Getorderhistoryprovider(),
                                                                  child:
                                                                  OrderHistoryPage(
                                                                    customerId: int.parse(
                                                                        Commonmethod
                                                                            .CustomerId),
                                                                  ),
                                                                ),
                                                          ),
                                                        );
                                                      } else {
                                                        Navigator
                                                            .pushReplacementNamed(
                                                            context,
                                                            '/Login');
                                                      }
                                                    },
                                                    child: Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius: DeviceUtils.isTablet(context)
                                                              ? mediaQuery.width * .02
                                                              : mediaQuery.width * 0.041,
                                                          backgroundColor: Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/tick.png',
                                                              fit: BoxFit.contain,
                                                              width: mediaQuery.width * 0.08,
                                                              height: mediaQuery.width * 0.08,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                            width: mediaQuery.width * 0.03),
                                                        Text(
                                                          'Order History',
                                                          style:
                                                          AppTextStyles.body(
                                                            fontSize: DeviceUtils.isTablet(context)
                                                                ? mediaQuery.width * 0.02
                                                                : mediaQuery.width * 0.034,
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
                                                    onTap: () {
                                                      if (Commonmethod
                                                          .CustomerId
                                                          .isNotEmpty) {
                                                        _showWifiPopUp(context);
                                                      } else {
                                                        Navigator
                                                            .pushReplacementNamed(
                                                            context,
                                                            '/Login');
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
                                                          backgroundColor: Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/wifi.png',
                                                              fit: BoxFit.contain,
                                                              width: mediaQuery.width * 0.08,
                                                              height: mediaQuery.width * 0.08,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                            width: mediaQuery
                                                                .width *
                                                                0.03),
                                                        Text(
                                                          'Get Wifi',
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
                                                  )
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: mediaQuery.height * 0.019),
                                            Padding(padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.004),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceBetween,
                                                children: [
                                                  Text(
                                                    'Settings & Support',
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
                                            Container(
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
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                          const ContactUsPage(),
                                                        ),
                                                      );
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
                                                          const Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/call.png',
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
                                                          'Contact Us',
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
                                                  SizedBox(height: mediaQuery.height * 0.015),
                                                  InkWell(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                          const FAQPage(),
                                                        ),
                                                      );
                                                    },
                                                    child: Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius:
                                                          DeviceUtils.isTablet(context)
                                                              ?   mediaQuery.width *
                                                              0.02: mediaQuery.width *
                                                              0.041,
                                                          backgroundColor:
                                                          const Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/Faq.png',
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
                                                          'FAQ',
                                                          style:
                                                          AppTextStyles.body(
                                                            fontSize:DeviceUtils.isTablet(context)
                                                                ? mediaQuery
                                                                .width *
                                                                0.02 : mediaQuery
                                                                .width *
                                                                0.034,
                                                            color: Colors.black,
                                                            fontWeight: FontWeight.w400,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(height: mediaQuery.height * 0.015),
                                                  InkWell(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              SettingsPage(),
                                                        ),
                                                      );
                                                    },
                                                    child: Row(
                                                      children: [
                                                        CircleAvatar(
                                                          radius:
                                                          mediaQuery.width *
                                                              0.041,
                                                          backgroundColor:
                                                          const Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/setting.png',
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
                                                          'Settings',
                                                          style:
                                                          AppTextStyles.body(
                                                            fontSize: mediaQuery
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
                                                      _showLogoutPopUp(context);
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
                                                          const Color(0xffF6F6F6),
                                                          child: ClipOval(
                                                            child: Image.asset(
                                                              'Assets/ProfilePage/logout.png',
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
                                                          'Logout',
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
                                                  )
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                                height:
                                                mediaQuery.height * 0.02),
                                          ],
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: DeviceUtils.isTablet(context)
                                  ? -mediaQuery.width * 0.10
                                  : -mediaQuery.width * 0.18,
                              left: DeviceUtils.isTablet(context)
                                  ? mediaQuery.width * 0.42
                                  : mediaQuery.width * 0.34,
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                radius: DeviceUtils.isTablet(context)
                                    ? mediaQuery.width * 0.08
                                    : mediaQuery.width * 0.15,
                                child: profileImageUrl != null &&
                                    profileImageUrl!.isNotEmpty
                                    ? ClipOval(
                                  child: Image.network(
                                    Baseurl.Apiurl + profileImageUrl!,
                                    fit: BoxFit.cover,
                                    width: DeviceUtils.isTablet(context)
                                        ? mediaQuery.width * 0.3
                                        : mediaQuery.width * 0.3,
                                    height: DeviceUtils.isTablet(context)
                                        ? mediaQuery.width * 0.3
                                        : mediaQuery.width * 0.3,
                                    loadingBuilder: (context, child,
                                        loadingProgress) {
                                      if (loadingProgress == null) {
                                        return child;
                                      }

                                      return Shimmer.fromColors(
                                        baseColor: Colors.grey[300]!,
                                        highlightColor: Colors.grey[100]!,
                                        child: Container(
                                          width: mediaQuery.width * 0.3,
                                          height: mediaQuery.width * 0.3,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[300],
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, _) =>
                                    const SizedBox(),
                                  ),
                                )
                                    : const SizedBox(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ))
              ],
            )));
  }

  void _showWifiPopUp(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(maxWidth: mediaquery.width)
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
                  child: Container(width: mediaquery.width,
                    height: DeviceUtils.isTablet(context)
                        ? mediaquery.height * 0.41
                        : mediaquery.height * 0.36,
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
                          'Assets/ProfilePage/wifiimg.png',
                          height: mediaquery.height * 0.15,
                        ),
                        SizedBox(height: mediaquery.height * 0.01),
                        Text(
                          "Free Wifi",
                          style: TextStyle(
                            fontSize: mediaquery.width * 0.041,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: mediaquery.height * 0.007),
                        SizedBox(
                          width: mediaquery.width * 0.88,
                          child: Text(
                            "Welcome to Atti Cafe! Connect to our free Wi-Fi and enjoy your stay.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: DeviceUtils.isTablet(context)
                                  ? mediaquery.width * 0.03
                                  : mediaquery.width * 0.036,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        SizedBox(height: mediaquery.height * 0.02),
                        Container(
                          padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:10,right: DeviceUtils.isTablet(context) ?  180:10),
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
                              final wifiProvider =
                                  Provider.of<GetWifiDetailsProvider>(context,
                                      listen: false);
                              final message = await wifiProvider.getWifiDetails(
                                  storeid!, int.parse(CustomerIDS!));

                              if (message.toLowerCase().contains('success')) {
                                ToastService.showSuccess(context,message);
                              } else {
                                ToastService.showError(context,message);
                              }
                              Navigator.of(context).pop();
                            },
                            child: Text(
                              'Confirm',
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context)
                                    ? mediaquery.width * 0.03
                                    : mediaquery.width * 0.038,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF000000),
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: DeviceUtils.isTablet(context)
                    ? mediaquery.height * 0.5
                    : mediaquery.height * 0.56,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    width: mediaquery.width * 0.12,
                    height: mediaquery.height * 0.07,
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
                      size: mediaquery.width * 0.06,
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

  void _showLogoutPopUp(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
              maxWidth: mediaquery.width,
            )
          : null, // No constraints for non-tablet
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
                            ? mediaquery.height * 0.29
                            : mediaquery.height * 0.27,
                        decoration: const BoxDecoration(
                          color: Color(0xfff6f6f6),
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(25.0)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: mediaquery.width * 0.06,
                            vertical: mediaquery.height * 0.02,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding:
                                    EdgeInsets.all(mediaquery.width * 0.03),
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
                                  children: [
                                    Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.asset(
                                            'Assets/log.png',
                                            width: DeviceUtils.isTablet(context)
                                                ? mediaquery.width * 0.10
                                                : mediaquery.width * 0.115,
                                            height:
                                                DeviceUtils.isTablet(context)
                                                    ? mediaquery.width * 0.10
                                                    : mediaquery.width * 0.115,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "Log Out",
                                        style: AppTextStyles.title(
                                          fontSize:
                                              DeviceUtils.isTablet(context)
                                                  ? mediaquery.width * 0.025
                                                  : mediaquery.width * 0.04,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "Are you sure you want to log out?",
                                        style:AppTextStyles.title(
                                          fontSize:
                                              DeviceUtils.isTablet(context)
                                                  ? mediaquery.width * 0.02
                                                  : mediaquery.width * 0.035,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                     SizedBox(height: mediaquery.height * 0.01),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFFEBEBEB),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                BorderRadius.circular(35),
                                              ),
                                              minimumSize: Size(
                                                  DeviceUtils.isTablet(context)
                                                      ? mediaquery.width * 0.40
                                                      : mediaquery.width * 0.21,
                                                  DeviceUtils.isTablet(context)
                                                      ? mediaquery.height * 0.04
                                                      : mediaquery.height * 0.048),
                                              elevation: 0,
                                            ),
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: Text(
                                              "Cancel",
                                              style: GoogleFonts
                                                  .inter(
                                                fontSize: DeviceUtils.isTablet(
                                                        context)
                                                    ? mediaquery.width * 0.020
                                                    : mediaquery.width * 0.038,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ),

                                        SizedBox(width: mediaquery.width * 0.01),

                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFFF2CE19),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(35),
                                              ),
                                              minimumSize: Size(
                                                  DeviceUtils.isTablet(context)
                                                      ? mediaquery.width * 0.40
                                                      : mediaquery.width * 0.21,
                                                  DeviceUtils.isTablet(context)
                                                      ? mediaquery.height * 0.04
                                                      : mediaquery.height *
                                                          0.048),
                                              elevation: 0,
                                            ),
                                            onPressed: () async {
                                              Navigator.pop(context);

                                              Commonmethod.reset();

                                              Provider.of<ProductCountProvider>(
                                                      context,
                                                      listen: false)
                                                  .cleartext();

                                              final FlutterSecureStorage
                                                  _secureStorage =
                                                  FlutterSecureStorage();

                                              await _secureStorage.deleteAll();

                                              await _secureStorage.write(
                                                  key: 'isFirstVisit',
                                                  value: false.toString());

                                              Navigator.pushAndRemoveUntil(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        LoginPage(
                                                            onCompleted:
                                                                () {})),
                                                (Route<dynamic> route) => false,
                                              );
                                            },
                                            child: Text(
                                              "Log Out",
                                              style: GoogleFonts
                                                  .inter(
                                                fontSize: DeviceUtils.isTablet(
                                                        context)
                                                    ? mediaquery.width * 0.020
                                                    : mediaquery.width * 0.038,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                ),
                Positioned(
                  top: DeviceUtils.isTablet(context)
                      ? mediaquery.height * 0.63
                      : mediaquery.height * 0.645,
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
            ));
      },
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
