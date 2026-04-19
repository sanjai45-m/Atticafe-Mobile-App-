import 'package:atticafe/Reuse/consts.dart';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../Model/OrderDetailsModel/order_history_model.dart';
import '../../Provider/OrderDetailsProvider/order_history_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/reuse_indicator.dart';
import '../CategoryPage/category_page.dart';
import 'ordersummary_page.dart';

class OrderHistoryPage extends StatefulWidget {
  final int customerId;

  const OrderHistoryPage({super.key, required this.customerId});

  @override
  _OrderHistorypageState createState() => _OrderHistorypageState();
}

class _OrderHistorypageState extends State<OrderHistoryPage> {
  bool isDineInSelected = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<Getorderhistoryprovider>(context, listen: false);
      provider.FetchOrderHistoryDetails(widget.customerId);
    });
  }

  String formatAddress(OrderStoreAddress address) {
    return [
      address.area,
      address.place,
    ].where((field) => field.isNotEmpty).join(', ');
  }

  String formatDate(String orderDate) {
    final parsedDate = DateTime.parse(orderDate);
    final formattedDate = DateFormat("MMM d, y").format(parsedDate);
    final formattedTime = DateFormat("h:mm a").format(parsedDate);
    return "$formattedDate | $formattedTime";
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;
    final provider = Provider.of<Getorderhistoryprovider>(context);

    List<Orderhistorymodel> dineInOrders =
        provider.getorderhistory.where((history) {
      return history.products
          .any((product) => product.orderType.trim().toLowerCase() == "dine-in");
    }).toList();

    List<Orderhistorymodel> takeawayOrders =
        provider.getorderhistory.where((history) {
      return history.products.any(
          (product) => product.orderType.trim().toLowerCase() == "takeaway");
    }).toList();

    String noOrdersMessage;
    if (provider.getorderhistory.isEmpty) {
      noOrdersMessage = "No Orders Found";
    } else if (isDineInSelected && dineInOrders.isEmpty) {
      noOrdersMessage = "No Dine-In Orders Found";
    } else if (!isDineInSelected && takeawayOrders.isEmpty) {
      noOrdersMessage = "No Takeaway Orders Found";
    } else {
      noOrdersMessage = "";
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Transform.translate(
          offset: const Offset(-12, 0),
          child: Text(
            "Order History",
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
            onPressed: () => Navigator.pop(context)
          ),
        ),
      ),
      body: Container(
        color: Colors.white,
        width: width * 0.99,
        child: provider.isLoading
            ?  buildCustomCircularProgressIndicator()
            : (isDineInSelected && dineInOrders.isEmpty) ||
                    (!isDineInSelected && takeawayOrders.isEmpty)
                ? _buildNoOrdersUI(mediaquery, noOrdersMessage)
                : _buildOrderHistoryList(
                    isDineInSelected ? dineInOrders : takeawayOrders,
                    mediaquery),
      ),
    );
  }

  Widget _buildOrderHistoryList(
      List<Orderhistorymodel> filteredOrderHistory, Size mediaquery) {
    final width = mediaquery.width;
    final height = mediaquery.height;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(
              top: height * 0.01,
              left: mediaquery.width * 0.02,
              right: mediaquery.width * 0.02,
              bottom: mediaquery.height * 0.01),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _dineToggle(isDineInSelected, () {
                    setState(() {
                      isDineInSelected = true;
                    });
                  }, () {
                    setState(() {
                      isDineInSelected = false;
                    });
                  }, mediaquery),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(
                vertical: height * 0.001, horizontal: width * 0.035),
            itemCount: filteredOrderHistory.length,
            itemBuilder: (context, index) {
              final history = filteredOrderHistory[index];
              final address = history.products.isNotEmpty
                  ? formatAddress(history.products.first.storeAddress)
                  : "No Address Available";
              final img = history.products.isNotEmpty
                  ? Baseurl.Apiurl + history.products.first.productImage
                  : 'Assets/OrderHistoryPage/img1.png';
              return _buildOrderCard(
                address,
                "#${history.orderId}",
                formatDate(history.orderDate),
                history.products.map((e) => e).toList(),
                history.totalPrice.toStringAsFixed(2),
                img,
                mediaquery,
                widget.customerId,
                history.orderId,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(
    String location,
    String OrderId,
    String dateTime,
    List<Productorderdetails> items,
    String totalPrice,
    String image,
    Size mediaquery,
    int customerId,
    int orderId,
  ) {
    bool showAllItems = false;
    final isNetworkImage =
        image.startsWith('http') || image.contains('Baseurl');
    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderSummaryPage(
                    customerId: widget.customerId,
                    orderId: orderId,
                  ),
                ),
              );
            },
            child: Card(
              color: Colors.white,
              margin: EdgeInsets.symmetric(
                  vertical: mediaquery.height * 0.01,
                  horizontal: mediaquery.width * 0.01),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 7,
              shadowColor: Colors.white.withOpacity(0.5),
              child: Padding(
                padding: EdgeInsets.only(
                  top: mediaquery.height * 0.01,
                  bottom: mediaquery.height * 0.005,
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
                                  height: mediaquery.height * 0.078,
                                  width: mediaquery.width * 0.19,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  image,
                                  height: mediaquery.height * 0.078,
                                  width: mediaquery.width * 0.19,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        SizedBox(width: mediaquery.width * 0.03),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                location,
                                style: AppTextStyles.body(
                                  fontWeight: FontWeight.w500,
                                  fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02:mediaquery.width * 0.031,
                                ),
                              ),
                              SizedBox(height: mediaquery.height * 0.004),
                              Text(
                                'Order ID: $OrderId',
                                style: AppTextStyles.body(
                                  color: Color(0xff989BA9),
                                  fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.029,fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(height: mediaquery.height * 0.004),
                              Text(
                                'Date & Time: $dateTime',
                                style: AppTextStyles.body(
                                  color: Color(0xff989BA9),
                                  fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.029,fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: mediaquery.height * 0.008),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: mediaquery.height * 0.004),
                      child: _dashedDivider(),
                    ),
                    SizedBox(height: mediaquery.height * 0.001),
                    Column(
                      children: (showAllItems ? items : items.take(2)).map(
                        (item) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: mediaquery.height * 0.002),
                            child: Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(
                                    top: mediaquery.height * 0.001,
                                    left: mediaquery.width * 0.01,
                                  ),
                                  child: Image.asset(
                                    item.isVeg
                                        ? 'Assets/CategoryPage/veg.png'
                                        : 'Assets/CategoryPage/nonveg.png',
                                    width: mediaquery.width * 0.03,
                                    height: mediaquery.height * 0.03,
                                  ),
                                ),
                                SizedBox(width: mediaquery.width * 0.02),
                                Expanded(
                                  child: SizedBox(
                                    width: mediaquery.width * 0.58,
                                    child: Text(
                                      item.productName,
                                      style: AppTextStyles.body(
                                          fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.03,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ).toList(),
                    ),
                    if (items.length > 2)
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: mediaquery.width * 0.02,
                            vertical: mediaquery.height * 0.001),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              showAllItems = !showAllItems;
                            });
                          },
                          child: Text(
                            showAllItems
                                ? 'Show less'
                                : '+ ${items.length - 2} more item(s)',
                            style: AppTextStyles.body(
                                color: const Color(0xFFF36D27),
                                fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.033,fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    SizedBox(height: mediaquery.height * 0.001),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: mediaquery.height * 0.007),
                      child: _dashedDivider(),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: mediaquery.width * 0.01),
                          child: SizedBox(
                            width: mediaquery.width * 0.5,
                            child: Text(
                              '₹ $totalPrice',
                              style: AppTextStyles.body(
                                fontWeight: FontWeight.w600,
                                fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.035,
                              ),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: mediaquery.width * 0.02,vertical: mediaquery.height * 0.002),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => BurgerPage(
                                          categoryID: items.first.categoryId,
                                        )),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                    horizontal: mediaquery.width * 0.04,
                                    vertical: mediaquery.height * 0.007),
                                backgroundColor: const Color(0xFFFFCE30),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                minimumSize: const Size(0, 0),
                                elevation: 0,     tapTargetSize: MaterialTapTargetSize.shrinkWrap, ),
                            child: Text(
                              'Reorder',
                              style: AppTextStyles.body(
                                  fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.03,
                                  color: const Color(0xFF000000),
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ));
      },
    );
  }

  Widget _buildNoOrdersUI(Size mediaquery, String message) {
    final width = mediaquery.width;
    final height = mediaquery.height;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(
              top: height * 0.01,
              left: mediaquery.width * 0.02,
              right: mediaquery.width * 0.02,
              bottom: mediaquery.height * 0.01),
          child: _dineToggle(
            isDineInSelected,
                () {
              setState(() {
                isDineInSelected = true;
              });
            },
                () {
              setState(() {
                isDineInSelected = false;
              });
            },
            mediaquery,
          ),
        ),
        SizedBox(height: height * 0.14),
        Image.asset(
          'Assets/OrderHistoryPage/noorders.png',
          height: height * 0.17,
          fit: BoxFit.contain,
        ),
        SizedBox(height: height * 0.027),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.1),
          child: Text(
            message,
            style: AppTextStyles.body(
              fontWeight: FontWeight.bold,
              fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: width * 0.039,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.1),
          child: Text(
            "Start your Le Atti Cafe journey today",
            style: AppTextStyles.body(
              color: const Color(0xff7C7E8C),
              fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: width * 0.033,
              fontWeight: FontWeight.w400
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Spacer(),
        Container(
          padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180: mediaquery.width *0.060,right: DeviceUtils.isTablet(context) ?  180:mediaquery.width *0.060),
          width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.5: double.infinity,
          height: mediaquery.height * 0.045,
          child: ElevatedButton(
            onPressed: () => {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        BurgerPage(categoryID: Baseurl.categoryid),
                  ))
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF2CE19),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding:
                  EdgeInsets.symmetric(vertical: mediaquery.height * 0.004),
              elevation: 0,
            ),
            child: Text(
              'Order Now',
              style: AppTextStyles.body(
                fontSize:DeviceUtils.isTablet(context) ? mediaquery.width*0.020: mediaquery.width * 0.038,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF000000),
              ),
            ),
          ),
        ),
        SizedBox(height: mediaquery.height * 0.02,)
      ],
    );
  }

  Widget _dashedDivider() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 8.0;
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

  Widget _dineToggle(bool isDineInSelected, VoidCallback onDineInTap,
      VoidCallback onTakeawayTap, Size mediaquery) {
    return Container(
      width: mediaquery.width * 0.835,
      height: mediaquery.height * 0.045,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
            color: Colors.grey.shade400, width: mediaquery.width * 0.001),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment:
                isDineInSelected ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: mediaquery.width * 0.44,
              height: mediaquery.height * 0.05,
              decoration: BoxDecoration(
                color: const Color(0xFFF2CE19),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onDineInTap,
                  behavior: HitTestBehavior.opaque,
                  child: Align(
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'Assets/OrderHistoryPage/dine.png',
                          width:DeviceUtils.isTablet(context) ?mediaquery.width * 0.03: mediaquery.width * 0.048,
                          height:DeviceUtils.isTablet(context) ? mediaquery.height * 0.04:mediaquery.height * 0.033,
                          color: isDineInSelected
                              ? Colors.black
                              : const Color(0xff7C7E8C),
                        ),
                        SizedBox(width: mediaquery.width * 0.02),
                        Text(
                          'Dine-in',
                          style: AppTextStyles.body(
                            color:
                            isDineInSelected ? Colors.black   : Color(0xff7C7E8C),
                            fontWeight: FontWeight.w500,
                            fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.03: mediaquery.width * 0.036,
                          ),
                        ),
                      ],
                    )
                  ),
                ),
              ),
              // Takeaway option
              Expanded(
                child: GestureDetector(
                  onTap: onTakeawayTap,
                  behavior: HitTestBehavior.opaque,
                  child: Align(
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'Assets/OrderHistoryPage/take.png',
                          width:DeviceUtils.isTablet(context) ?mediaquery.width * 0.03: mediaquery.width * 0.047,
                          height:DeviceUtils.isTablet(context) ? mediaquery.height * 0.04:mediaquery.height * 0.032,
                          color: !isDineInSelected
                              ? Colors.black
                              : Color(0xff7C7E8C),
                        ),
                        SizedBox(width: mediaquery.width * 0.02),
                        Text(
                          'Takeaway',
                          style: AppTextStyles.body(
                            color:
                            !isDineInSelected ? Colors.black   : Color(0xff7C7E8C),
                            fontWeight: FontWeight.w500,
                            fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.03: mediaquery.width * 0.036,
                          ),
                        ),
                      ],
                    ),
                  )
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
