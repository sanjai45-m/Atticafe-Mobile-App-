import 'dart:convert';
import 'dart:io';
import 'package:animations/animations.dart';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/UI/LoginPage/login_page.dart';
import 'package:atticafe/UI/WelcomePage/quote_page.dart';
import 'package:atticafe/UI/WelcomePage/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../FireBase/firebase_deviceid_update.dart';
import '../../Provider/CategoryProvider/category_provider.dart';
import '../../Provider/QuoteProvider/quote_page_provider.dart';
import '../../UrlConfig/baseurl.dart';
import '../SettingsPage/applock_scrren.dart';
import 'quote_navigate_page.dart';

class Initialscreen extends StatefulWidget {
   const Initialscreen({super.key});

  @override
  _InitialscreenState createState() => _InitialscreenState();
}

class _InitialscreenState extends State<Initialscreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _showLogo = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration:  const Duration(milliseconds: 1200),
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (Platform.isIOS) {
        await _checkFirstLaunch();
      }
      Future.delayed( const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          _showLogo = true;
          _controller.forward();
        });
      });
      _navigateToNextPage();
    });
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFreshInstall = prefs.getBool('first_run') ?? true;

    const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
      iOptions: IOSOptions(accessibility: KeychainAccessibility.unlocked,
          synchronizable: false),
    );

    if (isFreshInstall) {
      await _secureStorage.deleteAll();
      await prefs.setBool('first_run', false);
    }
  }

  Future<void> _navigateToNextPage() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    final bool isFirstVisit = (await _secureStorage.read(key: 'isFirstVisit')) == true;
    final String? storeAddressesJson = await _secureStorage.read(key: "storeAddresses");

    await Future.delayed(const Duration(milliseconds: 1000));
    if (storeAddressesJson != null) {
      try{
        List<dynamic> jsonList = jsonDecode(storeAddressesJson);
        Commonmethod.initializeAddresses(jsonList);
        final int? storeids = int.tryParse(await _secureStorage.read(key: 'storeID') ?? "");

        if (storeids != null) {
          Commonmethod.storeidvalue = storeids;
        }
      }catch (e){
        throw Exception("Error decoding storeAddresses JSON: $e",);
      }
    }

    final provider = Provider.of<Quotepageprovider>(context,listen: false);
    await provider.fetchQuote(context);
    if (Commonmethod.storeAddresses.isNotEmpty) {
      await Provider.of<CategoryProvider>(context, listen: false)
          .fetchCategories(context, Commonmethod.storeidvalue);

      final categories = Provider.of<CategoryProvider>(context, listen: false).categories;

      if (categories.isNotEmpty) {
        Baseurl.categoryid = categories[0]['categoryId'];
      }
    }

    String? customerID = await _secureStorage.read(key: "customerID");
    if(customerID!=null){
      Commonmethod.CustomerId=customerID;

      Provider.of<Firebaseif>(context,listen: false).updateDeviceId();

      Navigator.pushReplacement(context,
        PageRouteBuilder(
          transitionDuration:  const Duration(milliseconds: 600),
          pageBuilder: (context, animation, secondaryAnimation) => AppLockScreen(
            child: isFirstVisit
                ? const WelcomePage()
                : Commonmethod.storeAddresses.isEmpty
                ? const QuotePage()
                : const QuotePageNavigate(),
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.scaled,
              child: child,
            );
          },
        ),
      );
    }else{
      Navigator.pushReplacement(context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (context, animation, secondaryAnimation) => isFirstVisit
              ? const WelcomePage()
              : Commonmethod.storeAddresses.isEmpty
              ? LoginPage(onCompleted: (){})
              : const QuotePageNavigate(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.scaled,
              child: child,
            );
          },
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body: Stack(
        children: [
          Image.asset(
            'Assets/back.png',
            fit: BoxFit.fill,
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            cacheWidth: (MediaQuery.of(context).size.width * MediaQuery.of(context).devicePixelRatio).round(),
            cacheHeight: (MediaQuery.of(context).size.height * MediaQuery.of(context).devicePixelRatio).round(),
          ),
          Center(
            child: FadeScaleTransition(
              animation: _controller,
              child: _showLogo
                  ? Image.asset(
                'Assets/logoo.png',
                fit: BoxFit.contain,
                width: MediaQuery.of(context).size.width * 0.52,
                cacheWidth: (MediaQuery.of(context).size.width * MediaQuery.of(context).devicePixelRatio).round(),
                cacheHeight: (MediaQuery.of(context).size.height * MediaQuery.of(context).devicePixelRatio).round(),
              )
                  :  const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

