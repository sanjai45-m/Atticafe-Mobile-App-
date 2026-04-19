import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../Model/OrderDetailsModel/order_summary_model.dart';
import '../../Provider/OrderDetailsProvider/order_summary_provider.dart';
import '../../Provider/OrderDetailsProvider/order_summary_download.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../CategoryPage/category_page.dart';

class OrderSummaryPage extends StatefulWidget {
  final int customerId;
  final int orderId;

  const OrderSummaryPage(
      {super.key, required this.customerId, required this.orderId});

  @override
  _OrderSummaryPageState createState() => _OrderSummaryPageState();
}

class _OrderSummaryPageState extends State<OrderSummaryPage> {
  bool isDineInSelected = true;
  bool _isExpanded = false;
  bool isDownloading = false;
  String formatAddress(OrderSummaryStoreAddress address) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orderSummaryProvider = Provider.of<GetOrderSummaryprovider>(context, listen: false);
      orderSummaryProvider.FetchOrderSummaryDetails(widget.customerId, widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xfff6f6f6),
          elevation: 0,
          title: Transform.translate(
            offset: const Offset(-12, 0),
            child: Text(
              "Order Summary",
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
                onPressed: () => Navigator.pop(context)
            ),
          ),
        ),
        body: Consumer<GetOrderSummaryprovider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return buildCustomCircularProgressIndicator();
              }
              if (provider.getordersummary.isEmpty) {
            return const Center(child: Text("No order summary available."));
          }

          return Container(
            color: Color(0xfff6f6f6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.055,vertical: height * 0.001),
                  child: Text(
                    "Order Details",
                    style: AppTextStyles.body(
                      fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: width * 0.035,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF000000),
                    ),
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      vertical: height * 0.005,
                      horizontal: width * 0.035,
                    ),
                    itemCount: provider.getordersummary.length,
                    itemBuilder: (context, index) {
                      final order = provider.getordersummary[index];
                      final address = order.products.isNotEmpty
                          ? formatAddress(order.products.first.storeAddress)
                          : "No Address Available";
                      final img = order.products.isNotEmpty
                          ? Baseurl.Apiurl + order.products.first.productImage
                          : 'Assets/OrderHistoryPage/img1.png';
                      List<DiscountDetails> allDiscounts = order.products
                          .expand((product) => product.discount)
                          .toList();
                      final gstPercentage = order.gstDetails.gstPercentage;
                      final String formattedGstPercentage = (gstPercentage % 1 == 0)
                          ? gstPercentage.toInt().toString()
                          : gstPercentage.toString();

                      return _buildOrderSummaryCard(
                          address,
                          '#${order.orderId}',
                          formatDate(order.orderDate),
                          order.orderStatus,
                          img,
                          mediaquery,
                          order.products,
                          order.subTotal,
                          order.totalPrice,
                           order.gstDetails.totalGst,
                          formattedGstPercentage,
                          allDiscounts);
                    },
                  ),
                ),
              ],
            ),
          );
        }));
  }

  Widget _buildOrderSummaryCard(
      String location,
      String orderId,
      String dateTime,
      String payment,
      String image,
      Size mediaquery,
      List<Productordersummarydetails> products,
      double subTotal,
      double totalPrice,
      double totalGst,
      String GstPercentage,
      List<DiscountDetails> discount,) {
    final isNetworkImage =
        image.startsWith('http') || image.contains('Baseurl');
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: Colors.white,
              margin: EdgeInsets.symmetric(
                  vertical: mediaquery.height * 0.0001,
                  horizontal: mediaquery.width * 0.01),
              elevation: 4,
              shadowColor: Colors.white.withOpacity(0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  top: mediaquery.height * 0.01,
                  bottom: mediaquery.height * 0.01,
                  left: mediaquery.width * 0.02,
                  right: mediaquery.width * 0.02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: isNetworkImage
                              ? Image.network(
                                  image,
                                  height: mediaquery.height * 0.09,
                                  width: mediaquery.width * 0.22,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  image,
                                  height: mediaquery.height * 0.105,
                                  width: mediaquery.width * 0.235,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        SizedBox(width: mediaquery.width * 0.025),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                              location.trim(),
                                textAlign: TextAlign.start,
                                style: AppTextStyles.body(
                                  fontWeight: FontWeight.w500,
                                  fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.031,
                                ),
                              ),
                              SizedBox(height: mediaquery.height * 0.005),
                              Text(
                                'Order ID: $orderId',
                                style: AppTextStyles.body(
                                    color: Color(0xff989BA9),fontWeight: FontWeight.w400,
                                    fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.029),
                              ),
                               const SizedBox(height: 5),
                              Text(
                                'Date & Time: $dateTime',
                                style: AppTextStyles.body(
                                    color: Color(0xff989BA9),fontWeight: FontWeight.w400,
                                    fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.029),
                              ),
                               const SizedBox(height: 5),
                              RichText(
                                text: TextSpan(
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w400,
                                    fontSize: DeviceUtils.isTablet(context)
                                        ? mediaquery.width * 0.02
                                        : mediaquery.width * 0.029,
                                  ),
                                  children: [
                                    const TextSpan(
                                      text: 'Status: ',
                                      style: TextStyle(color: Color(0xff989BA9)),
                                    ),
                                    TextSpan(
                                      text: payment,
                                      style: TextStyle(
                                        color: payment.toLowerCase() == 'rejected'
                                            ? Color(0xffF44336)
                                            : (payment.toLowerCase() == 'completed' || payment.toLowerCase() == 'delivered')
                                            ? const Color(0xff00AA5B)
                                            : const Color(0xffF36D27),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: mediaquery.height * 0.01),
                              Row(
                                children: [
                                  SizedBox(
                                    width: mediaquery.width * 0.25,
                                    height: mediaquery.height * 0.034,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => BurgerPage(
                                                    categoryID: products.first.categoryId,
                                                  )),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          backgroundColor:
                                              const Color(0xFFFFCE30),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(6.5),
                                          ),
                                          minimumSize: const Size(0, 0),
                                          elevation: 0),
                                      child: Text(
                                        'Reorder',
                                        style: AppTextStyles.body(
                                          fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.032,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF000000),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: mediaquery.width * 0.02),
                                    child: SizedBox(
                                      width: mediaquery.width * 0.28,
                                      height: mediaquery.height * 0.036,
                                      child: ElevatedButton(
                                        onPressed: isDownloading
                                            ? null
                                            : () async {
                                          setState(() => isDownloading = true);
                                          await downloadInvoice(context, widget.orderId);
                                          setState(() => isDownloading = false);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          backgroundColor:
                                              const Color(0xFFFFFFFF),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            side: BorderSide(
                                              color: const Color(0xFFD4DBD8),
                                              width: mediaquery.width * 0.001,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: Text(
                                          'Show Invoice',
                                          style: AppTextStyles.body(
                                            fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.032,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF00AA5B),
                                          ),
                                          textScaleFactor: 1.0,
                                        ),

                                      ),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: mediaquery.height * 0.025),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: mediaquery.width * 0.015,vertical: mediaquery.height * 0.001),
              child: Text(
                "Bill Details",
                style: AppTextStyles.body(
                  fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.035,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF000000),
                ),
              ),
            ),
            SizedBox(height: mediaquery.height * 0.005),
            _singleCardWithMultipleItems(
                context, mediaquery, products, subTotal, totalPrice,totalGst,GstPercentage, discount),
            SizedBox(height: mediaquery.height *0.015,)
          ],
        );
      },
    );
  }

  Widget _singleCardWithMultipleItems(
      BuildContext context,
      Size mediaquery,
      List<Productordersummarydetails> products,
      double subTotal,
      double totalPrice,
      double totalGst,
      String GstPercentage,
      List<DiscountDetails> discount) {
    final mediaQuery = MediaQuery.of(context).size;
    return  Padding(
      padding: EdgeInsets.only(
        top: mediaquery.height * 0.002,
        left: mediaquery.width * 0.01,
        right: mediaquery.width * 0.01,
      ),
      child: Container(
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
          padding: EdgeInsets.only(top: mediaquery.height * 0.014, bottom: mediaquery.width * 0.001),
          child: Column(
            children: [
              for (var product in products)
                _productItem(
                  mediaquery,
                  product.productName,
                  product.productPrice,
                  product.isVeg,
                  product.quantity,
                  products,
                  product.discount,
                  showCustomization: product.isCustomizable,
                  sizeDetails: product.sizeDetails,
                  toppingDetails: product.toppingDetails,
                ),
              SizedBox(height: mediaquery.height * 0.009,),
              _priceSection(mediaquery, context,
                  subtotal: subTotal,
                  couponDiscount: 299.0,
                  deliveryFee: 299.0,
                  total: totalPrice,
                  totalGst: totalGst,
                  GstPercentage : GstPercentage),

            ],
          ),
        ),
      ),
    );
  }

  Widget _productItem(Size mediaquery, String title, double price, bool isVeg, int Quantity,
      List<Productordersummarydetails> products,
  List<DiscountDetails> discount,
      {bool showCustomization = false,
      List<OrderSummarySizeDetail>? sizeDetails,
      List<OrderSummaryToppingDetail>? toppingDetails}) {
    final selectedSizes = sizeDetails?.where((size) => size.isSelected).toList() ?? [];
    final selectedToppings = toppingDetails?.where((topping) => topping.isSelected).toList() ?? [];

    bool hasDiscount = discount.isNotEmpty;
    double discountPrice = hasDiscount ? Quantity * discount.first.discountPrice : (Quantity * price);

    String discountInfo = '';

    if (hasDiscount) {
      if (discount.first.isPercentage) {
        discountInfo = '(${discount.first.percentage% 1 ==0 ? discount.first.percentage.toInt() : discount.first.percentage}% OFF)';
      } else {
        discountInfo = '(₹${discount.first.amount % 1 ==0 ? discount.first.amount.toInt() : discount.first.amount} OFF)';
      }
    }


    return Padding(
      padding: EdgeInsets.only(bottom: mediaquery.height * 0.01,left: mediaquery.width * 0.02,right: mediaquery.width *0.02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row( crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                isVeg
                    ? 'Assets/CategoryPage/veg.png'
                    : 'Assets/CategoryPage/nonveg.png',
                width:DeviceUtils.isTablet(context) ?mediaquery.width * 0.02: mediaquery.width * 0.031,
                height: mediaquery.height * 0.027,
              ),
              SizedBox(width: mediaquery.width * 0.02),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.002),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, // Aligns text to the start
                    children: [
                      Text(
                        '$title x $Quantity',
                        style: AppTextStyles.body(
                          fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.03,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                      SizedBox(height: mediaquery.height * 0.005),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          if (hasDiscount) ...[
                            Text(
                              '₹ ${(Quantity * price).toStringAsFixed(2)}',
                              style:  TextStyle(
                                color: const  Color(0xff7C7E8C),
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.lineThrough,
                                fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.028,
                              ),
                            ),
                            SizedBox(width: mediaquery.width * 0.01),
                          ],
                          Text(
                            '₹ ${discountPrice.toStringAsFixed(2)}$discountInfo',
                            style: TextStyle(
                              color: const Color(0xff00AA5B),
                              fontWeight: FontWeight.w600,
                              fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.032,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            ],
          ),
          if (showCustomization &&
              (selectedSizes.isNotEmpty || selectedToppings.isNotEmpty))
            Transform.translate(
              offset: const Offset(2, -10),
              child: Container(
                child: Theme(
                  data: Theme.of(context).copyWith(
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    title: Row(
                      children: [
                        Text(
                          'Customization',
                          style: AppTextStyles.body(
                              color: Colors.grey,
                              fontSize: mediaquery.width * 0.0375),
                        ),
                      ],
                    ),
                    trailing: Transform.translate(
                      offset: const Offset(-180, 0),
                      child: Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.grey,
                        size: mediaquery.width * 0.06,
                      ),
                    ),
                    onExpansionChanged: (expanded) {
                      setState(() {
                        _isExpanded = expanded;
                      });
                    },
                    tilePadding:
                        const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                    collapsedShape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                      side: BorderSide.none,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                      side: BorderSide.none,
                    ),
                    children: [
                      if (selectedSizes.isNotEmpty)
                        Padding(
                          padding:
                              EdgeInsets.only(bottom: mediaquery.height * 0.01),
                          child: Column(
                            children: [
                              for (var size in selectedSizes)
                                _customizationDetail(
                                    size.sizeName, size.price, mediaquery),
                            ],
                          ),
                        ),
                      if (selectedToppings.isNotEmpty)
                        Padding(
                          padding:
                              EdgeInsets.only(top: mediaquery.height * 0.01),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var topping in selectedToppings)
                                _toppingDetail(topping.toppingName,
                                    topping.price, mediaquery),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _customizationDetail(String name, double price, Size mediaquery) {
    return Padding(
        padding: EdgeInsets.symmetric(
            horizontal: mediaquery.width * 0.013,
            vertical: mediaquery.height * 0.006),
        child: Transform.translate(
          offset: const Offset(0, -8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name,
                  style: AppTextStyles.body(fontSize: mediaquery.width * 0.038)),
              Text('₹ $price',
                  style: AppTextStyles.body(color: const Color(0xFF383A3E))),
            ],
          ),
        ));
  }

  Widget _toppingDetail(String name, double price, Size mediaquery) {
    return Padding(
        padding: EdgeInsets.symmetric(
            horizontal: mediaquery.width * 0.013,
            vertical: mediaquery.height * 0.006),
        child: Transform.translate(
          offset: const Offset(0, -25),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name,
                  style: AppTextStyles.body(fontSize: mediaquery.width * 0.038)),
              Text('₹ $price',
                  style: AppTextStyles.body(color: const Color(0xFF383A3E))),
            ],
          ),
        ));
  }

  Widget _priceSection(Size mediaquery, BuildContext context,
      {required double subtotal,
      required double couponDiscount,
      required double deliveryFee,
      required double total,
        required double totalGst,
      required String GstPercentage}) {
    return Padding(
        padding: EdgeInsets.symmetric(
            horizontal: mediaquery.width * 0.025, vertical: mediaquery.height * 0.01),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: mediaquery.height * 0.01),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (totalGst > 0 ) ...[
                    Text('GST ($GstPercentage%)',
                        style: AppTextStyles.body(
                            fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.032,fontWeight: FontWeight.w400)),
                    Text('₹ ${totalGst.toStringAsFixed(2)}',
                        style: AppTextStyles.body(
                            fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.033,fontWeight: FontWeight.w400)),
                  ]
                ],
              ),
            ),
            SizedBox(height: mediaquery.height * 0.01),
            Transform.translate(
              offset: const Offset(0, -20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Text('Subtotal',
                      style: AppTextStyles.body(fontWeight: FontWeight.w400,
                          fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.032)),
                  Text('₹ ${subtotal.toStringAsFixed(2)}',
                      style: AppTextStyles.body(fontWeight: FontWeight.w400,
                          fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.032)),
                ],
              ),
            ),
            // SizedBox(height: mediaquery.height * 0.01),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text('Applied Coupon', style: AppTextStyles.body(color: Colors.green, fontSize:  mediaquery.width * 0.038)),
            //     Text('- ₹ ${couponDiscount.toStringAsFixed(2)}', style: AppTextStyles.body(color: Colors.green, fontSize:  mediaquery.width * 0.038)),
            //   ],
            // ),
            // SizedBox(height: mediaquery.height * 0.01),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text('Delivery Fee', style: AppTextStyles.body(fontSize:  mediaquery.width * 0.038)),
            //     Text('₹ ${deliveryFee.toStringAsFixed(2)}', style: AppTextStyles.body(fontSize:  mediaquery.width * 0.038)),
            //   ],
            // ),
            // SizedBox(height: mediaquery.height * 0.001)
            Transform.translate(
              offset: const Offset(0, -15),
              child: _dashedDivider(),
            ),
            Transform.translate(
              offset: const Offset(0, -5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Amount',
                      style: AppTextStyles.body(
                          fontWeight: FontWeight.w600,
                          fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.033)),
                  Text('₹ ${total.toStringAsFixed(2)}',
                      style: AppTextStyles.body(
                          fontWeight: FontWeight.w600,
                          fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.035)),
                ],
              ),
            ),

          ],
        )
    );

  }

  Widget _dashedDivider() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 10.0;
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
