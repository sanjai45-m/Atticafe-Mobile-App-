import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../Model/CategoryModel/cart_map_model.dart';
import '../../Model/EventPageModel/cancel_event_model.dart';
import '../../Model/EventPageModel/create_event_model.dart';
import '../../Model/EventPageModel/event_products_add_model.dart';
import '../../Model/EventPageModel/get_created_events_model.dart';
import '../../Model/OrderDetailsModel/order_summary_model.dart';
import '../../Provider/EventPageProvider/create_event_provider.dart';
import '../../Provider/EventPageProvider/delete_customer_event_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../app_imports.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../CategoryPage/category_page.dart';
import 'event_home_page.dart';

class EventSummaryPage extends StatefulWidget {
  final int customereventId;
  final String? customerid;
  const EventSummaryPage({super.key, required this.customereventId,this.customerid});

  @override
  _EventSummaryPageState createState() => _EventSummaryPageState();
}

class _EventSummaryPageState extends State<EventSummaryPage> {

  bool isDineInSelected = true;
  bool isDownloading = false;
  late Map<int, SelectedProductData> eventProducts = {};

  

  String formatAddress(CreatedEventsModel address) {
    return [
      address.building,
      address.street,
      address.area,
      address.place,
      address.district,
      address.state,
      address.pincode
    ].where((field) => field.isNotEmpty).join(', ');
  }

