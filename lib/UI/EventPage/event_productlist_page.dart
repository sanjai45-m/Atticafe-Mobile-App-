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

class EventProductListPage extends StatefulWidget {
  final String? event;
  final Map<int, SelectedProductData> eventProducts;
  final String? eventType;
  final int? storeId;
  final String? eventDate;
  final int? slotId;
  final int? adultCount;
  final int? childCount;
  final String? storeAddress;
  final String? slotTime;
  final bool? isgst;
  final String? image;

  const EventProductListPage(
      {super.key,
      this.event,
      required this.eventProducts,
      this.eventType,
      this.storeId,
      this.eventDate,
      this.slotId,
      this.adultCount,
      this.childCount,
      this.storeAddress,
      this.slotTime,
      this.isgst,
      this.image});

  @override
  _EventProductListPageState createState() => _EventProductListPageState();
}

class _EventProductListPageState extends State<EventProductListPage> {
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
    eventProducts = widget.eventProducts;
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
                  onPressed: () => Navigator.pop(context),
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
                                ? width * 0.03
                                : width * 0.037,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.0001),
                      _buildEventSummaryCard(mediaquery),
                      if (eventProducts.isNotEmpty) ...[
                        Padding(
                          padding: EdgeInsets.only(left: width * 0.04),
                          child: Text(
                            'Items Added',
                            style: AppTextStyles.title(
                              fontSize: DeviceUtils.isTablet(context)
                                  ? width * 0.03
                                  : width * 0.038,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        _singleCardWithMultipleItems(context),
                        Padding(
                          padding: EdgeInsets.only(left: width * 0.045),
                          child: Text(
                            'Bill Details',
                            style: AppTextStyles.title(
                              fontSize: DeviceUtils.isTablet(context)
                                  ? width * 0.03
                                  : width * 0.038,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _billDetails(context, mediaquery),
                        Padding(padding: EdgeInsets.only(bottom: height * 0.1))
                      ]
                    ],
                  )),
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
                final bill = _calculateBill();
                final subTotal = bill['subtotal']!;
                final gst = bill['gst']!;
                final getGstProvider =
                    Provider.of<GetGstProvider>(context, listen: false);
                final gstDetails = getGstProvider.getallgst.first;

                final selectedProducts = eventProducts.entries.map((entry) {
                  return SelectEventProducts(
                    productID: entry.key,
                    quantity: entry.value.quantity,
                    productPrice: entry.value.price,
                    discountPrice: entry.value.discountedPrice ?? 0.0,
                    DiscountPercentage: entry.value.percentage != null
                        ? entry.value.percentage!.replaceAll('%', '')
                        : '0',
                    Amount: entry.value.amount ?? 0.0,
                    IsPercentage: entry.value.isPercentage!,
                  );
                }).toList();

                final event = CreateEventModel(
                  eventType: widget.eventType!,
                  storeId: widget.storeId!,
                  eventDate: widget.eventDate!,
                  adultCount: widget.adultCount!,
                  childCount: widget.childCount!,
                  slotId: widget.slotId!,
                  cgstPercentage: gstDetails.cgst.replaceAll('%', ''),
                  sgstPercentage: gstDetails.cgst.replaceAll('%', ''),
                  products: selectedProducts,
                  subTotal: subTotal,
                  gst: gst,
                );

                final provider =
                    Provider.of<CreateEventProvider>(context, listen: false);
                final success = await provider.CreateEnquiry(event);

                if (success) {
                  ToastService.showSuccess(context,"Event Created Successfully");
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            const EventsHomeScreen(initialTabIndex: 1)),
                    (route) => false,
                  );
                }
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
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const CreateEventScreen()),
            (route) => false,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEDEDED),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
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
            fontSize:
                DeviceUtils.isTablet(context) ? width * 0.032 : width * 0.037,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEventSummaryCard(Size mediaQuery) {
    String status = 'unknown';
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
                                  '${DateFormat('dd-MM-yyyy').format(DateTime.parse(widget.eventDate!))}',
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
                                    "${widget.storeAddress?.trim()}",
                                    style: AppTextStyles.body(
                                      fontSize: DeviceUtils.isTablet(context)
                                          ? mediaQuery.width * 0.027
                                          : mediaQuery.width * 0.03,fontWeight: FontWeight.w500,color:  Colors.black45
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
                  Positioned(
                    top: 0,
                    right: 0,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);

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
      ),
    );
  }

  Widget _singleCardWithMultipleItems(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final List<SelectedProductData> products = eventProducts.values.toList();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mediaquery.width * 0.03),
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
          padding: EdgeInsets.all(mediaquery.width * 0.024),
          child: Column(
            children: products.map((product) {
              return _productItem(
                product.productId,
                product.productName,
                product.price,
                product.quantity,
                product.stockQuantity,
                isVeg: product.isVeg,
                discountPrice: product.discountedPrice,
                isPercentage: product.isPercentage,
                percentage: product.percentage,
                discountAmount: product.amount?.toStringAsFixed(0),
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
    int quantity,
    int stockQuantity, {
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
              padding: EdgeInsets.only(
                top: DeviceUtils.isTablet(context)
                    ? mediaquery.height * 0.006
                    : mediaquery.height * 0.001,
                left: mediaquery.width * 0.01,
              ),
              child: Image.asset(
                isVeg
                    ? 'Assets/CategoryPage/veg.png'
                    : 'Assets/CategoryPage/nonveg.png',
                width: DeviceUtils.isTablet(context)
                    ? mediaquery.width * 0.020
                    : mediaquery.width * 0.033,
                height: DeviceUtils.isTablet(context)
                    ? mediaquery.height * 0.020
                    : mediaquery.height * 0.033,
              ),
            ),
            SizedBox(width: mediaquery.width * 0.017),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AppTextStyles.body(
                            fontWeight: FontWeight.w500,
                            fontSize: DeviceUtils.isTablet(context)
                                ? mediaquery.width * 0.024
                                : mediaquery.width * 0.03,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (stockQuantity == 0 || stockQuantity < quantity)
                        Row(
                          children: [
                            Text(
                              'Out of Stock',
                              style: AppTextStyles.body(
                                color: Colors.red,
                                fontSize: mediaquery.width * 0.03,fontWeight: FontWeight.w500,
                              ),
                            ),
                            InkWell(
                              child: Padding(
                                padding: EdgeInsets.only(left: mediaquery.width * 0.01,right: mediaquery.width * 0.02),
                                child:  Icon(Icons.cancel,size: mediaquery.width * 0.055,),
                              ),
                              onTap: () async {},
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            GestureDetector(
                              onTap: quantity > 0
                                  ? () {
                                      triggerVibration();
                                      setState(() {
                                        final updatedQty = quantity - 1;
                                        if (updatedQty > 0) {
                                          eventProducts.update(
                                              productId,
                                              (existing) => existing.copyWith(
                                                  quantity: updatedQty));
                                        } else {
                                          eventProducts.remove(productId);
                                        }
                                      });
                                    }
                                  : null,
                              child: Padding(
                                padding: EdgeInsets.only(
                                    left: mediaquery.width * 0.02),
                                child: Image.asset(
                                  'Assets/decrement.png',
                                  width: DeviceUtils.isTablet(context)
                                      ? mediaquery.width * 0.048
                                      : mediaquery.width * 0.055,
                                  height: DeviceUtils.isTablet(context)
                                      ? mediaquery.height * 0.023
                                      : mediaquery.height * 0.03,
                                ),
                              ),
                            ),
                            SizedBox(width: mediaquery.width * 0.02),
                            SizedBox(
                              width: mediaquery.width * 0.06,
                              child: Center(
                                child: Text(
                                  '$quantity',
                                  style: AppTextStyles.body(fontWeight: FontWeight.w500,
                                      fontSize: DeviceUtils.isTablet(context)
                                          ? mediaquery.width * 0.029
                                          : mediaquery.width * 0.035),
                                ),
                              ),
                            ),
                            SizedBox(width: mediaquery.width * 0.02),
                            InkWell(
                              onTap: quantity < stockQuantity
                                  ? () {
                                      triggerVibration();
                                      setState(() {
                                        final updatedQty = quantity + 1;
                                        eventProducts.update(
                                            productId,
                                            (existing) => existing.copyWith(
                                                quantity: updatedQty));
                                      });
                                    }
                                  : null,
                              child: Padding(
                                padding: EdgeInsets.only(
                                    right: mediaquery.width * 0.02),
                                child: Image.asset(
                                  'Assets/increment.png',
                                  width: DeviceUtils.isTablet(context)
                                      ? mediaquery.width * 0.048
                                      : mediaquery.width * 0.055,
                                  height: DeviceUtils.isTablet(context)
                                      ? mediaquery.height * 0.023
                                      : mediaquery.height * 0.03,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      if (discountPrice != null && discountPrice > 0)
                        Text(
                          '₹ ${(price * quantity).toStringAsFixed(2)}',
                          style: AppTextStyles.body(
                            color: const  Color(0xff7C7E8C),
                            fontWeight: FontWeight.w600,
                            fontSize: DeviceUtils.isTablet(context)
                                ? mediaquery.width * 0.015
                                : mediaquery.width * 0.028,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      SizedBox(
                          width: discountPrice != null
                              ? mediaquery.width * 0.01
                              : 0),
                      Text(
                        '₹ ${discountPrice != null ? (discountPrice * quantity).toStringAsFixed(2) : (price * quantity).toStringAsFixed(2)}'
                        ' ${discountPrice != null ? (isPercentage == true ? "(${percentage} OFF)" : "(₹${discountAmount} OFF)") : ""}',
                        style: AppTextStyles.body(
                          color: const Color(0xff00AA5B),
                          fontWeight: FontWeight.w600,
                          fontSize: DeviceUtils.isTablet(context)
                              ? mediaquery.width * 0.020
                              : mediaquery.width * 0.032,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Map<String, double> _calculateBill() {
    double subtotal = 0.0;

    eventProducts.forEach((_, product) {
      if (product.quantity > 0) {
        final unitPrice = product.discountedPrice ?? product.price;
        subtotal += unitPrice * product.quantity;
      }
    });

    double gst = 0.0;

    if (widget.isgst == true) {
      final getGstProvider =
          Provider.of<GetGstProvider>(context, listen: false);
      if (getGstProvider.getallgst.isNotEmpty) {
        final gstDetails = getGstProvider.getallgst.first;
        final gstPercentageStr = gstDetails.totalGst.replaceAll('%', '');
        final gstPercentage = double.tryParse(gstPercentageStr) ?? 0.0;
        gst = subtotal * (gstPercentage / 100);
      }
    }

    final total = subtotal + gst;

    return {
      'subtotal': subtotal,
      'gst': gst,
      'total': total,
    };
  }

  Widget _billDetails(BuildContext context, Size mediaquery) {
    final bill = _calculateBill();
    final subtotal = bill['subtotal']!;
    final gst = bill['gst']!;
    final total = bill['total']!;
    final getGstProvider = Provider.of<GetGstProvider>(context);
    final hasGst = widget.isgst;

    String gstLabel = '';
    if (hasGst! && getGstProvider.getallgst.isNotEmpty) {
      final gstDetails = getGstProvider.getallgst.first;
      gstLabel = 'GST (SGST ${gstDetails.sgst} + CGST ${gstDetails.cgst})';
    }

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
          if (hasGst && gst > 0 && gstLabel.isNotEmpty) ...[
            _billRow(
              mediaquery,
              gstLabel,
              '₹ ${gst.toStringAsFixed(2)}',
              color: Colors.black,
              fontSize: mediaquery.width * 0.032,
            ),
            SizedBox(height: mediaquery.height * 0.005),
          ],
          Padding(
            padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.01),
            child: _dashedDivider(),
          ),
          _billRow(mediaquery, 'Total Amount', '₹ ${total.toStringAsFixed(2)}',
              isBold: true, fontSize: mediaquery.width * 0.035,),
        ],
      ),
    );
  }

  Widget _billRow(Size mediaquery, String label, String value,
      {bool isBold = false, Color? color, double? fontSize}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.body(
            fontSize: DeviceUtils.isTablet(context)
                ? mediaquery.width * 0.024
                : (fontSize ?? mediaquery.width * 0.032),
            color: color ?? const Color(0xFF383A3E),
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.body(
            fontSize: DeviceUtils.isTablet(context)
                ? mediaquery.width * 0.028
                : (fontSize ??
                    (isBold
                        ? mediaquery.width * 0.04
                        : mediaquery.width * 0.032)),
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
}
