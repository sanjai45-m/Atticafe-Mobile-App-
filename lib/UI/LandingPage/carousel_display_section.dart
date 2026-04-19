import 'package:atticafe/Reuse/consts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../Model/DigitalMarketingModel/getall_digitalmarketing_model.dart';
import '../../Model/EventPageModel/upcoming_events_model.dart';
import '../../Provider/DigitalMarketingProvider/getall_digitalmarketing_provider.dart';
import '../../Provider/EventPageProvider/upcoming_events_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/reuse_widgets.dart';
import '../../UrlConfig/baseurl.dart';
import '../DigitalMarketingPage/new_branch_page.dart';
import '../DigitalMarketingPage/new_giftcard_page.dart';
import '../DigitalMarketingPage/new_product_page.dart';
import '../EventPage/event_details_page.dart';

class UpcomingEventsCarouselWidget extends StatefulWidget {
  final  String? CustomerIDS;

  const UpcomingEventsCarouselWidget({super.key, required this.CustomerIDS});

  @override
  _UpcomingEventsCarouselWidgetState createState() => _UpcomingEventsCarouselWidgetState();
}

class _UpcomingEventsCarouselWidgetState extends State<UpcomingEventsCarouselWidget> {
  int _currentSecondCarouselIndex = 0;
  String? customerid;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async{
      await _loadCustomerId();
      final upcomingProvider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
      final digitalProvider = Provider.of<GetallDigitalmarketingProvider>(context, listen: false);

      await upcomingProvider.FetchMyUpcomingEventsDetails(int.parse(customerid!));
      await digitalProvider.fetchAllDigitalMarketing();
    });
  }

  Future<void> _loadCustomerId() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    String? storedCustomerID = await _secureStorage.read(key: "customerID");
    setState(() {
      customerid = storedCustomerID ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    final double width = MediaQuery.of(context).size.width;

    return Consumer2<GetAllUpcomingEventsprovider, GetallDigitalmarketingProvider>(
      builder: (context, upcomingProvider, digitalProvider, child) {

        final isLoading = upcomingProvider.isLoading || digitalProvider.isLoading;
        final upcomingEvents = upcomingProvider.getallupcomingevents;
        final digitalBanners = digitalProvider.getalldigitalmarketing;
        final allBanners = [...upcomingEvents, ...digitalBanners];

        if (isLoading) {
          return SizedBox(
            height: height * 0.18,
            child:  Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: CarouselSlider(
                items: List.generate(3,
                      (index) => Container(
                    width: width * 0.95,
                    height: height * 0.18,
                    margin: EdgeInsets.symmetric(horizontal: width * 0.02),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                options: CarouselOptions(
                  height: height * 0.18,
                  enlargeCenterPage: true,
                  viewportFraction: 0.95,
                  autoPlay: false,
                ),
              ),
            ),
          );
        }

        if (allBanners.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            CarouselSlider(
              items: allBanners.map((item) {
                String imageUrl = '';
                VoidCallback? onTap;

                if (item is UpcomingEventModel) {
                  imageUrl = Baseurl.imageurl + item.bannerImage;
                  onTap = () {
                    if (widget.CustomerIDS == null || widget.CustomerIDS!.isEmpty) {
                      Navigator.pushReplacementNamed(context, '/Login');
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EventDetailsPage(
                            eventId: item.eventId,
                            customerId: int.parse(widget.CustomerIDS!),
                          ),
                        ),
                      );
                    }
                  };
                } else if (item is GetDigitalMarketingModel) {
                  imageUrl = Baseurl.imageurl + item.bannerImage;
                  onTap = () {
                   if(item.digitalMarketingTypeName == "New Franchise"){
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (context) => NewBranchDetailsPage(
                           dmtypeId: item.digitalMarketingId,
                         ),
                       ),
                     );
                   } else if (item.digitalMarketingTypeName == "New GiftCard"){
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (context) => NewGiftcardDetailsPage(
                           dmtypeId: item.digitalMarketingId,
                         ),
                       ),
                     );
                   }else if (item.digitalMarketingTypeName == "New Product"){
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (context) => NewProductDetailsPage(
                           dmtypeId: item.digitalMarketingId,
                         ),
                       ),
                     );
                   }
                  };
                }

                return GestureDetector(
                  onTap: onTap,
                  child: ReUseWidgets().buildBannerCard(imageUrl, width, height),
                );
              }).toList(),
              options: CarouselOptions(
                height: height * 0.18,
                autoPlay: allBanners.length > 1,
                enlargeCenterPage: true,
                viewportFraction: 0.9,
                scrollPhysics: allBanners.length > 1
                    ? null
                    : const NeverScrollableScrollPhysics(),
                onPageChanged: (index, reason) {
                  setState(() {
                    _currentSecondCarouselIndex = index;
                  });
                },
              ),
            ),
            // allBanners.length > 1
            //     ? Column(
            //   children: [
            //     SizedBox(height: height * 0.007),`
            //     Row(
            //       mainAxisAlignment: MainAxisAlignment.center,
            //       children: List.generate(
            //         allBanners.length,
            //             (index) => Container(
            //           margin: EdgeInsets.symmetric(horizontal: width * 0.01),
            //           child: _currentSecondCarouselIndex == index
            //               ? Container(
            //             padding: EdgeInsets.symmetric(
            //               horizontal: width * 0.01,
            //               vertical: height * 0.0006,
            //             ),
            //             decoration: BoxDecoration(
            //               color: Color(0xff444444),
            //               borderRadius: BorderRadius.circular(12),
            //             ),
            //             child: Text(
            //               '${index + 1}/${allBanners.length}',
            //               style: GoogleFonts.inter(
            //                 fontSize: width * 0.018,
            //                 fontWeight: FontWeight.w600,
            //                 color: Colors.white,
            //               ),
            //             ),
            //           )
            //               : Container(
            //             width: width * 0.015,
            //             height: height * 0.015,
            //             decoration: BoxDecoration(
            //               shape: BoxShape.circle,
            //               color: Colors.grey.withOpacity(0.5),
            //             ),
            //           ),
            //         ),
            //       ),
            //     ),
            //   ],
            // )
            //     : const SizedBox.shrink(),
            SizedBox(height: height * 0.01,),
            if (allBanners.length > 1)
              Padding(
                padding: EdgeInsets.only(bottom: height * 0.015),
                child: Center(
                  child: AnimatedSmoothIndicator(
                    activeIndex: _currentSecondCarouselIndex,
                    count: allBanners.length,
                    effect: ScrollingDotsEffect(
                      dotHeight: height * 0.008,
                      dotWidth: width * 0.016,
                      activeDotColor: Colors.orange,
                      dotColor: Colors.grey,
                    ),
                  ),
                ),
              ),

          ],
        );
      },
    );
  }
}