  String formatDate(String orderDate) {
    final parsedDate = DateTime.parse(orderDate);
    final formattedDate = DateFormat("MMM d, y").format(parsedDate);
    final formattedTime = DateFormat("h:mm a").format(parsedDate);
    return "$formattedDate | $formattedTime";
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<GetCustomereventByid>(context, listen: false).getCustomerEventById(widget.customereventId);
    });
  }


  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;


    final createdEventsProvider = Provider.of<GetCustomereventByid>(context);
    final events = createdEventsProvider.getcustomereventbyid;
    final isLoading = createdEventsProvider.isLoading;
    String status = events.isNotEmpty
        ? (events.first.approvalStatus)
        : 'unknown';

    return WillPopScope( onWillPop: () async {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const EventsHomeScreen(initialTabIndex: 1,)),
            (route) => false,
      );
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
              style:AppTextStyles.title(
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
              onPressed: () => Navigator.pushAndRemoveUntil(context,
                MaterialPageRoute(builder: (context) => const EventsHomeScreen(initialTabIndex: 1,)),
                    (route) => false,
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            Container(
              color: Colors.white,
              height: MediaQuery.of(context).size.height,
              child: isLoading
                  ? buildCustomCircularProgressIndicator()
                  : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
                      child: Text(
                        "Event Details",
                        style: AppTextStyles.body(
                          fontSize: DeviceUtils.isTablet(context) ?  width * 0.03 : width * 0.037,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.0001),
                    _buildEventSummaryCard(mediaquery, events.first),
                    SizedBox(height: height * 0.01),
                    if (events.first.products != null &&
                        events.first.products!.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(left: width * 0.05),
                            child: Text(
                              'Items Added',
                              style: AppTextStyles.title(
                                fontSize: DeviceUtils.isTablet(context) ?  width * 0.03 : width * 0.037,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: height * 0.005),
                          _singleCardWithMultipleItems(context, events.first),
                          SizedBox(height: height * 0.005),
                          Padding(
                            padding: EdgeInsets.only(left: width * 0.045),
                            child: Text(
                              'Bill Details',
                              style: AppTextStyles.title(
                                fontSize: DeviceUtils.isTablet(context) ?  width * 0.03 : width * 0.037,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          _billDetails(context, mediaquery, events.first),
                          Padding( padding: EdgeInsets.only(bottom:height * 0.1))
                        ],
                      )
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomButtons(status, height, width),
            ),
          ],
        )));
  }

  Widget _buildEventSummaryCard(Size mediaQuery, CreatedEventsModel event) {
    String status = event.approvalStatus;
    String formatTime(String rawTime) {
      final time = DateFormat("HH:mm:ss").parse(rawTime);
      return DateFormat("h:mm a").format(time);
    }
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                    Baseurl.Apiurl + event.image,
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
                          event.eventType,
                          style: AppTextStyles.body(
                            fontSize: DeviceUtils.isTablet(context) ? mediaQuery.width * 0.035 : mediaQuery.width * 0.037,
                            fontWeight: FontWeight.w600,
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
                            SizedBox(width: mediaQuery.width*0.01,),
                            Text(
                              "Adults: ${event.adultCount ?? 0}",
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context) ?
                                mediaQuery.width * 0.027 : mediaQuery.width * 0.03,
                                fontWeight: FontWeight.w500,color:  Colors.black54
                              ),
                            ),
                            SizedBox(width:mediaQuery.width*0.02,),
                            Image.asset(
                              "Assets/EventPage/pp.png",
                              height: mediaQuery.height * 0.017,
                              width: mediaQuery.width * 0.047,
                            ),
                            SizedBox(width:  mediaQuery.width*0.01,),
                            Text(
                              "Children’s: ${event.childCount ?? 0}",
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context) ?
                                mediaQuery.width * 0.027 : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black54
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
                            SizedBox(width:  mediaQuery.width*0.01,),
                            Text(
                              DateFormat('dd-MM-yyyy').format(DateTime.parse(event.eventDate)),
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context) ?
                                mediaQuery.width * 0.027 : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black54
                              ),
                            ),
                            SizedBox(width:  mediaQuery.width*0.02,),
                            Image.asset(
                              "Assets/EventPage/eventmappin.png",
                              height: mediaQuery.height * 0.017,
                              width: mediaQuery.width * 0.047,
                            ),
                            SizedBox(width:  mediaQuery.width*0.01,),
                            Text(
                              formatTime(event.slot),
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context) ?
                                mediaQuery.width * 0.027 : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black54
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
                            SizedBox(width:  mediaQuery.width*0.01,),
                            Expanded(
                              child: Text(
                                formatAddress(event).trim(),
                                style: AppTextStyles.body(
                                  fontSize: DeviceUtils.isTablet(context) ?
                                  mediaQuery.width * 0.027 : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black45
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            if (status.toLowerCase() == "rejected") ...[
              Padding(
                padding:  EdgeInsets.only(top: mediaQuery.height * 0.001,left: mediaQuery.width * 0.02,right: mediaQuery.width * 0.02),
                child: Container(
                  width: mediaQuery.width * 0.85,
                  padding: EdgeInsets.all(mediaQuery.width * 0.03),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5E0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Rejected Reason",
                        style: AppTextStyles.body(
                          fontSize: mediaQuery.width * 0.036,
                          fontWeight: FontWeight.bold,

                        ),
                      ),
                      SizedBox(height: mediaQuery.height * 0.005),
                      Text(
                        event.reason!,
                        style: AppTextStyles.body(
                          fontSize: mediaQuery.width * 0.032,fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: mediaQuery.height * 0.01,)
          ],
        ),

      ),

    );
  }

  Widget _singleCardWithMultipleItems(BuildContext context, CreatedEventsModel event) {
    final mediaquery = MediaQuery.of(context).size;
    final List<productdetails> products = event.products ?? [];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mediaquery.width * 0.04),
      child: Container(
        margin: EdgeInsets.only(bottom: mediaquery.height * 0.015),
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
        child: Padding(
          padding: EdgeInsets.all(mediaquery.width * 0.02),
          child: Column(
            children: products.map((product) {
              final hasDiscount = product.discountDetails != null && product.discountDetails!.isNotEmpty;

              final discount = hasDiscount ? product.discountDetails!.first : null;


              return _productItem(
                product.productId,
                product.productName,
                product.productPrice,
                product.productQuantity,
                isVeg: product.isVeg,
                discountPrice: discount?.discountPrice,
                isPercentage: discount?.isPercentage,
                percentage: discount?.percentage.toStringAsFixed(0) ,
                discountAmount: discount?.amount.toStringAsFixed(0),
              );

            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _productItem(
      int productId,
      String title,
      double price,
      int quantity, {
        bool isVeg = true,
        double? discountPrice,
        bool? isPercentage,
        String? percentage,
        String? discountAmount,
      }) {
    final mediaquery = MediaQuery.of(context).size;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: DeviceUtils.isTablet(context) ?
              mediaquery.height * 0.006 : mediaquery.height * 0.0001,  left: mediaquery.width * 0.01,),
              child: Image.asset(
                isVeg
                    ? 'Assets/CategoryPage/veg.png' : 'Assets/CategoryPage/nonveg.png',
                width: DeviceUtils.isTablet(context) ? mediaquery.width * 0.02 : mediaquery.width * 0.033,
                height: DeviceUtils.isTablet(context) ? mediaquery.height * 0.02 : mediaquery.height * 0.033,
              ),
            ),
            SizedBox(width: mediaquery.width * 0.017),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Padding(
                        padding:  EdgeInsets.symmetric(vertical: mediaquery.height*0.006),
                        child: Text(  '$title x $quantity', style: AppTextStyles.body(
                          fontWeight: FontWeight.w500,
                          fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.024 : mediaquery.width * 0.03,
                        ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding:  EdgeInsets.symmetric(vertical: mediaquery.height*0.0001),
                  child: Row(
                    children: [
                      if (discountPrice != null && discountPrice > 0)
                        Text(
                          '₹ ${(price * quantity).toStringAsFixed(2)}',
                          style: AppTextStyles.body(
                            color: const Color(0xff7C7E8C),
                            fontWeight: FontWeight.w600,
                            fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.0215 : mediaquery.width * 0.028,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      SizedBox(width: discountPrice != null ? mediaquery.width * 0.01 : 0),
                      Text(
                        '₹ ${discountPrice != null
                            ? (discountPrice * quantity).toStringAsFixed(2)
                            : (price * quantity).toStringAsFixed(2)}'
                            ' ${discountPrice != null
                            ? (isPercentage == true ? "(${percentage}% OFF)" : "(₹${discountAmount} OFF)")
                            : ""}',
                        style: AppTextStyles.body(
                          color: const Color(0xff00AA5B),
                          fontWeight: FontWeight.w600,
                          fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.024 : mediaquery.width * 0.032,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _billDetails(BuildContext context, Size mediaquery,CreatedEventsModel event) {
    final double subtotal = event.subTotal ?? 0.0;
    final double gst = event.gst ?? 0.0;
    final double total = event.total ?? 0.0;
    final double sgst = event.gstDetail?.sgstPercentage ?? 0.0;
    final double cgst = event.gstDetail?.cgstPercentage ?? 0.0;
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: mediaquery.width * 0.04,
        vertical: mediaquery.height * 0.005,
      ),
      padding: EdgeInsets.only(
          top: mediaquery.height * 0.015,
          bottom: mediaquery.height * 0.01,
          left: mediaquery.width * 0.025,
          right: mediaquery.width * 0.025),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 0.5,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _billRow(mediaquery, 'Subtotal', '₹ ${subtotal.toStringAsFixed(2)}'),
          SizedBox(height: mediaquery.height * 0.007),
            ...[
              _billRow(
                mediaquery,
                'GST (SGST ${sgst.toStringAsFixed(0)}% + CGST ${cgst.toStringAsFixed(0)}%)',
                '₹ ${gst.toStringAsFixed(2)}',
                color:  Colors.black,  fontSize: mediaquery.width * 0.031,),

              SizedBox(height: mediaquery.height * 0.005),
            ],

          Padding(
            padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.01),
            child: _dashedDivider(),
          ),
          _billRow(mediaquery,'Total Amount',
              '₹ ${total.toStringAsFixed(2)}', isBold: true,fontSize: mediaquery.width * 0.035),
        ],
      ),
    );
  }

  Widget _billRow(Size mediaquery, String label, String value,
      {bool isBold = false,Color? color,double? fontSize}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.body(
            fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.024 : (fontSize ?? mediaquery.width * 0.032),
            color: color ?? const Color(0xFF383A3E),
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.body(
            fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.028 :
            (fontSize ?? (isBold ? mediaquery.width * 0.04 : mediaquery.width * 0.032)),
            color: isBold ? Colors.black : const Color(0xFF383A3E),
            fontWeight: isBold ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _dashedDivider() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 12.0;
        const dashSpace = 8.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.grey.shade300),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildBottomButtons(String status, double height, double width) {
    switch (status.toLowerCase()) {
      case 'approved':
        return _buildCancelAndBooked(height, width);
      case 'pending':
        return _buildCancelAndPending(height, width);
      case 'rejected':
        return _buildRejectedOnly(height, width);
      default:
        return _buildCancelAndBooked(height, width);
    }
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
                          bottom: viewInsets + 1,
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
                                  fontSize: mediaquery.width * 0.045,
                                ),
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.01),
                            Text(
                              "Enter the Reason",
                              style: AppTextStyles.body(
                                fontWeight: FontWeight.w600,
                                fontSize: mediaquery.width * 0.036,
                                color: const Color(0xff4A505B),
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.01),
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
                                  fontSize: mediaquery.width * 0.032,fontWeight: FontWeight.w500,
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
                                    ToastService.showError(context,'Please enter a reason for cancellation.');
                                    return;
                                  }

                                  final cancelModel = CancelEventModel(reason: reason);

                                  try {
                                    final cancelProvider = Provider.of<DeleteCustomerEventProvider>(context, listen: false);
                                    bool isCancelled = await cancelProvider.DeleteEvent(bookingid, cancelModel);

                                    if (isCancelled) {
                                      Provider.of<GetCreatedEvents>(context, listen: false).fetchCreatedEventsDetails(int.parse(widget.customerid!));
                                      Navigator.pushAndRemoveUntil(context,
                                        MaterialPageRoute(builder: (context) => const EventsHomeScreen(initialTabIndex: 1,)), (route) => false,
                                      );
                                      ToastService.showSuccess(context,'Customer Event Booking cancelled successfully!');
                                    } else {
                                      ToastService.showError(context,
                                          'Failed to cancel the Customer Event Booking.');
                                    }
                                  } catch (e) {
                                    ToastService.showError(context,
                                        'An error occurred while cancelling.');
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFCE30),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(35),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: mediaquery.height * 0.004),
                                  elevation: 0,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Submit',
                                      style: AppTextStyles.body(
                                        fontSize: mediaquery.width * 0.038,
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
      },
    );
  }

  Widget _buildCancelAndBooked(double height, double width) {
    return Container(
      height: Platform.isIOS ? height * 0.099 :height * 0.08,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
      child: Row(
        children: [
          _buildCancelButton(height, width),
          SizedBox(width: width * 0.04),
          Expanded(
            child: ElevatedButton(
              onPressed: () {},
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
                    height: height * 0.02,
                    width: height * 0.02,
                    color: Colors.white,
                  ),
                  SizedBox(width: width * 0.02),
                  Text(
                    'Approved',
                    style: AppTextStyles.body(
                      fontSize: DeviceUtils.isTablet(context) ? width * 0.032 : width * 0.036,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCancelAndPending(double height, double width) {
    return Container(
      height: Platform.isIOS ? height * 0.099 :height * 0.08,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
      child: Row(
        children: [
          _buildCancelButton(height, width),
          SizedBox(width: width * 0.04),
          Expanded(
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF36D27),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(35),
                ),
                padding: EdgeInsets.symmetric(vertical: DeviceUtils.isTablet(context) ? height * 0.01 : height * 0.01),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'Assets/EventPage/eventtime1.png',
                    height: height * 0.02,
                    width: height * 0.02,
                    color: Colors.white,
                  ),
                   SizedBox(width: width * 0.02),
                  Text(
                    'Pending',
                    style: AppTextStyles.body(
                      fontSize: DeviceUtils.isTablet(context) ? width * 0.03 : width * 0.036,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRejectedOnly(double height, double width) {
    return Container(
      height: Platform.isIOS ? height * 0.099 :height * 0.08,
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: width * 0.06),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF02828),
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
                    'Assets/EventPage/r.png',
                    height: height * 0.02,
                    width: height * 0.02,
                    color: Colors.white,
                  ),
                  SizedBox(width: width * 0.02),
                  Text(
                    'Rejected',
                    style: AppTextStyles.body(
                      fontSize: DeviceUtils.isTablet(context) ? width * 0.03 : width * 0.036,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCancelButton(double height, double width) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          _showCancelReasonPopUp(context,widget.customereventId);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEDEDED),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
          padding: EdgeInsets.symmetric(vertical: DeviceUtils.isTablet(context) ? height * 0.01 : height * 0.01),
          elevation: 0,
        ),
        child: Text(
          'Cancel',
          style: AppTextStyles.body(
            fontSize: DeviceUtils.isTablet(context) ? width * 0.03 : width * 0.036,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

}
