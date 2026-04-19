import 'package:atticafe/Reuse/consts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';

import '../../CommonMethods/common_methods.dart';
import '../../Model/CategoryModel/cart_map_model.dart';
import '../../Model/CategoryModel/subcategory_model.dart';
import '../../Model/EventPageModel/event_products_add_model.dart';
import '../../Provider/CartProvider/add_to_cart_noncustomizable_provider.dart';
import '../../Provider/CartProvider/get_cart_product_detail_provider.dart';
import '../../Provider/CategoryProvider/category_provider.dart';
import '../../Provider/DashboardProvider/search_provider.dart';
import '../../Provider/FilterCategoryProvider/category_filter_provider.dart';
import '../../Provider/MyCartProvider/cartdetails_with_gst_provider.dart';
import '../../Provider/ProductProvider/product_count_provider.dart';
import '../../Provider/ProductProvider/product_detailsby _categoryid_provider.dart';
import '../../Provider/product_detailsby_cartproductmapid_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../CategoryPage/category_page.dart';
import '../LoginPage/login_page.dart';
import '../NavbarPage/globalnavbar_page.dart';
import 'landing_page.dart';

class Search extends StatefulWidget
{
  final bool isFromCreateEvent;
  final int categoryID;
  final bool isFromSearch;
  final int? productId;

  const Search({
    required this.categoryID,
    this.isFromCreateEvent = false,
    this.isFromSearch = false,
    this.productId
  });

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search>
{
  final ScrollController _scrollController = ScrollController();
  TextEditingController searchController = TextEditingController();
  Map<int, SelectedProductData> eventProductCounts = {};
  final bool _isLoading = false;
  int pageNo = 1;
  List<Product> productValue = [];
  List<Product> initialValue = [];
  List<Product> filteredProducts = [];
  List<GetSubctageorymodel> subcategory = [];
  bool visibility = false;
  bool filterVisibility = false;
  bool customization = false;
  bool reCustomization = false;
  final String sampleImage = 'https://via.placeholder.com/150';
  int selectedIndex = -1;
  double reInitialAmount = 0;
  int _selectedIndex = -1;
  int _reselectedIndex = -1;
  List<int> selectedIndexes = [];
  List<int> reCustomSelectedIndexes = [];
  int addProductId = -1;
  String? selectedSortOption;
  String? selectedVegFilter;
  int moreProductId = -1;
  double productPrice = 0;
  double sizePrice = 0;
  List<String> selectedOthers = [];
  int productCountInstance = 1;
  String? customerIDS;
  double amount = 0;
  int reCustomizationProductCount = 1;
  double reCustomizationAmount = 0;
  double reCustomizationProductPrice = 0;
  int? storeId;
  double reCustomizationProductSizePrice = 0;
  bool isNavigatedFromLandingPage = true;
  Map<int, bool> productAvailabilityMap = {};

  @override
  void initState()
  {
    super.initState();
    pageNo = 1;
    customerIDS = Commonmethod.CustomerId;
    storeId = Commonmethod.storeidvalue;

    // Initialize product count provider
    if (customerIDS != null && customerIDS!.isNotEmpty)
    {
      Provider.of<ProductCountProvider>(context, listen: false)
          .fetchProductCount(int.parse(customerIDS!));
    }

    WidgetsBinding.instance.addPostFrameCallback((_)
    {
      final searchProvider =
      Provider.of<SearchProvider>(context, listen: false);
      searchProvider.SearchData('', '1');
      _scrollController.addListener(_onScroll);
    }
    );

    WidgetsBinding.instance.addPostFrameCallback((_)
    {
      initialLoad();
    }
    );
  }

  Future<void> initialLoad() async
  {
    customerIDS = Commonmethod.CustomerId;
    storeId = Commonmethod.storeidvalue;

    final productProvider =
    Provider.of<ProductProvider>(context, listen: false);
    final productCountProvider =
    Provider.of<ProductCountProvider>(context, listen: false);
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    final customProductEdit =
    Provider.of<Customproductedit>(context, listen: false);
    final categoryProvider =
    Provider.of<CategoryProvider>(context, listen: false);

    customProductEdit.clearProdusctResponse();

    await Future.wait([
      productProvider.fetchProductsByCategoryId(
          widget.categoryID, int.parse(storeId.toString()),context),
      if (customerIDS != null && customerIDS!.isNotEmpty)
        productCountProvider.fetchProductCount(int.parse(customerIDS!)),
      filterProvider.fetchFiltersByCategoryId(widget.categoryID)
    ]);

    if (widget.isFromSearch && widget.productId != null)
    {
      int index =
      filteredProducts.indexWhere((p) => p.productId == widget.productId);
      if (index != -1)
      {
        final selectedProduct = filteredProducts.removeAt(index);
        filteredProducts.insert(0, selectedProduct);
      }
    }

    selectedIndex = categoryProvider.categories
        .indexWhere((test) => test['categoryId'] == widget.categoryID);
  }

  Future<void> startinitialload() async
  {
    if (mounted)
    {
      setState(()
      {
      }
      );
    }

    final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
    customerIDS = await secureStorage.read(key: "customerID");

    if (customerIDS != null && customerIDS!.isNotEmpty)
    {
      await Provider.of<ProductCountProvider>(context, listen: false)
          .fetchProductCount(int.parse(customerIDS.toString()));
    }
  }

  Future<void> successLoad() async
  {
    int selectedPro = selectedIndex;

    final productCountProvider =
    Provider.of<ProductCountProvider>(context, listen: false);
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    final customProductEdit =
    Provider.of<Customproductedit>(context, listen: false);
    final categoryProviderInstance =
    Provider.of<CategoryProvider>(context, listen: false);

    await Future.wait([
      if (customerIDS != null && customerIDS!.isNotEmpty)
        productCountProvider
            .fetchProductCount(int.parse(customerIDS.toString())),
      filterProvider.fetchFiltersByCategoryId(
          categoryProviderInstance.categories[selectedIndex]['categoryId']),
      Future(() => customProductEdit.clearProdusctResponse())
    ]);

    selectedIndex = selectedPro;
    setState(()
    {
    }
    );
  }

  void _onScroll()
  {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100)
    {
      if (!_isLoading)
      {
        setState(()
        {
          pageNo++;
        }
        );
        Provider.of<SearchProvider>(context, listen: false)
            .SearchData(searchController.text, pageNo.toString())
            .then((_)
        {
          setState(()
          {
          }
          );
        }
        );
      }
    }
  }

