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
import '../../Provider/DigitalMarketingProvider/get_digitalmarketing_byid.dart';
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
import '../GiftPage/giftcard_page.dart';

class NewGiftcardDetailsPage extends StatefulWidget {
  final int dmtypeId;

  const NewGiftcardDetailsPage(
      {super.key, required this.dmtypeId,});

  @override
  State<NewGiftcardDetailsPage> createState() => _NewGiftcardDetailsPageState();
}

class _NewGiftcardDetailsPageState extends State<NewGiftcardDetailsPage> {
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
    final provider = Provider.of<GetDigitalmarketingByid>(context, listen: false);
    await provider.getDigitalmarketingById(widget.dmtypeId,);
  }


  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return Consumer<GetDigitalmarketingByid>(
        builder: (context, provider, child) {
          final digitalmarketing = provider.getdigitalmarketingbyid.isNotEmpty
              ? provider.getdigitalmarketingbyid.first
              : null;

          return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                title: Transform.translate(
                  offset: const Offset(-12, 0),
                  child: Text(
                    'Gift Card Launch ',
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
                  : (digitalmarketing == null
                  ? const Center(child: Text('No Digital marketing data available.'))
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
                                          Baseurl.imageurl + digitalmarketing.innerImage,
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
                                  if (digitalmarketing.innerImage[_currentIndex].length > 1)
                                    Positioned(
                                      bottom: height * 0.01,
                                      left: width * 0.45,
                                      child: AnimatedSmoothIndicator(
                                        activeIndex: _currentIndex,
                                        count: digitalmarketing.innerImage[_currentIndex].length,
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
                                padding: EdgeInsets.symmetric(horizontal: width * 0.05, vertical: height * 0.02),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      digitalmarketing.title,
                                      style:  AppTextStyles.title(
                                          fontSize: width * 0.04,
                                          fontWeight: FontWeight.bold,

                                      ),
                                    ),
                                    SizedBox(height: height * 0.005),
                                    Text(
                                      digitalmarketing.highlightPoints,
                                      style:   AppTextStyles.body(
                                        fontSize: width * 0.035,
                                        color: Color(0xff00AA5B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                     SizedBox(height: height * 0.02),
                                    Text(
                                      digitalmarketing.description,
                                      style:  AppTextStyles.body(
                                        fontSize: width * 0.035,
                                        color: Color(0xff475467),
                                        fontWeight: FontWeight.w400
                                      ),
                                    ),
                                    SizedBox(height: height * 0.02),
                                    Text(
                                      "Gift Card",
                                      style:  AppTextStyles.body(
                                          fontSize: width * 0.038,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600
                                      ),
                                    ),
                                    Column(
                                      children: digitalmarketing.giftCards.map((giftCard) {
                                        return _buildGiftCardTile(
                                          mediaquery,
                                          giftCard.giftCardName,
                                          giftCard.gifCardDescription,
                                          giftCard.giftCardImage,
                                          context,
                                          giftCard.giftCardcategoryid,
                                          giftCard.giftCardId ,
                                        );
                                      }).toList(),
                                    )
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: EdgeInsets.only(bottom: height * 0.02),
                                child: Container(
                                  padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:18,right: DeviceUtils.isTablet(context) ?  180:18),
                                  width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                                  height:height * 0.0474,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (context) => GiftCardsPage()));
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFCE30),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(35),
                                      ),
                                      padding: EdgeInsets.symmetric(vertical: height * 0.0098,),
                                      elevation: 0,
                                    ),
                                    child:  Text(
                                      'Buy Now',
                                      style: AppTextStyles.body(
                                        fontSize: DeviceUtils.isTablet(context)
                                            ? width * 0.03
                                            : width * 0.038,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF000000),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        ));
                  }),
                ],
              )
              ));
        }
    );
  }
  Widget _buildGiftCardTile(Size size,String title, String subtitle, String imageName,BuildContext context,  int categoryId,
      int selectedGiftCardId,) {
    return InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GiftCardsPage(
                fromWallet: false,
                initialCategoryId: categoryId,
                initialGiftCardId: selectedGiftCardId,
              ),
            ),
          );
        },
      child: SizedBox(
        height: size.height * 0.16,
        width: size.width * 0.99,
        child: Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),),
            elevation: 7,
            shadowColor: Colors.white.withOpacity(0.5),
            margin: EdgeInsets.symmetric(vertical:size.height * 0.0055),
            child: Padding(padding: EdgeInsets.only(top:size.height * 0.003,bottom: size.height * 0.003,left:size.width * 0.020,right: size.width * 0.002),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      height: size.height * 0.13,
                      width: size.width * 0.42,
                      child: Image.network(
                        Baseurl.imageurl + imageName,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),

                  Padding(
                    padding:  EdgeInsets.only(right: size.width * 0.006),
                    child: SizedBox(
                      width: size.width * 0.426,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(height: size.height * 0.01),
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: size.width * 0.037,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: size.height * 0.004),
                                Text(
                                  subtitle,
                                  maxLines: 5,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.black45,
                                    fontSize: size.width * 0.028,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            )
        ),
      )
    );
  }

}
