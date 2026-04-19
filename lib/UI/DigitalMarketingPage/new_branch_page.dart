import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../CommonMethods/common_methods.dart';
import '../../Model/DashboardModel/bestseller_recommended_productdetails_model.dart';
import '../../Model/DigitalMarketingModel/getall_digitalmarketing_model.dart';
import '../../Model/EventPageModel/book_upcoming_event_model.dart';
import '../../Model/EventPageModel/cancel_event_model.dart';
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
import '../../Model/SelectStoreModel/select_store_model.dart';
import '../../Provider/CategoryProvider/category_provider.dart';
import '../../Provider/DigitalMarketingProvider/get_digitalmarketing_byid.dart';
import '../../Provider/EventPageProvider/book_upcoming_events_provider.dart';
import '../../Provider/EventPageProvider/cancel_event_provider.dart';
import '../../Provider/EventPageProvider/upcoming_eventbyid_provider.dart';
import '../../Provider/EventPageProvider/upcoming_events_provider.dart';
import '../../Provider/EventPageProvider/update_event_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../LandingPage/landing_page.dart';

class NewBranchDetailsPage extends StatefulWidget {
  final int dmtypeId;

  const NewBranchDetailsPage(
      {super.key, required this.dmtypeId,});

  @override
  State<NewBranchDetailsPage> createState() => _NewBranchDetailsPageState();
}

