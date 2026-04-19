import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../Model/DigitalMarketingModel/getall_digitalmarketing_model.dart';
import '../../Model/EventPageModel/get_created_events_model.dart';
import '../../Model/EventPageModel/upcoming_events_model.dart';
import '../../Provider/DigitalMarketingProvider/getall_digitalmarketing_provider.dart';
import '../../Provider/EventPageProvider/get_created_events.dart';
import '../../Provider/EventPageProvider/upcoming_events_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../DigitalMarketingPage/new_branch_page.dart';
import '../DigitalMarketingPage/new_giftcard_page.dart';
import '../DigitalMarketingPage/new_product_page.dart';
import '../PersonalDetailsPage/profile_setting_page.dart';
import 'create_event_page.dart';
import 'event_details_page.dart';
import 'event_summary_page.dart';

class EventsHomeScreen extends StatefulWidget {
  final int initialTabIndex;

  const EventsHomeScreen({super.key, this.initialTabIndex = 0});

  @override
  _EventsHomeScreenState createState() => _EventsHomeScreenState();
}

class _EventsHomeScreenState extends State<EventsHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? Customerid;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this,initialIndex: widget.initialTabIndex, );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadCustomerId();
      final provider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
      final createdProvider = Provider.of<GetCreatedEvents>(context, listen: false);
      final digitalMarketingProvider = Provider.of<GetallDigitalmarketingProvider>(context, listen: false);
      await Future.wait([
        provider.FetchMyUpcomingEventsDetails(int.parse(Customerid!)).catchError((e) {
          debugPrint("Error fetching upcoming events: $e");
        }),
        createdProvider.fetchCreatedEventsDetails(int.parse(Customerid!)).catchError((e) {
          debugPrint("Error fetching created events: $e");
        }),
        digitalMarketingProvider.fetchAllDigitalMarketing().catchError((e) {
          debugPrint("Error fetching Digital marketing events: $e");
        }),
      ]);
    });

  }

  Future<void>  _loadCustomerId() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    String? storedCustomerID = await _secureStorage.read(key: "customerID");
    setState(() {
      Customerid = storedCustomerID ?? '';
    });
  }

  String formatAddress(CreatedEventsModel address) {
    return [
      address.building,
      address.street,
      address.place,
      address.area,
      address.district,
      address.state,
      address.pincode
    ].where((field) => field.isNotEmpty).join(', ');
  }

  String formataddress(UpcomingEventModel event) {
    final store = event.storeDetails;
    return [
      store.building,
      store.street,
      store.place,
      store.area,
      store.district,
      store.state,
      store.pincode,
    ].where((field) => field.isNotEmpty).join(', ');
  }

  String format(GetDigitalMarketingModel item) {
    if (item.stores.isEmpty || item.stores.first.address == null) return '';
    final store = item.stores.first.address;
    return [
      store.building,
      store.street,
      store.place,
      store.area,
      store.state,
      store.pincode,
    ].where((field) => field.isNotEmpty).join(', ');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (!didPop) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProfilepageScreen()),
            );
          }
        },
    child: Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Transform.translate(
          offset: const Offset(-12, 0),
          child: Text(
            'Events & Offer',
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
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilepageScreen()))
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFFD96500),
              indicator: UnderlineTabIndicator(
                borderSide:  BorderSide(width: width * 0.006, color: Color(0xFFD96500)),
                insets: EdgeInsets.only(bottom: height * 0.011),
              ),

              splashFactory: NoSplash.splashFactory,
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              padding: EdgeInsets.only(right: width * 0.02, left: width * 0.04,bottom: height * 0.01),
              indicatorPadding: EdgeInsets.zero,
              labelPadding: EdgeInsets.zero,
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: Colors.transparent,
              tabs: [
                Tab(
                  child: Text(
                    "Upcoming Events",
                    style: AppTextStyles.body(
                      fontSize: DeviceUtils.isTablet(context) ? width * 0.022 : width * 0.032,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Tab(
                  child: Text(
                    "Created Events",
                    style: AppTextStyles.body(
                      fontSize: DeviceUtils.isTablet(context) ? width * 0.022 : width * 0.032,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                // Tab(
                //   child: Text(
                //     "Offers",
                //     style: AppTextStyles.body(
                //       fontSize: DeviceUtils.isTablet(context) ? width * 0.022 : width * 0.032,
                //       fontWeight: FontWeight.w500,
                //     ),
                //   ),
                // ),
              ],

            ),
          ),
        ),
      ),
      body: Container(
          color: Colors.white,
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildUpcomingEvents(width: width, height: height),
              _buildCreatedEvents(width: width, height: height),
            //   _buildDigitalMarketing(width: width, height: height),
            ],
          )
      ),
    ));
  }
  // Widget _buildDigitalMarketing({required double width, required double height}) {
  //   return Consumer<GetallDigitalmarketingProvider>(
  //       builder: (context, provider, child) {
  //         if (provider.isLoading) {
  //           return  buildCustomCircularProgressIndicator();
  //         }
  //         if (provider.getalldigitalmarketing.isEmpty) {
  //           return Padding(
  //             padding: EdgeInsets.symmetric(vertical: height * 0.1),
  //             child: Column(
  //               children: [
  //                 Image.asset(
  //                   'Assets/EventPage/offerimg.png',
  //                   width: width * 0.4,
  //                   height: height * 0.25,
  //                   fit: BoxFit.contain,
  //                 ),
  //                 Transform.translate(
  //                   offset: const Offset(0, -19),
  //                   child: Padding(
  //                     padding: EdgeInsets.symmetric(horizontal: width * 0.13),
  //                     child: Text(
  //                       "No offers available right now.",
  //                       style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: width * 0.041,
  //                       ),
  //                       textAlign: TextAlign.center,
  //                     ),
  //                   ),
  //                 ),
  //                 Transform.translate(
  //                   offset: const Offset(0, -12),
  //                   child: Padding(
  //                     padding: EdgeInsets.symmetric(horizontal: width * 0.14),
  //                     child: Text(
  //                       "Check back later for exciting deals and discounts just for you!",
  //                       style: TextStyle(
  //                         color: Color(0xff7C7E8C),
  //                         fontSize: width * 0.034,
  //
  //                       ),
  //                       textAlign: TextAlign.center,
  //                     ),
  //                   ),
  //                 )
  //               ],
  //             ),
  //           );
  //         } else {
  //           return ListView.builder(
  //             padding: EdgeInsets.only(
  //                 top: height * 0.001,
  //                 right: width * 0.05,
  //                 left: width * 0.05,
  //                 bottom: height * 0.01),
  //             itemCount: provider.getalldigitalmarketing.length,
  //             itemBuilder: (context, index) {
  //               final item = provider.getalldigitalmarketing[index];
  //               return GestureDetector(
  //                   onTap: () {
  //                     if(item.digitalMarketingTypeName == "New Franchise"){
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => NewBranchDetailsPage(
  //                             dmtypeId: item.digitalMarketingId,
  //                           ),
  //                         ),
  //                       );
  //                     } else if (item.digitalMarketingTypeName == "New GiftCard"){
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => NewGiftcardDetailsPage(
  //                             dmtypeId: item.digitalMarketingId,
  //                           ),
  //                         ),
  //                       );
  //                     }else if (item.digitalMarketingTypeName == "New Product"){
  //                       Navigator.push(
  //                         context,
  //                         MaterialPageRoute(
  //                           builder: (context) => NewProductDetailsPage(
  //                             dmtypeId: item.digitalMarketingId,
  //                           ),
  //                         ),
  //                       );
  //                     }
  //                   },
  //                   child: Card(
  //                     color: Colors.white,
  //                     margin: EdgeInsets.only(bottom: height * 0.02),
  //                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7),),
  //                     elevation: 7,
  //                     shadowColor: Colors.white.withOpacity(0.5),
  //                     child: Padding(
  //                       padding: EdgeInsets.only(
  //                           top: height * 0.01,
  //                           bottom: height * 0.01,
  //                           left: width * 0.03),
  //                       child: Row(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           ClipRRect(
  //                             borderRadius: BorderRadius.circular(8.0),
  //                             child: Image.network(
  //                               Baseurl.imageurl + item.bannerImage,
  //                               width: width * 0.23,
  //                               height: height * 0.1,
  //                               fit: BoxFit.cover,
  //                             ),
  //                           ),
  //                           SizedBox(width: width * 0.02),
  //                           Expanded(
  //                             child: Column(
  //                               crossAxisAlignment: CrossAxisAlignment.start,
  //                               children: [
  //                                 Text(
  //                                   item.title as String? ?? "",
  //                                   style: TextStyle(
  //                                     fontSize: DeviceUtils.isTablet(context) ? width*0.028 : width*0.036,
  //                                     fontWeight: FontWeight.bold,),
  //                                   maxLines: 1,
  //                                   overflow: TextOverflow.ellipsis,
  //                                 ),
  //                                 SizedBox(height: height * 0.003),
  //                                 Row(
  //                                   children: [
  //                                     Image.asset(
  //                                       'Assets/EventPage/eventcal.png',
  //                                       width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
  //                                       height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
  //                                       fit: BoxFit.cover,
  //                                     ),
  //                                     SizedBox(width: width * 0.01),
  //                                     Row(
  //                                       children: [
  //                                         Text(
  //                                           DateFormat('dd-MM-yyyy').format(DateTime.parse(item.startDate)),
  //                                           style: TextStyle(
  //                                               fontSize: DeviceUtils.isTablet(context) ? width*0.02 : width*0.03,
  //                                               color: Color(0xff989BA9)),
  //                                         ),
  //                                         SizedBox(width: width * 0.017),
  //                                         // Time Icon
  //                                         Image.asset(
  //                                           'Assets/EventPage/eventtime.png',
  //                                           width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
  //                                           height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
  //                                           fit: BoxFit.cover,
  //                                         ),
  //                                         SizedBox(width: width * 0.013),
  //                                         // Display Time
  //                                         Text(
  //                                           DateFormat('hh:mm a').format(
  //                                               DateTime.parse(item.startDate)),
  //                                           style: TextStyle(
  //                                               fontSize: DeviceUtils.isTablet(context) ? width*0.02 : width*0.029,
  //                                               color: Color(0xff989BA9)),
  //                                         ),
  //                                       ],
  //                                     ),
  //                                   ],
  //                                 ),
  //                                 Row(
  //                                   crossAxisAlignment: CrossAxisAlignment.start,
  //                                   children: [
  //                                     if (item.stores.isNotEmpty) ...[
  //                                       Image.asset(
  //                                         'Assets/EventPage/eventpin.png',
  //                                         width: DeviceUtils.isTablet(context) ? width * 0.015 : width * 0.028,
  //                                         height: DeviceUtils.isTablet(context) ? height * 0.014 : height * 0.016,
  //                                         fit: BoxFit.cover,
  //                                       ),
  //                                       SizedBox(width: width * 0.013),
  //                                     ],
  //                                     Expanded(
  //                                       child: Text(
  //                                         item.stores.isNotEmpty
  //                                             ? format(item).trim()
  //                                             : (item.description?.trim() ?? ''),
  //                                         style: TextStyle(
  //                                           fontSize: DeviceUtils.isTablet(context) ? width * 0.02 : width * 0.029,
  //                                           color: const Color(0xff989BA9),
  //                                         ),
  //                                         overflow: TextOverflow.visible,
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 )
  //
  //                               ],
  //                             ),
  //                           ),
  //                           SizedBox(width: width * 0.035),
  //                         ],
  //                       ),
  //                     ),
  //                   ));
  //             },
  //           );
  //         }
  //       });
  // }

  Widget _buildUpcomingEvents({required double width, required double height}) {
    return Consumer<GetAllUpcomingEventsprovider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return  buildCustomCircularProgressIndicator();
          }
          if (provider.getallupcomingevents.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: height * 0.1),
              child: Column(
                children: [
                  Image.asset(
                    'Assets/EventPage/evesearch.png',
                    width: width * 0.4,
                    height: height * 0.25,
                    fit: BoxFit.contain,
                  ),
                  Transform.translate(
                    offset: const Offset(0, -19),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.13),
                      child: Text(
                        "Looks like our events calendar is taking a little coffee break",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: width * 0.041,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -12),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.14),
                      child: Text(
                        "We’ll be back with more events soon!",
                        style: TextStyle(
                          color: Color(0xff7C7E8C),
                          fontSize: width * 0.034,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                ],
              ),
            );
          } else {
            return ListView.builder(
              padding: EdgeInsets.only(
                  top: height * 0.001,
                  right: width * 0.05,
                  left: width * 0.05,
                  bottom: height * 0.01),
              itemCount: provider.getallupcomingevents.length,
              itemBuilder: (context, index) {
                final event = provider.getallupcomingevents[index];
                return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => EventDetailsPage(
                                eventId: event.eventId,
                                customerId: int.parse(Customerid!))),
                      );
                    },
                    child: Card(
                      color: Colors.white,
                      margin: EdgeInsets.only(bottom: height * 0.02),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7),),
                      elevation: 7,
                      shadowColor: Colors.white.withOpacity(0.5),
                      child: Padding(
                        padding: EdgeInsets.only(
                            top: height * 0.01,
                            bottom: height * 0.01,
                            left: width * 0.03),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.network(
                                Baseurl.imageurl + event.image,
                                width: width * 0.23,
                                height: height * 0.1,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(width: width * 0.02),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: width * 0.01,
                                        vertical: height * 0.001,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xffECFFF6),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      child: Text(
                                        event.eventType,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: TextStyle(
                                          color: const Color(0xFF00AA5B),
                                          fontSize: DeviceUtils.isTablet(context) ? width*0.015 : width*0.021,
                                        ),
                                      ),
                                    ),
                                  ),

                                  SizedBox(width: width * 0.02),
                                  if (event.bookingStatus.isNotEmpty)
                                    Container(
                                      constraints: BoxConstraints(maxWidth: width * 0.4),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: width * 0.016,
                                        vertical: height * 0.002,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF00AA5B),
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(right: width * 0.01),
                                            child: Image.asset(
                                              'Assets/EventPage/eventcheck.png',
                                              width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.03,
                                              height: DeviceUtils.isTablet(context) ? height*0.01 : height*0.01,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          Flexible(
                                            child: Text(
                                              event.bookingStatus,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: DeviceUtils.isTablet(context) ? width*0.015 : width*0.022
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else if (event.bookingStatus.isEmpty && event.availableSeats == 0)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: width * 0.016,
                                        vertical: height * 0.002,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(right: width * 0.01),
                                            child: Image.asset(
                                              'Assets/EventPage/soldout.png',
                                              width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.03,
                                              height: DeviceUtils.isTablet(context) ? height*0.01 : height*0.01,
                                              fit: BoxFit.cover,
                                              color: Colors.white,
                                            ),
                                          ),
                                          Text(
                                            'Sold Out',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: DeviceUtils.isTablet(context) ? width*0.015 : width*0.022,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),

                              Text(
                                    event.title as String? ?? "",
                                    style: TextStyle(
                                        fontSize: DeviceUtils.isTablet(context) ? width*0.028 : width*0.036,
                                        fontWeight: FontWeight.bold,),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: height * 0.003),
                                  Row(
                                    children: [
                                      Image.asset(
                                        "Assets/EventPage/p.png",
                                        width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
                                        height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
                                        fit: BoxFit.cover,
                                        color: const Color(0xff989BA9),
                                      ),
                                      SizedBox(width: width * 0.01),
                                      Row(
                                        children: [
                                          Text(
                                          "Available Slots : ${event.availableSeats}",
                                            style: TextStyle(
                                                fontSize: DeviceUtils.isTablet(context) ? width*0.02 : width*0.03,
                                                color: Color(0xff989BA9)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: height * 0.003),
                                  Row(
                                    children: [
                                      Image.asset(
                                        'Assets/EventPage/eventcal.png',
                                        width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
                                        height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
                                        fit: BoxFit.cover,
                                      ),
                                      SizedBox(width: width * 0.01),
                                      Row(
                                        children: [
                                          Text(
                                            DateFormat('dd-MM-yyyy').format(DateTime.parse(event.startDate)),
                                            style: TextStyle(
                                                fontSize: DeviceUtils.isTablet(context) ? width*0.02 : width*0.03,
                                                color: Color(0xff989BA9)),
                                          ),
                                          SizedBox(width: width * 0.017),
                                          // Time Icon
                                          Image.asset(
                                            'Assets/EventPage/eventtime.png',
                                            width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
                                            height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
                                            fit: BoxFit.cover,
                                          ),
                                          SizedBox(width: width * 0.013),
                                          // Display Time
                                          Text(
                                            DateFormat('hh:mm a').format(
                                                DateTime.parse(event.startDate)),
                                            style: TextStyle(
                                                fontSize: DeviceUtils.isTablet(context) ? width*0.02 : width*0.029,
                                                color: Color(0xff989BA9)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if ((event.eventLocation.isNotEmpty)) ...[
                                    SizedBox(height: height * 0.003),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Image.asset(
                                          'Assets/EventPage/eventpin.png',
                                          width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
                                          height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
                                          fit: BoxFit.cover,
                                        ),
                                        SizedBox(width: width * 0.013),
                                        Expanded(
                                          child: Text(
                                            formataddress(event).trim(),
                                            style: TextStyle(
                                              fontSize: DeviceUtils.isTablet(context) ? width*0.02 : width*0.029,
                                              color:  const Color(0xff989BA9)
                                            ),
                                            overflow: TextOverflow.visible,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                ],
                              ),
                            ),
                            SizedBox(width: width * 0.035),
                          ],
                        ),
                      ),
                    ));
              },
            );
          }
        });
  }

  Widget _buildCreatedEvents({required double width, required double height}) {
    String formatTime(String rawTime) {
      final time = DateFormat("HH:mm:ss").parse(rawTime);
      return DateFormat("h:mm a").format(time);
    }

    return Consumer<GetCreatedEvents>(
        builder:  (context, provider, child){
          if (provider.getallcreatedevents.isEmpty){
            return SizedBox(
              height: height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: height * 0.1),
                    child: Column(
                      children: [
                        Image.asset(
                          'Assets/EventPage/evesearch.png',
                          width: width * 0.4,
                          height: height * 0.25,
                          fit: BoxFit.contain,
                        ),
                        Transform.translate(
                          offset: const Offset(0, -19),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: width * 0.13),
                            child: Text(
                              "You haven’t registered for any events yet.",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: width * 0.041,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        Transform.translate(offset: Offset(0, -12),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: width * 0.12),
                          child: Text(
                            "Register for an event and let us treat you to a memorable experience!",
                            style: TextStyle(
                              color: Color(0xff7C7E8C),
                              fontSize: width * 0.034,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),)
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: height * 0.02),
                    child: Container(
                      padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:20,right: DeviceUtils.isTablet(context) ?  180:20),
                      width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                      height: height * 0.0474,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateEventScreen(customerid: int.parse(Customerid!)),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFCE30),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: EdgeInsets.symmetric(vertical:height * 0.004),
                          elevation: 0,
                        ),
                        child: Text(
                          'Create New Event',
                          style: AppTextStyles.body(
                            fontSize:DeviceUtils.isTablet(context) ? width*0.020:width * 0.038,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            );

          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(
                      top: height * 0.001,
                      right: width * 0.05,
                      left: width * 0.05,
                      bottom: height * 0.01),
                  itemCount: provider.getallcreatedevents.length,
                  itemBuilder: (context, index) {
                    final event = provider.getallcreatedevents[index];
                    return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EventSummaryPage(customereventId: event.customerEventId,customerid: Customerid,),
                            ),
                          );
                        },
                        child: Card(
                          color: Colors.white,
                          margin: EdgeInsets.only(bottom: height * 0.02),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7)),
                          elevation: 7,
                          shadowColor: Colors.white.withOpacity(0.5),
                          child: Padding(
                            padding: EdgeInsets.only(
                                top: height * 0.01,
                                bottom: height * 0.01,
                                left: width * 0.03),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.network(
                                    Baseurl.Apiurl + event.image,
                                    width: width * 0.23,
                                    height: height * 0.1,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(width: width * 0.02),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [

                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Flexible(
                                          //   child: Container(
                                          //     padding: EdgeInsets.symmetric(
                                          //       horizontal: width * 0.01,
                                          //       vertical: height * 0.001,
                                          //     ),
                                          //     decoration: BoxDecoration(
                                          //       color: const Color(0xffECFFF6),
                                          //       borderRadius: BorderRadius.circular(3),
                                          //     ),
                                          //     child: Text(
                                          //       "Events",
                                          //       overflow: TextOverflow.ellipsis,
                                          //       maxLines: 1,
                                          //       style: TextStyle(
                                          //         color: const Color(0xFF00AA5B),
                                          //         fontSize: width * 0.021,
                                          //       ),
                                          //     ),
                                          //   ),
                                          // ),

                                          SizedBox(width: width * 0.02),
                                          if (event.approvalStatus.isNotEmpty)
                                            Container(
                                              constraints: BoxConstraints(maxWidth: width * 0.4),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: width * 0.016,
                                                vertical: height * 0.002,
                                              ),
                                              decoration: BoxDecoration(
                                                color: getStatusColor(event.approvalStatus),
                                                borderRadius: BorderRadius.circular(25),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Padding(
                                                    padding: EdgeInsets.only(right: width * 0.001),
                                                    child: Image.asset(
                                                      getStatusIcon(event.approvalStatus),
                                                      width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.032,
                                                      height: DeviceUtils.isTablet(context) ? height*0.01 : height*0.012,
                                                      fit: BoxFit.contain,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  Flexible(
                                                    child: Text(
                                                      event.approvalStatus,
                                                      overflow: TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: DeviceUtils.isTablet(context) ? width*0.015 : width*0.022,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                        ],
                                      ),

                                      Text(
                                        event.eventType,
                                        style: TextStyle(
                                            fontSize:  DeviceUtils.isTablet(context) ? width*0.028 : width*0.036,
                                            fontWeight: FontWeight.bold),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: height * 0.003),
                                      Row(
                                        children: [
                                          Image.asset(
                                            'Assets/EventPage/eventcal.png',
                                            width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
                                            height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
                                            fit: BoxFit.cover,
                                          ),
                                          SizedBox(width: width * 0.013),
                                          Row(
                                            children: [
                                              Text(
                                                DateFormat('dd-MM-yyyy').format(DateTime.parse(event.eventDate)),
                                                style: TextStyle(
                                                  fontSize:  DeviceUtils.isTablet(context) ? width*0.02 : width*0.03,
                                                  color: Color(0xff989BA9)
                                                ),
                                              ),

                                              SizedBox(width: width * 0.017),
                                              Image.asset(
                                                'Assets/EventPage/eventtime.png',
                                                width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
                                                height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
                                                fit: BoxFit.cover,
                                              ),
                                              SizedBox(width: width * 0.013),
                                              Text(
                                                formatTime(event.slot),
                                                style: TextStyle(
                                                    fontSize:  DeviceUtils.isTablet(context) ? width*0.02 : width*0.03,
                                                    color: const Color(0xff989BA9)),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                      if(formatAddress(event).isNotEmpty)...[
                                        SizedBox(height: height * 0.001),
                                        Row(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Image.asset(
                                              'Assets/EventPage/eventpin.png',
                                              width: DeviceUtils.isTablet(context) ? width*0.015 : width*0.028,
                                              height: DeviceUtils.isTablet(context) ? height*0.014 : height*0.016,
                                              fit: BoxFit.cover,
                                            ),
                                            SizedBox(width: width * 0.013),
                                            Expanded(
                                              child: Text(
                                                formatAddress(event).trim(),
                                                style: TextStyle(
                                                    fontSize:  DeviceUtils.isTablet(context) ? width*0.02 : width*0.029,
                                                    color:  const Color(0xff989BA9)),
                                                overflow: TextOverflow.visible,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ]
                                    ],
                                  ),
                                ),
                                SizedBox(width: width * 0.0293),
                              ],
                            ),
                          ),
                        )
                    );
                  },
                ),
              ),
              Container(
                padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:20,right: DeviceUtils.isTablet(context) ?  180:20),
                width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                height: height * 0.0474,
                child: ElevatedButton(
                  onPressed: ()  {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => CreateEventScreen(customerid: int.parse(Customerid!),)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFCE30),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(vertical: height * 0.004),
                    elevation: 0,
                  ),
                  child: Text(
                    'Create New Event',
                    style: AppTextStyles.body(
                      fontSize:DeviceUtils.isTablet(context) ? width*0.020:width * 0.038,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(height: height * 0.02)
            ],
          );
        });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Approved":
        return const Color(0xFF00AA5B); // Green
      case "Rejected":
        return const Color(0xFFF02828); // Red
      case "Pending":
        return const Color(0xFFD96500); // Orange
      default:
        return Colors.black;
    }
  }

  String getStatusIcon(String status) {
    switch (status) {
      case "Approved":
        return 'Assets/EventPage/eventcal1.png';
      case "Rejected":
        return 'Assets/EventPage/r.png';
      case "Pending":
        return 'Assets/EventPage/eventtime1.png';
      default:
        return 'Assets/EventPage/eventtime1.png';
    }
  }
}