  @override
  void dispose()
  {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context)
  {
    final mediaquery = MediaQuery.of(context).size;
    const int currentIndex = 0;
    final width = mediaquery.width;
    final productCountProvider = Provider.of<ProductCountProvider>(context);

    return GlobalNavbarWrapper(
        currentIndex: 3,
        child: WillPopScope(
            onWillPop: () async
            {
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LandingPage()),
                      (route) => false
              );
              return false;
            },
            child: GestureDetector(
                onTap: ()
                {
                  FocusScope.of(context).unfocus();
                },
                child: Scaffold(
                    resizeToAvoidBottomInset: false,
                    appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      title: Transform.translate(
                        offset: const Offset(-12, 0),
                        child: Text(
                          'Search',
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
                    body: Container(
                        color: Colors.white,
                        child: Column(
                            children: [
                              Padding(
                                  padding:  EdgeInsets.symmetric(horizontal: mediaquery.width * 0.05, vertical: mediaquery.height * 0.015,),
                                  child: Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xffF6F6F6),
                                              border: Border.all(color: Colors.grey.shade200),
                                              borderRadius: BorderRadius.circular(8.0),
                                            ),
                                            child: SizedBox(
                                              height: mediaquery.height * 0.05,
                                              child: TextField(
                                                controller: searchController,
                                                textAlign: TextAlign.start,
                                                textAlignVertical: TextAlignVertical.center,
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  border: InputBorder.none,
                                                  hintText: 'Search for item for more',
                                                  hintStyle: TextStyle(
                                                    color: const Color(0xFF9D9D9D),
                                                    fontSize: mediaquery.width * 0.035,
                                                  ),
                                                  prefixIcon: HugeIcon(
                                                    icon: HugeIcons.strokeRoundedSearch01,
                                                    color: const Color(0xFF888B9A),
                                                    size: mediaquery.width * 0.05,
                                                  ),
                                                  contentPadding: EdgeInsets.symmetric(
                                                    vertical: mediaquery.height * 0.012,
                                                  ),
                                                ),
                                                onChanged: (value) {
                                                  setState(() {
                                                    pageNo = 1;
                                                    Provider.of<SearchProvider>(context, listen: false).productList?.clear();
                                                  });
                                                  Provider.of<SearchProvider>(context, listen: false).SearchData(value, pageNo.toString());
                                                },
                                              ),
                                            ),
                                          ),
                                        )
                                      ]
                                  )
                              ),
                              Expanded(
                                  child: Consumer<SearchProvider>(
                                      builder: (BuildContext context,
                                          SearchProvider provider, Widget? child)
                                      {
                                        final productProvider =
                                        Provider.of<ProductProvider>(context,
                                            listen: false);

                                        if (provider.isLoading &&
                                            provider.productList!.isEmpty)
                                        {
                                          return buildCustomCircularProgressIndicator();
                                        }
                                        if (provider.productList!.isEmpty)
                                        {
                                          return const Center(child: Text('No Data Found'));
                                        }
                                        return ListView.builder(
                                            controller: _scrollController,
                                            itemCount: provider.productList!.length +
                                                (provider.isLoading ? 1 : 0),
                                            itemBuilder: (context, index)
                                            {
                                              if (index >= provider.productList!.length)
                                              {
                                                return buildCustomCircularProgressIndicator();
                                              }
                                              final products = provider.productList![index];

                                              // Get the current count for this product
                                              final currentCount = widget.isFromCreateEvent
                                                  ? (eventProductCounts[products.productId!]
                                                  ?.quantity ??
                                                  0)
                                                  : (productCountProvider
                                                  .productCount?.productCounts[
                                              products.productId!] ??
                                                  0);

                                              return Padding(
                                                padding:  EdgeInsets.symmetric(vertical: mediaquery.height * 0.0001),
                                                child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children:   [
                                                      if (index == 0) ...[
                                                        Container(
                                                          color: const Color(0xffFDF4EC),
                                                          height: mediaquery.height * 0.038,
                                                          width: double.infinity,
                                                          child: Padding(
                                                            padding:  EdgeInsets.symmetric(horizontal: mediaquery.width * 0.05),
                                                            child: Align(
                                                              alignment: Alignment.centerLeft,
                                                              child: RichText(
                                                                text: TextSpan(
                                                                  children: [
                                                                    TextSpan(
                                                                      text: provider.productList!.length.toString(),
                                                                      style:  TextStyle(
                                                                        color: const Color(0xffF36D27),
                                                                        fontSize: mediaquery.width * 0.035,
                                                                        fontWeight: FontWeight.bold,
                                                                        height:  mediaquery.height * 0.0014,
                                                                      ),
                                                                    ),
                                                                     TextSpan(
                                                                      text: ' Results Found',
                                                                      style: TextStyle(
                                                                        color: Colors.black,
                                                                        fontSize: mediaquery.width * 0.033,
                                                                        height: mediaquery.height * 0.0014,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(height: mediaquery.height * 0.01,),
                                                      ],
                                                      Row(
                                                          children: [
                                                            SizedBox(width: mediaquery.width * 0.02),
                                                            Expanded(
                                                                child: GestureDetector(
                                                                    behavior: HitTestBehavior.opaque,
                                                                    onTap: ()
                                                                    {
                                                                      Navigator.push(
                                                                          context,
                                                                          MaterialPageRoute(
                                                                              builder: (context) => BurgerPage(
                                                                                  categoryID: products.categoryId!,
                                                                                  productId: products.productId!,
                                                                                  isFromSearch: true
                                                                              )
                                                                          )
                                                                      );
                                                                    },
                                                                  child: Padding(
                                                                      padding:
                                                                      const EdgeInsets.all(8),
                                                                      child: Column(
                                                                          crossAxisAlignment:
                                                                          CrossAxisAlignment.start,
                                                                          children: [
                                                                            Row(
                                                                                children: [
                                                                                  products.isVeg == true
                                                                                      ? Padding(
                                                                                      padding: EdgeInsets.only(right: mediaquery.width * 0.01),
                                                                                      child:
                                                                                      Image.asset(
                                                                                          'Assets/CategoryPage/veg.png',
                                                                                          width: DeviceUtils.isTablet(context)
                                                                                              ? mediaquery.width * 0.020
                                                                                              : mediaquery.width * 0.032,
                                                                                          height: DeviceUtils.isTablet(context)
                                                                                              ? mediaquery.height * 0.010
                                                                                              : mediaquery.height * 0.032,
                                                                                          color: const Color(0xFF29C310)
                                                                                      )
                                                                                  )
                                                                                      : Padding(padding: EdgeInsets.only(right: mediaquery.width * 0.02),
                                                                                      child:
                                                                                      Image.asset(
                                                                                          'Assets/CategoryPage/nonveg.png',
                                                                                          width: DeviceUtils.isTablet(context) ? mediaquery.width * 0.020 : mediaquery.width * 0.032,
                                                                                          height: DeviceUtils.isTablet(context)
                                                                                              ? mediaquery.height * 0.010
                                                                                              : mediaquery.height * 0.032,
                                                                                          color: const Color(0xFFF02828)
                                                                                      )
                                                                                  ),
                                                                                  Padding(
                                                                                      padding: EdgeInsets.only(
                                                                                          left: DeviceUtils.isTablet(context) ? mediaquery.width * 0.00 : mediaquery.width * 0.003),
                                                                                      child: (products.discountDetails != null && products.discountDetails!.isNotEmpty)
                                                                                          ? Builder(
                                                                                          builder: (context)
                                                                                          {
                                                                                            final discount = products.discountDetails!.first;
                                                                                            final discountText = discount.isPercentage
                                                                                                ? "${discount.percentage} OFF"
                                                                                                : "₹${discount.amount} OFF";

                                                                                            return Container(
                                                                                                padding: EdgeInsets.symmetric(
                                                                                                    horizontal: mediaquery.width * 0.008,
                                                                                                    vertical: mediaquery.height * 0.002
                                                                                                ),
                                                                                                decoration: BoxDecoration(color: const Color(0xFFD9F7E7),
                                                                                                    borderRadius: BorderRadius.circular(3)
                                                                                                ),
                                                                                                child:
                                                                                                Center(
                                                                                                    child:
                                                                                                    Text(
                                                                                                        discountText,
                                                                                                        style: AppTextStyles.body(color: Colors.black,
                                                                                                            fontSize: DeviceUtils.isTablet(context)
                                                                                                                ? mediaquery.width * 0.020
                                                                                                                : mediaquery.width * 0.023,
                                                                                                            fontWeight: FontWeight.w700
                                                                                                        )
                                                                                                    )
                                                                                                )
                                                                                            );
                                                                                          }
                                                                                      )
                                                                                          : const SizedBox()
                                                                                  )
                                                                                ]
                                                                            ),
                                                                            SizedBox(
                                                                                height: mediaquery.height * 0.002),
                                                                            SizedBox(width: mediaquery.width * 0.5,
                                                                                child: Text(
                                                                                    products.productName.toString(),
                                                                                    style:
                                                                                    AppTextStyles.body(color: Colors.black,
                                                                                        fontSize: DeviceUtils.isTablet(context)
                                                                                            ? mediaquery.width * 0.020
                                                                                            : mediaquery.width * 0.031,
                                                                                        fontWeight: FontWeight.bold
                                                                                    ),
                                                                                    softWrap: true,
                                                                                    overflow: TextOverflow.ellipsis,
                                                                                    maxLines: 2
                                                                                )
                                                                            ),
                                                                            SizedBox(height: mediaquery.height * 0.004),
                                                                            SizedBox(width: mediaquery.width * 0.5,
                                                                                child: Text(products.productDescription.toString(),
                                                                                    style: AppTextStyles.body(
                                                                                        color: const Color(0xff7E8392),
                                                                                        fontSize: DeviceUtils.isTablet(context)
                                                                                            ? mediaquery.width * 0.014
                                                                                            : mediaquery.width * 0.024,
                                                                                        fontWeight:  FontWeight.w400
                                                                                    ),
                                                                                    softWrap: true,
                                                                                    overflow: TextOverflow.ellipsis,
                                                                                    maxLines: 2
                                                                                )
                                                                            ),
                                                                            SizedBox(height: mediaquery.height * 0.006),
                                                                            Row(
                                                                                children: [
                                                                                  if (products.discountDetails != null &&
                                                                                      products.discountDetails!.isNotEmpty) ...[
                                                                                    Text(
                                                                                        '₹ ${products.sizeDetails != null && products.sizeDetails!.any((size) => size.isDefault ?? false) ? products.sizeDetails!.firstWhere((size) => size.isDefault ?? false, orElse: () => products.sizeDetails!.first).price.toString() : products.productPrice.toString()}',
                                                                                        style: AppTextStyles.body(
                                                                                            color: const Color(0xFF7E8392),
                                                                                            fontWeight: FontWeight.bold,
                                                                                            fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.020
                                                                                                : mediaquery.width * 0.031,
                                                                                            decoration: TextDecoration.lineThrough
                                                                                        )
                                                                                    ),
                                                                                    SizedBox(width: mediaquery.width * 0.01),
                                                                                    Text(
                                                                                        '₹ ${products.discountDetails!.first.discountPrice.toString()}',
                                                                                        style: AppTextStyles.body(color: const Color(0xFF00AA5B),
                                                                                            fontWeight: FontWeight.bold,
                                                                                            fontSize: DeviceUtils.isTablet(context)
                                                                                                ? mediaquery.width * 0.020
                                                                                                : mediaquery.width * 0.035
                                                                                        )
                                                                                    )
                                                                                  ] else
                                                                                    Text(
                                                                                        '₹ ${products.sizeDetails != null && products.sizeDetails!.any((size) => size.isDefault ?? false) ? products.sizeDetails!.firstWhere((size) => size.isDefault ?? false, orElse: () => products.sizeDetails!.first).price.toString() : products.productPrice.toString()}',
                                                                                        style: AppTextStyles.body(
                                                                                            color: const Color(0xFF00AA5B),
                                                                                            fontWeight: FontWeight.bold,
                                                                                            fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.020 : mediaquery.width * 0.035
                                                                                        )
                                                                                    )
                                                                                ]
                                                                            ),
                                                                            SizedBox(height: mediaquery.height * 0.01),
                                                                            products.isCustomizable ==
                                                                                true ||
                                                                                products.isToppingsCustomizable ==
                                                                                    true
                                                                                ? Container(
                                                                                padding: EdgeInsets.symmetric(
                                                                                    horizontal:
                                                                                    mediaquery
                                                                                        .width *
                                                                                        0.01,
                                                                                    vertical: mediaquery
                                                                                        .height *
                                                                                        0.002),
                                                                                decoration:
                                                                                BoxDecoration(
                                                                                    color: const Color(
                                                                                        0xFFFFF1E9),
                                                                                    borderRadius:
                                                                                    BorderRadius
                                                                                        .circular(
                                                                                        5)
                                                                                ),
                                                                                child: Text(
                                                                                    "Customisable",
                                                                                    style: AppTextStyles.body(
                                                                                        color: const Color(
                                                                                            0xffF36D27),
                                                                                        fontSize:
                                                                                        mediaquery
                                                                                            .width *
                                                                                            0.024,
                                                                                        fontWeight:
                                                                                        FontWeight
                                                                                            .w500)
                                                                                )
                                                                            )
                                                                                : Container()
                                                                          ]
                                                                      )
                                                                  )
                                                                )
                                                            ),
                                                            Padding(padding: EdgeInsets.only(right: mediaquery.width * 0.02),
                                                                child: Stack(
                                                                    children: [
                                                                      Container(
                                                                          height: DeviceUtils.isTablet(context)
                                                                              ? mediaquery.height * 0.10
                                                                              : mediaquery.height * 0.12,
                                                                          width: DeviceUtils.isTablet(context)
                                                                              ? mediaquery.width * 0.20
                                                                              : mediaquery.width * 0.35,
                                                                          decoration: BoxDecoration(
                                                                              borderRadius: const BorderRadius.all(Radius.circular(27)),
                                                                              image: DecorationImage(
                                                                                  image: NetworkImage(Baseurl.Apiurl + products.productImage!),
                                                                                  fit: BoxFit.cover
                                                                              )
                                                                          )
                                                                      ),
                                                                      Padding(
                                                                          padding: EdgeInsets.only(
                                                                              top: DeviceUtils.isTablet(
                                                                                  context) ? mediaquery.height * 0.085
                                                                                  : mediaquery.height * 0.103,
                                                                              left: DeviceUtils.isTablet(context)
                                                                                  ? mediaquery.height * 0.027
                                                                                  : mediaquery.width * 0.064
                                                                          ),
                                                                          child: products.stockQuantity == 0
                                                                              ? SizedBox(
                                                                              width: DeviceUtils.isTablet(context)
                                                                                  ? mediaquery.width * 0.12
                                                                                  : mediaquery.width * 0.225,
                                                                              height: DeviceUtils.isTablet(context)
                                                                                  ? mediaquery.height * 0.033
                                                                                  : mediaquery.height * 0.04,
                                                                              child:
                                                                              Container(
                                                                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                                                                                  decoration:
                                                                                  BoxDecoration(color: const Color(0xffFFE3D4),
                                                                                      border: Border.all(color: const Color(0xffF36D27), width: 1.5),
                                                                                      borderRadius: BorderRadius.circular(12)
                                                                                  ),
                                                                                  child:
                                                                                  InkWell(child:
                                                                                  Center(child:
                                                                                  Text("Out Of Stock",
                                                                                      style: AppTextStyles.body(
                                                                                          color: Colors.black,
                                                                                          fontWeight: FontWeight.w500,
                                                                                          fontSize: DeviceUtils.isTablet(context)
                                                                                              ? mediaquery.width * 0.014
                                                                                              : mediaquery.width * 0.025
                                                                                      )
                                                                                  )
                                                                                  ),
                                                                                      onTap: () {ToastService.showError(context,"Out Of Stock");}
                                                                                  )
                                                                              )
                                                                          )
                                                                              : (currentCount > 0)
                                                                              ? SizedBox(
                                                                              width: DeviceUtils.isTablet(context) ? mediaquery.width * 0.12
                                                                                  : mediaquery.width * 0.225,
                                                                              height: DeviceUtils.isTablet(context)
                                                                                  ? mediaquery.height * 0.033
                                                                                  : mediaquery.height * 0.04,
                                                                              child: Container(
                                                                                  padding: EdgeInsets.symmetric(horizontal: mediaquery.width *0.01, vertical:  mediaquery.height *0.005),
                                                                                  decoration: BoxDecoration(color: const Color(0xffFFE3D4),
                                                                                      border: Border.all(color: const Color(0xffF36D27), width: 1),
                                                                                      borderRadius: BorderRadius.circular(12)
                                                                                  ),
                                                                                  child: Row(
                                                                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                                                      children: [
                                                                                        InkWell(
                                                                                            onTap: () async
                                                                                            {
                                                                                              triggerVibration();
                                                                                              if (widget.isFromCreateEvent)
                                                                                              {
                                                                                                final hasDiscount = products.discountDetails!.isNotEmpty;
                                                                                                final discount = hasDiscount ? products.discountDetails!.first : null;
                                                                                                int currentCount = eventProductCounts[products.productId!]?.quantity ?? 0;
                                                                                                if (currentCount > 0)
                                                                                                {
                                                                                                  eventProductCounts[products.productId!] = SelectedProductData(
                                                                                                      productId: products.productId!,
                                                                                                      productName: products.productName!,
                                                                                                      isVeg: products.isVeg!,
                                                                                                      price: products.productPrice!,
                                                                                                      discountedPrice: products.discountDetails!.isNotEmpty ? products.discountDetails!.first.discountPrice : null,
                                                                                                      quantity: currentCount - 1,
                                                                                                      isPercentage: hasDiscount ? discount?.isPercentage : false,
                                                                                                      percentage: hasDiscount ? discount?.percentage : null,
                                                                                                      amount: hasDiscount ? discount?.amount : null,
                                                                                                      hasDiscount: products.discountDetails!.isNotEmpty,
                                                                                                      stockQuantity: products.stockQuantity!
                                                                                                  );
                                                                                                  setState(()
                                                                                                  {
                                                                                                  }
                                                                                                  );
                                                                                                }
                                                                                              }
                                                                                              else
                                                                                              {
                                                                                                if (products.isCustomizable! || products.isToppingsCustomizable!)
                                                                                                {
                                                                                                  await Provider.of<CartProvider>(context, listen: false).fetchCartDetails(int.parse(customerIDS.toString()), storeId!, products.productId!);
                                                                                                  customization = true;
                                                                                                  moreProductId = products.productId!;
                                                                                                  addProductId = products.productId!;
                                                                                                }
                                                                                                else
                                                                                                {
                                                                                                  final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                                                                                  await addToCartProvider.addNonCustomizableToCart(
                                                                                                      customerId: int.parse(customerIDS.toString()),
                                                                                                      storeId: int.parse(storeId.toString()),
                                                                                                      productId: products.productId!,
                                                                                                      price: (currentCount - 1) * products.productPrice!,
                                                                                                      quantity: currentCount - 1
                                                                                                  );
                                                                                                  setState(()
                                                                                                  {
                                                                                                  }
                                                                                                  );
                                                                                                  await Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                                                                                                  Provider.of<Getallmycartdetailsprovider>(context, listen: false).FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
                                                                                                }
                                                                                              }
                                                                                            },
                                                                                            child: Padding(
                                                                                                padding: const EdgeInsets.all(1),
                                                                                                child: Icon(Icons.remove, color: Colors.black, size: DeviceUtils.isTablet(context) ? mediaquery.width * 0.020 : mediaquery.width * 0.05)
                                                                                            )),
                                                                                        Container(
                                                                                            width: mediaquery.width * 0.05,
                                                                                            decoration: BoxDecoration(color: const Color(0xFFFFE9DD), borderRadius: BorderRadius.circular(5)),
                                                                                            child: Text(
                                                                                                textAlign: TextAlign.center,
                                                                                                currentCount.toString(),
                                                                                                style: AppTextStyles.body(
                                                                                                    color: const Color(0xffF36D27),
                                                                                                    fontWeight: FontWeight.w600,
                                                                                                    fontSize: DeviceUtils.isTablet(context) ? mediaquery.width * 0.020 : mediaquery.width * 0.036
                                                                                                )
                                                                                            )
                                                                                        ),
                                                                                        InkWell(
                                                                                            onTap: () async
                                                                                            {
                                                                                              triggerVibration();
                                                                                              if (widget.isFromCreateEvent)
                                                                                              {
                                                                                                final hasDiscount = products.discountDetails!.isNotEmpty;
                                                                                                final discount = hasDiscount ? products.discountDetails!.first : null;
                                                                                                int currentCount = eventProductCounts[products.productId!]?.quantity ?? 0;
                                                                                                if (currentCount >= products.stockQuantity!)
                                                                                                {
                                                                                                  ToastService.showError(context,"Out Of Stock");
                                                                                                  return;
                                                                                                }
                                                                                                eventProductCounts[products.productId!] = SelectedProductData(
                                                                                                    productId: products.productId!,
                                                                                                    productName: products.productName!,
                                                                                                    isVeg: products.isVeg!,
                                                                                                    price: products.productPrice!,
                                                                                                    discountedPrice: products.discountDetails!.isNotEmpty ? products.discountDetails!.first.discountPrice : null,
                                                                                                    quantity: currentCount + 1,
                                                                                                    isPercentage: hasDiscount ? discount?.isPercentage : false,
                                                                                                    percentage: hasDiscount ? discount?.percentage : null,
                                                                                                    amount: hasDiscount ? discount?.amount : null,
                                                                                                    hasDiscount: products.discountDetails!.isNotEmpty,
                                                                                                    stockQuantity: products.stockQuantity!
                                                                                                );
                                                                                                setState(()
                                                                                                {
                                                                                                }
                                                                                                );
                                                                                              }
                                                                                              else
                                                                                              {
                                                                                                if (products.isCustomizable! || products.isToppingsCustomizable!)
                                                                                                {
                                                                                                  await Provider.of<CartProvider>(context, listen: false).fetchCartDetails(int.parse(customerIDS.toString()), storeId!, products.productId!);
                                                                                                  customization = true;
                                                                                                  moreProductId = products.productId!;
                                                                                                  addProductId = products.productId!;
                                                                                                }
                                                                                                else
                                                                                                {
                                                                                                  int currentCount = productCountProvider.productCount?.productCounts[products.productId!] ?? 0;
                                                                                                  if (currentCount >= products.stockQuantity!)
                                                                                                  {
                                                                                                    ToastService.showError(context,"Out Of Stock");
                                                                                                    return;
                                                                                                  }

                                                                                                  final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                                                                                  await addToCartProvider.addNonCustomizableToCart(
                                                                                                      customerId: int.parse(customerIDS.toString()),
                                                                                                      storeId: int.parse(storeId.toString()),
                                                                                                      productId: products.productId!,
                                                                                                      price: (currentCount + 1) * products.productPrice!,
                                                                                                      quantity: currentCount + 1
                                                                                                  );
                                                                                                  await Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                                                                                                  setState(()
                                                                                                  {
                                                                                                  }
                                                                                                  );

                                                                                                  Provider.of<Getallmycartdetailsprovider>(context, listen: false).FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
                                                                                                  setState(()
                                                                                                  {
                                                                                                  }
                                                                                                  );
                                                                                                }
                                                                                              }
                                                                                            },
                                                                                            child: Padding(padding: const EdgeInsets.all(1), child: Icon(Icons.add, color: Colors.black, size: DeviceUtils.isTablet(context) ? mediaquery.width * 0.020 : mediaquery.width * 0.05)))
                                                                                      ]
                                                                                  )
                                                                              )
                                                                          )
                                                                              : SizedBox(
                                                                              width: DeviceUtils.isTablet(
                                                                                  context)
                                                                                  ? mediaquery.width *
                                                                                  0.12
                                                                                  : mediaquery.width *
                                                                                  0.225,
                                                                              height: DeviceUtils.isTablet(
                                                                                  context)
                                                                                  ? mediaquery.height *
                                                                                  0.033
                                                                                  : mediaquery.height *
                                                                                  0.04,
                                                                              child:
                                                                              ElevatedButton(
                                                                                  onPressed:
                                                                                      () async
                                                                                  {
                                                                                    triggerVibration();
                                                                                    if (widget
                                                                                        .isFromCreateEvent)
                                                                                    {
                                                                                      final hasDiscount = products
                                                                                          .discountDetails!
                                                                                          .isNotEmpty;
                                                                                      final discount = hasDiscount
                                                                                          ? products.discountDetails!.first
                                                                                          : null;
                                                                                      int currentCount =
                                                                                          eventProductCounts[products.productId!]?.quantity ?? 0;
                                                                                      if (currentCount >=
                                                                                          products.stockQuantity!)
                                                                                      {
                                                                                        ToastService.showError(context,"Out Of Stock");
                                                                                        return;
                                                                                      }
                                                                                      eventProductCounts[products.productId!] =
                                                                                          SelectedProductData(
                                                                                              productId:
                                                                                              products.productId!,
                                                                                              productName:
                                                                                              products.productName!,
                                                                                              isVeg:
                                                                                              products.isVeg!,
                                                                                              price:
                                                                                              products.productPrice!,
                                                                                              discountedPrice: products.discountDetails!.isNotEmpty
                                                                                                  ? products.discountDetails!.first.discountPrice
                                                                                                  : null,
                                                                                              quantity:
                                                                                              1,
                                                                                              isPercentage: hasDiscount
                                                                                                  ? discount?.isPercentage
                                                                                                  : false,
                                                                                              percentage: hasDiscount
                                                                                                  ? discount?.percentage
                                                                                                  : null,
                                                                                              amount: hasDiscount
                                                                                                  ? discount?.amount
                                                                                                  : null,
                                                                                              hasDiscount:
                                                                                              products.discountDetails!.isNotEmpty,
                                                                                              stockQuantity:
                                                                                              products.stockQuantity!
                                                                                          );
                                                                                      setState(
                                                                                              ()
                                                                                          {
                                                                                          }
                                                                                      );
                                                                                    }
                                                                                    else
                                                                                    {
                                                                                      if (customerIDS == null ||
                                                                                          customerIDS.toString().isEmpty)
                                                                                      {
                                                                                        Navigator.pop(context);
                                                                                        Navigator.of(context).pushAndRemoveUntil(
                                                                                            MaterialPageRoute(builder: (context) => LoginPage(onCompleted: ()
                                                                                            {
                                                                                            }
                                                                                            )),
                                                                                                (route) => false
                                                                                        );
                                                                                        return;
                                                                                      }

                                                                                      if (products.isCustomizable! ||
                                                                                          products.isToppingsCustomizable!)
                                                                                      {
                                                                                        addProductId =
                                                                                        products.productId!;
                                                                                        if (productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).isCustomizable ==
                                                                                            true)
                                                                                        {
                                                                                          _selectedIndex = productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).sizeDetails.indexWhere((test) => test.isDefault == true);
                                                                                          amountSize(productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).sizeDetails.firstWhere((test) => test.isDefault == true).price);
                                                                                        }
                                                                                        else
                                                                                        {
                                                                                          _selectedIndex = 0;
                                                                                          amountSize(productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).productPrice);
                                                                                        }
                                                                                        visibility =
                                                                                        true;
                                                                                        setState(()
                                                                                        {
                                                                                        }
                                                                                        );
                                                                                      }
                                                                                      else
                                                                                      {
                                                                                        final addToCartProvider =
                                                                                        Provider.of<NonAddToCartProvider>(context, listen: false);
                                                                                        await addToCartProvider.addNonCustomizableToCart(
                                                                                            customerId: int.parse(customerIDS.toString()),
                                                                                            storeId: int.parse(storeId.toString()),
                                                                                            productId: products.productId!,
                                                                                            price: products.productPrice!,
                                                                                            quantity: 1
                                                                                        );
                                                                                        successLoad();
                                                                                        await Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                                                                                        Provider.of<Getallmycartdetailsprovider>(context, listen: false).FetchMyCartDetails(int.parse(Commonmethod.CustomerId),
                                                                                            storeId!);
                                                                                      }
                                                                                    }
                                                                                  },
                                                                                  style: ElevatedButton
                                                                                      .styleFrom(
                                                                                      backgroundColor: Colors.white,
                                                                                      foregroundColor: Colors.white,
                                                                                      padding: const EdgeInsets
                                                                                          .symmetric(
                                                                                          horizontal:
                                                                                          0,
                                                                                          vertical:
                                                                                          0),
                                                                                      shape:
                                                                                      RoundedRectangleBorder(
                                                                                          borderRadius:
                                                                                          BorderRadius.circular(12),
                                                                                          side: const BorderSide(
                                                                                              color: Color(0xFFF36D27),
                                                                                              width: 1)
                                                                                      ),
                                                                                      elevation:
                                                                                      0
                                                                                  ),
                                                                                  child:
                                                                                  Text(
                                                                                      'ADD',
                                                                                      style: GoogleFonts
                                                                                          .inter(
                                                                                          fontSize: DeviceUtils.isTablet(context)
                                                                                              ? mediaquery.width * 0.02
                                                                                              : mediaquery.width * 0.036,
                                                                                          color:
                                                                                          const Color(0xFFF36D27),
                                                                                          fontWeight:
                                                                                          FontWeight.w600
                                                                                      )
                                                                                  )
                                                                              )
                                                                          )
                                                                      )
                                                                    ]
                                                                )
                                                            )
                                                          ]
                                                      ),
                                                      SizedBox(height: mediaquery.height * 0.0001),
                                                      const Divider(thickness: 0.8,color: Color(0xffE7E7E7),),
                                                    ]
                                                ),
                                              );
                                            }
                                        );
                                      }
                                  )
                              )
                            ]
                        )
                    )))
        )
    );
  }

  void amountSize(double price)
  {
    amount = amount - sizePrice * productCountInstance;
    sizePrice = price;
    amount = amount + price * productCountInstance;
    setState(()
    {
    }
    );
  }
}
