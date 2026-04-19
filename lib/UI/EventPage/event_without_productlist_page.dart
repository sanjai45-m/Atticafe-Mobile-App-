import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../Model/CategoryModel/cart_map_model.dart';
import '../../Model/EventPageModel/create_event_model.dart';
import '../../Model/EventPageModel/event_products_add_model.dart';
import '../../Model/OrderDetailsModel/order_summary_model.dart';
import '../../Provider/EventPageProvider/create_event_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../app_imports.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../CategoryPage/category_page.dart';
import 'create_event_page.dart';
import 'event_home_page.dart';

class EventWithoutProductListPage extends StatefulWidget {
  final int customerid;
  final String eventType;
  final int storeId;
  final String eventDate;
  final int slotId;
  final int adultCount;
  final int childCount;
  final String storeAddress;
  final String slotTime;
  final String image;

  const EventWithoutProductListPage(
      {super.key,
      required this.customerid,
      required this.eventType,
      required this.storeId,
      required this.eventDate,
      required this.slotId,
      required this.adultCount,
      required this.childCount,
      required this.storeAddress,
      required this.slotTime,
      required this.image});

  @override
  _EventWithoutProductListPageState createState() =>
      _EventWithoutProductListPageState();
}

class _EventWithoutProductListPageState
    extends State<EventWithoutProductListPage> {
  bool isDineInSelected = true;
  bool isDownloading = false;
  late Map<int, SelectedProductData> eventProducts;

  String formatDate(String orderDate) {
    final parsedDate = DateTime.parse(orderDate);
    final formattedDate = DateFormat("MMM d, y").format(parsedDate);
    final formattedTime = DateFormat("h:mm a").format(parsedDate);
    return "$formattedDate | $formattedTime";
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GetGstProvider>(context, listen: false).fetchGstDetails();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return WillPopScope(
        onWillPop: () async {
          Navigator.pop(context, true);
          return false;
        },
        child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Transform.translate(
                offset: const Offset(-12, 0),
                child: Text(
                  "Event Summary",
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
                  onPressed:  () => Navigator.pop(context, true),
                ),
              ),
            ),
            body: Stack(
              children: [
                Container(
                  color: Colors.white,
                  height: MediaQuery.of(context).size.height,
                  child: SingleChildScrollView(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: width * 0.07),
                        child: Text(
                          "Event Details",
                          style: AppTextStyles.title(
                            fontSize: DeviceUtils.isTablet(context)
                                ? width * 0.03 : width * 0.037,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.0001),
                      _buildEventSummaryCard(mediaquery),
                    ],
                  )),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'Assets/EventPage/nosummary.png',
                        width: width * 0.5,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: height * 0.001),
                      Text(
                        'No items added to this event yet!',
                        style: AppTextStyles.body(
                            fontSize: width * 0.038,
                            fontWeight: FontWeight.w500,
                            color: Color(0xff383A3E)),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildCancelAndReserve(height, width),
                ),
              ],
            )));
  }

  Widget _buildCancelAndReserve(double height, double width) {
    return Container(
      height: Platform.isIOS ? height * 0.099 : height * 0.08,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
      child: Row(
        children: [
          _buildCancelButton(height, width),
          SizedBox(width: width * 0.04),
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                final event = CreateEventModel(
                  eventType: widget.eventType,
                  storeId: widget.storeId,
                  eventDate: widget.eventDate,
                  adultCount: widget.adultCount,
                  childCount: widget.childCount,
                  slotId: widget.slotId,
                );

                final provider =
                    Provider.of<CreateEventProvider>(context, listen: false);
                final success = await provider.CreateEnquiry(event);

                if (success) {
                  final refreshProvider =
                      Provider.of<GetCreatedEvents>(context, listen: false);
                  await refreshProvider
                      .fetchCreatedEventsDetails(widget.customerid);
                  ToastService.showSuccess(context,"Event Created Successfully");
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            const EventsHomeScreen(initialTabIndex: 1)),
                    (route) => false,
                  );
                }
                ;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFCE30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(35),
                ),
                padding: EdgeInsets.symmetric(
                    vertical: DeviceUtils.isTablet(context)
                        ? height * 0.01
                        : height * 0.01),
                elevation: 0,
              ),
              child: Text(
                'Reserve',
                style: AppTextStyles.body(
                  fontSize: DeviceUtils.isTablet(context)
                      ? width * 0.032
                      : width * 0.037,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelButton(double height, double width) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEDEDED),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
          padding: EdgeInsets.symmetric(
              vertical: DeviceUtils.isTablet(context)
                  ? height * 0.01
                  : height * 0.01),
          elevation: 0,
        ),
        child: Text(
          'Cancel',
          style: AppTextStyles.body(
            fontSize: DeviceUtils.isTablet(context)
                ? width * 0.027 : width * 0.037,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildEventSummaryCard(Size mediaQuery) {
    return Padding(
        padding: EdgeInsets.symmetric(
          vertical: mediaQuery.height * 0.003,
          horizontal: mediaQuery.width * 0.04,
        ),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(7),
          ),
          elevation: 7,
          shadowColor: Colors.white.withOpacity(0.5),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(mediaQuery.width * 0.02),
                child: Stack(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            Baseurl.imageurl + widget.image!,
                            height: mediaQuery.height * 0.09,
                            width: mediaQuery.width * 0.2,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: mediaQuery.width * 0.03),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${widget.eventType}',
                                style: AppTextStyles.body(
                                  fontSize: DeviceUtils.isTablet(context)
                                      ? mediaQuery.width * 0.035
                                      : mediaQuery.width * 0.037,fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: mediaQuery.height * 0.005),
                              Row(
                                children: [
                                  Image.asset(
                                    "Assets/EventPage/p.png",
                                    height: mediaQuery.height * 0.017,
                                    width: mediaQuery.width * 0.047,
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.01),
                                  Text(
                                    "Adults : ${widget.adultCount}",
                                    style: AppTextStyles.body(
                                      fontSize: DeviceUtils.isTablet(context)
                                          ? mediaQuery.width * 0.027
                                          : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black54
                                    ),
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.02),
                                  Image.asset(
                                    "Assets/EventPage/pp.png",
                                    height: mediaQuery.height * 0.017,
                                    width: mediaQuery.width * 0.047,
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.01),
                                  Text(
                                    "Children’s : ${widget.childCount}",
                                    style: AppTextStyles.body(
                                      fontSize: DeviceUtils.isTablet(context)
                                          ? mediaQuery.width * 0.027
                                          : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black54
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: mediaQuery.height * 0.006),
                              Row(
                                children: [
                                  Image.asset(
                                    "Assets/EventPage/eventcal1.png",
                                    height: mediaQuery.height * 0.017,
                                    width: mediaQuery.width * 0.047,
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.01),
                                  Text(
                                    '${DateFormat('EEEE dd, yyyy').format(DateTime.parse(widget.eventDate!))}',
                                    style: AppTextStyles.body(
                                      fontSize: DeviceUtils.isTablet(context)
                                          ? mediaQuery.width * 0.027
                                          : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black54
                                    ),
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.02),
                                  Image.asset(
                                    "Assets/EventPage/eventmappin.png",
                                    height: mediaQuery.height * 0.017,
                                    width: mediaQuery.width * 0.047,
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.01),
                                  Text(
                                    "${widget.slotTime}",
                                    style: AppTextStyles.body(
                                      fontSize: DeviceUtils.isTablet(context)
                                          ? mediaQuery.width * 0.027
                                          : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black54
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: mediaQuery.height * 0.006),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Image.asset(
                                    "Assets/EventPage/eventtime1.png",
                                    height: mediaQuery.height * 0.017,
                                    width: mediaQuery.width * 0.047,
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.009),
                                  Expanded(
                                    child: Text(
                                      "${widget.storeAddress.trim()}",
                                      style: AppTextStyles.body(
                                        fontSize: DeviceUtils.isTablet(context)
                                            ? mediaQuery.width * 0.027
                                            : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color: Colors.black45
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
                    Positioned(
                      top: 0,
                      right: 0,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Image.asset(
                          'Assets/edit.png',
                          height: mediaQuery.width * 0.065,
                          width: mediaQuery.width * 0.065,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
