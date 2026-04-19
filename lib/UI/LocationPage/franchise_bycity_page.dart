import 'dart:convert';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/UI/LandingPage/landing_page.dart';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../../Model/SelectStoreModel/select_store_model.dart';
import '../../Provider/CategoryProvider/category_provider.dart';
import '../../Provider/StoreLocationProvider/store_details_bycity_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import 'dashed_divider.dart';

class SelectStoreScreen extends StatefulWidget {
  final int locationid;

  const SelectStoreScreen(this.locationid, {super.key});

  @override
  State<SelectStoreScreen> createState() => _SelectStoreScreenState();
}

class _SelectStoreScreenState extends State<SelectStoreScreen> with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = "";
  int _currentIndex = 0;
  String Categoryname = "";
  final Map<int, VideoPlayerController> _videoControllers = {};
  List<Store> filteredStores = [];
  bool _locationPermissionDenied = false;
  double? _currentLat;
  double? _currentLng;
  final Map<int, double> _storeDistances = {};
  final Map<int, double> _storeTimes = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<StoreProviderBycity>(context, listen: false);
      provider.fetchStoresByCity(widget.locationid).then((_) {
        setState(() {
          filteredStores = provider.stores;
          _isLoading = false;
        });
      });
      _searchController.addListener(_onSearchChanged);
    });
    WidgetsBinding.instance.addObserver(this);
    _fetchCurrentLocation();
  }

  @override
  void dispose() {
    _videoControllers.forEach((key, controller) {
      controller.dispose();
    });

    _searchController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _fetchCurrentLocation();
    }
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

      _calculateStoreDistances();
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

  String _getTodayWeekday() {
    final today = DateTime.now();
    return DateFormat('EEEE').format(today).toUpperCase();
  }

  String _formatTime(String isoDate) {
    final date = DateTime.parse(isoDate);
    return DateFormat('h:mm a').format(date);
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

  String _formattime(double minutes) {
    if (minutes >= 60) {
      int hours = (minutes ~/ 60);
      int remainingMinutes = (minutes % 60).toInt();
      return remainingMinutes > 0 ? "$hours hr $remainingMinutes min" : "$hours hr";
    } else {
      return "${minutes.toInt()} min";
    }
  }

  void _calculateStoreDistances() {
    if (_currentLat == null || _currentLng == null) return;

    setState(() {
      _storeDistances.clear();
      _storeTimes.clear();
      for (var store in filteredStores) {
        double endLat = double.parse(store.storeAddresses.first.latitude);
        double endLng = double.parse(store.storeAddresses.first.longitude);

        double distance = calculateDistance(_currentLat!, _currentLng!, endLat, endLng);
        _storeDistances[store.storeId] = distance;

        double speed;
        if (distance < 2) {
          speed = 20;
        } else if (distance < 10) {
          speed = 30;
        }else if (distance < 20) {
          speed = 40;
        } else if (distance < 35) {
          speed = 50;
        }else if (distance < 50){
          speed = 60;
        }else {
          speed = 80;
        }

        double estimatedTime = (distance / speed) * 60;
        _storeTimes[store.storeId] = estimatedTime;
      }
    });
  }

  double calculateDistance(double startLat, double startLng, double endLat, double endLng) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng) / 1000;
  }

  void _onSearchChanged() {
    setState(() {
      searchQuery = _searchController.text.toLowerCase();
      filteredStores = Provider.of<StoreProviderBycity>(context, listen: false).stores
          .where((store) =>
              store.storeName.toLowerCase().contains(searchQuery) ||
              store.storeAddresses.any((address) =>
                  formatAddress(address).toLowerCase().contains(searchQuery)) ||
              store.storeAmenities.any((amenity) =>
                  amenity.storeAmenities.toLowerCase().contains(searchQuery)))
          .toList();
    });
  }

  Future<void> saveStoreAddresses(List<StoreAddres> storeAddresses) async {
    if (storeAddresses.isEmpty) {
      return;
    }

    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    List<Map<String, dynamic>> jsonList = storeAddresses.map((address) => address.toJson()).toList();
    Commonmethod.initializeAddresses(jsonList);
    String jsonString = jsonEncode(jsonList);

    await _secureStorage.write(key: 'storeAddresses', value:jsonString);
  }

  String formatAddress(StoreAddres address) {
    return [
      address.building,
      address.street,
      address.area,
      address.place,
      address.state,
      address.country,
      address.pincode
    ].where((field) => field.isNotEmpty).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Transform.translate(
            offset: const Offset(-12, 0),
            child: Text(
              'Select Store',
              style: AppTextStyles.title(
                fontSize:DeviceUtils.isTablet(context) ?width * 0.035: width * 0.048,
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
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade300,
                blurRadius: 4,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: Padding(
            padding:  EdgeInsets.all(DeviceUtils.isTablet(context) ? 20 :  16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:  EdgeInsets.symmetric(horizontal: DeviceUtils.isTablet(context) ?  8 : 0),
                  child: SizedBox(
                    height: mediaquery.height* 0.053,
                    width:DeviceUtils.isTablet(context) ? MediaQuery.of(context).size.width * 0.95: MediaQuery.of(context).size.width * 0.95,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search area',
                        hintStyle: GoogleFonts.inter(color: const Color(0xff817C7C),
                            textStyle: TextStyle(fontSize:DeviceUtils.isTablet(context) ? mediaquery.width* 0.020: mediaquery.width* 0.0345,fontWeight: FontWeight.w500 )),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor:  const Color(0xffF6F6F6),
                        contentPadding: EdgeInsets.symmetric(vertical: mediaquery.height* 0.01, horizontal: mediaquery.width*0.03),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height * 0.01),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.02),
                  child: Text('STORES',
                    style: AppTextStyles.body(
                        fontWeight: FontWeight.w500,
                        fontSize:DeviceUtils.isTablet(context) ? width * 0.02  :width * 0.035,
                        color: const Color(0xFFA9A9A9),
                    letterSpacing: 1.3),
                  ),
                ),
                SizedBox(height: width * 0.01),
                Expanded(
                  child: _isLoading
                      ? ListView.builder(
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 4.0),
                        child: Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 7,
                            shadowColor: Colors.white.withOpacity(0.5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Container(
                                        height: mediaquery.height * 0.13,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: mediaquery.height * 0.01,
                                      left: mediaquery.width * 0.45,
                                      child: Container(
                                        height: mediaquery.height * 0.01,
                                        width: mediaquery.width * 0.2,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            height: mediaquery.height * 0.03,
                                            width: mediaquery.width * 0.25, // Same as the original
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                          ),
                                          SizedBox(width: mediaquery.width * 0.05),

                                          // Second Placeholder
                                          Container(
                                            height: mediaquery.height * 0.03,
                                            width: mediaquery.width * 0.25,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      Container(
                                        height: mediaquery.height * 0.02,
                                        width: mediaquery.width * 0.7,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Container(
                                        height: mediaquery.height * 0.025,
                                        width: mediaquery.width * 0.5,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  )
                      :filteredStores.isEmpty
                      ? Center(
                    child: Text('No stores Available',
                      style: AppTextStyles.body(
                        fontSize: width * 0.045,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500
                      ),
                    ),
                  )
                      : ListView.builder(
                    itemCount: filteredStores.length,
                    itemBuilder: (context, index) {
                      final store = filteredStores[index];
                      return InkWell(
                        onTap: () async {
                          _showStoreDetails(context, store);
                        },
                        child: Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 7,
                          shadowColor: Colors.white.withOpacity(0.5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: SizedBox(
                                      height:DeviceUtils.isTablet(context) ? height * 0.20: height * 0.15,
                                      child: PageView.builder(
                                        controller: _pageController,
                                        onPageChanged: (pageIndex) {
                                          setState(() {
                                            _currentIndex = pageIndex;
                                          });
                                        },
                                        itemCount: store.storeIvs.length,
                                        itemBuilder: (context, imgIndex) {
                                          return ClipRRect(
                                              borderRadius: BorderRadius.circular(5),
                                              child: CachedNetworkImage(
                                                imageUrl: Baseurl.Apiurl + store.storeIvs[imgIndex].image,
                                                width: double.infinity,
                                                fit: BoxFit.fill,
                                                placeholder: (context, url) => Shimmer.fromColors(
                                                  baseColor: Colors.grey[300]!,
                                                  highlightColor: Colors.grey[100]!,
                                                  child: Container(
                                                    width: double.infinity,
                                                    height: height * 0.15,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                errorWidget: (context, url, error) => const Center(
                                                  child: Icon(Icons.error, size: 45, ),
                                                ),
                                              ),);
                                        },
                                      ),
                                    ),
                                  ),
                                  if (store.storeIvs.length > 1)
                                    Positioned(
                                      bottom: height * 0.01,
                                      left: width * 0.45,
                                      child: AnimatedSmoothIndicator(
                                        activeIndex: _currentIndex,
                                        count: store.storeIvs.length,
                                        effect: WormEffect(
                                          dotHeight: height * 0.01,
                                          dotWidth: width * 0.02,
                                          activeDotColor: Colors.orange,
                                          dotColor: Colors.grey,
                                        ),
                                        onDotClicked: (index) {
                                          _pageController.animateToPage(
                                            index,
                                            duration: const Duration(milliseconds: 300),
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: width * 0.022,bottom: height *0.002),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Transform.translate(offset: const Offset(0, -2),
                                    child:Row(
                                 children: [
                                   Container(
                                     padding: EdgeInsets.symmetric(vertical: height * 0.005, horizontal: width * 0.01),
                                     decoration: BoxDecoration(
                                       borderRadius:BorderRadius.circular(6),
                                       gradient: const LinearGradient(
                                         colors: [
                                           Color(0xffFFE6E6),
                                           Color(0xffFFFFFF)
                                         ],
                                         begin: Alignment.topLeft ,
                                         end: Alignment.bottomRight,
                                       ),
                                     ),
                                     child: Row(
                                       children: [
                                         Icon(Icons.access_time, size:DeviceUtils.isTablet(context) ? width * 0.020: width * 0.037,
                                             color: const Color(0xffF36D27)),
                                         SizedBox(width: width * 0.01),
                                         Text(
                                           _storeDistances.containsKey(store.storeId)
                                               ? _formattime(_storeTimes[store.storeId]!)
                                               : "Fetching...",
                                           style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ? width * 0.020: width * 0.026,fontWeight: FontWeight.w500,),
                                         ),

                                         SizedBox(width: width * 0.05),
                                         Icon(Icons.directions_car_filled,
                                             size:DeviceUtils.isTablet(context) ? width * 0.020: width * 0.037,
                                             color: const Color(0xffF36D27)),
                                         SizedBox(width: width * 0.01),
                                         Text(
                                           _storeDistances.containsKey(store.storeId)
                                               ? "${_storeDistances[store.storeId]!.toStringAsFixed(2)} km"
                                               : "Fetching...",
                                           style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ? width * 0.020: width * 0.026,fontWeight: FontWeight.w500,),
                                         ),
                                       ],
                                     ),
                                   ),
                                 ],
                               ),),
                                    SizedBox(height: height * 0.003),
                                    Text(
                                      formatAddress(store.storeAddresses.first).trim(),
                                      style: AppTextStyles.body(
                                        fontWeight: FontWeight.w400,
                                        fontSize:DeviceUtils.isTablet(context) ? width * 0.020: width * 0.03,
                                      ),
                                    ),
                                    SizedBox(height: height * 0.007),
                                    if (store.storeAmenities.isNotEmpty) ...[
                                      const DashedDivider(),
                                      SizedBox(height: height * 0.006),
                                      Row(
                                        children: [
                                          ...store.storeAmenities.take(2).map<Widget>((amenity) {
                                            return Flexible( // Ensure it doesn't overflow
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.check_circle, size: width * 0.032, color: Colors.green),
                                                  SizedBox(width: width * 0.01),
                                                  Flexible(
                                                    child: Text(
                                                      amenity.storeAmenities,
                                                      style: AppTextStyles.body(
                                                        fontSize: width * 0.03,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      softWrap: false,
                                                    ),
                                                  ),
                                                  SizedBox(width: width * 0.05),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                          if (store.storeAmenities.length > 2)
                                            Padding(
                                              padding:  EdgeInsets.only(right: width *0.02),
                                              child: Text(
                                                "+${store.storeAmenities.length - 2} more",
                                                style: AppTextStyles.body(
                                                  fontSize: width * 0.03,
                                                  fontWeight: FontWeight.w400,
                                                  color: const Color(0xffF36D27)
                                                ),
                                              ),
                                            ),

                                        ],
                                      ),
                                      SizedBox(height: height * 0.006),
                                    ]

                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      )
    );
  }

  void _showStoreDetails(BuildContext context, Store store) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    bool isDropdownOpen = false;
    PageController pageController = PageController();
    int currentIndex = 0;
    final isOpen = _isStoreOpen(store.storeTimings.first.startTime, store.storeTimings.first.endTime);
    final storeTimings = [
      {
        "day": "SUNDAY",
        "startTime": store.storeTimings.first.startTime,
        "endTime": store.storeTimings.first.endTime
      },
      {
        "day": "MONDAY",
        "startTime": store.storeTimings.first.startTime,
        "endTime": store.storeTimings.first.endTime
      },
      {
        "day": "TUESDAY",
        "startTime": store.storeTimings.first.startTime,
        "endTime": store.storeTimings.first.endTime
      },
      {
        "day": "WEDNESDAY",
        "startTime": store.storeTimings.first.startTime,
        "endTime": store.storeTimings.first.endTime
      },
      {
        "day": "THURSDAY",
        "startTime": store.storeTimings.first.startTime,
        "endTime": store.storeTimings.first.endTime
      },
      {
        "day": "FRIDAY",
        "startTime": store.storeTimings.first.startTime,
        "endTime": store.storeTimings.first.endTime
      },
      {
        "day": "SATURDAY",
        "startTime": store.storeTimings.first.startTime,
        "endTime": store.storeTimings.first.endTime
      },
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      isDismissible: true,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: mediaQuery.width,
      ) : null,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (BuildContext context, StateSetter setState) {

          double getContainerHeight() {
            if (DeviceUtils.isTablet(context)) {
              return isDropdownOpen
                  ? mediaQuery.height * 0.80
                  : mediaQuery.height * 0.65;
            } else {
              return isDropdownOpen
                  ? mediaQuery.height * 0.85
                  : mediaQuery.height * 0.48;
            }
          }
          double getCloseButtonTopPosition() {
            if (DeviceUtils.isTablet(context)) {
              return isDropdownOpen
                  ? mediaQuery.height * 0.35
                  : mediaQuery.height * 0.28;
            } else {
              return isDropdownOpen
                  ? mediaQuery.height * 0.07
                  : mediaQuery.height * 0.44;
            }
          }
          return GestureDetector(
            onTap: () {Navigator.of(context).pop();},
            child: Container(
              color: Colors.transparent,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(bottom: 0,
                      child: GestureDetector(onTap: () {},
                        child: Container(
                          width: mediaQuery.width,
                          height: getContainerHeight(),
                          // height:DeviceUtils.isTablet(context)? mediaQuery.height * 0.65: mediaQuery.height * 0.55,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF6F6F6),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Card(
                                    color: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),),
                                    elevation: 7,
                                    shadowColor: Colors.white.withOpacity(0.5),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Stack(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: SizedBox(
                                                height:DeviceUtils.isTablet(context) ? height * 0.20: height * 0.15,
                                                child: PageView.builder(
                                                  controller: pageController,
                                                  onPageChanged: (pageIndex) {setState(() {currentIndex = pageIndex;});},
                                                  itemCount: store.storeIvs.length,
                                                  itemBuilder: (context, imgIndex) {
                                                    return ClipRRect(
                                                      borderRadius: BorderRadius.circular(5),
                                                      child:CachedNetworkImage(
                                                        imageUrl: Baseurl.Apiurl + store.storeIvs[imgIndex].image,
                                                        width: double.infinity,
                                                        fit: BoxFit.cover,
                                                        placeholder: (context, url) => Shimmer.fromColors(
                                                          baseColor: Colors.grey[300]!,
                                                          highlightColor: Colors.grey[100]!,
                                                          child: Container(
                                                            width: double.infinity,
                                                            height: height * 0.15,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                        errorWidget: (context, url, error) => const Center(
                                                          child: Icon(Icons.error, size: 45,),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                            if (store.storeIvs.length > 1)
                                              Positioned(
                                                bottom: mediaQuery.height * 0.01,
                                                left: mediaQuery.width * 0.45,
                                                child: AnimatedSmoothIndicator(
                                                  activeIndex: currentIndex,
                                                  count: store.storeIvs.length,
                                                  effect: WormEffect(
                                                    dotHeight: mediaQuery.height * 0.01,
                                                    dotWidth: mediaQuery.width * 0.02,
                                                    activeDotColor: Colors.orange,
                                                    dotColor: Colors.grey,
                                                  ),
                                                  onDotClicked: (index) {
                                                    pageController.animateToPage(
                                                      index,
                                                      duration: const Duration(milliseconds: 300),
                                                      curve: Curves.easeInOut,
                                                    );
                                                  },
                                                ),
                                              ),
                                          ],
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(left: width * 0.022,bottom: height *0.002),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Transform.translate(offset: const Offset(0, -2),
                                                child:   Row(
                                                  children: [
                                                    Container(
                                                      padding: EdgeInsets.symmetric(vertical: height * 0.005, horizontal: width * 0.01),
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(6),
                                                        gradient: const LinearGradient(
                                                          colors: [
                                                            Color(0xffFFE6E6),
                                                            Color(0xffFFFFFF),
                                                          ],
                                                          begin: Alignment.topLeft,
                                                          end: Alignment.bottomRight,
                                                        ),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Icon(Icons.access_time, size:DeviceUtils.isTablet(context) ?width * 0.020: width * 0.037,
                                                              color: const Color(0xffF36D27)),
                                                          SizedBox(width: width * 0.01),
                                                          Text(
                                                            _storeDistances.containsKey(store.storeId)
                                                                ? _formattime(_storeTimes[store.storeId]!)
                                                                : "Fetching...",
                                                            style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ?width * 0.020: width * 0.026,fontWeight: FontWeight.w500,),
                                                          ),

                                                          SizedBox(width: width * 0.05),
                                                          Icon(Icons.directions_car_filled,
                                                              size:DeviceUtils.isTablet(context) ?width * 0.020: width * 0.037,
                                                              color: const Color(0xffF36D27)),
                                                          SizedBox(width: width * 0.01),
                                                          Text(
                                                            _storeDistances.containsKey(store.storeId)
                                                                ? "${_storeDistances[store.storeId]!.toStringAsFixed(2)} km"
                                                                : "Fetching...",
                                                            style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ?width * 0.020: width * 0.026,fontWeight: FontWeight.w500, ),
                                                          ),

                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),),
                                              SizedBox(height: mediaQuery.height * 0.003),
                                              Text(
                                                formatAddress(store.storeAddresses.first).trim(),
                                                style: AppTextStyles.body(fontWeight: FontWeight.w400, fontSize:DeviceUtils.isTablet(context) ?width * 0.020:  width * 0.03,),),
                                              SizedBox(height: height * 0.007,),
                                              const DashedDivider(),
                                              SizedBox(height: height * 0.001,),
                                              Wrap(
                                                spacing: width * 0.04,
                                                runSpacing: height * 0.004,
                                                children: store.storeAmenities.map<Widget>((amenity) {
                                                  return Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.check_circle, size: width * 0.032, color: Colors.green),
                                                      SizedBox(width: width * 0.01),
                                                      ConstrainedBox(
                                                        constraints: BoxConstraints(maxWidth: width * 0.8),
                                                        child: Text(
                                                          amenity.storeAmenities,
                                                          style: AppTextStyles.body(
                                                            fontSize: width * 0.028,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                }).toList(),
                                              ),
                                              SizedBox(height: height * 0.001,),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                Transform.translate(offset: const Offset(0, -9),
                                  child: Padding(
                                    padding: const EdgeInsets.all(7.0),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.translucent,
                                      onTap: () {
                                        setState(() {
                                          isDropdownOpen = !isDropdownOpen;
                                        });
                                      },child: Card(
                                      color: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 7,
                                      shadowColor: Colors.white.withOpacity(0.5),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Transform.translate(offset: Offset(0, 4),
                                                child:  Container(
                                                  decoration:  BoxDecoration(
                                                    color: Color(0xFFF36D27),
                                                    borderRadius: BorderRadius.only(
                                                      topRight: Radius.circular(10),
                                                      bottomRight: Radius.circular(10),
                                                    ),
                                                  ),
                                                  margin: EdgeInsets.only(top: mediaQuery.height * 0.008),
                                                  height: mediaQuery.height * 0.028,
                                                  width: mediaQuery.width * 0.010,
                                                ),),
                                              SizedBox(height: mediaQuery.height * 0.03,  width: mediaQuery.width * 0.02,),
                                              Expanded(
                                                child: Transform.translate(
                                                  offset: const Offset(0, 8),
                                                  child: Text( "Timings",
                                                    style: AppTextStyles.body(
                                                      fontWeight: FontWeight.w500,
                                                      fontSize:DeviceUtils.isTablet(context) ?  width * 0.02: width * 0.04,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(top: height * 0.02, right: width * 0.03),
                                                child: Container(
                                                  padding: EdgeInsets.all(2),
                                                  child: Transform.rotate(
                                                    angle: isDropdownOpen ? -90 * 3.1415927 / 180 : 90 * 3.1415927 / 180,
                                                    child: Image.asset(
                                                      'Assets/arrow.png',
                                                      fit: BoxFit.contain,
                                                      width: mediaQuery.width * 0.04,
                                                      height: mediaQuery.height * 0.017,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          isDropdownOpen
                                              ? Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Transform.translate(
                                                offset: const Offset(0, 5),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(12.0),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(9.0),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFE6F0EB),
                                                      borderRadius: BorderRadius.circular(8.0),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            RichText(
                                                              text: TextSpan(
                                                                text: "${_getTodayWeekday().toUpperCase()} - ",
                                                                style: AppTextStyles.body(
                                                                  fontSize: DeviceUtils.isTablet(context)
                                                                      ? mediaQuery.width * 0.020
                                                                      : mediaQuery.width * 0.032,
                                                                  fontWeight: FontWeight.w500,
                                                                ),
                                                                children: [
                                                                  TextSpan(
                                                                    text: _isStoreOpen(
                                                                        store.storeTimings.first.startTime,
                                                                        store.storeTimings.first.endTime)
                                                                        ? "OPEN"
                                                                        : "CLOSED",
                                                                    style: AppTextStyles.body(
                                                                      fontSize: DeviceUtils.isTablet(context)
                                                                          ? mediaQuery.width * 0.020
                                                                          : mediaQuery.width * 0.032,
                                                                      fontWeight: FontWeight.w500,
                                                                      color: _isStoreOpen(
                                                                          store.storeTimings.first.startTime,
                                                                          store.storeTimings.first.endTime)
                                                                          ? const Color(0xFF00AA5B)
                                                                          : Colors.red,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            SizedBox(height: height * 0.01),
                                                            Row(
                                                              children: [
                                                                SizedBox(width: width * 0.01),
                                                                RichText(
                                                                  text: TextSpan(
                                                                    text: _formatTime(
                                                                        store.storeTimings.first.startTime),
                                                                    style: AppTextStyles.body(
                                                                        fontSize: DeviceUtils.isTablet(context)
                                                                            ? mediaQuery.width * 0.02
                                                                            : mediaQuery.width * 0.032,),
                                                                    children: [
                                                                      TextSpan(
                                                                        text: " to ",
                                                                        style: AppTextStyles.body(
                                                                          fontSize: DeviceUtils.isTablet(context)
                                                                              ? mediaQuery.width * 0.02
                                                                              : mediaQuery.width * 0.032,
                                                                        ),
                                                                      ),
                                                                      TextSpan(
                                                                        text: _formatTime(
                                                                            store.storeTimings.first.endTime),
                                                                        style: AppTextStyles.body(
                                                                          fontSize: DeviceUtils.isTablet(context)
                                                                              ? mediaQuery.width * 0.02
                                                                              : mediaQuery.width * 0.032,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Transform.translate(
                                                offset: DeviceUtils.isTablet(context)
                                                    ? const Offset(-320, -20)
                                                    : const Offset(7, -5),

                                                child: Text(
                                                  "Working Hours",
                                                  style: AppTextStyles.body(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: DeviceUtils.isTablet(context)
                                                        ? width * 0.02
                                                        : width * 0.034,
                                                  ),
                                                ),
                                              ),
                                              Transform.translate(
                                                offset: const Offset(0, -13),
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: width * 0.03, vertical: height * 0.01),
                                                  child: Column(
                                                    children: storeTimings.map((timing) {
                                                      final isOpen = _isStoreOpen(
                                                          timing['startTime']!, timing['endTime']!);
                                                      final formattedStartTime =
                                                      _formatTime(timing['startTime']!);
                                                      final formattedEndTime =
                                                      _formatTime(timing['endTime']!);

                                                      return Padding(
                                                        padding:
                                                        EdgeInsets.symmetric(vertical: height * 0.007),
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          children: [
                                                            RichText(
                                                              text: TextSpan(
                                                                text: timing['day'] == _getTodayWeekday()
                                                                    ? "${timing['day']} - "
                                                                    : "${timing['day']} ",
                                                                style: AppTextStyles.body(
                                                                  fontSize: DeviceUtils.isTablet(context)
                                                                      ? width * 0.02
                                                                      : width * 0.03,
                                                                  fontWeight: timing['day'] == _getTodayWeekday()
                                                                      ? FontWeight.bold
                                                                      : FontWeight.normal,
                                                                ),
                                                                children: [
                                                                  if (timing['day'] == _getTodayWeekday())
                                                                    TextSpan(
                                                                      text: isOpen ? "OPEN" : "CLOSED",
                                                                      style: AppTextStyles.body(
                                                                        color: isOpen
                                                                            ? const Color(0xFF00AA5B)
                                                                            : Colors.red,
                                                                      ),
                                                                    ),
                                                                ],
                                                              ),
                                                            ),
                                                            Text(
                                                              "$formattedStartTime to $formattedEndTime",
                                                              style: AppTextStyles.body(
                                                                fontSize: DeviceUtils.isTablet(context)
                                                                    ? width * 0.02
                                                                    : width * 0.032,
                                                                fontWeight: timing['day'] == _getTodayWeekday()
                                                                    ? FontWeight.bold
                                                                    : FontWeight.normal,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }).toList(),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                              : Padding(
                                            padding: EdgeInsets.only(
                                              left: width * 0.04,
                                              top: height * 0.015,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    )
                                  ),),
                              ],
                            ),
                          ),
                        ),
                      )),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Padding(padding: EdgeInsets.symmetric(vertical: height * 0.001,),
                      child: GestureDetector(
                          onTap: () {},
                          child: Container(
                            color: Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: width * 0.03, vertical: height * 0.017),
                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Transform.translate(
                                  offset: const Offset(10, -4),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFEBEBEB),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      padding: EdgeInsets.symmetric(horizontal: width * 0.05,
                                      ), elevation: 0,
                                    ),
                                    onPressed: () async {
                                      try {
                                        Position position = await _getCurrentLocation();
                                        double currentLat = position.latitude;
                                        double currentLng = position.longitude;

                                        double destLat = double.parse(store.storeAddresses.first.latitude);
                                        double destLng = double.parse(store.storeAddresses.first.longitude);

                                        openGoogleMaps(currentLat, currentLng, destLat, destLng);
                                      } catch (e) {
                                        throw Exception("Error getting location: $e");
                                      }
                                    },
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
                                        SizedBox(width: width * 0.02 ,),
                                        Text('Get Direction',
                                          style: AppTextStyles.body(
                                              fontSize: DeviceUtils.isTablet(context) ?width * 0.02: width * 0.038,
                                              fontWeight: FontWeight.w500),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: mediaQuery.width * 0.01),

                                Transform.translate(offset: const Offset(0, -4),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFCE30),
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20)),
                                        padding: EdgeInsets.symmetric(horizontal: width * 0.09),
                                        elevation: 0,
                                      ),
                                      onPressed: isOpen
                                          ? () async {
                                        final FlutterSecureStorage _secureStorage = FlutterSecureStorage();

                                        await _secureStorage.write(key: 'storeID', value:  store.storeId.toString());
                                        Commonmethod.storeidvalue = store.storeId;
                                        await _secureStorage.write(key: 'storeName', value:store.storeName);
                                        await _secureStorage.write(key: 'contactNumber', value:store.contactNumber.toString());
                                        saveStoreAddresses(store.storeAddresses);

                                        await Provider.of<CategoryProvider>(context, listen: false).fetchCategories(context,Commonmethod.storeidvalue);
                                        final categories = Provider.of<CategoryProvider>(context, listen: false).categories;
                                        if (categories.isNotEmpty) {
                                          Baseurl.categoryid = categories[0]['categoryId'];
                                        }

                                        Navigator.pushAndRemoveUntil(context,
                                          MaterialPageRoute(builder: (context) => const LandingPage()), (Route<dynamic> route) => false,
                                        );
                                      } : null,
                                      child: Text('Order Now',
                                        style: AppTextStyles.body(
                                            fontSize: DeviceUtils.isTablet(context) ?width * 0.02: width * 0.038,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    )),
                              ],
                            ),
                          )
                      ),
                    ),
                  ),
                  Positioned(
                    top: getCloseButtonTopPosition(),
                    left: DeviceUtils.isTablet(context)
                        ? (mediaQuery.width / 2) - 50
                        : (mediaQuery.width / 2) - 25,
                    child: GestureDetector(
                      onTap: () {Navigator.of(context).pop();
                      },
                      child: Container(
                        width:DeviceUtils.isTablet(context)? mediaQuery.width * 0.10: mediaQuery.width * 0.12,
                        height:DeviceUtils.isTablet(context)?mediaQuery.height * 0.04 : mediaQuery.height * 0.07,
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
                        child: Icon(Icons.close,
                          color: Colors.white,
                          size:DeviceUtils.isTablet(context)? mediaQuery.width * 0.04 :mediaQuery.width * 0.06,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        );
      },

    );
  }
}
