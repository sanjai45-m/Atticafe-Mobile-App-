import 'dart:async';
import 'dart:io';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/UI/LandingPage/product_video_section.dart';
import 'package:atticafe/UI/LandingPage/store_advertisment_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../../Provider/CategoryProvider/category_provider.dart';
import '../../Provider/DashboardProvider/bestselling_product_details_provider.dart';
import '../../Provider/DashboardProvider/notification_count_provider.dart';
import '../../Provider/DashboardProvider/product_map_apiprovider.dart';
import '../../Provider/DashboardProvider/recommended_product_details_provider.dart';
import '../../Provider/DigitalMarketingProvider/getall_digitalmarketing_provider.dart';
import '../../Provider/LoyaltyPointsProvider/get_loyaltypoints_provider.dart';
import '../../Provider/ProductProvider/product_count_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_widgets.dart';
import '../../UrlConfig/baseurl.dart';
import '../../main.dart';
import '../DigitalMarketingPage/new_branch_page.dart';
import '../DigitalMarketingPage/new_giftcard_page.dart';
import '../DigitalMarketingPage/new_product_page.dart';
import '../NavbarPage/globalnavbar_page.dart';
import 'banner_carousel_section.dart';
import 'landing_appbar_page.dart';
import 'carousel_display_section.dart';
import 'category_display_section.dart';
import 'loyaltypoints_bottom_sheet.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  _LandingPageState createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with AutomaticKeepAliveClientMixin,RouteAware{
  final int currentIndex = 0;
  int? storeid;
  List<dynamic> storeadress = [];
  String? CustomerIDS;
  String Storename = "";
  Map<int, bool> productAvailabilityMap = {};
  bool isLoadingAvailability = true;
  var size, height, width;
  int loyaltyPoints = 0;
  double walletAmount = 0.0;
  double amountsPerPoint =0.0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }
  // Future<void> _checkAndShowPromotion() async {
  //   final marketingProvider = Provider.of<GetallDigitalmarketingProvider>(context, listen: false);
  //   try{
  //     await marketingProvider.fetchAllDigitalMarketing();
  //
  //     if (marketingProvider.getalldigitalmarketing.isNotEmpty &&
  //         marketingProvider.getalldigitalmarketing.first.popupImage.isNotEmpty) {
  //       final currentPromo = marketingProvider.getalldigitalmarketing.first.popupImage;
  //
  //       final prefs = await SharedPreferences.getInstance();
  //       String? lastShownPromo = prefs.getString('lastShownPromo');
  //
  //       if (lastShownPromo != currentPromo) {
  //         await _showPromotionPopUp(context);
  //         await prefs.setString('lastShownPromo', currentPromo);
  //       }
  //     }
  //   }catch (e,stackTrace){
  //   debugPrint("Error fetching marketing promotions: $e");
  //   debugPrint("StackTrace: $stackTrace");
  //   }
  //
  //
  //   await _loadInitialData();
  // }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await startinitialload();
    if (!mounted) return;

    if (mounted) {
      setState(() {
        isLoadingAvailability = true;
      });
    }
    final catgeorypro = Provider.of<CategoryProvider>(context,listen: false);
    final bestSellingProvider = Provider.of<GetBestsellingProductsProvider>(context, listen: false);
    final recommendedProvider = Provider.of<GetRecommendedProductsProvider>(context, listen: false);
    final notificationProvider = Provider.of<GetNotificationCount>(context, listen: false);
    Future.delayed(Duration.zero, () async {
      try {
        await Future.wait([
          bestSellingProvider.fetchBestsellingProducts(storeid!, 187),
          catgeorypro.fetchCategories(context, storeid!),
          _fetchLoyaltyPoints(),
          recommendedProvider.fetchRecommendedProducts(storeid!, 187),
        ]);
        final filteredTop10Products = bestSellingProvider
            .getbestsellingproducts
            .where((p) => p.stockQuantity != 0)
            .take(10)
            .toList();

        await _checkAllProductAvailability(filteredTop10Products);
        if (Commonmethod.CustomerId.isNotEmpty) {
          await notificationProvider.FetchNotifcationCount(int.parse(Commonmethod.CustomerId));
        }
      } catch (e, stackTrace) {
        debugPrint("Initial load error: $e");
        debugPrint("StackTrace: $stackTrace");
      }
      if (mounted) {
        setState(() {
          isLoadingAvailability = false;
        });
      }
    });
  }

  Future<void> _fetchLoyaltyPoints() async {
    if (CustomerIDS != null) {
      final loyaltyProvider = Provider.of<GetLoyaltypointsProvider>(context, listen: false);
      await loyaltyProvider.getLoyaltypoints(int.parse(CustomerIDS!));

      if (!mounted) return;
      if (loyaltyProvider.getloyaltypoints.isNotEmpty) {
        setState(() {
          loyaltyPoints = loyaltyProvider.getloyaltypoints.first.points;
          walletAmount = loyaltyProvider.getloyaltypoints.first.walletAmount;
          amountsPerPoint = loyaltyProvider.getloyaltypoints.first.amountPerPoints;
        });
      }
    }
  }


  Future<void> startinitialload() async {
    storeadress = Commonmethod.storeAddresses;
    storeid = Commonmethod.storeidvalue;
    if (mounted) {
      setState(() {});
    }

    Storename = storeadress[0].area;

    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    CustomerIDS = await secureStorage.read(key: "customerID");

    Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(CustomerIDS.toString()));
  }

  Future<void> _checkAllProductAvailability(List<dynamic> productsToCheck) async {
    final productProvider = Provider.of<ProductMapApiprovider>(context, listen: false);

    await productProvider.fetchProductsByStoreId(storeid!);
    Map<int, bool> availabilityMap = {};

    for (var product in productsToCheck) {
      await productProvider.fetchProductsByStoreId(storeid!);
      bool isAvailable = productProvider.products.any((p) => p.productId == product.productId);
      availabilityMap[product.productId] = isAvailable;
    }

    if (mounted) {
      setState(() {
        productAvailabilityMap = availabilityMap;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    super.build(context);
    final mediaquery = MediaQuery.of(context).size;
    height = mediaquery.height;
    width = mediaquery.width;
    final med = MediaQuery.of(context);
    final h = med.size.height - med.padding.top - med.padding.bottom;
    return GlobalNavbarWrapper(
        currentIndex: currentIndex,
        child: Container(
            color: Colors.white,
            child: Stack(
              children: [
                Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: height * 0.001),
                        child: LandingAppBar(
                          width: width,
                          height: height,
                          storeAddress: storeadress,
                          context: context,
                        ),
                      ),
                      SizedBox(height: height * 0.001),
                      Expanded(
                        child: CustomScrollView(
                          physics: const ClampingScrollPhysics(),
                          slivers: [
                            const SliverToBoxAdapter(child: BannerCarouselWidget(),),
                            SliverToBoxAdapter(child: SizedBox(height: height * 0.013),),
                            const SliverToBoxAdapter(child: ProductAdvertisementVideoWidget(),),
                            SliverToBoxAdapter(child: SizedBox(height: height * 0.001),),
                            const SliverToBoxAdapter(child: CategorySectionWidget(),),
                            SliverToBoxAdapter(child: SizedBox(height: height * 0.015),),
                            SliverToBoxAdapter(child:UpcomingEventsCarouselWidget(CustomerIDS: CustomerIDS,)),
                            SliverToBoxAdapter(child: SizedBox(height: height * 0.015),),
                            SliverToBoxAdapter(
                              child: Consumer<GetBestsellingProductsProvider>(
                                builder: (context, provider, _) {
                                  if (provider.isLoading) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Bestseller',
                                                style: AppTextStyles.title(
                                                  fontSize: DeviceUtils.isTablet(context) ? width * 0.030 : width * 0.042,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: height * 0.001),
                                        SizedBox(
                                          height: height * 0.26,
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              children: [
                                                SizedBox(width: width * 0.041),
                                                ...List.generate(
                                                  5,
                                                      (index) => Row(
                                                    children: [
                                                      buildBestsellerShimmer(width, height, context),
                                                      if (index != 4) SizedBox(width: width * 0.005),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: width * 0.005),
                                              ],
                                            ),
                                          ),
                                        ),

                                      ],
                                    );
                                  }
                                  final bestsellerProducts = provider.getbestsellingproducts
                                      .where((product) => product.stockQuantity != 0)
                                      .take(10)
                                      .toList();
                                  if (bestsellerProducts.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Bestseller',
                                              style:AppTextStyles.title(
                                                fontSize:DeviceUtils.isTablet(context) ? width * 0.030 : width * 0.042,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: DeviceUtils.isTablet(context) ?  height * 0.25 : height * 0.26,
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              SizedBox(width: width * 0.041),
                                              ...bestsellerProducts.where((product) => product.stockQuantity != 0).map((product) {
                                                String displayPrice = product.sizeDetails.where((size) => size.isDefault == true)
                                                    .map((size) => size.price.toString()).firstOrNull ?? product.productPrice.toString();
                                                bool hasDiscount = product.discountDetails.isNotEmpty;

                                                String discountLabel = "";
                                                if (hasDiscount) {
                                                  var discount = product.discountDetails.first;
                                                  if (discount.isPercentage) {
                                                    discountLabel = "${discount.percentage} OFF";
                                                  } else {
                                                    discountLabel = "₹${discount.amount} OFF";
                                                    discountLabel = "₹${discount.amount % 1 == 0 ? discount.amount.toInt() : discount.amount} OFF";
                                                  }
                                                }
                                                String finalPrice = hasDiscount ? product.discountDetails.first.discountPrice.toStringAsFixed(2) : displayPrice;
                                                return ReUseWidgets().buildBestsellerCard(
                                                    context, product.productName, finalPrice, product.productImage, product.productDescription,
                                                    product, width, height, this, productAvailabilityMap, CustomerIDS, storeid, hasDiscount, discountLabel
                                                );
                                              }),
                                              SizedBox(width: width * 0.02),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            SliverToBoxAdapter(child: SizedBox(height: height * 0.01),),
                            SliverToBoxAdapter(
                              child: SizedBox(
                                child: Row(
                                  mainAxisAlignment:MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ReUseWidgets().buildLettersCard('Assets/LandingPage/letter.png',context, width, height),
                                  ],
                                ),
                              ),
                            ),
                            SliverToBoxAdapter(child: SizedBox(height: height * 0.015),),
                            SliverToBoxAdapter(
                              child: Consumer<GetRecommendedProductsProvider>(
                                builder: (context, provider, _) {
                                  if (provider.isLoading) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Recommended',
                                                style: AppTextStyles.title(
                                                  fontSize: DeviceUtils.isTablet(context) ? width * 0.030 : width * 0.042,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: height * 0.001),
                                        SizedBox(
                                          height: height * 0.26,
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              children: [
                                                SizedBox(width: width * 0.041),
                                                ...List.generate(
                                                  5,
                                                      (index) => Row(
                                                    children: [
                                                      buildBestsellerShimmer(width, height, context),
                                                      if (index != 4) SizedBox(width: width * 0.005),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: width * 0.005),
                                              ],
                                            ),
                                          ),
                                        ),

                                      ],
                                    );
                                  }
                                  final bestrecommendedProducts = provider.getrecommendedproducts.where((product) => product.stockQuantity != 0).take(10).toList();                            if (bestrecommendedProducts.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Recommended',
                                              style: AppTextStyles.title(
                                                fontSize:DeviceUtils.isTablet(context) ? width * 0.030 : width * 0.042,

                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      SizedBox(
                                        height: DeviceUtils.isTablet(context) ? height * 0.25 : height * 0.26,
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              SizedBox(width:DeviceUtils.isTablet(context) ? width * 0.03: width * 0.041),
                                              ...bestrecommendedProducts.where((product) => product.stockQuantity != 0).map((product) {
                                                String displayPrice = product.sizeDetails
                                                    .where((size) => size.isDefault == true)
                                                    .map((size) => size.price.toString())
                                                    .firstOrNull ?? product.productPrice.toString();

                                                bool hasDiscount = product.discountDetails.isNotEmpty;

                                                String discountLabel = "";
                                                if (hasDiscount) {
                                                  var discount = product.discountDetails.first;
                                                  if (discount.isPercentage) {
                                                    discountLabel = "${discount.percentage} OFF";
                                                  } else {
                                                    discountLabel = "₹${discount.amount % 1 == 0 ? discount.amount.toInt() : discount.amount} OFF";

                                                  }
                                                }

                                                String finalPrice = hasDiscount
                                                    ? product.discountDetails.first.discountPrice.toStringAsFixed(2)
                                                    : displayPrice;
                                                return ReUseWidgets().buildRecommendCard(product.productName,
                                                    finalPrice,
                                                    product.productImage,
                                                    product.productDescription,
                                                    product, width, height, context, this, CustomerIDS, storeid, hasDiscount,
                                                    discountLabel);
                                              }),
                                              SizedBox(width: width * 0.02),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            SliverToBoxAdapter(child: SizedBox(height: height * 0.015),),
                            // SliverToBoxAdapter(child: SizedBox(height: height * 0.0001),),
                            // SliverToBoxAdapter(child: StoriesSection(width: width, height: height, context: context),),
                            SliverToBoxAdapter(child: const StoreAdvertisementVideoWidget(),),
                            SliverPadding( padding: EdgeInsets.only(bottom: Platform.isIOS ? 170 : height * 0.158), sliver: const SliverToBoxAdapter(),),
                          ],
                        ),
                      ),
                    ]
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height:  Platform.isIOS ?height * 0.18 :  h * 0.145,
                        width: double.infinity,
                        child:   Image.asset(
                          'Assets/green.png',
                          fit: BoxFit.fill,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: height * 0.012, left: width * 0.039, right: width * 0.05),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.translate(
                              offset: Offset(10, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'Assets/star.png',
                                        height: height * 0.032,
                                        width: width * 0.11,
                                        fit: BoxFit.contain,
                                      ),
                                      SizedBox(width: width * 0.008),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: width * 0.17,
                                            child: Text(
                                              '$loyaltyPoints',
                                              style: TextStyle(
                                                fontSize: width * 0.035,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                          ),
                                          Text(
                                            'Stars',
                                            style: TextStyle(
                                              fontSize: width * 0.027,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: height * 0.04,
                              width: width * 0.245,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    top: -height * 0.035,
                                    right: 0,
                                    child: InkWell(
                                      onTap: () {
                                        showRewardBottomSheet(context,loyaltyPoints,walletAmount,amountsPerPoint);
                                      },
                                      borderRadius: BorderRadius.circular(40),
                                      child: Container(
                                        height: height * 0.08,
                                        width: height * 0.08,
                                        alignment: Alignment.center,
                                        color: Colors.transparent,
                                        child: Image.asset(
                                          'Assets/ar.png',
                                          height: height * 0.035,
                                          width: height * 0.035,
                                          fit: BoxFit.contain,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Transform.translate(
                              offset: Offset(13, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'Assets/wall.png',
                                        height: height * 0.032,
                                        width: width * 0.11,
                                        fit: BoxFit.contain,
                                      ),
                                      SizedBox(width: width * 0.008),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: width * 0.23,
                                            child: Text(
                                              '₹ ${walletAmount.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontSize: width * 0.035,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                          ),
                                          Text(
                                            'Total Balance',
                                            style: TextStyle(
                                              fontSize: width * 0.027,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              ],
            )),);
  }
}

void showRewardBottomSheet(BuildContext context,int loyaltyPoints, double walletAmount,double amountsperpoint ) {
  final mediaquery = MediaQuery.of(context).size;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: DeviceUtils.isTablet(context)
        ? BoxConstraints(maxWidth: mediaquery.width)
        : null,

    builder: (context) => UpdatedRewardBottomSheet(
      loyaltyPoints: loyaltyPoints,
      walletAmount: walletAmount, amountsperpoint: amountsperpoint,

    ),
  );
}

Widget buildBestsellerShimmer(double width, double height, BuildContext context) {
  return SizedBox(
    width: DeviceUtils.isTablet(context) ? width * 0.31 : width * 0.46,
    child: Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: height * 0.13,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// Future<void> _showPromotionPopUp(BuildContext context) async {
//   final mediaquery = MediaQuery.of(context).size;
//   final marketingProvider = Provider.of<GetallDigitalmarketingProvider>(context, listen: false);
//
//   await marketingProvider.fetchAllDigitalMarketing();
//
//   if (marketingProvider.getalldigitalmarketing.isEmpty ||
//       marketingProvider.getalldigitalmarketing.first.popupImage.isEmpty) {
//     return;
//   }
//
//   final imageUrl = marketingProvider.getalldigitalmarketing.first.popupImage;
//
//   showModalBottomSheet(
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     constraints: DeviceUtils.isTablet(context)
//         ? BoxConstraints(maxWidth: mediaquery.width)
//         : null,
//     builder: (BuildContext context) {
//       return GestureDetector(
//         onTap: () {
//           Navigator.of(context).pop();
//         },
//         behavior: HitTestBehavior.opaque,
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             Positioned(
//               bottom: 0,
//               child: GestureDetector(
//                 onTap: () {
//                   if(marketingProvider.getalldigitalmarketing.first.digitalMarketingTypeName == "New Franchise"){
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => NewBranchDetailsPage(
//                           dmtypeId: marketingProvider.getalldigitalmarketing.first.digitalMarketingId,
//                         ),
//                       ),
//                     );
//                   } else if (marketingProvider.getalldigitalmarketing.first.digitalMarketingTypeName == "New GiftCard"){
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => NewGiftcardDetailsPage(
//                           dmtypeId: marketingProvider.getalldigitalmarketing.first.digitalMarketingId,
//                         ),
//                       ),
//                     );
//                   }else if (marketingProvider.getalldigitalmarketing.first.digitalMarketingTypeName == "New Product"){
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => NewProductDetailsPage(
//                           dmtypeId: marketingProvider.getalldigitalmarketing.first.digitalMarketingId,
//                         ),
//                       ),
//                     );
//                   }
//                 },
//                 child: Container(
//                   width: mediaquery.width,
//                   height: DeviceUtils.isTablet(context)
//                       ? mediaquery.height * 0.41
//                       : mediaquery.height * 0.65,
//                   padding: EdgeInsets.zero,
//                   decoration: const BoxDecoration(
//                     color: Colors.transparent,
//                     borderRadius:
//                     BorderRadius.vertical(top: Radius.circular(25.0)),
//                   ),
//                   child: ClipRRect(
//                     borderRadius: const BorderRadius.vertical(top: Radius.circular(25.0)),
//                     child: Image.network(
//                       Baseurl.imageurl+imageUrl,
//                       fit: BoxFit.fill,
//                       width: mediaquery.width,
//                       height: DeviceUtils.isTablet(context)
//                           ? mediaquery.height * 0.41
//                           : mediaquery.height * 0.36,
//                       loadingBuilder: (context, child, progress) {
//                         if (progress == null) return child;
//                         return Center(child: CircularProgressIndicator());
//                       },
//                       errorBuilder: (context, error, stackTrace) =>
//                           Center(child: Text('Image failed to load')),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: DeviceUtils.isTablet(context)
//                   ? mediaquery.height * 0.5
//                   : mediaquery.height * 0.27,
//               child: GestureDetector(
//                 onTap: () {
//                   Navigator.of(context).pop();
//                 },
//                 child: Container(
//                   width: mediaquery.width * 0.12,
//                   height: mediaquery.height * 0.07,
//                   decoration: const BoxDecoration(
//                     color: Color(0xFF484640),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black12,
//                         blurRadius: 4,
//                         spreadRadius: 2,
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     Icons.close,
//                     color: Colors.white,
//                     size: mediaquery.width * 0.06,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );
//     },
//   );
// }


