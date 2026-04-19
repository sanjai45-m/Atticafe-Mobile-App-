import 'package:atticafe/Reuse/consts.dart';
import 'package:atticafe/UI/LandingPage/search_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../../CommonMethods/common_methods.dart';
import '../../Provider/DashboardProvider/notification_count_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../UrlConfig/baseurl.dart';
import '../LocationPage/get_allcity_page.dart';
import 'notification_page.dart';

class LandingAppBar extends StatelessWidget {
  final double width;
  final double height;
  final List storeAddress;
  final BuildContext context;

  const LandingAppBar({
    Key? key,
    required this.width,
    required this.height,
    required this.storeAddress,
    required this.context,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + height * 0.007,
          left: width * 0.03,
          right: width * 0.02),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFFFCE30),
                  radius: DeviceUtils.isTablet(context)
                      ? width * 0.03
                      : width * 0.048,
                  child: Image.asset(
                    'Assets/location.png',
                    height: height * 0.021,
                  ),
                ),
                SizedBox(width: width * 0.017),
                InkWell(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Outlet",
                        style: AppTextStyles.body(
                          fontSize: DeviceUtils.isTablet(context)
                              ? width * 0.02
                              : width * 0.03,
                          color: Color(0xffA8A8A8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: width * 0.21),
                            child: Text(
                              storeAddress.isEmpty ? "" : storeAddress[0].area,
                              style: AppTextStyles.body(
                                fontSize: DeviceUtils.isTablet(context)
                                    ? width * 0.02
                                    : width * 0.029,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Transform.translate(
                              offset: const Offset(-1, 0),
                              child: Image.asset(
                                'Assets/ardown.png',
                                height: height * 0.016,
                                width: width * 0.04,
                              ))
                        ],
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const SelectCityScreen(isFromProfile: false)));
                  },
                ),
              ],
            ),
          ),
          SizedBox(
            width: width * 0.21,
            child: Align(
              alignment: Alignment.center,
              child: Image.asset(
                'Assets/logo1.png',
                height: height * 0.1,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding:  EdgeInsets.only(right:width * 0.05),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Search(categoryID: Baseurl.categoryid)),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10), // increases touchable area
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFE4E0D2),
                        ),
                        child: Image.asset(
                          'Assets/search.png',
                          height: height * 0.021,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: width * 0.025),
                  Consumer<GetNotificationCount>(
                    builder: (context, notificationProvider, child) {
                      int? notificationCount = notificationProvider.getnotificationcount ?? 0;
                      if (notificationCount < 1) {
                        return InkWell(
                            borderRadius: BorderRadius.circular(30),
                            onTap: () {
                              if (Commonmethod.CustomerId.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const Notificationpage()),
                                );
                              } else {
                                Navigator.pushReplacementNamed(context, '/Login');
                              }
                            },
                            child: Transform.translate(offset: const Offset(-15, 0),
                              child: CircleAvatar(
                                backgroundColor: const Color(0xFFE4E0D2),
                                radius: width * 0.048,
                                child: Image.asset(
                                  'Assets/noti.png',
                                  height: height * 0.021,
                                ),
                              ),)
                        );
                      }

                      return Transform.translate(offset: const Offset(-15, 0),
                          child: badges.Badge(
                            position: badges.BadgePosition.topEnd(top: -7, end: -1),
                            badgeStyle: const badges.BadgeStyle(
                              badgeColor: Color(0xffF36D27),
                              padding: EdgeInsets.all(5),
                            ),
                            badgeContent: Text(
                              notificationCount.toString(),
                              style: AppTextStyles.body(
                                color: Colors.white,
                                fontSize: width * 0.03,
                                fontWeight: FontWeight.w400
                              ),
                            ),
                            child: InkWell(
                                onTap: () async {
                                  if (Commonmethod.CustomerId.isNotEmpty) {
                                    notificationProvider.clearNotificationCount();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const Notificationpage()),
                                    );
                                  } else {
                                    Navigator.pushReplacementNamed(context, '/Login');
                                  }
                                },
                                child: Transform.translate(offset: const Offset(-1, 0),
                                  child: CircleAvatar(
                                    backgroundColor: const Color(0xFFE4E0D2),
                                    radius: width * 0.05,
                                    child: Image.asset(
                                      'Assets/noti.png',
                                      height: height * 0.023,
                                    ),
                                  ),)
                            ),
                          ));
                    },
                  )

                ],
              ),
          ),
        ],
      ),
    );
  }
}
