import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../app_imports.dart';
import '../CategoryPage/category_page.dart';

class NewProductDetailsPage extends StatefulWidget {
  final int dmtypeId;

  const NewProductDetailsPage(
      {super.key, required this.dmtypeId,});

  @override
  State<NewProductDetailsPage> createState() => _NewProductDetailsPageState();
}

class _NewProductDetailsPageState extends State<NewProductDetailsPage> {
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
    final mediaquery = MediaQuery
        .of(context)
        .size;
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
                    'New Launch',
                    style: AppTextStyles.title(
                      fontSize: DeviceUtils.isTablet(context)
                          ? width * 0.035
                          : width * 0.048,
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
                  ? const Center(
                  child: Text('No Digital marketing data available.'))
                  : Stack(
                children: [
                  LayoutBuilder(builder: (context, constraints) {
                    return SingleChildScrollView(
                        child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ), child: IntrinsicHeight(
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
                                          Baseurl.imageurl +
                                              digitalmarketing.innerImage,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, _) {
                                            return const Center(
                                              child: Text(
                                                  'Image not available',
                                                  style: TextStyle(
                                                      color: Colors.black)),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                  if (digitalmarketing
                                      .innerImage[_currentIndex].length > 1)
                                    Positioned(
                                      bottom: height * 0.01,
                                      left: width * 0.45,
                                      child: AnimatedSmoothIndicator(
                                        activeIndex: _currentIndex,
                                        count: digitalmarketing
                                            .innerImage[_currentIndex].length,
                                        effect: WormEffect(
                                          dotHeight: height * 0.01,
                                          dotWidth: width * 0.02,
                                          activeDotColor: Colors.orange,
                                          dotColor: Colors.grey,
                                        ),
                                        onDotClicked: (index) {
                                          _pageController.animateToPage(
                                            index,
                                            duration: const Duration(
                                                milliseconds: 300),
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: width * 0.05,
                                    vertical: height * 0.02),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment
                                      .start,
                                  children: [
                                    Text(
                                      digitalmarketing.title,
                                      style: AppTextStyles.title(
                                        fontSize: width * 0.04,
                                        fontWeight: FontWeight.bold,

                                      ),
                                    ),
                                    SizedBox(height: height * 0.005),
                                    Text(
                                      digitalmarketing.highlightPoints,
                                      style: AppTextStyles.body(
                                        fontSize: width * 0.035,
                                        color: Color(0xff00AA5B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: height * 0.02),
                                    Text(
                                      digitalmarketing.description,
                                      style: AppTextStyles.body(
                                          fontSize: width * 0.035,
                                          color: Color(0xff475467),
                                          fontWeight: FontWeight.w400
                                      ),
                                    ),
                                    SizedBox(height: height * 0.02),
                                    Text(
                                      "Your Special",
                                      style: AppTextStyles.body(
                                          fontSize: width * 0.038,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600
                                      ),
                                    ),

                                    SizedBox(
                                      height: DeviceUtils.isTablet(context)
                                          ? height * 0.25
                                          : height * 0.23,
                                      child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment
                                                .spaceEvenly,
                                            children: List.generate(
                                                digitalmarketing.products
                                                    .length, (i) {
                                              final product = digitalmarketing
                                                  .products[i];
                                              final discount = digitalmarketing
                                                  .discounts.isNotEmpty
                                                  ? digitalmarketing.discounts
                                                  .first
                                                  : null;

                                              String discountLabel = '';
                                              if (discount != null) {
                                                if (discount.isPercentage) {
                                                  discountLabel = "${discount
                                                      .percentage} OFF";
                                                } else {
                                                  discountLabel =
                                                  "₹${discount.amount % 1 == 0
                                                      ? discount.amount
                                                      .toInt()
                                                      : discount.amount} OFF";
                                                  print("discount :$discountLabel");
                                                }
                                              }

                                              return buildnewproductCard(
                                                product.productName,
                                                product.productPrice,
                                                product.productImage,
                                                product.productDescription,
                                                mediaquery.width,
                                                mediaquery.height,
                                                discount != null,
                                                discountLabel,
                                              );
                                            }),
                                          )
                                      ),
                                    ),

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
                                    onPressed: () async {
                                      if (digitalmarketing.stores.isNotEmpty) {
                                        final store = digitalmarketing.stores.first;
                                        final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
                                        await _secureStorage.write(key: 'storeID', value: store.storeId.toString());
                                        Commonmethod.storeidvalue = store.storeId;
                                        print("commonmethod: ${Commonmethod.storeidvalue}");
                                        await _secureStorage.write(key: 'storeName', value: store.storeName);
                                        await _secureStorage.write(key: 'contactNumber', value: store.contactnumber.toString());

                                        await Provider.of<CategoryProvider>(context, listen: false).fetchCategories(context,Commonmethod.storeidvalue);

                                        Baseurl.categoryid = Provider.of<CategoryProvider>(context, listen: false)
                                            .categories[0]['categoryId'];
                                      }

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => BurgerPage(
                                            categoryID: digitalmarketing.products.first.categoryId!,
                                            productId: digitalmarketing.products.first.productId!,
                                            isFromSearch: true,
                                          ),
                                        ),
                                      );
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
                                      'Order Now',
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
  Widget buildnewproductCard(String name,
      double price,
      String imagePath,
      String productDescription,
      double width, double height,
      bool hasDiscount,
      String discountLabel,) {
    return SizedBox(
      width: DeviceUtils.isTablet(context) ? width * 0.32 : width * 0.46,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 6,
        shadowColor: Colors.white.withOpacity(0.3),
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
                    cacheHeight: (height * 0.130 * MediaQuery
                        .of(context)
                        .devicePixelRatio).round(),

                  ),
                ),
                if (hasDiscount && discountLabel.isNotEmpty)
                  Positioned(
                    top: 5,
                    right: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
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
                          fontSize: DeviceUtils.isTablet(context) ? width *
                              0.02 : width * 0.028,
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
                  padding: EdgeInsets.only(
                      left: width * 0.01, top: height * 0.01),
                  child: SizedBox(
                    width: width * 0.4,
                    child: Text(
                      name,
                      style: AppTextStyles.body(fontSize: DeviceUtils
                          .isTablet(context) ? width * 0.020 : width * 0.03,
                          color: Colors.black,
                          fontWeight: FontWeight.w500),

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
                      style: AppTextStyles.body(fontSize: DeviceUtils
                          .isTablet(context) ? width * 0.015 : width * 0.021,
                          color: Colors.grey,
                          fontWeight: FontWeight.w400),
                      maxLines: 4,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Padding(padding: EdgeInsets.only(
                    left: width * 0.02, top: height * 0.01),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        '₹$price',
                        style: AppTextStyles.body(
                          color: hasDiscount
                              ? const Color(0xFF00AA5B)
                              : Colors.black,
                          fontSize: DeviceUtils.isTablet(context) ? width *
                              0.020 : width * 0.038, fontWeight: FontWeight
                            .bold,

                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: height * 0.005,),
              ],
            ),
          ],
        ),
      ),
    );
  }
}