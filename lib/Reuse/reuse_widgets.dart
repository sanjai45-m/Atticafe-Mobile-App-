import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../CommonMethods/common_methods.dart';
import '../Model/CategoryModel/cart_post_model.dart';
import '../Model/DashboardModel/bestseller_recommended_productdetails_model.dart';
import '../Provider/CartProvider/add_to_cart_noncustomizable_provider.dart';
import '../Provider/CartProvider/add_to_cart_provider.dart';
import '../Provider/FranchiseEnquiryProvider/create_franchise_enquiry_provider.dart';
import '../Provider/ProductProvider/product_count_provider.dart';
import '../UI/BlogPage/new_article_detail_page.dart';
import '../UI/FranchiseEnquiryPage/franchise_enquiry_form_page.dart';
import '../UrlConfig/baseurl.dart';
import '../toasterr/toasterr/toast_service.dart';
import 'add_button_reusewidget.dart';
import 'app_textstyle.dart';
import 'consts.dart';

class ReUseWidgets {
  Widget buildVideoPlayer(
      BuildContext context,
      VideoPlayerController controller,
      String key,
      State state,
      ) {
    final mediaQuery = MediaQuery.of(context).size;
    final double height = mediaQuery.height;
    final double width = mediaQuery.width;

    return VisibilityDetector(
      key: Key(key),
      onVisibilityChanged: (VisibilityInfo info) {
        if (!state.mounted) return;
        if (info.visibleFraction > 0.1) {
          if (!controller.value.isPlaying &&
              controller.value.position < controller.value.duration) {
            controller.play();
          }
        } else {
          if (controller.value.isPlaying) {
            controller.pause();
          }
        }
      },
      child: Container(
        height: height * 0.27,
        width: width * 0.9,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Stack(
            children: [
              controller.value.isInitialized && controller.value.duration > Duration.zero
                  ? SizedBox.expand(child: VideoPlayer(controller))
                  : const SizedBox.shrink(),
              if (!controller.value.isPlaying)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      state.setState(() {
                        controller.play();
                      });
                    },
                  ),
                ),
              Positioned(
                bottom: height * 0.001,
                left: width * 0.01,
                child: IconButton(
                  icon: Icon(
                    controller.value.volume > 0
                        ? Icons.volume_up
                        : Icons.volume_off,
                    color: Colors.white,
                    size:DeviceUtils.isTablet(context) ? width * 0.04: width * 0.07,
                  ),
                  onPressed: () {
                    state.setState(() {
                      if (controller.value.volume > 0) {
                        controller.setVolume(0);
                      } else {
                        controller.setVolume(1.0);
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildProductVideoPlayer(
      BuildContext context,
      VideoPlayerController controller,
      String key,
      State state,
      ) {
    final mediaQuery = MediaQuery.of(context).size;
    final double height = mediaQuery.height;
    final double width = mediaQuery.width;

    return VisibilityDetector(
      key: Key(key),
      onVisibilityChanged: (VisibilityInfo info) {
        if (!state.mounted) return;
        if (info.visibleFraction > 0.1) {
          if (!controller.value.isPlaying &&
              controller.value.position < controller.value.duration) {
            controller.play();
          }
        } else {
          if (controller.value.isPlaying) {
            controller.pause();
          }
        }
      },
      child: Container(
        height: height * 0.27,
        width: width * 0.9,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Stack(
            children: [
              controller.value.isInitialized && controller.value.duration > Duration.zero
                  ? SizedBox.expand(child: VideoPlayer(controller))
                  : const SizedBox.shrink(),
              if (!controller.value.isPlaying)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      state.setState(() {
                        controller.play();
                      });
                    },
                  ),
                ),
              Positioned(
                bottom: height * 0.001,
                left: width * 0.01,
                child: IconButton(
                  icon: Icon(
                    controller.value.volume > 0
                        ? Icons.volume_up
                        : Icons.volume_off,
                    color: Colors.white,
                    size:DeviceUtils.isTablet(context) ? width * 0.04: width * 0.07,
                  ),
                  onPressed: () {
                    state.setState(() {
                      if (controller.value.volume > 0) {
                        controller.setVolume(0);
                      } else {
                        controller.setVolume(1.0);
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildEventBannerCard(String imagePath,double width, double height) {
    return SizedBox(
      child: Card(
        elevation: 0,
        margin: EdgeInsets.symmetric(
            horizontal: width * 0.0001, vertical: height * 0.001),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: imagePath,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBannerCard(String imagePath,double width, double height) {
    return SizedBox(
      child: Card(
        elevation: 0,
        margin: EdgeInsets.symmetric(
            horizontal: width * 0.001, vertical: height * 0.001),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: imagePath,
              fit: BoxFit.fill,
              width: double.infinity,
              height: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryCard(String title, String imagePath,double width, double height,BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CachedNetworkImage(
          imageUrl: imagePath,
          imageBuilder: (context, imageProvider) => CircleAvatar(
            backgroundColor: Colors.white,
            radius:DeviceUtils.isTablet(context)?width * 0.050: width * 0.08,
            backgroundImage: imageProvider,
          ),
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: CircleAvatar(
              backgroundColor: Colors.grey[300],
              radius:DeviceUtils.isTablet(context)?width * 0.050: width * 0.08,
            ),
          ),
          errorWidget: (context, url, error) => Icon(Icons.error),
        ),
        SizedBox(height: height * 0.001),
        SizedBox(
          height: height * 0.036,
          width: width * 0.19,
          child: Text(
            title,
            style: AppTextStyles.body(
              color: Colors.black,
              fontSize:DeviceUtils.isTablet(context)? width * 0.018 : width * 0.027,
              fontWeight: FontWeight.w400
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget buildBestsellerCard(
      BuildContext context,
      String name,
      String price,
      String imagePath,
      String productDescription,
      GetBestProductDetails product,
      double width, double height,
      State state,
      Map<int, bool> productAvailabilityMap,
      String? CustomerIDS,int? storeid,
      bool hasDiscount,
      String discountLabel,
      ) {
    bool isAvailable = productAvailabilityMap[product.productId] ?? true;
    return SizedBox(
      width: DeviceUtils.isTablet(context)  ? width * 0.31 :width * 0.46,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),),
        elevation: 7,
        shadowColor: Colors.white.withOpacity(0.5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.zero,),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Image.network(
                          Baseurl.Apiurl + imagePath,
                          width: double.infinity,
                          height: height * 0.130,
                          fit: BoxFit.cover,
                          cacheWidth: (height * 0.130 * MediaQuery.of(context).devicePixelRatio).round(),
                        );
                      },
                    )
                ),
                if (hasDiscount && discountLabel.isNotEmpty)
                Positioned(
                  top: 5,
                  right: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                      ),
                    ),
                    child: Text(
                      discountLabel,
                      style: AppTextStyles.body(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize:DeviceUtils.isTablet(context)? width * 0.02:width * 0.028,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: width * 0.01, top: height * 0.01),
                  child: SizedBox(width: width * 0.4,
                    child: Text(
                      name,
                      style: AppTextStyles.body(fontSize: DeviceUtils.isTablet(context)  ? width * 0.020: width * 0.03 , color: Colors.black, fontWeight: FontWeight.w500),
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                SizedBox(height: height * 0.003,),
                Padding(
                  padding: EdgeInsets.only(left: width * 0.01),
                  child: SizedBox(
                    width:  width * 0.4,
                    child: Text(productDescription,
                      style: AppTextStyles.body(fontSize: DeviceUtils.isTablet(context)  ? width * 0.015 : width * 0.021, color: Colors.grey, fontWeight: FontWeight.w400),
                      softWrap: true, overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: width * 0.01, top: height * 0.02),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text('₹$price',
                        style: AppTextStyles.body(
                          color: hasDiscount ? const Color(0xFF00AA5B) : Colors.black,
                          fontSize:DeviceUtils.isTablet(context)  ? width * 0.020 :width * 0.037 , fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(width: DeviceUtils.isTablet(context)  ? width * 0.13 : width * 0.2,
                        height: height * 0.04,
                       child: AddButtonOrCounterWidget(
                          context: context,
                          product: product,
                          isAvailable: isAvailable,
                          width: width,
                          height: height,
                          state: state,
                          CustomerIDS: CustomerIDS,
                          storeid: storeid,
                          price: price,
                        ),

                      )
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildRecommendCard(
      String name,
      String price,
      String imagePath,
      String productDescription,
      GetBestProductDetails product,
      double width, double height,
      BuildContext context,
      State state,
      String? CustomerIDS,
      int? storeid,
      bool hasDiscount,
      String discountLabel,
      ) {
    return SizedBox(
      width: DeviceUtils.isTablet(context)  ? width * 0.32 :width * 0.46,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 7,
        shadowColor: Colors.white.withOpacity(0.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                    bottom: Radius.zero,
                  ),
                  child: Image.network(
                    Baseurl.Apiurl + imagePath,
                    width: double.infinity,
                    height: height * 0.130,
                    fit: BoxFit.cover,
                    cacheHeight: (height * 0.130 * MediaQuery.of(context).devicePixelRatio).round(),

                  ),
                ),
                if (hasDiscount && discountLabel.isNotEmpty)
                  Positioned(
                    top: 5,
                    right: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(8),
                          bottomLeft: Radius.circular(8),
                        ),
                      ),
                      child: Text(
                        discountLabel,
                        style: AppTextStyles.body(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize:DeviceUtils.isTablet(context)? width * 0.02:width * 0.028,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: width * 0.01, top: height * 0.01),
                  child: SizedBox(
                    width: width * 0.4,
                    child: Text(
                      name,
                      style: AppTextStyles.body(fontSize: DeviceUtils.isTablet(context)  ? width * 0.020: width * 0.03 , color: Colors.black, fontWeight: FontWeight.w500),

                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                SizedBox(height: height * 0.0001,),
                Padding(
                  padding: EdgeInsets.only(left: width * 0.01),
                  child: SizedBox(
                    width: width * 0.4,
                    child: Text(
                      productDescription,
                      style: AppTextStyles.body(fontSize: DeviceUtils.isTablet(context)  ? width * 0.015 : width * 0.021, color: Colors.grey, fontWeight: FontWeight.w400),

                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Padding(padding: EdgeInsets.only(left: width * 0.01, top: height * 0.02),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '₹$price',
                        style: AppTextStyles.body(
                          color: hasDiscount ? const Color(0xFF00AA5B) : Colors.black,
                          fontSize:DeviceUtils.isTablet(context)  ? width * 0.020 :width * 0.037 , fontWeight: FontWeight.bold,

                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: DeviceUtils.isTablet(context)  ? width * 0.13 : width * 0.2,
                        height: height * 0.04,
                        child: product.stockQuantity == 0
                            ? Container(
                          child: Container(
                            padding:  EdgeInsets.symmetric(horizontal: width * 0.01, vertical: height * 0.01),
                            decoration: BoxDecoration(
                              color:  const Color(0xffFFE3D4),
                              border: Border.all(color:  const Color(0xffF36D27), width: 1.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              child: Center(
                                child: Text("Out Of Stock",
                                  style: AppTextStyles.body(
                                      color: Colors.black,
                                      fontSize:DeviceUtils.isTablet(context) ?width * 0.016: width * 0.025),
                                ),
                              ),
                              onTap: () {ToastService.showError(context,"Out Of Stock");},
                            ),
                          ),
                        )
                            : Provider.of<ProductCountProvider>(context).productCount != null
                            ? Provider.of<ProductCountProvider>(context).productCount!.productCounts[product.productId] !=null
                            ? Transform.translate(
                            offset: const Offset(-6, 0),
                            child: SizedBox(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                                decoration: BoxDecoration(
                                  color: const Color(0xffFFE3D4),
                                  border: Border.all(
                                      color: const Color(0xffF36D27), width: 1.5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    InkWell(
                                        onTap: () async {
                                          int currentCount = Provider.of<ProductCountProvider>(context, listen: false)
                                              .productCount!.productCounts[product.productId] ?? 0;
                                          triggerVibration();
                                          if (currentCount > 1) {
                                            final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                            await addToCartProvider.addNonCustomizableToCart(
                                              customerId: int.parse(CustomerIDS.toString()),
                                              storeId: int.parse(storeid.toString()),
                                              productId: product.productId,
                                              price: (currentCount - 1) *  product.productPrice,
                                              quantity: currentCount - 1,
                                            );

                                            Provider.of<ProductCountProvider>(context, listen: false)
                                                .productCount!
                                                .productCounts[product.productId] = currentCount - 1;
                                          }
                                          else if (currentCount == 1) {
                                            final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                            await addToCartProvider.addNonCustomizableToCart(
                                              customerId: int.parse(CustomerIDS.toString()),
                                              storeId: int.parse(storeid.toString()),
                                              productId: product.productId,
                                              price: (currentCount - 1) *  product.productPrice,
                                              quantity: currentCount - 1,
                                            );

                                            Provider.of<ProductCountProvider>(context, listen: false)
                                                .productCount!
                                                .productCounts
                                                .remove(product.productId);
                                          }
                                          state.setState(() {});
                                        },

                                        child:  Padding(
                                          padding: EdgeInsets.all(1),
                                          child: Icon(Icons.remove,
                                            color: Colors.black,
                                            size: DeviceUtils.isTablet(context) ? 25 :20 ,),
                                        )),
                                    Text(
                                      Provider.of<ProductCountProvider>(context, listen: false).productCount!.productCounts[product.productId].toString(),
                                      style: AppTextStyles.body(
                                        color: const Color(0xffF36D27),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    InkWell(
                                        onTap: () async {
                                          int currentCount = Provider.of<ProductCountProvider>(context, listen: false).productCount!.productCounts[product.productId] ?? 0;
                                          triggerVibration();
                                          if (currentCount >= product.stockQuantity!) {
                                            ToastService.showError(context,"Out Of Stock");
                                            return;
                                          }

                                          final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                          await addToCartProvider.addNonCustomizableToCart(
                                            customerId: int.parse(CustomerIDS.toString()),
                                            storeId: int.parse(storeid.toString()),
                                            productId: product.productId,
                                            price: (currentCount + 1) *  product.productPrice,
                                            quantity: currentCount + 1,
                                          );
                                          Provider.of<ProductCountProvider>(context, listen: false).productCount!.productCounts[product.productId] = currentCount + 1;
                                          state.setState(() {});
                                        },
                                        child:  Padding(
                                          padding: EdgeInsets.all(1),
                                          child: Icon(Icons.add, color: Colors.black,
                                            size: DeviceUtils.isTablet(context) ? 25 :20 ,),
                                        )),
                                  ],
                                ),
                              ),
                            ))
                            : Padding(
                          padding: EdgeInsets.only(
                              left: width * 0.06,
                              top: height * 0.001),
                          child: GestureDetector(
                            onTap: () async {
                              if (Commonmethod.CustomerId.isNotEmpty) {
                                triggerVibration();
                                final addToCartProvider = Provider.of<AddToCartProvider>(context, listen: false);
                                bool isAdded = await addToCartProvider.addToCart(
                                  int.parse(CustomerIDS!),
                                  storeid!,
                                  AddToCartRequest(
                                    products: [
                                      Productadd(
                                        productId: product.productId,
                                        cartProductMapId: 0,
                                        productPrice: double.tryParse(price) ?? 0.0,
                                        toppingMapIds: [],
                                        sizeMappingIds: product.isCustomizable
                                            ? product.sizeDetails.where((e) => e.isDefault).map((e) => e.sizeMappingId).toList() : [],
                                        quantity: 1,
                                      )
                                    ],
                                    price: double.tryParse(price) ?? 0.0,
                                  ),
                                );
                                Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(Commonmethod.CustomerId));

                              } else {
                                Navigator.pushReplacementNamed(context, '/Login');
                              }
                            },
                            child: Icon(
                              Icons.add_circle_rounded,
                              color: const Color(0xFFF36D27),
                              size:DeviceUtils.isTablet(context) ?width * 0.05: width * 0.075,
                            ),
                          ),
                        )
                            : Padding(
                          padding: EdgeInsets.only(
                              left: width * 0.06, top: height * 0.001),
                          child: GestureDetector(
                            onTap: () async {
                              if (Commonmethod.CustomerId.isNotEmpty) {
                                triggerVibration();
                                final addToCartProvider = Provider.of<AddToCartProvider>(context, listen: false);
                                bool isAdded = await addToCartProvider.addToCart(
                                  int.parse(CustomerIDS!),
                                  storeid!,
                                  AddToCartRequest(
                                    products: [
                                      Productadd(
                                        productId: product.productId,
                                        cartProductMapId: 0,
                                        productPrice: double.tryParse(price) ?? 0.0,
                                        toppingMapIds: [],
                                        sizeMappingIds: product.isCustomizable ? product.sizeDetails.where((e) => e.isDefault)
                                            .map((e) => e.sizeMappingId).toList() : [],
                                        quantity: 1,
                                      )
                                    ],
                                    price: double.tryParse(price) ?? 0.0,
                                  ),
                                );
                                Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(Commonmethod.CustomerId));

                              } else {
                                Navigator.pushReplacementNamed(context, '/Login');
                              }
                            },
                            child: Icon(
                              Icons.add_circle_rounded,
                              color: const Color(0xFFF36D27),
                              size:DeviceUtils.isTablet(context)?width * 0.05 : width * 0.08,                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLettersCard(String imagePath, BuildContext context, double width, double height,) {
    return Center(
      child: SizedBox(
        width: DeviceUtils.isTablet(context) ? width * 0.92:  width * 0.93,
        height: DeviceUtils.isTablet(context) ? height * 0.20:height * 0.185,
        child: Card(
          color: const Color(0xfffffd6c0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 7,
          shadowColor: Colors.white.withOpacity(0.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                    vertical: height * 0.01, horizontal: width * 0.03),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(
                    imagePath,
                    width:DeviceUtils.isTablet(context) ?width * 0.05: width * 0.07,
                    height: DeviceUtils.isTablet(context) ?width * 0.05: width * 0.062,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.03),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Partner with Us – Start Your Own Le Atti Café!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(
                        fontWeight: FontWeight.w600,
                        fontSize: DeviceUtils.isTablet(context) ? width * 0.020 : width * 0.036,
                      ),
                    ),
                    Text(
                      'Interested in owning an Le Atti Café franchise? Fill out the enquiry form, and let’s start this exciting journey together!',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(
                          fontSize: DeviceUtils.isTablet(context) ? width * 0.020:width * 0.028,
                          color: const Color(0xFF3B3B3B),
                          fontWeight: FontWeight.w400),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        top: height * 0.01,
                      ),
                      child: SizedBox(
                        width:DeviceUtils.isTablet(context) ? width * 0.25: width * 0.32,
                        height:DeviceUtils.isTablet(context) ?height * 0.035: height * 0.04,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChangeNotifierProvider(
                                  create: (context) => CreateFranchiseEnquiry(),
                                  child: const FranchiseEnquiryForm(),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF36D27),
                              padding: EdgeInsets.symmetric(
                                  vertical: height * 0, horizontal: width * 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0),
                          child: Text(
                            'Franchise Enquiry',
                            style: AppTextStyles.body(
                              fontSize: DeviceUtils.isTablet(context) ? width * 0.020:width * 0.0312,
                              color: const Color(0xFFFFFFFF),
                              height: height * 0.001,
                              fontWeight: FontWeight.w500
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildStoriesCard(String imagePath, BuildContext context,double width, double height) {

    return Center(
      child: SizedBox(

        width:DeviceUtils.isTablet(context) ?width * 0.92 : width * 0.97,
        child: Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 7,
          shadowColor: Colors.white.withOpacity(0.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.asset(
                  imagePath,
                  width: double.infinity,
                  height: height * 0.192,
                  fit: BoxFit.fill,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: height * 0.02,
                  bottom: height * 0.02,
                  right: width * 0.01,
                  left: width * 0.03,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'The Secret Behind Le Atti Cafes Irresistible Coffee Blends',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(
                        fontWeight: FontWeight.bold,
                        fontSize:DeviceUtils.isTablet(context) ? width * 0.025 :  width * 0.0385,
                      ),
                    ),
                    Text(
                      'Discover the story of how we craft our signature coffee that keeps you coming back for more.',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body(
                        fontSize:DeviceUtils.isTablet(context) ? width * 0.020 :  width * 0.032,
                        color: Colors.grey,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        top: height * 0.02,
                      ),
                      child: SizedBox(
                        width: width * 0.23,
                        height: height * 0.042,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const NewArticlesdetailspage()));
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF36D27),
                              padding: EdgeInsets.symmetric(
                                  vertical: height * 0, horizontal: width * 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0),
                          child: Text(
                            'Know More',
                            style: AppTextStyles.body(
                              fontSize: DeviceUtils.isTablet(context) ? width * 0.020 :width * 0.034,
                              color: const Color(0xFFFFFFFF),
                              height: height * 0.001,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

// class ReverseTriangleClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     double curveRadius = size.width * 0.2;
//     Path path = Path();
//     path.moveTo(size.width, 0); // Start at top-right
//     path.lineTo(0, 0);          // Move to top-left
//     path.lineTo(size.width, size.height); // Draw diagonal to bottom-right
//     path.close();
//     return path;
//   }
//
//   @override
//   bool shouldReclip(ReverseTriangleClipper oldClipper) => false;
// }
