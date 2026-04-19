import 'package:atticafe/Reuse/consts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../Model/DigitalMarketingModel/getall_digitalmarketing_model.dart';
import '../../Model/EventPageModel/upcoming_events_model.dart';
import '../../Provider/DigitalMarketingProvider/getall_digitalmarketing_provider.dart';
import '../../Provider/EventPageProvider/upcoming_events_provider.dart';
import '../../Reuse/reuse_widgets.dart';
import '../../UrlConfig/baseurl.dart';

class BannerCarouselWidget extends StatefulWidget {
  const BannerCarouselWidget({super.key});

  @override
  State<BannerCarouselWidget> createState() => _BannerCarouselWidgetState();
}

class _BannerCarouselWidgetState extends State<BannerCarouselWidget> {
  int _bannerCarouselIndex = 0;
  String? Customerid;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async{
      await _loadCustomerId();
      final upcomingProvider = Provider.of<GetAllUpcomingEventsprovider>(context, listen: false);
      final digitalProvider = Provider.of<GetallDigitalmarketingProvider>(context, listen: false);

      await upcomingProvider.FetchMyUpcomingEventsDetails(int.parse(Customerid!));
      await digitalProvider.fetchAllDigitalMarketing();
    });
  }

  Future<void> _loadCustomerId() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    String? storedCustomerID = await _secureStorage.read(key: "customerID");
    setState(() {
      Customerid = storedCustomerID ?? '';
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
        final digitalMarketingItems = digitalProvider.getalldigitalmarketing;

        final allBanners = [...upcomingEvents, ...digitalMarketingItems];

        if (isLoading) {
          return SizedBox(
            height: height * 0.29,
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: CarouselSlider(
                items: List.generate(
                  3,
                  (index) => Container(
                    width: width * 0.99,
                    height: height * 0.29,
                    margin: EdgeInsets.symmetric(horizontal: width * 0.02),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                options: CarouselOptions(
                  height: height * 0.29,
                  enlargeCenterPage: true,
                  viewportFraction: 0.99,
                  autoPlay: false,
                ),
              ),
            ),
          );
        }

        if (allBanners.isEmpty) {
          return const SizedBox.shrink();
        }

        return Stack(
          children: [
            CarouselSlider(
              items: allBanners.map((item) {
                String imageUrl;

                if (item is UpcomingEventModel) {
                  imageUrl = Baseurl.imageurl + item.image;
                } else if (item is GetDigitalMarketingModel) {
                  imageUrl = Baseurl.imageurl + item.topImage;
                } else {
                  imageUrl = "";
                }

                return GestureDetector(
                  onTap: () {},
                  child: ReUseWidgets().buildEventBannerCard(imageUrl, width, height),
                );
              }).toList(),
              options: CarouselOptions(
                height: height * 0.29,
                autoPlay: allBanners.length > 1,
                enlargeCenterPage:allBanners.length > 1,
                viewportFraction: DeviceUtils.isTablet(context) ? 0.81 : 0.99,
                enableInfiniteScroll: allBanners.length >
                    1, // Prevents infinite looping if only one event
                scrollPhysics: allBanners.length > 1
                    ? const BouncingScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                onPageChanged: (index, reason) {
                  setState(() {
                    _bannerCarouselIndex = index;
                  });
                },
              ),
            ),
            if (allBanners.length > 1)
              Positioned(
                bottom: height * 0.015,
                left: 0,
                right: 0,
                child: Center(
                  child: AnimatedSmoothIndicator(
                    activeIndex: _bannerCarouselIndex,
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
