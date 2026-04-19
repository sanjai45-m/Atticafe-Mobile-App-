import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../CommonMethods/common_methods.dart';
import '../../Model/EventPageModel/book_upcoming_event_model.dart';
import '../../Model/EventPageModel/cancel_event_model.dart';
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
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

class EventDetailsPage extends StatefulWidget {
  final int eventId;
  final int customerId;

  const EventDetailsPage(
      {super.key, required this.eventId, required this.customerId});

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  int counter = 0;
  bool isBooked = false;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      InitialLoad();
    });
  }

  Future<void> InitialLoad() async {
    final provider = Provider.of<GetUpcomingEventByIdprovider>(context, listen: false);
    await provider.FetchMyUpcomingEventsDetailsById(widget.eventId, widget.customerId);
    final fetchedEvent = provider.getupcomingeventbyid.isNotEmpty
        ? provider.getupcomingeventbyid.first
        : null;
    if (fetchedEvent != null && fetchedEvent.bookingStatus == "Booked") {
      setState(() {
        isBooked = true;
      });
    }
  }

  String formataddress(UpcomingEventByEventidModel event) {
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


  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    final eventProvider = Provider.of<GetUpcomingEventByIdprovider>(context);

    return Consumer<GetUpcomingEventByIdprovider>(
      builder: (context, provider, child) {
        final event = provider.getupcomingeventbyid.isNotEmpty
            ? provider.getupcomingeventbyid.first
            : null;

        return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              actions: [
                if (isBooked)
                  Padding(
                    padding:  EdgeInsets.only(right: width*0.03),
                    child: IconButton(
                      onPressed: () {
                        _showCountDialog(
                          context,
                          mediaquery,
                          initialAdults: event?.adultCount ?? 0,
                          initialChildren: event?.childCount ?? 0,
                          bookingId: event!.bookingId,
                          isUpdate: true,
                        );
                      },
                      icon: Image.asset(
                        'Assets/edit.png',
                        height: width * 0.065,
                        width: width * 0.065,
                      ),
                    ),
                  ),
              ],
              title: Transform.translate(
                offset: const Offset(-12, 0),
                child: Text(
                  'Event Details',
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
            body: provider.isLoading
            ? buildCustomCircularProgressIndicator()
                : (event == null
            ? const Center(child: Text('No event data available.'))
        : Stack(
              children: [
                LayoutBuilder(builder: (context, constraints){
                  return SingleChildScrollView(
                      child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),  child: IntrinsicHeight(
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
                                        Baseurl.imageurl + event.innerImage,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, _) {
                                          return const Center(
                                            child: Text('Image not available',
                                                style: TextStyle(color: Colors.black)),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                                if (event.innerImage[_currentIndex].length > 1)
                                  Positioned(
                                    bottom: height * 0.01,
                                    left: width * 0.45,
                                    child: AnimatedSmoothIndicator(
                                      activeIndex: _currentIndex,
                                      count: event.innerImage[_currentIndex].length,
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
                              padding: EdgeInsets.symmetric(horizontal: width * 0.05, vertical: height * 0.004),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      DeviceUtils.isTablet(context)
                                          ?    Flexible(
                                          child: Transform.translate(offset: Offset(0, 8),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: width * 0.005,
                                                vertical: height * 0.0006,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE8F5E9),
                                                borderRadius: BorderRadius.circular(3),
                                              ),
                                              child: Text(
                                                event.eventType,
                                                maxLines: 1,
                                                style: TextStyle(
                                                    color: Color(0xff00AA5B),
                                                    fontWeight: FontWeight.w500,
                                                    fontSize:  width *0.02),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ))
                                      ) :  Flexible(
                                          child: Transform.translate(offset: Offset(0, -5),
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: width * 0.005,
                                                  vertical: height * 0.0006,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFE8F5E9),
                                                  borderRadius: BorderRadius.circular(3),
                                                ),
                                                child: Text(
                                                  event.eventType,
                                                  maxLines: 1,
                                                  style: TextStyle(
                                                      color: Color(0xff00AA5B),
                                                      fontWeight: FontWeight.w500,
                                                      fontSize:  width *0.024),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ))
                                      ) ,

                                      Padding(
                                        padding: EdgeInsets.only(top: height * 0.003),
                                        child: Container(
                                            padding: EdgeInsets.only(
                                                top: height * 0.001,
                                                bottom: height * 0.001,
                                                left: width * 0.025,
                                                right: width * 0.03),
                                            decoration: BoxDecoration(
                                              color: const Color(0XFF26532E),
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            child: Center(
                                              child: Column(
                                                children: [
                                                  Text(
                                                    DateFormat('dd').format(DateTime.parse(event.startDate)),
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: DeviceUtils.isTablet(context)
                                                          ? width * 0.0298 : width * 0.045,
                                                    ),
                                                  ),
                                                  Transform.translate(
                                                    offset: const Offset(0, -3),
                                                    child: Text(
                                                      DateFormat('EEE').format(
                                                          DateTime.parse(event.startDate)),
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: DeviceUtils.isTablet(context)
                                                            ? width * 0.027 : width * 0.035,
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            )),
                                      ),
                                    ],
                                  ),

                                  Transform.translate(
                                    offset: const Offset(0, -19),
                                    child: SizedBox(
                                      width: width * 0.77,
                                      child: Text(
                                        event.title,
                                        style: TextStyle(
                                          fontSize:  DeviceUtils.isTablet(context)
                                              ? width * 0.03 : width *0.036,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.visible,
                                      ),
                                    ),
                                  ),

                                  ...[
                                    if (isBooked)
                                      Transform.translate(
                                        offset: const Offset(0, -17),
                                        child: Row(
                                          children: [
                                            Image.asset(
                                              'Assets/EventPage/p.png',
                                              width: width * 0.032,
                                              height: height * 0.016,
                                              fit: BoxFit.cover,
                                            ),
                                            SizedBox(width: width * 0.013),
                                            Text(
                                              "Adults: ${event.adultCount ?? '--'}",
                                              style: TextStyle(
                                                  fontSize:  DeviceUtils.isTablet(context)
                                                      ? width * 0.027 : width * 0.031,
                                                  color: Colors.grey),
                                            ),
                                            SizedBox(width: width * 0.017),
                                            Image.asset(
                                              'Assets/EventPage/pp.png',
                                              width: width * 0.032,
                                              height: height * 0.016,
                                              fit: BoxFit.cover,
                                            ),
                                            SizedBox(width: width * 0.013),
                                            Text(
                                              "Children’s: ${event.childCount ?? '--'}",
                                              style: TextStyle(
                                                  fontSize: DeviceUtils.isTablet(context)
                                                      ? width * 0.027 : width * 0.031,
                                                  color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                  SizedBox(height: height * 0.003,),
                                  Transform.translate(
                                    offset: const Offset(0, -15),
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          'Assets/EventPage/eventcal1.png',
                                          width: width * 0.032,
                                          height: height * 0.016,
                                          fit: BoxFit.cover,
                                        ),
                                        SizedBox(width: width * 0.013),
                                        Text(
                                          '${DateFormat('dd-MM-yyyy').format(DateTime.parse(event.startDate))} - ${DateFormat('dd-MM-yyyy').format(DateTime.parse(event.endDate))}',
                                          style: TextStyle(
                                              fontSize: DeviceUtils.isTablet(context)
                                                  ? width * 0.027 : width * 0.031,
                                              color: Colors.grey),
                                        ),
                                        SizedBox(width: width * 0.017),
                                        Image.asset(
                                          'Assets/EventPage/eventtime1.png',
                                          width: width * 0.032,
                                          height: height * 0.016,
                                          fit: BoxFit.cover,
                                        ),
                                        SizedBox(width: width * 0.013),
                                        Text(
                                          DateFormat('hh:mm a')
                                              .format(DateTime.parse(event.startDate)),
                                          style: TextStyle(
                                              fontSize: DeviceUtils.isTablet(context)
                                                  ? width * 0.027 : width * 0.031,
                                              color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if(event.eventLocation.isNotEmpty)...[
                                    Transform.translate(
                                      offset: const Offset(0, -8),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Image.asset(
                                            'Assets/EventPage/eventmappin.png',
                                            width: width * 0.032,
                                            height: height * 0.016,
                                            fit: BoxFit.cover,
                                          ),
                                          SizedBox(width: width * 0.01),
                                          Expanded(child: Transform.translate(offset: Offset(0, -2),
                                              child: Text(
                                                formataddress(event).trim(),
                                                style: TextStyle(
                                                    color: const Color(0xFF989BA9),
                                                    fontSize: DeviceUtils.isTablet(context)
                                                        ? width * 0.027 : width * 0.031,),
                                              )),),
                                        ],
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: height * 0.0001),
                                  Text(
                                    "Event Details",
                                    style: TextStyle(
                                      fontSize:  DeviceUtils.isTablet(context)
                                          ? width * 0.03 : width *0.037,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: height * 0.001),
                                  Text(
                                    event.description,
                                    style:  TextStyle(color: Color(0xFF6A6A6A),fontSize: DeviceUtils.isTablet(context)
                                        ? width * 0.027 : width * 0.0325,),
                                  ),
                                  SizedBox(height: height * 0.01),
                                  Text(
                                    "Contact Person",
                                    style: TextStyle(
                                      fontSize:  DeviceUtils.isTablet(context)
                                          ? width * 0.03 : width *0.037,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: height * 0.006),
                                  Container(
                                    padding: const EdgeInsets.all(8.0),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEBE1),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                event.storeDetails.storeName,
                                                style:  TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize:  DeviceUtils.isTablet(context)
                                                      ? width * 0.027 : width *0.035,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.only(right: 4),
                                                    child: Image.asset(
                                                      'Assets/EventPage/eventmail1.png',
                                                      width: width * 0.034,
                                                      height: height * 0.02,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                   SizedBox(width: width * 0.005),
                                                  Expanded(
                                                    child: Text(
                                                      event.storeDetails.emailId,
                                                      style:  TextStyle(color: Color(0xFF4A4A4A),fontSize: DeviceUtils.isTablet(context)
                                                          ? width * 0.027 : width * 0.034),
                                                      overflow: TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.only(right: 4),
                                                    child: Image.asset(
                                                      'Assets/EventPage/eventphone1.png',
                                                      width: width * 0.034,
                                                      height: height * 0.02,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  SizedBox(width: width * 0.005),
                                                  Expanded(
                                                    child: Text(
                                                      event.storeDetails.contactNumber.toString(),
                                                      style:  TextStyle(color: Color(0xFF4A4A4A),fontSize: DeviceUtils.isTablet(context)
                                                          ? width * 0.027 : width * 0.034),
                                                      overflow: TextOverflow.ellipsis,
                                                      maxLines: 1,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                ],
                              ),
                            ),
                            SizedBox(height: height * 0.10),
                          ],
                        ),
                      )
                      ));
                }),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: Platform.isIOS ? height *0.095 : height*0.08,
                    color: Colors.white,
                    child: Builder(
                      builder: (_) {
                        final event = provider.getupcomingeventbyid.first;
                        if (event.bookingStatus == "Booked") {
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: DeviceUtils.isTablet(context)
                                ? width * 0.08 : width * 0.045),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      _showCancelReasonPopUp(context,event.bookingId);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFEDEDED),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(35),
                                      ),
                                      padding: EdgeInsets.symmetric(vertical: height * 0.01),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: AppTextStyles.body(
                                        fontSize: DeviceUtils.isTablet(context)
                                            ? width * 0.027 : width * 0.036,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: width * 0.04),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      // final provider = Provider.of<GetUpcomingEventByIdprovider>(context, listen: false);
                                      // await provider.FetchMyUpcomingEventsDetailsById(widget.eventId, widget.customerId);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF29C310),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(35),
                                      ),
                                      padding: EdgeInsets.symmetric(vertical: height * 0.01),
                                      elevation: 0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          'Assets/EventPage/eventcal1.png',
                                          height: height * 0.021,
                                          width: width * 0.041,
                                          color: Colors.white,
                                        ),
                                         SizedBox(width: width * 0.01),
                                        Text(
                                          'Booked',
                                          style: AppTextStyles.body(
                                            fontSize: DeviceUtils.isTablet(context)
                                                ? width * 0.027 : width * 0.036,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else if (event.bookingStatus == "" && event.availableSeats == 0) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final provider = Provider.of<GetUpcomingEventByIdprovider>(context, listen: false);
                                      await provider.FetchMyUpcomingEventsDetailsById(widget.eventId, widget.customerId);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFEBEBEB),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      padding: EdgeInsets.symmetric(vertical: height * 0.01),
                                      elevation: 0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          'Assets/EventPage/soldout.png',
                                          width: width * 0.055,
                                          height: height * 0.027,
                                          fit: BoxFit.contain,
                                        ),
                                        SizedBox(width: width * 0.018),
                                        Text(
                                          'Sold Out',
                                          style: AppTextStyles.body(
                                            fontSize: width * 0.041,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: width * 0.06),
                                child: SizedBox(
                                  width:  DeviceUtils.isTablet(context)
                                      ? width * 0.7 : double.infinity ,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      _showCountDialog(context,mediaquery);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF2CE19),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(35),
                                      ),
                                      padding: EdgeInsets.symmetric(vertical: height * 0.01),
                                      elevation: 0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Book Now',
                                          style: AppTextStyles.body(
                                            fontSize:  DeviceUtils.isTablet(context)
                                                ? width * 0.033 : width * 0.039,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: height * 0.01),
                            ],
                          );
                        }
                      },
                    ),
                  ),
                )
              ],
            )
            ));
      }
    );
  }

  Widget _buildGuestCounter(
      Size mediaquery,
      String title,
      int count,
      int availableSeats,
      Function(int) onChange, {
        bool checkSeatLimit = false,
      }) {
    bool isTablet = DeviceUtils.isTablet(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.006),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.body(
              fontSize: isTablet ? mediaquery.width * 0.035 : mediaquery.width * 0.034,
              color: Color(0xff7E8392),
              fontWeight: FontWeight.w400,
            ),
          ),
          count == 0
              ? InkWell(
            onTap: () {
              triggerVibration();
              onChange(1);
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: mediaquery.width * 0.068, vertical: mediaquery.height * 0.0051
              ),
              decoration: BoxDecoration(
                color: const Color(0xffFFE3D4),
                border: Border.all(color: const Color(0xffF36D27), width: mediaquery.width * 0.0035),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "ADD",
                style: AppTextStyles.body(
                  color: const Color(0xffF36D27),
                  fontSize: isTablet ? mediaquery.width * 0.028 : mediaquery.width * 0.035,
                ),
              ),
            ),
          )
              : Container(
            padding: EdgeInsets.symmetric(
              horizontal: mediaquery.width * 0.0055,
              vertical: mediaquery.height * 0.0001,
            ),
            decoration: BoxDecoration(
              color: const Color(0xffFFE3D4),
              border: Border.all(color: const Color(0xffF36D27), width: mediaquery.width * 0.0035),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  onTap: () {
                    triggerVibration();
                    if (count > 1) {
                      onChange(count - 1);
                    } else {
                      onChange(0);
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.remove, color: Colors.black, size: mediaquery.width * 0.05),
                  ),
                ),
                Container(
                  width: mediaquery.width * 0.06,
                  decoration: BoxDecoration(color: const Color(0xFFFFE9DD),
                      borderRadius: BorderRadius.circular(5)
                  ),
                  child: Center(
                    child: Text(
                      '$count',
                      style: AppTextStyles.body(
                        color: const Color(0xffF36D27),
                        fontSize: isTablet ? mediaquery.width * 0.03 : null,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    triggerVibration();
                    if (!checkSeatLimit || count < availableSeats) {
                      onChange(count + 1);
                    } else {
                      ToastService.showError(context,"Guest count exceeds available seats");
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.add, color: Colors.black, size: mediaquery.width * 0.05),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  void _showCountDialog(
      BuildContext context,
      Size size, {
        int initialAdults = 0,
        int initialChildren = 0,
        int bookingId = 0,
        bool isUpdate = false,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(maxWidth: size.width)
          : null,
      barrierColor: Colors.black.withOpacity(0.5),
      isDismissible: true,
      builder: (BuildContext context) {
        final mediaQuery = MediaQuery.of(context);
        int adultsCount = initialAdults;
        int childrenCount = initialChildren;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final eventDetailProvider = Provider.of<GetUpcomingEventByIdprovider>(context, listen: false);
            int availableSeats = eventDetailProvider.getupcomingeventbyid.first.availableSeats ?? 0;

            if (isUpdate) {
              availableSeats += initialAdults;
            }

            double closeIconTop = mediaQuery.size.height * 0.66 - mediaQuery.viewInsets.bottom;

            return GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              behavior: HitTestBehavior.opaque,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: mediaQuery.size.width,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF6F6F6),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: mediaQuery.viewInsets.bottom,
                            top: mediaQuery.size.height * 0.015,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: mediaQuery.size.width * 0.9,
                                padding: EdgeInsets.symmetric(
                                  horizontal: mediaQuery.size.width * 0.06,
                                  vertical: mediaQuery.size.height * 0.01,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Number of Guests',
                                      style: AppTextStyles.body(
                                        fontSize: DeviceUtils.isTablet(context)
                                            ? mediaQuery.size.width * 0.038
                                            : mediaQuery.size.width * 0.036,
                                      ),
                                    ),
                                    SizedBox(height: mediaQuery.size.height * 0.015),
                                    _buildGuestCounter(
                                      mediaQuery.size,
                                      "Select Adults",
                                      adultsCount,
                                      availableSeats,
                                          (newVal) => setModalState(() => adultsCount = newVal),
                                      checkSeatLimit: true,
                                    ),
                                    _buildGuestCounter(
                                      mediaQuery.size,
                                      "Select Children's",
                                      childrenCount,
                                      availableSeats,
                                          (newVal) => setModalState(() => childrenCount = newVal),
                                      checkSeatLimit: false,
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                  top: mediaQuery.size.height * 0.01,
                                  left: mediaQuery.size.width * 0.06,
                                  right: mediaQuery.size.width * 0.06,
                                  bottom: mediaQuery.size.height * 0.01,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: mediaQuery.size.height * 0.0454,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final totalSelected = adultsCount;
                                      if (adultsCount == 0) {
                                        Navigator.of(context).pop();
                                        ToastService.showError(context,'At least one adult must be selected.');
                                        return;
                                      }

                                      if (totalSelected == 0) {
                                        Navigator.of(context).pop();
                                        ToastService.showError(context,'Please select the number of guests.');
                                        return;
                                      }

                                      if (adultsCount > availableSeats) {
                                        Navigator.of(context).pop();
                                        ToastService.showError(context,'Selected guests exceed available seats.');
                                        return;
                                      }

                                      final model = BookUpcomingEventModel(
                                        eventId: widget.eventId,
                                        customerId: widget.customerId,
                                        adultcount: adultsCount,
                                        childcount: childrenCount,
                                      );

                                      if (isUpdate) {
                                        final updateProvider = Provider.of<UpdateEventProvider>(context, listen: false);
                                        final success = await updateProvider.UpdateEvent(bookingId, model);
                                        if (success) {
                                          ToastService.showSuccess(context,"Booking updated successfully");
                                          await eventDetailProvider.FetchMyUpcomingEventsDetailsById(widget.eventId, widget.customerId);
                                          final provider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
                                          await provider.FetchMyUpcomingEventsDetails(widget.customerId);
                                          Navigator.of(context).pop();
                                        } else {
                                          ToastService.showError(context,"Update failed. Try again.");
                                        }
                                      } else {
                                        final bookProvider = Provider.of<BookUpcomingEventsProvider>(context, listen: false);
                                        final bookingData = await bookProvider.bookUpcomingEvents(model);
                                        if (bookingData != null) {
                                          ToastService.showSuccess(context,'Event booked successfully!');
                                          await eventDetailProvider.FetchMyUpcomingEventsDetailsById(widget.eventId, widget.customerId);
                                          setState(() {
                                            isBooked = true;
                                          });
                                          final provider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
                                          await provider.FetchMyUpcomingEventsDetails(widget.customerId);
                                          Navigator.of(context).pop();
                                        } else {
                                          ToastService.showError(context,'Booking failed. Try again.');
                                        }
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF2CE19),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        vertical: mediaQuery.size.height * 0.012,
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      'Confirm',
                                      style: AppTextStyles.body(
                                        fontSize: DeviceUtils.isTablet(context)
                                            ? mediaQuery.size.width * 0.034
                                            : mediaQuery.size.width * 0.038,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: mediaQuery.size.height * 0.01),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: closeIconTop,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: mediaQuery.size.width * 0.12,
                        height: mediaQuery.size.height * 0.07,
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
                          size: mediaQuery.size.width * 0.06,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  void _showCancelReasonPopUp(BuildContext context, int bookingid) {
    final mediaquery = MediaQuery.of(context).size;
    final TextEditingController reasonController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
          maxWidth:mediaquery.width
      )
          : null,
      builder: (BuildContext context) {
        final viewInsets = MediaQuery.of(context).viewInsets.bottom;

        return LayoutBuilder(
          builder: (context, constraints) {
            double closeIconTop =
                mediaquery.height * 0.61 - viewInsets;

            return GestureDetector(
              onTap: () => Navigator.of(context).pop(),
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
                        padding: EdgeInsets.only(
                          left: mediaquery.width * 0.06,
                          right: mediaquery.width * 0.06,
                          top: mediaquery.height * 0.01,
                          bottom: DeviceUtils.isTablet(context) ? viewInsets + 25 : viewInsets + 1,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                          BorderRadius.vertical(top: Radius.circular(25.0)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                "Reason",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: DeviceUtils.isTablet(context)
                                      ? mediaquery.width * 0.037 : mediaquery.width * 0.045,
                                ),
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.01),
                            Text(
                              "Enter the Reason",
                              style: AppTextStyles.body(
                                fontWeight: FontWeight.w600,
                                fontSize: DeviceUtils.isTablet(context)
                                    ? mediaquery.width * 0.032 : mediaquery.width * 0.036,
                                color: const Color(0xff4A505B),
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.005),
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F3F3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                controller: reasonController,
                                maxLines: 3,
                                style: AppTextStyles.body(
                                  fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.028 : mediaquery.width * 0.032,fontWeight: FontWeight.w400
                                ),
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.all(12),
                                  hintText:
                                  "Enter the Reason for Cancelling Your Event Booking",
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.014),
                            Container(
                              padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:5,right: DeviceUtils.isTablet(context) ?  180:5),
                              width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                              height: mediaquery.height * 0.0474,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final reason = reasonController.text.trim();

                                  if (reason.isEmpty) {
                                    FocusScope.of(context).unfocus();
                                    await Future.delayed(const Duration(milliseconds: 200));
                                    ToastService.showError(context,
                                        'Please enter a reason for cancellation.');
                                    return;
                                  }

                                  final cancelModel = CancelEventModel(reason: reason);
                                  try {
                                    final cancelProvider = Provider.of<CancelEventProvider>(context, listen: false);
                                    bool isCancelled = await cancelProvider.CancelEvent(bookingid, cancelModel);

                                    if (isCancelled) {
                                      final upcomingEventProvider = Provider.of<GetUpcomingEventByIdprovider>(context, listen: false);
                                      await upcomingEventProvider.FetchMyUpcomingEventsDetailsById(widget.eventId, widget.customerId);
                                      setState(() {
                                        isBooked = false;
                                      });
                                      ToastService.showSuccess(context,'Booking cancelled successfully!');
                                      final provider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
                                      await provider.FetchMyUpcomingEventsDetails(widget.customerId);
                                      Navigator.of(context).pop();
                                    } else {
                                      ToastService.showError(context,'Failed to cancel the booking.');
                                    }
                                  } catch (e) {
                                    ToastService.showError(context,'An error occurred while cancelling.');
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFCE30),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(35),
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.004),
                                  elevation: 0,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Submit',
                                      style: AppTextStyles.body(
                                        fontSize:DeviceUtils.isTablet(context) ? mediaquery.width*0.020:mediaquery.width * 0.038,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.01),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: closeIconTop,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: mediaquery.width * 0.12,
                        height: mediaquery.height * 0.07,
                        decoration: const BoxDecoration(
                          color: Color(0xff484640),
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
      },
    );
  }

}
