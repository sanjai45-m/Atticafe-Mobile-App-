import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../Model/NotificationModel/notification_details_model.dart';
import '../../Provider/DashboardProvider/notification_details_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/reuse_indicator.dart';
import '../OrderHistoryPage/ordersummary_page.dart';
import 'landing_page.dart';

class Notificationpage extends StatefulWidget {
  const Notificationpage({super.key});

  @override
  _NotificationpageState createState() => _NotificationpageState();
}

class _NotificationpageState extends State<Notificationpage> {

  String? CustomerIDS;

  @override
  void initState() {
    super.initState();
    load().then((_) {
      _fetchNotifications();
    });
  }

  Future<void> load() async {
    final FlutterSecureStorage secureStorage = FlutterSecureStorage();
    CustomerIDS = await secureStorage.read(key: "customerID");
  }

  void _fetchNotifications() {
    final notificationProvider = Provider.of<GetNotificationByCustomerId>(context, listen: false);
    notificationProvider.clearNotifications();
    notificationProvider.FetchNotifcationByCustomerId(int.parse(CustomerIDS!));
  }


  @override
  Widget build(BuildContext context) {
    final notificationProvider = Provider.of<GetNotificationByCustomerId>(context);
    final notifications = notificationProvider.getnotificationbyid;
    final mediaquery = MediaQuery.of(context).size;

    return WillPopScope(onWillPop: () async {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LandingPage()),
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
            'Notifications',
            style: AppTextStyles.title(
              fontSize:DeviceUtils.isTablet(context) ?mediaquery.width * 0.035: mediaquery.width * 0.048,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: mediaquery.width * 0.03),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            iconSize: mediaquery.width * 0.063,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => LandingPage()),
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: notificationProvider.isLoading
          ? buildCustomCircularProgressIndicator()
          : notifications.isEmpty
          ? _buildEmptyNotification()
          : _buildNotificationList(notifications),
    ));
  }

  Widget _buildEmptyNotification() {
    final mediaquery = MediaQuery.of(context).size;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding:
                EdgeInsets.only(top:DeviceUtils.isTablet(context) ?  mediaquery.width * 0.45: mediaquery.width * 0.55),
            child: Image.asset(
              "Assets/Notification.png",
              fit: BoxFit.contain,
              width:DeviceUtils.isTablet(context) ? mediaquery.width * 0.2: mediaquery.width * 0.45,
            ),
          ),
          SizedBox(height: mediaquery.height * 0.009),
          Text(
            "You're All Caught Up!",
            style: AppTextStyles.body(
              fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.042,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: mediaquery.height * 0.004),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: mediaquery.width * 0.10),
            child: Text(
              'There are no new notifications at the moment. Stay tuned for updates, offers, and announcements!',
              textAlign: TextAlign.center,
              style: AppTextStyles.body(
                fontSize:DeviceUtils.isTablet(context) ? mediaquery.width * 0.02: mediaquery.width * 0.036,
                fontWeight: FontWeight.normal,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationList(List<GetNotificationModel> notifications) {
    Map<String, List<GetNotificationModel>> groupedNotifications = {};
    final mediaquery = MediaQuery.of(context).size;

    for (var notification in notifications) {
      String formattedDate = _formatDate(notification.createdDate);
      groupedNotifications
          .putIfAbsent(formattedDate, () => [])
          .add(notification);
    }

    return ListView(
      padding: const EdgeInsets.all(6),
      children: groupedNotifications.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:  EdgeInsets.symmetric(vertical: mediaquery.height * 0.01, horizontal: mediaquery.width *0.045),
              child: Text(
                entry.key,
                style: AppTextStyles.body(
                  fontSize:mediaquery.width *0.028,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            ),
            ...entry.value
                .map((notification) => _buildNotificationCard(notification)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildNotificationCard(GetNotificationModel notification) {
    final mediaquery = MediaQuery.of(context).size;
    return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderSummaryPage(
                customerId: int.parse(CustomerIDS!),
                orderId: notification.orderId,
              ),
            ),
          );
        },
      child: Padding(
        padding:  EdgeInsets.symmetric( horizontal: mediaquery.width * 0.035,),
        child: Card(
          shadowColor: Colors.white.withOpacity(0.5),
          color: Colors.white,
          elevation: 4,
          margin:  EdgeInsets.symmetric(vertical: mediaquery.height * 0.009),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding:  EdgeInsets.symmetric(vertical: mediaquery.height * 0.012, horizontal: mediaquery.width * 0.03,),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: mediaquery.width * 0.05,
                  backgroundImage: const AssetImage('Assets/ordernoti.png'),
                ),
                SizedBox(width: mediaquery.width * 0.025),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.notificationTitle,
                        style: AppTextStyles.body(
                            fontSize: mediaquery.width * 0.034, fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: mediaquery.height * 0.003),
                      Text(
                        notification.notificationBody,
                        style: AppTextStyles.body(fontSize: mediaquery.width * 0.03,color: const Color(0xff475467),fontWeight: FontWeight.w400,),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: mediaquery.width * 0.02),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context)=>
                                  OrderSummaryPage(customerId: int.parse(CustomerIDS!), orderId: notification.orderId,)));
                            },
                            child:  Text(
                              "View Details",
                              style: TextStyle(
                                color: const Color(0xffF36D27),
                                fontWeight: FontWeight.w400,
                                fontSize: mediaquery.width * 0.033,
                              ),
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(190, 0),
                            child: Text(
                              _formatTimeAgo(notification.createdDate),
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xff595452)),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      )
    );
  }

  String _formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    DateTime today = DateTime.now();
    DateTime yesterday = today.subtract(const Duration(days: 1));

    if (DateFormat('yyyy-MM-dd').format(dateTime) ==
        DateFormat('yyyy-MM-dd').format(today)) {
      return "TODAY";
    } else if (DateFormat('yyyy-MM-dd').format(dateTime) ==
        DateFormat('yyyy-MM-dd').format(yesterday)) {
      return "YESTERDAY";
    } else {
      return DateFormat('dd MMM yyyy').format(dateTime);
    }
  }

  String _formatTimeAgo(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    Duration diff = DateTime.now().difference(dateTime);

    if (diff.inMinutes < 60) {
      return "${diff.inMinutes} minutes ago";
    } else if (diff.inHours < 24) {
      return "${diff.inHours} hours ago";
    } else {
      return DateFormat('dd MMM yyyy').format(dateTime);
    }
  }
}