class _NewBranchDetailsPageState extends State<NewBranchDetailsPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  int counter = 0;
  bool isBooked = false;
  double? _currentLat;
  double? _currentLng;
  bool _locationPermissionDenied = false;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      InitialLoad();
    });
    _fetchCurrentLocation();
  }

  Future<void> InitialLoad() async {
    final provider = Provider.of<GetDigitalmarketingByid>(context, listen: false);
    await provider.getDigitalmarketingById(widget.dmtypeId,);
  }

  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      bool openSettings = await _showLocationDialog(context);
      if (!openSettings) {
        return Future.error("User denied enabling location.");
      }
      return Future.error("Location services are disabled.");
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error("Location permissions are denied.");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _locationPermissionDenied = true;
      return Future.error("Location permissions are permanently denied. Enable manually in settings.");
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<bool> _showLocationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title:  Text("Enable Location", style: AppTextStyles.title(
          fontWeight: FontWeight.w600,
          fontSize: MediaQuery.of(context).size.width * 0.04,
        ),),
        content:  Text("Location services are disabled. Please enable them in settings.",style: AppTextStyles.body(
          fontWeight: FontWeight.w500,
          fontSize: MediaQuery.of(context).size.width * 0.033,)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel",style: AppTextStyles.body(
              fontWeight: FontWeight.w500,
              fontSize: MediaQuery.of(context).size.width * 0.033,)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context, true);
              await Geolocator.openLocationSettings();
            },
            child: Text("Open Settings",style: AppTextStyles.body(
              fontWeight: FontWeight.w500,
              fontSize: MediaQuery.of(context).size.width * 0.033,)),
          ),
        ],
      ),
    ) ?? false;
  }

  Future<void> _fetchCurrentLocation() async {
    if (_locationPermissionDenied) return;
    try {
      Position position = await _getCurrentLocation();
      setState(() {
        _currentLat = position.latitude;
        _currentLng = position.longitude;
      });

    } catch (e) {
      if (e.toString().contains("permissions are denied")) {
        _locationPermissionDenied = true;
      }
    }
  }

  void openGoogleMaps(double currentLat, double currentLng, double destLat, double destLng) async {
    final String googleMapsUrl =
        "https://www.google.com/maps/dir/?api=1&origin=$currentLat,$currentLng&destination=$destLat,$destLng&travelmode=driving";

    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl), mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not open Google Maps';
    }
  }
  bool _isStoreOpen(String startTime, String endTime) {
    final now = DateTime.now();
    final nowTime = TimeOfDay.fromDateTime(now);

    final start = TimeOfDay.fromDateTime(DateTime.parse(startTime).toLocal());
    final end = TimeOfDay.fromDateTime(DateTime.parse(endTime).toLocal());

    final nowMinutes = nowTime.hour * 60 + nowTime.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }
  Future<void> saveStoreAddresses(List<StoreAddres> storeAddresses) async {
    if (storeAddresses.isEmpty) {
      return;
    }

    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    List<Map<String, dynamic>> jsonList = storeAddresses.map((address) => address.toJson()).toList();
    Commonmethod.initializeAddresses(jsonList);
    String jsonString = jsonEncode(jsonList);

    await _secureStorage.write(key: 'storeAddresses', value: jsonString);
  }


    @override
    Widget build(BuildContext context) {
      final mediaquery = MediaQuery.of(context).size;
      final width = mediaquery.width;
      final height = mediaquery.height;

      return Consumer<GetDigitalmarketingByid>(
          builder: (context, provider, child) {

            final digitalmarketing = provider.getdigitalmarketingbyid.isNotEmpty
                ? provider.getdigitalmarketingbyid.first
                : null;
            final stores = digitalmarketing?.stores ?? [];
            final isOpen = stores.isNotEmpty
                ? _isStoreOpen(stores.first.starttime, stores.first.endtime)
                : false;
            return Scaffold(
                backgroundColor: Colors.white,
                appBar: AppBar(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  title: Transform.translate(
                    offset: const Offset(-12, 0),
                    child: Text(
                      stores.isNotEmpty
                          ? '${stores.first.address.area} Branch'
                          : 'New Branch',
                      style: AppTextStyles.title(
                        fontSize: DeviceUtils.isTablet(context)
                            ? width * 0.035
                            : width * 0.048,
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
                body: provider.isLoading
                    ? buildCustomCircularProgressIndicator()
                    : (digitalmarketing == null
                    ? const Center(
                    child: Text('No Digital marketing data available.'))
                    : Stack(
                  children: [
                    LayoutBuilder(builder: (context, constraints) {
                      return SingleChildScrollView(
                          child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ), child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    SizedBox(
                                      height: height * 0.28,
                                      child: PageView.builder(
                                        controller: _pageController,
                                        onPageChanged: (index) {
                                          setState(() {
                                            _currentIndex = index;
                                          });
                                        },
                                        itemCount: 1,
                                        itemBuilder: (context, index) {
                                          return Image.network(
                                            Baseurl.imageurl +
                                                digitalmarketing.innerImage,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, _) {
                                              return const Center(
                                                child: Text(
                                                    'Image not available',
                                                    style: TextStyle(
                                                        color: Colors.black)),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                    if (digitalmarketing
                                        .innerImage[_currentIndex].length > 1)
                                      Positioned(
                                        bottom: height * 0.01,
                                        left: width * 0.45,
                                        child: AnimatedSmoothIndicator(
                                          activeIndex: _currentIndex,
                                          count: digitalmarketing
                                              .innerImage[_currentIndex].length,
                                          effect: WormEffect(
                                            dotHeight: height * 0.01,
                                            dotWidth: width * 0.02,
                                            activeDotColor: Colors.orange,
                                            dotColor: Colors.grey,
                                          ),
                                          onDotClicked: (index) {
                                            _pageController.animateToPage(
                                              index,
                                              duration: const Duration(
                                                  milliseconds: 300),
                                              curve: Curves.easeInOut,
                                            );
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: width * 0.05,
                                      vertical: height * 0.02),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment
                                        .start,
                                    children: [
                                      Text(
                                        digitalmarketing.title,
                                        style: AppTextStyles.title(
                                          fontSize: width * 0.04,
                                          fontWeight: FontWeight.bold,

                                        ),
                                      ),
                                      SizedBox(height: height * 0.005),
                                      Text(
                                        digitalmarketing.highlightPoints,
                                        style: AppTextStyles.body(
                                          fontSize: width * 0.035,
                                          color: Color(0xff00AA5B),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(height: height * 0.02),
                                      Text(
                                        digitalmarketing.description,
                                        style: AppTextStyles.body(
                                            fontSize: width * 0.035,
                                            color: Color(0xff475467),
                                            fontWeight: FontWeight.w400
                                        ),
                                      ),
                                      SizedBox(height: height * 0.02),
                                      if (digitalmarketing.products.isNotEmpty) ...[
                                        Text(
                                          "Special Offer",
                                          style: AppTextStyles.body(
                                            fontSize: width * 0.038,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(
                                          height: DeviceUtils.isTablet(context) ? height * 0.25 : height * 0.23,
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                              children: List.generate(digitalmarketing.products.length, (i) {
                                                final product = digitalmarketing.products[i];
                                                final discount = digitalmarketing.discounts.isNotEmpty
                                                    ? digitalmarketing.discounts.first
                                                    : null;

                                                String discountLabel = '';
                                                if (discount != null) {
                                                  if (discount.isPercentage) {
                                                    discountLabel = "${discount.percentage} OFF";
                                                  } else {
                                                    discountLabel = "₹${discount.amount % 1 == 0 ? discount.amount.toInt() : discount.amount} OFF";
                                                  }
                                                }

                                                return buildnewproductCard(
                                                  product.productName,
                                                  product.productPrice,
                                                  product.productImage,
                                                  product.productDescription,
                                                  mediaquery.width,
                                                  mediaquery.height,
                                                  discount != null,
                                                  discountLabel,
                                                );
                                              }),
                                            ),
                                          ),
                                        ),
                                      ]

                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Padding(
                                  padding: EdgeInsets.only(
                                      bottom: height * 0.02,
                                      left: width * 0.05,
                                      right: width * 0.05),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () async {
                                            try {
                                              Position position = await _getCurrentLocation();
                                              double currentLat = position
                                                  .latitude;
                                              double currentLng = position
                                                  .longitude;

                                              double destLat = double.parse(
                                                  digitalmarketing.stores.first
                                                      .address.latitude);
                                              double destLng = double.parse(
                                                  digitalmarketing.stores.first
                                                      .address.longitude);

                                              openGoogleMaps(
                                                  currentLat, currentLng,
                                                  destLat, destLng);
                                            } catch (e) {
                                              throw Exception(
                                                  "Error getting location: $e");
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Color(0xffF1F1F1),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius
                                                  .circular(35),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                                vertical: height * 0.012),
                                            elevation: 0,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Transform.scale(
                                                scale: 1.5,
                                                child: Image.asset(
                                                  'Assets/gmap.png',
                                                  height: height * 0.017,
                                                  width: width * 0.04,
                                                ),
                                              ),
                                              SizedBox(width: width * 0.02),
                                              Text(
                                                'Get Direction',
                                                style: AppTextStyles.body(
                                                  fontSize: DeviceUtils
                                                      .isTablet(context)
                                                      ? width * 0.02
                                                      : width * 0.038,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              )
                                            ],
                                          ),

                                        ),
                                      ),
                                      SizedBox(width: width * 0.04),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: isOpen
                                              ? () async {
                                            final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
                                            final storeDetail = digitalmarketing.stores.first;
                                            await _secureStorage.write(key: 'storeID', value: digitalmarketing.stores.first.storeId.toString());
                                            Commonmethod.storeidvalue = digitalmarketing.stores.first.storeId;
                                            await _secureStorage.write(key: 'storeName', value: storeDetail.storeName);
                                            await _secureStorage.write(key: 'contactNumber', value: storeDetail.toString());
                                            StoreAddres convertedAddress = StoreAddres(
                                              storeAddressId: storeDetail.address.storeAddressId,
                                              building: storeDetail.address.building,
                                              street: storeDetail.address.street,
                                              area: storeDetail.address.area,
                                              place: storeDetail.address.place,
                                              landmark: storeDetail.address.landmark,
                                              state: storeDetail.address.state,
                                              country: storeDetail.address.country,
                                              pincode: storeDetail.address.pincode,
                                              latitude: storeDetail.address.latitude,
                                              longitude: storeDetail.address.longitude,
                                            );


                                            await saveStoreAddresses([convertedAddress]);
                                            await Provider.of<CategoryProvider>(context, listen: false).fetchCategories(context,Commonmethod.storeidvalue);
                                            Baseurl.categoryid = Provider.of<CategoryProvider>(context, listen: false).categories[0]['categoryId'];
                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(builder: (
                                                  context) => const LandingPage()), (
                                                Route<dynamic> route) => false,
                                            );
                                          } : null,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                                0xFFFFCE30),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius
                                                  .circular(35),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                                vertical: height * 0.012),
                                            elevation: 0,
                                          ),
                                          child: Text(
                                            'Order Now',
                                            style: AppTextStyles.body(
                                              fontSize: DeviceUtils.isTablet(
                                                  context)
                                                  ? width * 0.03
                                                  : width * 0.035,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              ],
                            ),
                          )
                          ));
                    }),
                  ],
                )
                ));
          }
      );
    }
    Widget buildnewproductCard(String name,
        double price,
        String imagePath,
        String productDescription,
        double width, double height,
        bool hasDiscount,
        String discountLabel,) {
      return SizedBox(
        width: DeviceUtils.isTablet(context) ? width * 0.32 : width * 0.46,
        child: Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 6,
          shadowColor: Colors.white.withOpacity(0.3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                      bottom: Radius.zero,
                    ),
                    child: Image.network(
                      Baseurl.Apiurl + imagePath,
                      width: double.infinity,
                      height: height * 0.130,
                      fit: BoxFit.cover,
                      cacheHeight: (height * 0.130 * MediaQuery
                          .of(context)
                          .devicePixelRatio).round(),

                    ),
                  ),
                  if (hasDiscount && discountLabel.isNotEmpty)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(8),
                            bottomLeft: Radius.circular(8),
                          ),
                        ),
                        child: Text(
                          discountLabel,
                          style: AppTextStyles.body(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: DeviceUtils.isTablet(context) ? width *
                                0.02 : width * 0.028,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        left: width * 0.01, top: height * 0.01),
                    child: SizedBox(
                      width: width * 0.4,
                      child: Text(
                        name,
                        style: AppTextStyles.body(fontSize: DeviceUtils
                            .isTablet(context) ? width * 0.020 : width * 0.03,
                            color: Colors.black,
                            fontWeight: FontWeight.w500),

                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SizedBox(height: height * 0.0001,),
                  Padding(
                    padding: EdgeInsets.only(left: width * 0.01),
                    child: SizedBox(
                      width: width * 0.4,
                      child: Text(
                        productDescription,
                        style: AppTextStyles.body(fontSize: DeviceUtils
                            .isTablet(context) ? width * 0.015 : width * 0.021,
                            color: Colors.grey,
                            fontWeight: FontWeight.w400),
                        maxLines: 4,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Padding(padding: EdgeInsets.only(
                      left: width * 0.02, top: height * 0.01),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '₹$price',
                          style: AppTextStyles.body(
                            color: hasDiscount
                                ? const Color(0xFF00AA5B)
                                : Colors.black,
                            fontSize: DeviceUtils.isTablet(context) ? width *
                                0.020 : width * 0.038, fontWeight: FontWeight
                              .bold,

                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: height * 0.005,),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }