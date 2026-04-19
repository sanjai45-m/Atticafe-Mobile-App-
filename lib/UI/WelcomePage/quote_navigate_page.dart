import 'package:atticafe/Reuse/consts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Provider/QuoteProvider/quote_page_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../../app_imports.dart';
import '../LandingPage/landing_page.dart';


class QuotePageNavigate extends StatefulWidget {
  const QuotePageNavigate({super.key});

  @override
  State<QuotePageNavigate> createState() => _QuotePageNavigateState();
}

class _QuotePageNavigateState extends State<QuotePageNavigate> {
  String? username;
  String? firstname;
  String greetingMessage = "";


  @override
  void initState() {
    super.initState();
    initialload();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ));
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
    super.dispose();
  }

  Future<void> initialload() async {
    await _setGreetingMessage();
    await _loadUsername();
  }

  Future<void> _loadUsername() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    String? storedUsername = await _secureStorage.read(key: "userName");
    String? storedFirstName = await _secureStorage.read(key: "firstname");
    setState(() {
      username = storedUsername ?? "";
      firstname = storedFirstName ?? "";
    });
  }

  Future<void> _setGreetingMessage() async {
    final now = DateTime.now();
    final hour = now.hour;

    if (hour >= 0 && hour < 12) {
      greetingMessage = "Good Morning";
    } else if (hour >= 12 && hour < 18) {
      greetingMessage = "Good Afternoon";
    } else {
      greetingMessage = "Good Evening";
    }
    setState(() {});
  }


  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final height = mediaquery.height;
    final width = mediaquery.width;
    final quoteProvider = Provider.of<Quotepageprovider>(context);

    return Scaffold(
      body:  quoteProvider.isLoading
          ? buildCustomCircularProgressIndicator()
          : quoteProvider.details == null
          ? Stack(
        children: [
          Image.asset(
            'Assets/nodata.png',
            fit: BoxFit.cover,
            width: width,
            height: height,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Center(
                child: CircleAvatar(
                  backgroundColor: const Color(0xFFFFCE30),
                  radius: DeviceUtils.isTablet(context) ? width * 0.05 : width * 0.065,
                  child: IconButton(
                    onPressed: () async {
                      final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
                      String? customerID = await _secureStorage.read(key: "customerID");
                      if (customerID != null) {
                        Commonmethod.CustomerId = customerID;
                      }
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (context) => const LandingPage()));
                    },
                    icon: Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.black,
                      size: DeviceUtils.isTablet(context) ? width * 0.05 : width * 0.07,
                    ),
                  ),
                ),
              ),
              SizedBox(height: height * 0.03),
            ],
          ),
        ],
      )
          : Stack(
        children: [
          CachedNetworkImage(
            imageUrl: Baseurl.imageurl + quoteProvider.details!.image,
            fit: BoxFit.cover,
            width:width,
            height:height,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: width * 0.1),
                child: Image.asset(
                  'Assets/logo1.png',
                  fit: BoxFit.fill,
                  width:width * 0.25,
                ),
              ),
              SizedBox(height:height * 0.0099),
              SizedBox(
                width: width * 0.9,
                child: Text(
                  firstname != null && firstname!.isNotEmpty
                      ? '$greetingMessage, ${(firstname!)}'
                      : greetingMessage,
                  textAlign: TextAlign.center,
                  style:AppTextStyles.title(
                    fontSize:DeviceUtils.isTablet(context) ? width * 0.05 : width * 0.061,
                    color: const Color(0xFFFFFFFF),
                  ),
                  overflow: TextOverflow.visible,
                ),
              ),
              SizedBox(height:height * 0.004),
              Text(
                'Welcome to Le Atti Cafe!',
                style: AppTextStyles.body(
                  fontSize:DeviceUtils.isTablet(context) ?width * 0.035: width * 0.045,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFFFFFF),
                ),
              ),
              SizedBox(height:height * 0.004),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.067),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    quoteProvider.details!.slogan,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(
                      fontSize: DeviceUtils.isTablet(context) ? width * 0.035 : width * 0.04,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
              Spacer(),
              CircleAvatar(
                  backgroundColor: const Color(0xFFFFCE30),
                  radius: DeviceUtils.isTablet(context) ? width *0.05 :width *0.065,
                  child:  IconButton(
                    onPressed: () async {
                      final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
                      String? customerID = await _secureStorage.read(key: "customerID");
                      if(customerID!=null){
                        Commonmethod.CustomerId= customerID;
                      }
                      Navigator.pushReplacement(context,MaterialPageRoute(builder: (context) => const LandingPage()));
                    },
                    icon:  Icon(Icons.arrow_forward_rounded, color: Colors.black,
                      size:DeviceUtils.isTablet(context) ?width*0.05:  width*0.07,),

                  )
              ),
              SizedBox(height: height*0.03,),
            ],
          )
        ],
      )
    );
  }

}