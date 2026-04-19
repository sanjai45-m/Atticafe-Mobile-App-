import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/Model/CategoryModel/product_model.dart';
import 'package:atticafe/Model/ProductCountModel/product_count_model.dart';
import 'package:atticafe/UI/CategoryPage/section_button.dart';
import 'package:atticafe/UI/CategoryPage/topping_button.dart';
import 'package:atticafe/UI/CategoryPage/veg_or_non_veg.dart';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../Model/CategoryModel/cart_post_model.dart';
import '../../Model/CategoryModel/subcategory_model.dart';
import '../../Model/CategoryModel/update_cart_request_model.dart';
import '../../Model/EventPageModel/event_products_add_model.dart';
import '../../Model/ProductRecustomizationModel/product_recustomization_model.dart';
import '../../Provider/CartProvider/add_to_cart_noncustomizable_provider.dart';
import '../../Provider/CartProvider/add_to_cart_provider.dart';
import '../../Provider/CartProvider/get_cart_product_detail_provider.dart';
import '../../Provider/CartProvider/update_recustomization_product_provider.dart';
import '../../Provider/CategoryProvider/category_provider.dart';
import '../../Provider/CategoryProvider/subcategory_detailsby_categoryid_provider.dart';
import '../../Provider/FilterCategoryProvider/category_filter_provider.dart';
import '../../Provider/ProductProvider/SubCategoryProductProvider.dart';
import '../../Provider/ProductProvider/product_detailsby _categoryid_provider.dart';
import '../../Provider/ProductProvider/update_recustomization_details_provider.dart';
import '../../Provider/product_detailsby_cartproductmapid_provider.dart';
import '../../Provider/MyCartProvider/delete_mycart_details_provider.dart';
import '../../Provider/MyCartProvider/cartdetails_with_gst_provider.dart';
import '../../Provider/ProductProvider/product_count_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/loader.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../EventPage/event_productlist_page.dart';
import '../LoginPage/login_page.dart';
import '../MyCartPage/mycart_page.dart';
import 'customize_option.dart';
import 'dash_divider.dart';
import 'filter_button.dart';
import 'filter_icon_buttons.dart';
import 'others_button.dart';

class BurgerPage extends StatefulWidget {
  final int categoryID;
  final int? productId;
  final bool isFromSearch;
  final bool isFromCreateEvent;
  final String? eventType;
  final int? storeId;
  final String? eventDate;
  final int? slotId;
  final int? adultCount;
  final int? childCount;
  final String? storeAddress;
  final String? slotTime;
  final bool? isGst;
  final String? image;

  const BurgerPage({
    super.key,
    required this.categoryID,
    this.productId,
    this.isFromSearch = false,
    this.isFromCreateEvent = false,
    this.eventType,
    this.storeId,
    this.eventDate,
    this.slotId,
    this.adultCount,
    this.childCount,
    this.storeAddress,
    this.slotTime,
    this.isGst,
    this.image
  });

  @override
  State<BurgerPage> createState() => _BurgerPageState();
}

class _BurgerPageState extends State<BurgerPage>
    with AutomaticKeepAliveClientMixin {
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
  late ScrollController _scrollController;
  bool isNavigatedFromLandingPage = true;
  Map<int, SelectedProductData> eventProductCounts = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      initialLoad();
    });
  }

  Future<void> initialLoad() async {
    customerIDS = Commonmethod.CustomerId;
    storeId = Commonmethod.storeidvalue;

    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final productCountProvider = Provider.of<ProductCountProvider>(context, listen: false);
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    final customProductEdit = Provider.of<Customproductedit>(context, listen: false);
    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);

    customProductEdit.clearProdusctResponse();
    await Future.wait([
      productProvider.fetchProductsByCategoryId(
        widget.categoryID, int.parse(storeId.toString()),context),
      if (customerIDS != null && customerIDS!.isNotEmpty)
        productCountProvider.fetchProductCount(int.parse(customerIDS!)),
      filterProvider.fetchFiltersByCategoryId(widget.categoryID),
    ]);

    filteredProducts = productProvider.products;
    initialValue = filteredProducts;

    if (widget.isFromSearch && widget.productId != null) {
      int index = filteredProducts.indexWhere((p) => p.productId == widget.productId);
      if (index != -1) {
        final selectedProduct = filteredProducts.removeAt(index);
        filteredProducts.insert(0, selectedProduct);
      }
    }

    selectedIndex = categoryProvider.categories
        .indexWhere((test) => test['categoryId'] == widget.categoryID);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void applyFilterChanges() {
    setState(() {
      filteredProducts = applyFilters(
        products: initialValue,
        sortBy: selectedSortOption,
        isVegFilter: selectedVegFilter,
        additionalFilters: selectedOthers,
      );
    });

    Navigator.pop(context);
  }

  List<Product> applyFilters({
    required List<Product> products,
    String? sortBy,
    String? isVegFilter,
    List<String>? additionalFilters,
  }) {
    var filteredProducts = List<Product>.from(products);
    if (isVegFilter != null && isVegFilter.isNotEmpty) {
      filteredProducts = filteredProducts
          .where((product) => product.isVeg == (isVegFilter == "Veg"))
          .toList();
    }

    if (additionalFilters != null && additionalFilters.isNotEmpty) {
      filteredProducts = filteredProducts.where((product) {
        return product.filterDetails.any((filterDetail) =>
            additionalFilters.contains(filterDetail.filterName));
      }).toList();
    }

    if (sortBy == "Price - low to high") {
      filteredProducts.sort((a, b) => (a.isCustomizable &&
                  a.sizeDetails.any((size) => size.isDefault)
              ? a.sizeDetails.firstWhere((size) => size.isDefault).price
              : a.productPrice)
          .compareTo(
              (b.isCustomizable && b.sizeDetails.any((size) => size.isDefault)
                  ? b.sizeDetails.firstWhere((size) => size.isDefault).price
                  : b.productPrice)));
    } else if (sortBy == "Price - high to low") {
      filteredProducts.sort((a, b) => (b.isCustomizable &&
                  b.sizeDetails.any((size) => size.isDefault)
              ? b.sizeDetails.firstWhere((size) => size.isDefault).price
              : b.productPrice)
          .compareTo(
              (a.isCustomizable && a.sizeDetails.any((size) => size.isDefault)
                  ? a.sizeDetails.firstWhere((size) => size.isDefault).price
                  : a.productPrice)));
    }
    return filteredProducts;
  }

  Future<void> successLoad() async {
    int selectedPro = selectedIndex;

    final productCountProvider =
        Provider.of<ProductCountProvider>(context, listen: false);
    final filterProvider = Provider.of<FilterProvider>(context, listen: false);
    final customProductEdit =
        Provider.of<Customproductedit>(context, listen: false);
    final categoryProviderInstance =
        Provider.of<CategoryProvider>(context, listen: false);

    await Future.wait([
      productCountProvider.fetchProductCount(int.parse(customerIDS.toString())),
      filterProvider.fetchFiltersByCategoryId(
          categoryProviderInstance.categories[selectedIndex]['categoryId']),

      // Clear product response
      Future(() => customProductEdit.clearProdusctResponse()),
    ]);

    selectedIndex = selectedPro;
    setState(() {});
  }

  Future<void> selectedCategory(int id) async {
    if (!mounted) return;

    Provider.of<CategoryProvider>(context, listen: false).categories.clear();
    subcategory = [];
    filteredProducts = [];
    initialValue = [];

    await Provider.of<CategoryProvider>(context, listen: false)
        .fetchCategories(context,int.parse(storeId.toString()));

    if (!mounted) return;

    final providers = Provider.of<SubCategoryProvider>(context, listen: false);
    final value = await providers.fetchSubCategories(id);

    // Ensure the context is still valid
    if (!mounted) return;
    // Fetch product count
    Provider.of<ProductCountProvider>(context, listen: false)
        .fetchProductCount(int.parse(customerIDS.toString()));

    if (value) {
      if (providers.subCategories.isEmpty) {
        subcategory = [];

        // Fetch products by category ID
        await Provider.of<ProductProvider>(context, listen: false)
            .fetchProductsByCategoryId(id, int.parse(storeId.toString()),context);

        // Ensure the context is still valid
        if (!mounted) return;

        filteredProducts =
            Provider.of<ProductProvider>(context, listen: false).products;
        initialValue = filteredProducts;

        // Fetch filters by category ID
        final filterProvider =
            Provider.of<FilterProvider>(context, listen: false);
        filterProvider.fetchFiltersByCategoryId(id);
      } else {
        subcategory = providers.subCategories;
        selectedIndex = -1;

        if (providers.subCategories.isNotEmpty) {
          // Fetch products by subcategory ID
          await Provider.of<SubProductProvider>(context, listen: false)
              .fetchProductsByCategoryId(
                  providers.subCategories[0].subCategoryId,context);
          // Ensure the context is still valid
          if (!mounted) return;

          filteredProducts =
              Provider.of<SubProductProvider>(context, listen: false).products;
        }
      }
    }

    // Clear product response
    Provider.of<Customproductedit>(context, listen: false)
        .clearProdusctResponse();

    // Update the UI only if the widget is still mounted
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cartProviderCustomizable = Provider.of<CartProvider>(context);
    final mediaQuery = MediaQuery.of(context).size;
    final categoryProviderValue = Provider.of<CategoryProvider>(context, listen: false);
    final Recustomizationproduct = Provider.of<Customproductedit>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    final subcategoryProvider = Provider.of<SubProductProvider>(context);
    final counterproductive = Provider.of<ProductCountProvider>(context).productCount;
    final filterProvider = Provider.of<FilterProvider>(context);
    final cartProvider = Provider.of<AddToCartProvider>(context);
    return WillPopScope(
        onWillPop: () async => true,
        child: Scaffold(
            appBar: categoryProviderValue.isLoading
                ? AppBar()
                :  AppBar(
              backgroundColor:
              visibility || customization || reCustomization
                  ? Colors.black.withOpacity(0.4) : Colors.white,
          elevation: 0,
          title: Transform.translate(
            offset: const Offset(-12, 0),
            child: Text(
                selectedIndex != -1
                    ? categoryProviderValue.categories[selectedIndex]
                ['categoryName'] : "",
              style: AppTextStyles.title(
                fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.035: mediaQuery.width * 0.048,
              ),
            ),
          ),
          leading: Padding(
            padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.03),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              iconSize: mediaQuery.width * 0.063,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
            body: Container(
              color: Colors.white,
              child: Stack(
                children: [
                  categoryProviderValue.categories.isEmpty ?
                  Padding(
              padding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.height * 0.17,horizontal:  MediaQuery.of(context).size.width * 0.1),
          child: Column(
            children: [Image.asset(
              'Assets/noproducts.png',
              width: MediaQuery.of(context).size.width * 0.75,
              height: MediaQuery.of(context).size.height * 0.25,
              fit: BoxFit.contain,
            ),
              Transform.translate(
                offset: const Offset(0, -19),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.08),
                  child: Text(
                    "No Products Available Right Now",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: MediaQuery.of(context).size.width * 0.041,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -12),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.14),
                  child: Text(
                    "We'll be back with more products soon!",
                    style: TextStyle(
                      color: Color(0xff7C7E8C),
                      fontSize: MediaQuery.of(context).size.width * 0.034,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            ],
          ),
        )
          :    Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                              height: mediaQuery.height * 0.12,
                              child: Consumer<CategoryProvider>(
                                builder: (context, provider, child) {
                                  int categoryIndex = provider.categories
                                      .indexWhere((category) => category['categoryId'] == widget.categoryID);
                                  if (isNavigatedFromLandingPage &&
                                      categoryIndex != -1) {
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      _scrollController.animateTo(
                                        categoryIndex * (mediaQuery.width * 0.2),
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                      setState(() {
                                        isNavigatedFromLandingPage = false;
                                      });
                                    });
                                  }
                                  return CategoryRowList(
                                      provider,
                                      filterProvider,
                                      categoryProviderValue,
                                      mediaQuery);
                                },
                              ),
                            ),
                      SizedBox(height: mediaQuery.height * 0.01),
                      SizedBox(
                        height: mediaQuery.height * 0.05,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(left: mediaQuery.width * 0.045),
                                child: SizedBox(
                                  height: mediaQuery.height * 0.045,
                                  width:DeviceUtils.isTablet(context)?  mediaQuery.width * 0.15: mediaQuery.width * 0.24,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      _showFilterDialog(context);
                                      setState(() {});
                                    },
                                    icon: Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: Image.asset(
                                        'Assets/CategoryPage/sort.png',
                                        height:DeviceUtils.isTablet(context)?mediaQuery.width * 0.02:  mediaQuery.width * 0.045,
                                        width:DeviceUtils.isTablet(context)? mediaQuery.width * 0.02: mediaQuery.width * 0.045,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    label: Row(
                                      children: [
                                        Text(
                                          "Filters",
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.body(
                                              fontSize: DeviceUtils.isTablet(context)? mediaQuery.width * 0.020:    mediaQuery.width * 0.031,fontWeight: FontWeight.w500),
                                        ),
                                        SizedBox(
                                            width: mediaQuery.width * 0.01),
                                        Image.asset(
                                          'Assets/ardown.png',
                                          height:  DeviceUtils.isTablet(context)?  mediaQuery.width * 0.020: mediaQuery.width * 0.035,
                                          width:  DeviceUtils.isTablet(context)?  mediaQuery.width * 0.020: mediaQuery.width * 0.035,
                                          fit: BoxFit.contain,
                                        ),
                                      ],
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Color(0xFFEFEFEF),
                                      ), shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10), // radius here
                                    ),
                                      foregroundColor: Colors.white,
                                      backgroundColor: Colors.white,
                                      padding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: mediaQuery.height * 0.008),
                      Expanded(
                        child: productProvider.isLoading || subcategoryProvider.isLoading
                            ? const Center(child: LoaderWidget())
                            : filteredProducts.isEmpty
                            ? const Center(child: Text("No Products Available"))
                            : ProductList(mediaQuery, counterproductive, productProvider)
                      ),
                      (widget.isFromCreateEvent &&
                          eventProductCounts.values.fold<int>(0, (sum, item) => sum + item.quantity) > 0) ||
                          (!widget.isFromCreateEvent && counterproductive?.productCounts != null && counterproductive!.productCounts.values.isNotEmpty &&
                              counterproductive.productCounts.values.reduce((a, b) => a + b) > 0)
                          ? SizedBox(height: mediaQuery.height * 0.08) : const SizedBox()
                    ],
                  ),
                  Visibility(
                      visible: visibility,
                      child: InkWell(
                        child: Container(
                          color: Colors.black.withOpacity(0.4),
                        ),
                        onTap: () {
                          visibility = false;
                          setState(() {});
                        },
                      )),
                  Visibility(
                      visible: customization,
                      child: InkWell(
                        child: Container(
                          color: Colors.black.withOpacity(0.4),
                        ),
                        onTap: () {
                          customization = false;
                          setState(() {});
                        },
                      )),
                  Visibility(
                    visible: filterVisibility,
                    child: Container(
                      color: Colors.black.withOpacity(0.4),
                    ),
                  ),
                  Visibility(
                    visible: reCustomization,
                    child: InkWell(
                      child: Container(
                        color: Colors.black.withOpacity(0.4),
                      ),
                      onTap: () {
                        reCustomization = false;
                        setState(() {});
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 0.0,
                    right: 0.0,
                    left: 0.0,
                    child: Visibility(
                      visible: visibility,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            child: Center(
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 45,
                                    height: 45,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF484640),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                            onTap: () {
                              visibility = false;
                              setState(() {});
                            },
                          ),
                          SizedBox(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  SizedBox(
                                    height: mediaQuery.height * 0.03,
                                  ),
                                  visibility
                                      ? SingleChildScrollView(
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFF6F6F6),
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(16),
                                                topRight: Radius.circular(16),
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(
                                                    width:
                                                        mediaQuery.width * 0.05,
                                                    height: mediaQuery.height *
                                                        0.02),
                                                addProductId != -1
                                                    ? Padding(
                                                        padding: EdgeInsets.symmetric(
                                                            horizontal:
                                                                mediaQuery
                                                                        .width *
                                                                    0.03,
                                                            vertical: mediaQuery
                                                                    .height *
                                                                0.001),
                                                        child: Card(
                                                          color: Colors.white,
                                                          shape:
                                                              RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          elevation: 7,
                                                          shadowColor: Colors
                                                              .white
                                                              .withOpacity(0.5),
                                                          child: Row(
                                                            children: [
                                                              SizedBox(
                                                                  width: mediaQuery
                                                                          .width *
                                                                      0.03),
                                                              productProvider
                                                                      .products
                                                                      .isNotEmpty
                                                                  ? Container(
                                                                      height: mediaQuery
                                                                              .width *
                                                                          0.24,
                                                                      width: mediaQuery
                                                                              .width *
                                                                          0.24,
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(12),
                                                                        image:
                                                                            DecorationImage(
                                                                          image:
                                                                              NetworkImage(Baseurl.imageurl + productProvider.products.firstWhere((test) => test.productId == addProductId).productImage.toString()),
                                                                          fit: BoxFit
                                                                              .cover,
                                                                        ),
                                                                      ),
                                                                    )
                                                                  : Container(),
                                                              SizedBox(
                                                                  width: mediaQuery
                                                                          .width *
                                                                      0.014),
                                                              Padding(
                                                                padding: EdgeInsets.only(
                                                                    top: mediaQuery
                                                                            .height *
                                                                        0.01,
                                                                    bottom:
                                                                        mediaQuery
                                                                                .height *
                                                                            0.005,
                                                                    left: mediaQuery
                                                                            .width *
                                                                        0.02,
                                                                    right: mediaQuery
                                                                            .width *
                                                                        0.005),
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    SizedBox(
                                                                        height: mediaQuery.height *
                                                                            0.005),
                                                                    Row(
                                                                      children: [
                                                                        productProvider.products.firstWhere((test) => test.productId == addProductId).isVeg
                                                                            ? Padding(
                                                                                padding: EdgeInsets.only(right: mediaQuery.width * 0.02),
                                                                                child: Image.asset(
                                                                                  'Assets/CategoryPage/veg.png',
                                                                                  width: mediaQuery.width * 0.04,
                                                                                  height: mediaQuery.height * 0.02,
                                                                                  color: const Color(0xFF29C310),
                                                                                ),
                                                                              )
                                                                            : Padding(
                                                                                padding: EdgeInsets.only(right: mediaQuery.width * 0.02),
                                                                                child: Image.asset(
                                                                                  'Assets/CategoryPage/nonveg.png',
                                                                                  width: mediaQuery.width * 0.04,
                                                                                  height: mediaQuery.height * 0.02,
                                                                                  color: const Color(0xFFF02828),
                                                                                ),
                                                                              ),
                                                                        SizedBox(
                                                                          width:
                                                                              mediaQuery.width * 0.4,
                                                                          height:
                                                                              mediaQuery.height * 0.03,
                                                                          child:
                                                                              ListView.builder(
                                                                            addRepaintBoundaries:
                                                                                true,
                                                                            addAutomaticKeepAlives:
                                                                                true,
                                                                            scrollDirection:
                                                                                Axis.horizontal,
                                                                            itemCount:
                                                                                productProvider.products.firstWhere((test) => test.productId == addProductId).userRecTypeDetails.length,
                                                                            itemBuilder:
                                                                                (context, index) {
                                                                              final containerColor = index % 2 == 0 ? const Color(0xFFFBF0BB) : const Color(0xFFBBE3FB);
                                                                              final recType = productProvider.products.firstWhere((test) => test.productId == addProductId).userRecTypeDetails[index];
                                                                              return Padding(
                                                                                padding: EdgeInsets.only(left: mediaQuery.width * 0.0001),
                                                                                child: Container(
                                                                                  padding: EdgeInsets.symmetric(
                                                                                    horizontal: mediaQuery.width * 0.01,
                                                                                    vertical: mediaQuery.height * 0.0001,
                                                                                  ),
                                                                                  margin: const EdgeInsets.symmetric(vertical: 5),
                                                                                  decoration: BoxDecoration(
                                                                                    color: containerColor,
                                                                                    borderRadius: BorderRadius.circular(3),
                                                                                  ),
                                                                                  child: Center(
                                                                                    child: Text(
                                                                                      recType.userRecTypeName,
                                                                                      style: AppTextStyles.body(color: Colors.black, fontSize: mediaQuery.width * 0.029, fontWeight: FontWeight.w400),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              );
                                                                            },
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    SizedBox(
                                                                        height: mediaQuery.height *
                                                                            0.005),
                                                                    Transform
                                                                        .translate(
                                                                      offset:
                                                                          const Offset(
                                                                              0,
                                                                              -4),
                                                                      child:
                                                                          SizedBox(
                                                                        width: mediaQuery.width *
                                                                            0.56,
                                                                        child:
                                                                            Text(
                                                                          productProvider
                                                                              .products
                                                                              .firstWhere((test) => test.productId == addProductId)
                                                                              .productName,
                                                                          style: AppTextStyles.body(
                                                                              fontSize: mediaQuery.width * 0.038,),
                                                                          softWrap:
                                                                              true,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          maxLines:
                                                                              2,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Transform
                                                                        .translate(
                                                                      offset:
                                                                          const Offset(
                                                                              0,
                                                                              -4),
                                                                      child:
                                                                          SizedBox(
                                                                        width: mediaQuery.width *
                                                                            0.56,
                                                                        child:
                                                                            SizedBox(
                                                                          width:
                                                                              mediaQuery.width * 0.5,
                                                                          child:
                                                                              Text(
                                                                            productProvider.products.firstWhere((test) => test.productId == addProductId).productDescription,
                                                                            style:
                                                                            AppTextStyles.body(
                                                                              color: const Color(0xFF7E8392),
                                                                              fontSize: mediaQuery.width * 0.0275,
                                                                            ),
                                                                            softWrap:
                                                                                true,
                                                                            overflow:
                                                                                TextOverflow.ellipsis,
                                                                            maxLines:
                                                                                2,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                        height: mediaQuery.height *
                                                                            0.005),
                                                                    Transform
                                                                        .translate(
                                                                      offset:
                                                                          const Offset(
                                                                              0,
                                                                              -4),
                                                                      child:
                                                                          Text(
                                                                        '₹ ${sizePrice.toString()}',
                                                                        style: AppTextStyles.body(
                                                                            color:
                                                                                const Color(0xFF00AA5B),
                                                                            fontSize: mediaQuery.width * 0.038),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      )
                                                    : Container(),

                                                /// Customize Your Order Section
                                                productProvider.products
                                                            .isNotEmpty &&
                                                        addProductId != -1
                                                    ? productProvider.products
                                                                .firstWhere((productmatch) =>
                                                                    productmatch
                                                                        .productId ==
                                                                    addProductId)
                                                                .isCustomizable ==
                                                            true
                                                        ? Padding(
                                                            padding: EdgeInsets.symmetric(
                                                                horizontal:
                                                                    mediaQuery
                                                                            .width *
                                                                        0.03,
                                                                vertical: mediaQuery
                                                                        .height *
                                                                    0.01),
                                                            child: Card(
                                                                color: Colors
                                                                    .white,
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                                elevation: 7,
                                                                shadowColor: Colors
                                                                    .white
                                                                    .withOpacity(
                                                                        0.5),
                                                                child: Column(
                                                                  children: [
                                                                    Padding(
                                                                      padding: EdgeInsets.symmetric(
                                                                          horizontal: mediaQuery.width *
                                                                              0.04,
                                                                          vertical:
                                                                              mediaQuery.height * 0.0099),
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.centerLeft,
                                                                        child:
                                                                            Text(
                                                                          "Customize Your Order",
                                                                          style: AppTextStyles.body(
                                                                              fontSize: mediaQuery.width * 0.042),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Padding(
                                                                        padding:
                                                                            EdgeInsets
                                                                                .symmetric(
                                                                          vertical:
                                                                              mediaQuery.height * 0.001,
                                                                        ),
                                                                        child:
                                                                            const DashedDivider()),
                                                                    SizedBox(
                                                                        height: mediaQuery.height *
                                                                            0.02),
                                                                    SizedBox(
                                                                      height: mediaQuery
                                                                              .height *
                                                                          0.16,
                                                                      child: Consumer<
                                                                          ProductProvider>(
                                                                        builder: (context,
                                                                            sizeProvider,
                                                                            _) {
                                                                          if (sizeProvider
                                                                              .isLoading) {
                                                                            return buildCustomCircularProgressIndicator();
                                                                          }

                                                                          return ListView
                                                                              .builder(
                                                                            addRepaintBoundaries:
                                                                                true,
                                                                            addAutomaticKeepAlives:
                                                                                true,
                                                                            scrollDirection:
                                                                                Axis.horizontal,
                                                                            itemCount:
                                                                                productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).sizeDetails.length,
                                                                            itemBuilder:
                                                                                (context, index) {
                                                                              bool isSelected = _selectedIndex == index;
                                                                              final size = productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).sizeDetails[index];
                                                                              return InkWell(
                                                                                  onTap: () {
                                                                                    if (_selectedIndex != index) {
                                                                                      amountSize(size.price);
                                                                                      _selectedIndex = index;
                                                                                      setState(() {});
                                                                                    } else {
                                                                                      _selectedIndex = 0;
                                                                                      amountSize(productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).sizeDetails[0].price);
                                                                                      setState(() {});
                                                                                    }
                                                                                  },
                                                                                  child: CustomizeOption(
                                                                                    isSelected: isSelected,
                                                                                    image: Baseurl.imageurl + size.sizeImage,
                                                                                    sizes: mediaQuery,
                                                                                    title: size.sizeName,
                                                                                    size: size.quantity,
                                                                                    price: "₹${size.price}",
                                                                                  ));
                                                                            },
                                                                          );
                                                                        },
                                                                      ),
                                                                    ),
                                                                  ],
                                                                )),
                                                          )
                                                        : Container()
                                                    : Container(),
                                                productProvider.products
                                                        .firstWhere(
                                                            (productmatch) =>
                                                                productmatch
                                                                    .productId ==
                                                                addProductId)
                                                        .toppingsDetails
                                                        .isEmpty
                                                    ? const SizedBox.shrink()
                                                    : Padding(
                                                        padding: EdgeInsets.symmetric(
                                                            horizontal:
                                                                mediaQuery
                                                                        .width *
                                                                    0.03,
                                                            vertical: mediaQuery
                                                                    .height *
                                                                0.001),
                                                        child: Card(
                                                            color: Colors.white,
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            elevation: 7,
                                                            shadowColor: Colors
                                                                .white
                                                                .withOpacity(
                                                                    0.5),
                                                            child: Padding(
                                                              padding: EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      mediaQuery
                                                                              .width *
                                                                          0.02,
                                                                  vertical:
                                                                      mediaQuery
                                                                              .height *
                                                                          0.02),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    "Toppings",
                                                                    style: AppTextStyles.body(
                                                                        fontSize:
                                                                            mediaQuery.width *
                                                                                0.042),
                                                                  ),
                                                                  Padding(
                                                                      padding: EdgeInsets.symmetric(
                                                                          vertical: mediaQuery.height *
                                                                              0.005),
                                                                      child:
                                                                          const DashedDivider()),
                                                                  productProvider
                                                                          .isLoading
                                                                      ? buildCustomCircularProgressIndicator()
                                                                      : addProductId !=
                                                                              -1
                                                                          ? SizedBox(
                                                                              height: mediaQuery.height / 7,
                                                                              child: ListView.builder(
                                                                                addRepaintBoundaries: true,
                                                                                addAutomaticKeepAlives: true,
                                                                                itemCount: productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).toppingsDetails.length,
                                                                                itemBuilder: (context, index) {
                                                                                  final topping = productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).toppingsDetails[index];
                                                                                  final isSelected = selectedIndexes.contains(index);

                                                                                  return SingleChildScrollView(
                                                                                    child: Transform.translate(
                                                                                        offset: const Offset(0, -5),
                                                                                        child: ToppingOption(
                                                                                          mediaQuery: mediaQuery,
                                                                                          title: topping.toppingName,
                                                                                          price: "₹ ${topping.price.toStringAsFixed(2)}",
                                                                                          isSelected: isSelected,
                                                                                          onSelect: (isSelectedNow) {
                                                                                            setState(() {
                                                                                              if (isSelectedNow == true) {
                                                                                                selectedIndexes.add(index);
                                                                                                amount = amount + topping.price * productCountInstance;
                                                                                              } else {
                                                                                                amount = amount - topping.price * productCountInstance;
                                                                                                selectedIndexes.remove(index);
                                                                                              }
                                                                                            });
                                                                                          },
                                                                                        )),
                                                                                  );
                                                                                },
                                                                              ),
                                                                            )
                                                                          : Container()
                                                                ],
                                                              ),
                                                            )),
                                                      ),

                                                SizedBox(
                                                    height: mediaQuery.height *
                                                        0.001),
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: mediaQuery.width * 0.04,
                                  vertical: mediaQuery.height * 0.004),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: const Color(0xFFFFCE30),
                                            width: 1.5),
                                        borderRadius:
                                            BorderRadius.circular(22)),
                                    child: Row(
                                      children: [
                                        InkWell(
                                          child: const Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                color: Color(0xFFFFCE30),
                                                size: 28,
                                              ),
                                              Icon(
                                                Icons.remove,
                                                color: Colors.black,
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                          onTap: () {
                                            if (amount != 0 &&
                                                productCountInstance > 1) {
                                              amount -= amount /
                                                  int.parse(productCountInstance
                                                      .toString());
                                              productCountInstance--;
                                            }
                                            setState(() {});
                                          },
                                        ),
                                        SizedBox(
                                          width: mediaQuery.width * 0.025,
                                        ),
                                        Text(productCountInstance.toString(),
                                            style: AppTextStyles.body(
                                                fontSize:
                                                    mediaQuery.width * 0.04)),
                                        SizedBox(
                                          width: mediaQuery.width * 0.038,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            if (productProvider.products
                                                    .firstWhere(
                                                        (productmatch) =>
                                                            productmatch
                                                                .productId ==
                                                            addProductId)
                                                    .stockQuantity! <=
                                                productCountInstance) {
                                              ToastService.showError(context,
                                                  "Out Of Stock");
                                            } else {
                                              amount +=
                                                  amount / productCountInstance;
                                              productCountInstance++;
                                              setState(() {});
                                            }
                                          },
                                          child: const Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                color: Color(0xFFFFCE30),
                                                size: 28,
                                              ),
                                              Icon(
                                                Icons.add,
                                                color: Colors.black,
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.1),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFF2CE19),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(22)),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          elevation: 0),
                                      onPressed: () async {
                                        // if(_selectedIndex ==-1){
                                        //   Commonmethod.failuretoaster("Please Select the Size");
                                        //   return;
                                        // }
                                        List<
                                            int> selectedToppingMapIds = selectedIndexes
                                                .isNotEmpty
                                            ? selectedIndexes
                                                .map((index) => productProvider
                                                    .products
                                                    .firstWhere((test) =>
                                                        test.productId ==
                                                        addProductId)
                                                    .toppingsDetails
                                                    .elementAt(index)
                                                    .toppingMappingId) // Use a default value or handle null safely
                                                .where((id) =>
                                                    id !=
                                                    0) // Remove any default/fallback values if necessary
                                                .toList()
                                            : [];

                                        final request = AddToCartRequest(
                                          products: [
                                            Productadd(
                                              productId: addProductId,
                                              toppingMapIds:
                                                  selectedToppingMapIds,
                                              sizeMappingIds: productProvider
                                                          .products
                                                          .firstWhere((test) =>
                                                              test.productId ==
                                                              addProductId)
                                                          .isCustomizable ==
                                                      true
                                                  ? [
                                                      productProvider.products
                                                          .firstWhere((test) =>
                                                              test.productId ==
                                                              addProductId)
                                                          .sizeDetails[
                                                              _selectedIndex]
                                                          .sizeMappingId
                                                    ]
                                                  : [],
                                              quantity: productCountInstance,
                                              //cart map id is not required ,we passed because api team is requested
                                              cartProductMapId: 0,
                                              productPrice: amount,
                                            ),
                                          ],
                                          price: amount,
                                        );

                                        bool completed =
                                            await cartProvider.addToCart(
                                                int.parse(
                                                    customerIDS.toString()),
                                                int.parse(storeId.toString()),
                                                request);
                                        if (completed) {
                                          visibility = false;
                                          _selectedIndex = -1;
                                          selectedIndexes = [];
                                          addProductId = -1;
                                          sizePrice = 0;
                                          productCountInstance = 1;
                                          amount = 0;
                                          setState(() {});
                                          successLoad();
                                        } else {
                                          visibility = false;
                                          setState(() {});
                                        }
                                      },
                                      child: Text(
                                        "Add item ₹ ${amount.toStringAsFixed(2)}",
                                        style: AppTextStyles.body(color: Colors.black),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Recustomizationproduct.productResponse != null
                      ? Positioned(
                          bottom: 0.0,
                          left: 0.0,
                          right: 0.0,
                          child: Visibility(
                            visible: reCustomization,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                InkWell(
                                  child: Center(
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Background transparent circular container
                                        Container(
                                          width: 45, // Adjust size
                                          height: 45,
                                          decoration: const BoxDecoration(
                                            color: Color(0xff484640),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        // Icon on top of the transparent container
                                        const Icon(
                                          Icons.close, // "X" (close) icon
                                          color: Colors.white, // White icon
                                          size: 22, // Adjust size
                                        ),
                                      ],
                                    ),
                                  ),
                                  onTap: () {
                                    reCustomization = false;
                                    _reselectedIndex = -1;

                                    reCustomSelectedIndexes = [];

                                    reCustomizationProductSizePrice = 0;
                                    reCustomizationProductCount = 1;
                                    reCustomizationAmount = 0;
                                    setState(() {});
                                    reCustomization = false;
                                    setState(() {});
                                  },
                                ),
                                SizedBox(
                                    child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      SizedBox(
                                        height: mediaQuery.height * 0.03,
                                      ),
                                      reCustomization
                                          ? SingleChildScrollView(
                                              child: Container(
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFF6F6F6),
                                                borderRadius: BorderRadius.only(
                                                  topLeft: Radius.circular(16),
                                                  topRight: Radius.circular(16),
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black12,
                                                    blurRadius: 4,
                                                    spreadRadius: 2,
                                                  )
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(
                                                      width: mediaQuery.width *
                                                          0.05,
                                                      height:
                                                          mediaQuery.height *
                                                              0.02),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal:
                                                                mediaQuery
                                                                        .width *
                                                                    0.03,
                                                            vertical: mediaQuery
                                                                    .height *
                                                                0.001),
                                                    child: Card(
                                                      color: Colors.white,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      elevation: 7,
                                                      shadowColor: Colors.white
                                                          .withOpacity(0.5),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(3.0),
                                                        child: Row(
                                                          children: [
                                                            SizedBox(
                                                                width: mediaQuery
                                                                        .width *
                                                                    0.03),
                                                            productProvider
                                                                        .products
                                                                        .isNotEmpty &&
                                                                    Recustomizationproduct
                                                                            .productResponse
                                                                            ?.product
                                                                            ?.productDetails !=
                                                                        null
                                                                ? Container(
                                                                    height: mediaQuery
                                                                            .width *
                                                                        0.22,
                                                                    width: mediaQuery
                                                                            .width *
                                                                        0.22,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              12),
                                                                      image:
                                                                          DecorationImage(
                                                                        image: NetworkImage(Baseurl.imageurl +
                                                                            productProvider.products.firstWhere((test) => test.productId == Recustomizationproduct.productResponse?.product?.productDetails.productId).productImage.toString()),
                                                                        fit: BoxFit
                                                                            .cover,
                                                                      ),
                                                                    ),
                                                                  )
                                                                : Container(),
                                                            SizedBox(
                                                                width: mediaQuery
                                                                        .width *
                                                                    0.04),
                                                            Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                SizedBox(
                                                                    height: mediaQuery
                                                                            .height *
                                                                        0.005),
                                                                VegorNonVeg(
                                                                    productProvider:
                                                                        productProvider,
                                                                    addProductId:
                                                                        addProductId,
                                                                    mediaQuery:
                                                                        mediaQuery),
                                                                SizedBox(
                                                                    height: mediaQuery
                                                                            .height *
                                                                        0.005),
                                                                Transform
                                                                    .translate(
                                                                  offset:
                                                                      const Offset(
                                                                          0,
                                                                          -4),
                                                                  child:
                                                                      SizedBox(
                                                                    width: mediaQuery
                                                                            .width *
                                                                        0.56,
                                                                    child: Text(
                                                                      Recustomizationproduct
                                                                          .productResponse!
                                                                          .product!
                                                                          .productDetails
                                                                          .productName,
                                                                      style: AppTextStyles.body(
                                                                          fontSize: mediaQuery.width *
                                                                              0.038,),
                                                                      softWrap:
                                                                          true,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                      maxLines:
                                                                          2,
                                                                    ),
                                                                  ),
                                                                ),
                                                                Transform
                                                                    .translate(
                                                                  offset:
                                                                      const Offset(
                                                                          0,
                                                                          -4),
                                                                  child:
                                                                      SizedBox(
                                                                    width: mediaQuery
                                                                            .width *
                                                                        0.56,
                                                                    child:
                                                                        SizedBox(
                                                                      width: mediaQuery
                                                                              .width *
                                                                          0.5,
                                                                      child:
                                                                          Text(
                                                                        Recustomizationproduct
                                                                            .productResponse!
                                                                            .product!
                                                                            .productDetails
                                                                            .productDescription,
                                                                        style: GoogleFonts
                                                                            .inter(
                                                                          color:
                                                                              const Color(0xFF7E8392),
                                                                          fontSize:
                                                                              mediaQuery.width * 0.0275,
                                                                        ),
                                                                        softWrap:
                                                                            true,
                                                                        overflow:
                                                                            TextOverflow.ellipsis,
                                                                        maxLines:
                                                                            2,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                    height: mediaQuery
                                                                            .height *
                                                                        0.005),
                                                                Transform
                                                                    .translate(
                                                                  offset:
                                                                      const Offset(
                                                                          0,
                                                                          -4),
                                                                  child: Text(
                                                                    '₹ ${reCustomizationProductSizePrice.toString()}',
                                                                    style: AppTextStyles.body(
                                                                        color: const Color(
                                                                            0xFF00AA5B),
                                                                        fontSize:
                                                                            mediaQuery.width *
                                                                                0.038),
                                                                  ),
                                                                ),
                                                              ],
                                                            )
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  /// Customize Your Order Section
                                                  productProvider.products
                                                              .isNotEmpty &&
                                                          productProvider
                                                                  .products
                                                                  .firstWhere((test) =>
                                                                      test.productId ==
                                                                      Recustomizationproduct
                                                                          .productResponse!
                                                                          .product!
                                                                          .productDetails
                                                                          .productId)
                                                                  .isCustomizable ==
                                                              true
                                                      ? Padding(
                                                          padding: EdgeInsets.symmetric(
                                                              horizontal:
                                                                  mediaQuery
                                                                          .width *
                                                                      0.03,
                                                              vertical: mediaQuery
                                                                      .height *
                                                                  0.01),
                                                          child: Card(
                                                              color:
                                                                  Colors.white,
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            8),
                                                              ),
                                                              elevation: 7,
                                                              shadowColor: Colors
                                                                  .white
                                                                  .withOpacity(
                                                                      0.5),
                                                              child: Column(
                                                                children: [
                                                                  Padding(
                                                                    padding: EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            mediaQuery.width *
                                                                                0.04,
                                                                        vertical:
                                                                            mediaQuery.height *
                                                                                0.01),
                                                                    child:
                                                                        Align(
                                                                      alignment:
                                                                          Alignment
                                                                              .centerLeft,
                                                                      child:
                                                                          Text(
                                                                        "Customize Your Order",
                                                                        style: AppTextStyles.body(
                                                                            fontSize: mediaQuery.width * 0.042),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  Padding(
                                                                    padding:
                                                                        EdgeInsets
                                                                            .symmetric(
                                                                      vertical:
                                                                          mediaQuery.height *
                                                                              0.001,
                                                                    ),
                                                                    child:
                                                                        const DashedDivider(),
                                                                  ),
                                                                  const VerticalSpacing(
                                                                      heightFactor:
                                                                          0.02),
                                                                  SizedBox(
                                                                    height: mediaQuery
                                                                            .height *
                                                                        0.16,
                                                                    child: Consumer<
                                                                        Customproductedit>(
                                                                      builder: (context,
                                                                          sizeProvider,
                                                                          _) {
                                                                        return ListView
                                                                            .builder(
                                                                          scrollDirection:
                                                                              Axis.horizontal,
                                                                          addRepaintBoundaries:
                                                                              true,
                                                                          addAutomaticKeepAlives:
                                                                              true,
                                                                          itemCount: sizeProvider
                                                                              .productResponse
                                                                              ?.product
                                                                              ?.productDetails
                                                                              .sizeDetails
                                                                              .length,
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            final size =
                                                                                sizeProvider.productResponse?.product?.productDetails.sizeDetails[index];
                                                                            bool
                                                                                isSelected =
                                                                                _reselectedIndex == index;
                                                                            return InkWell(
                                                                                onTap: () {
                                                                                  if (_reselectedIndex != index) {
                                                                                    recustomisable(size.price);
                                                                                    _reselectedIndex = index;
                                                                                    setState(() {});
                                                                                  }
                                                                                  // else{
                                                                                  //   _reselectedIndex = -1;
                                                                                  //   recustomisable(0);
                                                                                  //   setState(() {
                                                                                  //
                                                                                  //   });
                                                                                  // }
                                                                                },
                                                                                child: CustomizeOption(
                                                                                  isSelected: isSelected,
                                                                                  image: Baseurl.imageurl + size!.sizeImage,
                                                                                  sizes: mediaQuery,
                                                                                  title: size.sizeName,
                                                                                  size: "${size.Quantity}",
                                                                                  price: "₹${size.price}",
                                                                                ));
                                                                          },
                                                                        );
                                                                      },
                                                                    ),
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      : const SizedBox.shrink(),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal:
                                                                mediaQuery
                                                                        .width *
                                                                    0.03,
                                                            vertical: mediaQuery
                                                                    .height *
                                                                0.001),
                                                    child: Recustomizationproduct
                                                                    .productResponse
                                                                    ?.product
                                                                    ?.productDetails
                                                                    .toppingDetails ==
                                                                null ||
                                                            Recustomizationproduct
                                                                .productResponse!
                                                                .product!
                                                                .productDetails
                                                                .toppingDetails
                                                                .isEmpty
                                                        ? const SizedBox
                                                            .shrink()
                                                        : Card(
                                                            color: Colors.white,
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            elevation: 7,
                                                            shadowColor: Colors
                                                                .white
                                                                .withOpacity(
                                                                    0.5),
                                                            child: Padding(
                                                              padding: EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      mediaQuery
                                                                              .width *
                                                                          0.02,
                                                                  vertical:
                                                                      mediaQuery
                                                                              .height *
                                                                          0.02),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Text(
                                                                    "Toppings",
                                                                    style: AppTextStyles.body(
                                                                        fontSize:
                                                                            mediaQuery.width *
                                                                                0.042),
                                                                  ),
                                                                  Padding(
                                                                    padding: EdgeInsets.symmetric(
                                                                        vertical:
                                                                            mediaQuery.height *
                                                                                0.005),
                                                                    child:
                                                                        const DashedDivider(),
                                                                  ),
                                                                  SizedBox(
                                                                      height:
                                                                          mediaQuery.height /
                                                                              7,
                                                                      child: ListView
                                                                          .builder(
                                                                        addRepaintBoundaries:
                                                                            true,
                                                                        addAutomaticKeepAlives:
                                                                            true,
                                                                        itemCount:
                                                                            Recustomizationproduct.productResponse?.product?.productDetails.toppingDetails.length ??
                                                                                0,
                                                                        itemBuilder:
                                                                            (context,
                                                                                index) {
                                                                          final topping = Recustomizationproduct
                                                                              .productResponse
                                                                              ?.product
                                                                              ?.productDetails
                                                                              .toppingDetails[index];
                                                                          // Check if topping exists and calculate the initial selection state
                                                                          final isSelected =
                                                                              topping != null && (reCustomSelectedIndexes.contains(index));

                                                                          return SingleChildScrollView(
                                                                              child: Transform.translate(
                                                                            offset:
                                                                                const Offset(0, -5),
                                                                            child:
                                                                                ToppingOption(
                                                                              mediaQuery: mediaQuery,
                                                                              title: topping?.toppingsName ?? "Unknown", // Fallback title
                                                                              price: topping != null ? "₹ ${topping.price.toStringAsFixed(2)}" : "₹ 0.00", // Fallback price
                                                                              isSelected: isSelected,
                                                                              onSelect: (isSelectedNow) {
                                                                                if (isSelectedNow != null) {
                                                                                  if (isSelectedNow) {
                                                                                    // Add to selected indices and increase the amount
                                                                                    if (!reCustomSelectedIndexes.contains(index)) {
                                                                                      reCustomSelectedIndexes.add(index);
                                                                                    }
                                                                                    reCustomizationAmount += reCustomizationProductCount * topping!.price; // Safe handling of price
                                                                                  } else {
                                                                                    // Remove from selected indices and decrease the amount
                                                                                    reCustomSelectedIndexes.remove(index);
                                                                                    reCustomizationAmount -= reCustomizationProductCount * topping!.price; // Safe handling of price
                                                                                  }
                                                                                  // Check for null
                                                                                  setState(() {});
                                                                                }
                                                                              },
                                                                            ),
                                                                          ));
                                                                        },
                                                                      ))
                                                                ],
                                                              ),
                                                            )),
                                                  ),

                                                  SizedBox(
                                                      height:
                                                          mediaQuery.height *
                                                              0.001),
                                                ],
                                              ),
                                            ))
                                          : const SizedBox.shrink(),
                                    ],
                                  ),
                                )),
                                Container(
                                  color: Colors.white,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: mediaQuery.width * 0.04,
                                        vertical: mediaQuery.height * 0.004),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  color:
                                                      const Color(0xffFFCE30),
                                                  width: 1.5),
                                              borderRadius:
                                                  BorderRadius.circular(22)),
                                          child: Row(
                                            children: [
                                              InkWell(
                                                child: const Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.circle,
                                                      color: Color(0xFFFFCE30),
                                                      size: 28,
                                                    ),
                                                    Icon(
                                                      Icons.remove,
                                                      color: Colors.black,
                                                      size: 20,
                                                    ),
                                                  ],
                                                ),
                                                onTap: () {
                                                  setState(() {
                                                    if (reCustomizationProductCount !=
                                                            0 &&
                                                        reCustomizationProductCount >
                                                            1) {
                                                      reCustomizationAmount -=
                                                          reCustomizationAmount /
                                                              reCustomizationProductCount;
                                                      reCustomizationProductCount--;
                                                    }
                                                  });
                                                },
                                              ),
                                              SizedBox(
                                                width: mediaQuery.width * 0.025,
                                              ),
                                              Text(
                                                  reCustomizationProductCount
                                                      .toString(),
                                                  style: AppTextStyles.body(
                                                      fontSize:
                                                          mediaQuery.width *
                                                              0.04)),
                                              SizedBox(
                                                width: mediaQuery.width * 0.038,
                                              ),
                                              InkWell(
                                                  onTap: () {
                                                    if (productProvider.products
                                                            .firstWhere((test) =>
                                                                test.productId ==
                                                                Recustomizationproduct
                                                                    .productResponse!
                                                                    .product!
                                                                    .productDetails
                                                                    .productId)
                                                            .stockQuantity! <=
                                                        reCustomizationProductCount) {
                                                      ToastService.showError(context,
                                                              "Out Of Stock");
                                                    } else {
                                                      reCustomizationAmount +=
                                                          reCustomizationAmount /
                                                              reCustomizationProductCount;
                                                      reCustomizationProductCount++;
                                                      setState(() {});
                                                    }
                                                  },
                                                  child: const Stack(
                                                    alignment: Alignment.center,
                                                    children: [
                                                      Icon(
                                                        Icons.circle,
                                                        color:
                                                            Color(0xFFFFCE30),
                                                        size: 28,
                                                      ),
                                                      Icon(
                                                        Icons.add,
                                                        color: Colors.black,
                                                        size: 20,
                                                      ),
                                                    ],
                                                  )),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: mediaQuery.width * 0.1),
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color(0xFFF2CE19),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            22)),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 12),
                                                elevation: 0),
                                            onPressed: () async {
                                              // if(_reselectedIndex ==-1){
                                              //   Commonmethod.failuretoaster("Please Select the Size");
                                              //   return;
                                              // }
                                              List<int> selectedToppingMapIds =
                                                  reCustomSelectedIndexes
                                                      .map((index) {
                                                        final toppingDetails =
                                                            Recustomizationproduct
                                                                .productResponse
                                                                ?.product
                                                                ?.productDetails
                                                                .toppingDetails;

                                                        // Check if toppingDetails is null or index is out of bounds
                                                        if (toppingDetails !=
                                                                null &&
                                                            index <
                                                                toppingDetails
                                                                    .length) {
                                                          return toppingDetails[
                                                                  index]
                                                              .toppingsMapId;
                                                        } else {
                                                          return []; // Return null if no valid topping
                                                        }
                                                      })
                                                      .whereType<
                                                          int>() // Filter out null values
                                                      .toList();

                                              ///new
                                              final products =
                                                  ReCartProductRequest(
                                                toppingMapIds:
                                                    selectedToppingMapIds,
                                                sizeMappingIds:
                                                    Recustomizationproduct
                                                                .productResponse
                                                                ?.product
                                                                ?.productDetails
                                                                .sizeDetails
                                                                .isNotEmpty ??
                                                            false
                                                        ? [
                                                            Recustomizationproduct
                                                                .productResponse!
                                                                .product!
                                                                .productDetails
                                                                .sizeDetails[
                                                                    _reselectedIndex]
                                                                .sizeMappingId
                                                          ]
                                                        : [],
                                                quantity:
                                                    reCustomizationProductCount,
                                                cartProductMapId:
                                                    Recustomizationproduct
                                                        .productResponse!
                                                        .product!
                                                        .cartProductMapId,
                                                price: reCustomizationAmount,
                                              );

                                              // Call the API using the provider
                                              final cartProvider =
                                                  Provider.of<RecustomProvider>(
                                                      context,
                                                      listen: false);
                                              bool success = await cartProvider
                                                  .createCartProduct(products);

                                              if (success) {
                                                reCustomization = false;
                                                _reselectedIndex = -1;

                                                reCustomSelectedIndexes = [];

                                                sizePrice = 0;
                                                productCountInstance = 1;
                                                amount = 0;
                                                setState(() {});
                                                successLoad();
                                              } else {
                                                visibility = false;
                                                setState(() {});
                                              }

                                              ///
                                            },
                                            child: Text(
                                              "Add item ₹ ${reCustomizationAmount.toStringAsFixed(2)}",
                                              style: AppTextStyles.body(
                                                  fontSize:
                                                      mediaQuery.width * 0.04,),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ))
                      : Container(),
                  Positioned(
                      bottom: 0.0,
                      left: 0.0,
                      right: 0.0,
                      child: Visibility(
                        visible: customization,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              child: Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 65,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF484640),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () {
                                Provider.of<Customproductedit>(context,
                                        listen: false)
                                    .clearProdusctResponse();
                                customization = false;
                                setState(() {});
                              },
                            ),
                            SizedBox(
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: mediaQuery.height * 0.01,
                                  ),
                                  Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF6F6F6),
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(16),
                                        topRight: Radius.circular(16),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          spreadRadius: 2,
                                        )
                                      ],
                                    ),
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                              width: mediaQuery.width * 0.05),
                                          Padding(
                                            padding: EdgeInsets.only(
                                                left: mediaQuery.width * 0.04,
                                                top: mediaQuery.height * 0.015),
                                            child: Text("Your Customization",
                                                style: AppTextStyles.body(
                                                    fontSize: mediaQuery.width * 0.042,)),
                                          ),
                                          moreProductId != -1
                                              ? SizedBox(
                                                  height:
                                                      mediaQuery.height / 2.5,
                                                  child: cartProviderCustomizable
                                                          .cartResponse!
                                                          .productDetails
                                                          .isEmpty
                                                      ? buildCustomCircularProgressIndicator()
                                                      : ListView.builder(
                                                          addRepaintBoundaries:
                                                              true,
                                                          addAutomaticKeepAlives:
                                                              true,
                                                          itemCount:
                                                              cartProviderCustomizable
                                                                  .cartResponse!
                                                                  .productDetails
                                                                  .length,
                                                          itemBuilder: (context,
                                                              groupIndex) {
                                                            final productGroup =
                                                                cartProviderCustomizable
                                                                        .cartResponse!
                                                                        .productDetails[
                                                                    groupIndex];
                                                            return Padding(
                                                              padding: EdgeInsets
                                                                  .symmetric(
                                                                horizontal:
                                                                    mediaQuery
                                                                            .width *
                                                                        0.03,
                                                                vertical: mediaQuery
                                                                        .height *
                                                                    0.01,
                                                              ),
                                                              child: Card(
                                                                color: Colors
                                                                    .white,
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                ),
                                                                elevation: 7,
                                                                shadowColor: Colors
                                                                    .white
                                                                    .withOpacity(
                                                                        0.4),
                                                                child: Column(
                                                                  children: productGroup
                                                                      .details
                                                                      .map(
                                                                          (productDetail) {
                                                                    return Column(
                                                                      children: productDetail
                                                                          .products
                                                                          .map(
                                                                              (product) {
                                                                        return Row(
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            SizedBox(width: mediaQuery.width * 0.04),
                                                                            Expanded(
                                                                              child: Column(
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: [
                                                                                  SizedBox(height: mediaQuery.height * 0.01),
                                                                                  Row(
                                                                                    children: [
                                                                                      product.isVeg
                                                                                          ? Padding(
                                                                                              padding: EdgeInsets.only(right: mediaQuery.width * 0.02),
                                                                                              child: Image.asset(
                                                                                                'Assets/CategoryPage/veg.png',
                                                                                                width: mediaQuery.width * 0.04,
                                                                                                height: mediaQuery.height * 0.02,
                                                                                                color: Colors.green,
                                                                                              ),
                                                                                            )
                                                                                          : Padding(
                                                                                              padding: EdgeInsets.only(right: mediaQuery.width * 0.02),
                                                                                              child: Image.asset(
                                                                                                'Assets/CategoryPage/nonveg.png',
                                                                                                width: mediaQuery.width * 0.04,
                                                                                                height: mediaQuery.height * 0.02,
                                                                                                color: Colors.red,
                                                                                              ),
                                                                                            ),
                                                                                      SizedBox(width: mediaQuery.width * 0.0001),
                                                                                      SizedBox(
                                                                                        width: mediaQuery.width * 0.4,
                                                                                        height: mediaQuery.height * 0.03,
                                                                                        child: ListView.builder(
                                                                                          scrollDirection: Axis.horizontal,
                                                                                          addRepaintBoundaries: true,
                                                                                          addAutomaticKeepAlives: true,
                                                                                          itemCount: product.userRecType.length,
                                                                                          itemBuilder: (context, index) {
                                                                                            final containerColor = index % 2 == 0 ? const Color(0xFFFBF0BB) : const Color(0xFFBBE3FB);
                                                                                            final recType = product.userRecType[index];
                                                                                            return Padding(
                                                                                              padding: EdgeInsets.only(left: mediaQuery.width * 0.0001),
                                                                                              child: Container(
                                                                                                padding: EdgeInsets.symmetric(
                                                                                                  horizontal: mediaQuery.width * 0.01,
                                                                                                  vertical: mediaQuery.height * 0.0001,
                                                                                                ),
                                                                                                margin: const EdgeInsets.symmetric(vertical: 5),
                                                                                                decoration: BoxDecoration(
                                                                                                  color: containerColor,
                                                                                                  borderRadius: BorderRadius.circular(3),
                                                                                                ),
                                                                                                child: Center(
                                                                                                  child: Text(
                                                                                                    recType,
                                                                                                    style: AppTextStyles.body( fontSize: mediaQuery.width * 0.029, fontWeight: FontWeight.w400),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            );
                                                                                          },
                                                                                        ),
                                                                                      ),
                                                                                      SizedBox(width: mediaQuery.width * 0.09),
                                                                                      Transform.translate(
                                                                                        offset: const Offset(80, 0),
                                                                                        child: InkWell(
                                                                                          onTap: () async {
                                                                                            await Provider.of<Customproductedit>(
                                                                                              context,
                                                                                              listen: false,
                                                                                            ).getProductByCartProductMapId(productDetail.cartProductMapId);
                                                                                            reCustomization = true;
                                                                                            reCustomizationProductCount = Provider.of<Customproductedit>(
                                                                                              context,
                                                                                              listen: false,
                                                                                            ).productResponse!.product!.productDetails.quantity;

                                                                                            customization = false;
                                                                                            if (Provider.of<Customproductedit>(
                                                                                              context,
                                                                                              listen: false,
                                                                                            ).productResponse!.product!.productDetails.sizeDetails.isNotEmpty) {
                                                                                              reCustomizationProductSizePrice = Provider.of<Customproductedit>(
                                                                                                context,
                                                                                                listen: false,
                                                                                              ).productResponse!.product!.productDetails.sizeDetails.firstWhere((test) => test.isSelected == true).price;
                                                                                            } else {
                                                                                              reCustomizationProductSizePrice = productProvider.products.firstWhere((selected) => selected.productId == product.productId).productPrice;
                                                                                            }
                                                                                            _reselectedIndex = Provider.of<Customproductedit>(
                                                                                              context,
                                                                                              listen: false,
                                                                                            ).productResponse!.product!.productDetails.sizeDetails.indexWhere((test) => test.isSelected == true);
                                                                                            final selectedIndexes = Provider.of<Customproductedit>(
                                                                                              context,
                                                                                              listen: false,
                                                                                            ).productResponse?.product?.productDetails.toppingDetails.asMap().entries.where((entry) => entry.value.isSelected == true).map((entry) => entry.key).toList();

                                                                                            if (selectedIndexes != null) {
                                                                                              reCustomSelectedIndexes.addAll(selectedIndexes);
                                                                                            }

                                                                                            reCustomizationAmount = Provider.of<Customproductedit>(
                                                                                              context,
                                                                                              listen: false,
                                                                                            ).productResponse!.product!.productDetails.productPrice!;

                                                                                            setState(() {});
                                                                                          },
                                                                                          child: Image.asset(
                                                                                            fit: BoxFit.fill,
                                                                                            'Assets/edit.png',
                                                                                            width: mediaQuery.width * 0.069,
                                                                                          ),
                                                                                        ),
                                                                                      )
                                                                                    ],
                                                                                  ),
                                                                                  SizedBox(height: mediaQuery.height * 0.007),
                                                                                  SizedBox(
                                                                                    width: mediaQuery.width * 0.8,
                                                                                    child: Text(
                                                                                      product.productName,
                                                                                      style: AppTextStyles.body(
                                                                                        fontSize: mediaQuery.width * 0.04,
                                                                                      ),
                                                                                      maxLines: 2,
                                                                                      overflow: TextOverflow.ellipsis,
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(
                                                                                    width: mediaQuery.width * 0.8,
                                                                                    child: Text(
                                                                                      product.productDescription,
                                                                                      maxLines: 2,
                                                                                      style: AppTextStyles.body(
                                                                                        color: const Color(0xff7E8392),
                                                                                        fontSize: mediaQuery.width * 0.033,
                                                                                      ),
                                                                                      overflow: TextOverflow.ellipsis,
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(height: mediaQuery.height * 0.005),
                                                                                  Text(
                                                                                    "₹ ${(product.productUnitPrice * product.quantity).toStringAsFixed(2)}",
                                                                                    style: AppTextStyles.body(
                                                                                      color: const Color(0xFF00AA5B),
                                                                                      fontSize: mediaQuery.width * 0.04,
                                                                                    ),
                                                                                  ),
                                                                                  SizedBox(height: mediaQuery.height * 0.01),
                                                                                  SizedBox(
                                                                                    width: mediaQuery.width * 0.25,
                                                                                    height: mediaQuery.height * 0.03,
                                                                                    child: Row(
                                                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                      children: [
                                                                                        GestureDetector(
                                                                                          onTap: () {
                                                                                            setState(() {
                                                                                              if (product.quantity > 0) {
                                                                                                product.quantity--;
                                                                                              }
                                                                                            });
                                                                                          },
                                                                                          child: Container(
                                                                                            width: mediaQuery.width * 0.07,
                                                                                            height: double.infinity,
                                                                                            alignment: Alignment.center,
                                                                                            decoration: BoxDecoration(
                                                                                              border: Border.all(color: Colors.grey, width: 1),
                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                            ),
                                                                                            child: Text(
                                                                                              '-',
                                                                                              style: AppTextStyles.body(
                                                                                                fontSize: mediaQuery.width * 0.045,
                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                        Text(
                                                                                          product.quantity.toString(),
                                                                                          style: AppTextStyles.body(
                                                                                            fontSize: mediaQuery.width * 0.042,
                                                                                          ),
                                                                                        ),
                                                                                        // Increment Button
                                                                                        GestureDetector(
                                                                                          onTap: () {
                                                                                            setState(() {
                                                                                              if (product.stockQuantity <= product.quantity) {
                                                                                                ToastService.showError(context,"Out Of Stock");
                                                                                              } else {
                                                                                                product.quantity++;
                                                                                              }
                                                                                            });
                                                                                          },
                                                                                          child: Container(
                                                                                            width: mediaQuery.width * 0.07,
                                                                                            height: double.infinity,
                                                                                            alignment: Alignment.center,
                                                                                            decoration: BoxDecoration(
                                                                                              border: Border.all(color: Colors.grey, width: 1),
                                                                                              borderRadius: BorderRadius.circular(4),
                                                                                            ),
                                                                                            child: Text(
                                                                                              '+',
                                                                                              style: AppTextStyles.body(
                                                                                                fontSize: mediaQuery.width * 0.045,

                                                                                              ),
                                                                                            ),
                                                                                          ),
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                  const VerticalSpacing(heightFactor: 0.02),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        );
                                                                      }).toList(),
                                                                    );
                                                                  }).toList(),
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                )
                                              : Container(),

                                          /// Customize Your Order Section

                                          SizedBox(
                                              height:
                                                  mediaQuery.height * 0.001),
                                          Container(
                                            color: const Color(0xffF6F6F6),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      mediaQuery.width * 0.04,
                                                  vertical: mediaQuery.height *
                                                      0.002),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: ElevatedButton(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            Colors.white,
                                                        shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        22)),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 12),
                                                        elevation: 0,
                                                      ),
                                                      onPressed: () async {
                                                        addProductId =
                                                            moreProductId;
                                                        _selectedIndex = productProvider
                                                            .products
                                                            .firstWhere(
                                                                (productmatch) =>
                                                                    productmatch
                                                                        .productId ==
                                                                    addProductId)
                                                            .sizeDetails
                                                            .indexWhere((size) =>
                                                                size.isDefault ==
                                                                true);
                                                        // Provider.of<SizeProvider>(context,listen: false).fetchSizes(13);
                                                        // Provider.of<ToppingProvider>(context,listen: false).fetchToppings(13);
                                                        if (productProvider.products
                                                                .firstWhere((productmatch) =>
                                                                    productmatch
                                                                        .productId ==
                                                                    addProductId)
                                                                .isCustomizable ==
                                                            true) {
                                                          productPrice = productProvider
                                                              .products
                                                              .firstWhere((productmatch) =>
                                                                  productmatch
                                                                      .productId ==
                                                                  addProductId)
                                                              .sizeDetails
                                                              .firstWhere((size) =>
                                                                  size.isDefault ==
                                                                  true)
                                                              .price;
                                                          customization = false;
                                                        } else {
                                                          productPrice = productProvider
                                                              .products
                                                              .firstWhere((productmatch) =>
                                                                  productmatch
                                                                      .productId ==
                                                                  addProductId)
                                                              .productPrice;
                                                        }
                                                        customization = false;
                                                        visibility = true;
                                                        sizePrice =
                                                            productPrice;
                                                        amount = productPrice;
                                                        setState(() {});
                                                      },
                                                      child: Text(
                                                        "Add New Customization",
                                                        style: AppTextStyles.body(
                                                            fontSize: mediaQuery
                                                                    .width *
                                                                0.04,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: const Color(
                                                                0xffF36D27)),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                          Container(
                                            color: const Color(0xFFF6F6F6),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      mediaQuery.width * 0.04,
                                                  vertical:
                                                      mediaQuery.height * 0.02),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              const Color(
                                                                  0xFFF2CE19),
                                                          shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          22)),
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 8),
                                                          elevation: 0),
                                                      onPressed: () async {
                                                        // if(_selectedIndex ==-1){
                                                        //   Commonmethod.failuretoaster("Please Select the Size");
                                                        //   return;
                                                        // }
                                                        selectedIndexes
                                                            .map((index) => productProvider
                                                                .products
                                                                .firstWhere((test) =>
                                                                    test.productId ==
                                                                    addProductId)
                                                                .toppingsDetails[
                                                                    index]
                                                                .toppingId)
                                                            .toList();
                                                        // final request = UpdateCartRequest(
                                                        //   products: [
                                                        //     ProductRecustomization(
                                                        //       productId: addproductid,
                                                        //       toppingMapIds: selectedToppingMapIds,
                                                        //       sizeMappingIds: [productProvider.products.firstWhere((test)=>test.productId == addproductid).sizeDetails[_selectedIndex].sizeId],
                                                        //       quantity: productcount, cartProductMapId: cartProvidercCutomizable.cartResponse?.products.first.cartProductMapId ?? 0, productPrice: null,
                                                        //     ),
                                                        //   ],
                                                        //   price: amount,
                                                        // );
                                                        final updateCartRequest =
                                                            UpdateCartRequest(
                                                          products: cartProviderCustomizable
                                                                  .cartResponse
                                                                  ?.productDetails
                                                                  .expand((productGroup) =>
                                                                      productGroup
                                                                          .details)
                                                                  .map(
                                                                      (productDetail) {
                                                                return ProductRecustomization(
                                                                  productId:
                                                                      addProductId,
                                                                  cartProductMapId:
                                                                      productDetail
                                                                          .cartProductMapId,
                                                                  productPrice: productDetail
                                                                          .products
                                                                          .first
                                                                          .productUnitPrice *
                                                                      productDetail
                                                                          .products
                                                                          .first
                                                                          .quantity,
                                                                  toppingMapIds: productDetail
                                                                      .products
                                                                      .expand((product) =>
                                                                          product
                                                                              .toppingDetails)
                                                                      .where((topping) =>
                                                                          topping
                                                                              .isSelected ==
                                                                          true)
                                                                      .map((topping) =>
                                                                          topping
                                                                              .toppingMapId)
                                                                      .toList(),
                                                                  sizeMappingIds: productDetail
                                                                      .products
                                                                      .expand((product) =>
                                                                          product
                                                                              .sizeDetails) // Flatten all toppingDetails from all products.
                                                                      .where((topping) =>
                                                                          topping
                                                                              .isSelected ==
                                                                          true) // Filter only selected toppings.
                                                                      .map((topping) =>
                                                                          topping
                                                                              .sizeMappingId) // Extract toppingMapId of selected toppings.
                                                                      .toList(),
                                                                  quantity: productDetail
                                                                      .products
                                                                      .first
                                                                      .quantity,
                                                                );
                                                              }).toList() ??
                                                              [],
                                                          price: amount,
                                                        );

                                                        bool completed = await Provider
                                                                .of<Updaterecustomisation>(
                                                                    context,
                                                                    listen:
                                                                        false)
                                                            .updateCart(
                                                                updateCartRequest,
                                                                int.parse(
                                                                    customerIDS
                                                                        .toString()),
                                                                int.parse(storeId
                                                                    .toString()));
                                                        if (completed) {
                                                          visibility = false;

                                                          _selectedIndex = -1;
                                                          selectedIndexes = [];
                                                          addProductId = -1;
                                                          sizePrice = 0;
                                                          productCountInstance =
                                                              1;
                                                          amount = 0;
                                                          customization = false;
                                                          setState(() {});
                                                          successLoad();
                                                        } else {
                                                          visibility = false;
                                                          setState(() {});
                                                        }
                                                      },
                                                      child: Text(
                                                        "Confirm",
                                                        style: AppTextStyles.body(
                                                            fontSize: mediaQuery
                                                                    .width *
                                                                0.043,),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                  !visibility &&
                          !reCustomization &&
                          !filterVisibility &&
                          !customization
                      ? Padding(
                          padding: EdgeInsets.only(top: mediaQuery.height * 0.10),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: (widget.isFromCreateEvent &&
                                eventProductCounts.values.fold<int>(0, (sum, item) => sum + item.quantity) > 0) ||
                                (!widget.isFromCreateEvent && counterproductive?.productCounts != null && counterproductive!.productCounts.values.isNotEmpty &&
                                    counterproductive.productCounts.values.reduce((a, b) => a + b) > 0)
                                ? SizedBox(height: mediaQuery.height * 0.09,
                                    child: Padding(
                                      padding: EdgeInsets.only(top: mediaQuery.height * 0.01),
                                      child: Card(
                                        color: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        elevation: 7,
                                        shadowColor: Colors.white.withOpacity(0.5),
                                        child: Padding(
                                          padding: const EdgeInsets.only(bottom: 6.0),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.only(left: mediaQuery.width * 0.05,bottom: mediaQuery.height * 0.009),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(widget.isFromCreateEvent ? 'My Event' : 'My Cart',
                                                      style: AppTextStyles.body(
                                                        fontSize:DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 : mediaQuery.width * 0.03,
                                                        fontWeight:FontWeight.normal,
                                                      ),
                                                    ),
                                                    Text(
                                                      widget.isFromCreateEvent ? '${eventProductCounts.values.fold<int>(0, (sum, item) => sum + item.quantity)} Item Added'
                                                          : counterproductive == null ? "0" : counterproductive.productCounts.values.reduce((a, b) => a + b).toString().isEmpty
                                                          ? "0" : '${counterproductive.productCounts.values.reduce((a, b) => a + b)} Item Added',
                                                      style: AppTextStyles.body(
                                                        fontSize: DeviceUtils.isTablet(context) ? mediaQuery.width * 0.02 : mediaQuery.width *0.035,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(right: mediaQuery.width * 0.02, bottom: mediaQuery.height * 0.0001,top: mediaQuery.height * 0.008),
                                                child: Row(
                                                  children: [
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFCE30),
                                                          fixedSize: Size(mediaQuery.width * 0.36, mediaQuery.height * 0.044),
                                                          minimumSize: Size(0, 0),
                                                          padding: EdgeInsets.zero,
                                                          shape: RoundedRectangleBorder(
                                                                borderRadius: BorderRadius.circular(35),
                                                              ), elevation: 0),
                                                      onPressed: () async {
                                                        if (widget.isFromCreateEvent) {
                                                          final result = await Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => EventProductListPage(
                                                                  eventProducts: eventProductCounts,
                                                                  eventType: widget.eventType,
                                                                  storeId: widget.storeId,
                                                                  eventDate: widget.eventDate,
                                                                  slotId: widget.slotId,
                                                                  adultCount: widget.adultCount,
                                                                  childCount: widget.childCount,
                                                                  storeAddress: widget.storeAddress,
                                                                  slotTime: widget.slotTime,
                                                                  isgst: widget.isGst,
                                                                  image: widget.image
                                                              ),
                                                            ),
                                                          );

                                                          if (result == true) {
                                                            setState(() {});
                                                          }
                                                        } else {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => const MyCartScreen(),
                                                            ),
                                                          );
                                                        }
                                                      },
                                                      child: Text(
                                                        widget.isFromCreateEvent ? 'View Item' : 'View Cart',
                                                        style: AppTextStyles.body(
                                                          fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.02: mediaQuery.width * 0.034,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    GestureDetector(
                                                      onTap: () {_showDeletePopUp(context);},
                                                      child: CircleAvatar(
                                                        radius:DeviceUtils.isTablet(context)?20: 18,
                                                        backgroundColor: const Color(0xffFFE0E0),
                                                        child: Image.asset("Assets/deleicon.png"),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 3),
                                                  ],
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        )
                      : const SizedBox.shrink()
                ],
              ),
            )));
  }

  ListView ProductList(Size mediaQuery, ProductCount? productcountprovider,
      ProductProvider productProvider) {
    return ListView.builder(
      shrinkWrap: true,
      addRepaintBoundaries: true,
      addAutomaticKeepAlives: true,
      cacheExtent: 1000,
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        final product = filteredProducts[index];
        final validRecTypes = product.userRecTypeDetails
            .where((recType) => recType.userRecTypeName != null && recType.userRecTypeName!.trim().isNotEmpty)
            .toList();
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: mediaQuery.width * 0.017,
                  vertical: mediaQuery.height * 0.002),
              child: Row(
                children: [
                  SizedBox(width: mediaQuery.width * 0.02),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              product.isVeg
                                  ? Padding(
                                      padding: EdgeInsets.only(right: mediaQuery.width * 0.01),
                                      child: Image.asset(
                                        'Assets/CategoryPage/veg.png',
                                        width:DeviceUtils.isTablet(context)? mediaQuery.width * 0.02: mediaQuery.width * 0.032,
                                        height:DeviceUtils.isTablet(context)?mediaQuery.height * 0.010:  mediaQuery.height * 0.032,
                                        color: const Color(0xFF29C310),
                                      ),
                                    )
                                  : Padding(
                                      padding: EdgeInsets.only(right: mediaQuery.width * 0.02),
                                      child: Image.asset(
                                        'Assets/CategoryPage/nonveg.png',
                                        width:DeviceUtils.isTablet(context)? mediaQuery.width * 0.02: mediaQuery.width * 0.032,
                                        height:DeviceUtils.isTablet(context)?mediaQuery.height * 0.010:  mediaQuery.height * 0.032,
                                        color: const Color(0xFFF02828),
                                      ),
                                    ),
                              if (validRecTypes.isNotEmpty)
                              SizedBox(
                                width: mediaQuery.width * 0.4,
                                height: mediaQuery.height * 0.03,
                                child: ListView.builder(
                                  addRepaintBoundaries: true,
                                  addAutomaticKeepAlives: true,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: product.userRecTypeDetails.length,
                                  itemBuilder: (context, index) {
                                    final containerColor = index % 2 == 0
                                        ? const Color(0xFFFBF0BB)
                                        : const Color(0xFFBBE3FB);
                                    final recType = product.userRecTypeDetails[index];
                                    return Padding(
                                      padding: EdgeInsets.only(left: mediaQuery.width * 0.001),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: mediaQuery.width * 0.01,
                                          vertical: mediaQuery.height * 0.0001,
                                        ),
                                        margin: const EdgeInsets.symmetric(vertical: 5),
                                        decoration: BoxDecoration(
                                          color: containerColor,
                                          borderRadius: BorderRadius.circular(3),
                                        ),
                                        child: Center(
                                          child: Text(
                                            recType.userRecTypeName,
                                            style: AppTextStyles.body(
                                                fontSize:
                                                    mediaQuery.width * 0.029,
                                                fontWeight: FontWeight.w400),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left:DeviceUtils.isTablet(context)?  mediaQuery.width * 0.00: mediaQuery.width * 0.001),
                                child: product.discountDetails.isNotEmpty
                                    ? Builder(
                                  builder: (context) {
                                    final discount = product.discountDetails.first;
                                    final discountText = discount.isPercentage
                                        ? "${discount.percentage} OFF"
                                        : "₹${discount.amount % 1 == 0 ? discount.amount.toInt() : discount.amount} OFF";

                                    return Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: mediaQuery.width * 0.008,
                                        vertical: mediaQuery.height * 0.002,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD9F7E7),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      child: Center(
                                        child: Text(
                                          discountText,
                                          style: AppTextStyles.body(
                                            fontSize:DeviceUtils.isTablet(context)? mediaQuery.width * 0.015: mediaQuery.width * 0.023,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                )
                                    : const SizedBox(),
                              )
                            ],
                          ),
                          SizedBox(height: mediaQuery.height * 0.002),
                          SizedBox(
                            width: mediaQuery.width * 0.5,
                            child: Text(
                              product.productName,
                              style: AppTextStyles.body(
                                fontSize:DeviceUtils.isTablet(context)? mediaQuery.width * 0.020:
                                mediaQuery.width * 0.031,
                              ),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                          SizedBox(height: mediaQuery.height * 0.004),
                          SizedBox(
                            width: mediaQuery.width * 0.5,
                            child: Text(
                              product.productDescription,
                              style: AppTextStyles.body(
                                color: const Color(0xff7E8392),
                                fontSize:DeviceUtils.isTablet(context)?mediaQuery.width * 0.015:
                                mediaQuery.width * 0.022,  fontWeight:  FontWeight.w400
                              ),
                              softWrap: true,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                          SizedBox(height: mediaQuery.height * 0.006),
                          Row(
                            children: [
                              if (product.discountDetails.isNotEmpty) ...[
                                Text(
                                  '₹ ${product.sizeDetails.any((size) => size.isDefault)
                                      ? product.sizeDetails.firstWhere((size) => size.isDefault).price.toString()
                                      : product.productPrice.toString()}',
                                  style: AppTextStyles.body(
                                    color: const Color(0xFF7E8392),
                                    fontWeight: FontWeight.bold,
                                    fontSize:DeviceUtils.isTablet(context)? mediaQuery.width * 0.015:mediaQuery.width * 0.031,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                SizedBox(width: mediaQuery.width * 0.01),
                                Text(
                                  '₹ ${product.discountDetails.first.discountPrice.toStringAsFixed(2)}',
                                  style: AppTextStyles.body(
                                    color: const Color(0xFF00AA5B),
                                    fontSize:DeviceUtils.isTablet(context)?mediaQuery.width * 0.02: mediaQuery.width * 0.035,
                                  ),
                                ),
                              ] else
                                Text(
                                  '₹ ${product.sizeDetails.any((size) => size.isDefault)
                                      ? product.sizeDetails.firstWhere((size) => size.isDefault).price.toString()
                                      : product.productPrice.toStringAsFixed(2)}',
                                  style: AppTextStyles.body(
                                    color: const Color(0xFF00AA5B),
                                    fontSize:DeviceUtils.isTablet(context)?mediaQuery.width * 0.02: mediaQuery.width * 0.035,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: mediaQuery.height * 0.01),
                          product.isCustomizable || product.isToppingsCustomizable
                              ? Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: mediaQuery.width * 0.01,
                                      vertical: mediaQuery.height * 0.002),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF1E9),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    "Customisable",
                                    style: AppTextStyles.body(
                                        color: const Color(0xffF36D27),
                                        fontSize: mediaQuery.width * 0.024,
                                        fontWeight: FontWeight.w500),
                                  ),
                                )
                              : Container()
                        ],
                      ),
                    ),
                  ),
                  // Padding(
                  //   padding: EdgeInsets.only(right: mediaQuery.width * 0.01),
                  //   child: Stack(
                  //     children: [
                  //       Container(
                  //         height: mediaQuery.height * 0.13, width: mediaQuery.width * 0.37,
                  //         decoration: BoxDecoration(
                  //           borderRadius: const BorderRadius.all(Radius.circular(30)),
                  //           image: DecorationImage(
                  //             // image: NetworkImage(Baseurl.Apiurl + product.productImage),
                  //             image: NetworkImage(Baseurl.Apiurl + product.productImage),
                  //             fit: BoxFit.cover,
                  //           ),
                  //         ),
                  //       ),
                  //       Padding(
                  //         padding: EdgeInsets.only(
                  //           top: mediaQuery.height * 0.11,
                  //           left: mediaQuery.width * 0.07,
                  //         ),
                  //         child: (product.stockQuantity == 0 ||
                  //                 (productcountprovider?.productCounts[product.productId] != null &&
                  //                     product.stockQuantity! <= productcountprovider!.productCounts[product.productId]!))
                  //             ? SizedBox(
                  //                 width: mediaQuery.width * 0.26,
                  //                 height: mediaQuery.height * 0.045,
                  //                 child: Container(
                  //                   padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  //                   decoration: BoxDecoration(
                  //                     color: const Color(0xffFFE3D4),
                  //                     border: Border.all(color: const Color(0xffF36D27), width: 1.5),
                  //                     borderRadius: BorderRadius.circular(22),
                  //                   ),
                  //                   child: InkWell(
                  //                     child: Center(
                  //                       child: Text("Out Of Stock",
                  //                         style: AppTextStyles.body(color: Colors.black, fontSize: mediaQuery.width * 0.029),
                  //                       ),
                  //                     ),
                  //                     onTap: () {Commonmethod.failuretoaster("Out Of Stock");},
                  //                   ),
                  //                 ),
                  //               )
                  //             // : productcountprovider?.productCounts[product.productId] != null
                  //             : ((productcountprovider?.productCounts[product.productId] ?? 0) > 0)
                  //                 ? SizedBox(
                  //                     width: mediaQuery.width * 0.26,
                  //                     height: mediaQuery.height * 0.045,
                  //                     child: Container(
                  //                       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  //                       decoration: BoxDecoration(
                  //                         color: const Color(0xffFFE3D4),
                  //                         border: Border.all(color: const Color(0xffF36D27), width: 1.5),
                  //                         borderRadius: BorderRadius.circular(12),
                  //                       ),
                  //                       child: Row(
                  //                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  //                         children: [
                  //                           InkWell(
                  //                               onTap: () async {
                  //                                 if (product.isCustomizable || product.isToppingsCustomizable) {
                  //                                   await Provider.of<CartProvider>(context, listen: false).fetchCartDetails(int.parse(customerIDS.toString()), storeId!, product.productId);
                  //                                   customization = true;
                  //                                   moreProductId = product.productId;
                  //                                   addProductId = product.productId;
                  //                                 } else {
                  //                                   int currentCount = productcountprovider?.productCounts[product.productId] ?? 0;
                  //                                   final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                  //                                   // double finalPrice = product.discountDetails.isNotEmpty
                  //                                   //     ? product.discountDetails.first.discountPrice
                  //                                   //     : product.productPrice;
                  //                                   if (currentCount >= 1) {
                  //                                     await addToCartProvider.addNonCustomizableToCart(
                  //                                       customerId: int.parse(customerIDS.toString()),
                  //                                       storeId: int.parse(storeId.toString()),
                  //                                       productId: product.productId,
                  //                                       price: currentCount == 1 ? 0 : product.productPrice,
                  //                                       quantity: productcountprovider!.productCounts[product.productId] = currentCount - 1,
                  //                                     );
                  //                                   }
                  //                                   setState(() {});
                  //                                   if (addToCartProvider.errorMessage != null) {
                  //                                     Commonmethod.failuretoaster(addToCartProvider.errorMessage.toString());
                  //                                   } else {
                  //                                     Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                  //                                     Provider.of<Getallmycartdetailsprovider>(context, listen: false)
                  //                                         .FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
                  //
                  //                                   }
                  //                                 }
                  //                               },
                  //                               child: const Padding(
                  //                                 padding: EdgeInsets.all(2),
                  //                                 child: Icon(Icons.remove, color: Colors.black),)),
                  //                           Text(
                  //                             productcountprovider!.productCounts[product.productId].toString(),
                  //                             style: AppTextStyles.body(
                  //                               color: const Color(0xffF36D27),
                  //                               fontWeight: FontWeight.bold,
                  //                               fontSize: mediaQuery.width * 0.044,
                  //                             ),
                  //                           ),
                  //                           InkWell(
                  //                               onTap: () async {
                  //                                 if (product.isCustomizable || product.isToppingsCustomizable) {
                  //                                   print("storeiddddddddd$storeId");
                  //                                   await Provider.of<CartProvider>(context, listen: false).fetchCartDetails(int.parse(customerIDS.toString()), storeId!, product.productId);
                  //                                   customization = true;
                  //                                   moreProductId = product.productId;
                  //                                   addProductId = product.productId;
                  //                                 } else {
                  //                                   int currentCount = productcountprovider.productCounts[product.productId] ?? 0;
                  //                                   final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                  //                                   // double finalPrice = product.discountDetails.isNotEmpty
                  //                                   //     ? product.discountDetails.first.discountPrice
                  //                                   //     : product.productPrice;
                  //                                   await addToCartProvider.addNonCustomizableToCart(
                  //                                     customerId: int.parse(customerIDS.toString()),
                  //                                     storeId: int.parse(storeId.toString()),
                  //                                     productId: product.productId,
                  //                                     price: (currentCount + 1) *  product.productPrice,
                  //                                     quantity: productcountprovider.productCounts[product.productId] = currentCount + 1,
                  //                                   );
                  //                                   if (addToCartProvider.errorMessage != null) {
                  //                                     Commonmethod.failuretoaster(addToCartProvider.errorMessage.toString());
                  //                                   } else {
                  //                                     Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                  //                                     Provider.of<Getallmycartdetailsprovider>(context, listen: false)
                  //                                         .FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
                  //
                  //                                   }
                  //                                 }
                  //                                 setState(() {});
                  //                               },
                  //                               child: const Padding(
                  //                                 padding: EdgeInsets.all(2),
                  //                                 child: Icon(Icons.add,
                  //                                     color: Colors.black),
                  //                               )),
                  //                         ],
                  //                       ),
                  //                     ),
                  //                   )
                  //                 : SizedBox(
                  //                     width: mediaQuery.width * 0.22,
                  //                     height: mediaQuery.height * 0.037,
                  //                     child: ElevatedButton(
                  //                       onPressed: () async {
                  //                        if (customerIDS == null || customerIDS.toString().isEmpty) {
                  //                           Navigator.pushNamed(context, '/Login');
                  //                           return;
                  //                         }
                  //                         if (product.isCustomizable || product.isToppingsCustomizable) {
                  //                           addProductId = product.productId;
                  //                           if (productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).isCustomizable == true) {
                  //                             _selectedIndex = productProvider.products.firstWhere((productmatch) => productmatch.productId ==
                  //                                 addProductId).sizeDetails.indexWhere((test) => test.isDefault == true);
                  //                             amountSize(productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId)
                  //                                 .sizeDetails.firstWhere((test) => test.isDefault == true).price);
                  //                           } else {
                  //                             _selectedIndex = 0;
                  //                             amountSize(productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).productPrice);
                  //                           }
                  //                           visibility = true;
                  //                           setState(() {});
                  //                         } else {
                  //                           final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                  //                           // double finalPrice = product.discountDetails.isNotEmpty
                  //                           //     ? product.discountDetails.first.discountPrice
                  //                           //     : product.productPrice;
                  //                           await addToCartProvider.addNonCustomizableToCart(
                  //                             customerId: int.parse(customerIDS.toString()),
                  //                             storeId: int.parse(storeId.toString()),
                  //                             productId: product.productId,
                  //                             price: product.productPrice,
                  //                             quantity: 1,
                  //                           );
                  //                           if (addToCartProvider.errorMessage != null) {
                  //                             Commonmethod.failuretoaster(addToCartProvider.errorMessage.toString());
                  //                           } else {
                  //                             successLoad();
                  //                             Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                  //                             Provider.of<Getallmycartdetailsprovider>(context, listen: false)
                  //                                 .FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
                  //
                  //                           }
                  //                         }
                  //                       },
                  //                       style: ElevatedButton.styleFrom(
                  //                         backgroundColor: Colors.white,
                  //                         foregroundColor: Colors.green,
                  //                         padding: const EdgeInsets.symmetric(
                  //                             horizontal: 0, vertical: 0),
                  //                         shape: RoundedRectangleBorder(
                  //                           borderRadius:
                  //                               BorderRadius.circular(12),
                  //                           side: BorderSide(
                  //                               color: const Color(0xFFF36D27),
                  //                               width:
                  //                                   mediaQuery.width * 0.004),
                  //                         ),
                  //                         elevation: 0, // Remove shadow
                  //                       ),
                  //                       child: Text(
                  //                         'ADD',
                  //                         style: AppTextStyles.body(
                  //                           fontSize: mediaQuery.width * 0.04,
                  //                           color: const Color(0xFFF36D27),
                  //                           fontWeight: FontWeight.bold,
                  //                         ),
                  //                       ),
                  //                     ),
                  //                   ),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  Padding(
                    padding: EdgeInsets.only(right: mediaQuery.width * 0.01),
                    child: Stack(
                      children: [
                        Container(
                          height:DeviceUtils.isTablet(context)? mediaQuery.height * 0.10: mediaQuery.height * 0.12,
                          width:DeviceUtils.isTablet(context)?  mediaQuery.width * 0.20:mediaQuery.width * 0.35,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(Radius.circular(27)),
                            image: DecorationImage(
                              // image: NetworkImage(Baseurl.Apiurl + product.productImage),
                              image: NetworkImage(Baseurl.Apiurl + product.productImage),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top:DeviceUtils.isTablet(context)? mediaQuery.height * 0.085: mediaQuery.height * 0.103,
                            left:DeviceUtils.isTablet(context)?mediaQuery.height * 0.027: mediaQuery.width * 0.064,

                          ),
                          child: product.stockQuantity == 0
                              ? SizedBox(
                            width:DeviceUtils.isTablet(context)?mediaQuery.width * 0.12 :  mediaQuery.width * 0.225,
                            height: DeviceUtils.isTablet(context)?mediaQuery.height * 0.033 :mediaQuery.height * 0.04,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xffFFE3D4),
                                border: Border.all(color: const Color(0xffF36D27), width: 1.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: InkWell(
                                child: Center(
                                  child: Text("Out Of Stock",
                                    style: AppTextStyles.body(
                                      fontWeight: FontWeight.w400,
                                      fontSize:DeviceUtils.isTablet(context)?mediaQuery.width * 0.014: mediaQuery.width * 0.025,
                                    ),
                                  ),
                                ),
                                onTap: () {ToastService.showError(context,"Out Of Stock");},
                              ),
                            ),
                          )
                              : ((widget.isFromCreateEvent
                              ? (eventProductCounts[product.productId]?.quantity ?? 0)
                              : (productcountprovider?.productCounts[product.productId] ?? 0)) > 0)
                              ? SizedBox(
                            width:DeviceUtils.isTablet(context)?mediaQuery.width * 0.12 : mediaQuery.width * 0.225,
                            height:DeviceUtils.isTablet(context)?mediaQuery.height * 0.033 : mediaQuery.height * 0.04,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: mediaQuery.width *0.01, vertical:  mediaQuery.height *0.005),
                              decoration: BoxDecoration(
                                color: const Color(0xffFFE3D4),
                                border: Border.all(color: const Color(0xffF36D27), width: 1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  InkWell(
                                      onTap: () async {
                                        triggerVibration();
                                        if (widget.isFromCreateEvent) {
                                          final hasDiscount = product.discountDetails.isNotEmpty;
                                          final discount = hasDiscount ? product.discountDetails.first : null;
                                          int currentCount =  eventProductCounts[product.productId]?.quantity ?? 0;
                                          if (currentCount > 0) {
                                            eventProductCounts[product.productId] = SelectedProductData(
                                              productId: product.productId,
                                              productName: product.productName,
                                              isVeg: product.isVeg,
                                              price: product.productPrice,
                                              discountedPrice: product.discountDetails.isNotEmpty
                                                  ? product.discountDetails.first.discountPrice
                                                  : null,
                                              quantity: currentCount - 1,
                                              isPercentage: hasDiscount ? discount?.isPercentage : false,
                                              percentage: hasDiscount ? discount?.percentage : null,
                                              amount: hasDiscount ? discount?.amount : null,
                                              hasDiscount: product.discountDetails.isNotEmpty,
                                              stockQuantity: product.stockQuantity!,
                                            );
                                            setState(() {});
                                          }
                                        } else{
                                          if (product.isCustomizable || product.isToppingsCustomizable) {
                                            await Provider.of<CartProvider>(context, listen: false).fetchCartDetails(int.parse(customerIDS.toString()), storeId!, product.productId);
                                            customization = true;
                                            moreProductId = product.productId;
                                            addProductId = product.productId;
                                          } else {
                                            int currentCount = productcountprovider?.productCounts[product.productId] ?? 0;
                                            final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                            // double finalPrice = product.discountDetails.isNotEmpty
                                            //     ? product.discountDetails.first.discountPrice
                                            //     : product.productPrice;
                                            if (currentCount >= 1) {
                                              await addToCartProvider.addNonCustomizableToCart(
                                                customerId: int.parse(customerIDS.toString()),
                                                storeId: int.parse(storeId.toString()),
                                                productId: product.productId,
                                                price: (currentCount - 1) *  product.productPrice,
                                                quantity: productcountprovider!.productCounts[product.productId] = currentCount - 1,
                                              );
                                            }
                                            setState(() {});
                                            Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                                            Provider.of<Getallmycartdetailsprovider>(context, listen: false)
                                                .FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);

                                          }
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(1),
                                        child: Icon(Icons.remove, color: Colors.black,size:DeviceUtils.isTablet(context)?mediaQuery.width * 0.020: mediaQuery.width * 0.05),)),
                                  Container(
                                    width: mediaQuery.width *0.05,
                                    decoration: BoxDecoration(color: const Color(0xFFFFE9DD),
                                      borderRadius: BorderRadius.circular(5)
                                    ),
                                    child: Text(
                                      textAlign: TextAlign.center,
                                      (widget.isFromCreateEvent
                                          ? eventProductCounts[product.productId]?.quantity ?? 0
                                          : productcountprovider?.productCounts[product.productId] ?? 0)
                                          .toString(),
                                      style: AppTextStyles.body(
                                        color: const Color(0xffF36D27),
                                        fontWeight: FontWeight.w600,
                                        fontSize:DeviceUtils.isTablet(context)?mediaQuery.width * 0.020: mediaQuery.width * 0.036,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                      onTap: () async {
                                        triggerVibration();
                                        if (widget.isFromCreateEvent) {
                                          final hasDiscount = product.discountDetails.isNotEmpty;
                                          final discount = hasDiscount ? product.discountDetails.first : null;
                                          int currentCount =  eventProductCounts[product.productId]?.quantity ?? 0;
                                          if (currentCount >= product.stockQuantity!) {
                                            ToastService.showError(context,"Out Of Stock");
                                            return;
                                          }
                                          eventProductCounts[product.productId] = SelectedProductData(
                                            productId: product.productId,
                                            productName: product.productName,
                                            isVeg: product.isVeg,
                                            price: product.productPrice,
                                            discountedPrice: product.discountDetails.isNotEmpty
                                                ? product.discountDetails.first.discountPrice
                                                : null,
                                            quantity: currentCount + 1,
                                            isPercentage: hasDiscount ? discount?.isPercentage : false,
                                            percentage: hasDiscount ? discount?.percentage : null,
                                            amount: hasDiscount ? discount?.amount : null,
                                            hasDiscount: product.discountDetails.isNotEmpty,
                                            stockQuantity: product.stockQuantity!,
                                          );
                                          setState(() {});
                                        } else{
                                          if (product.isCustomizable || product.isToppingsCustomizable) {

                                            await Provider.of<CartProvider>(context, listen: false).fetchCartDetails(int.parse(customerIDS.toString()), storeId!, product.productId);
                                            customization = true;
                                            moreProductId = product.productId;
                                            addProductId = product.productId;
                                          } else {
                                            int currentCount = productcountprovider?.productCounts[product.productId] ?? 0;
                                            if (currentCount >= product.stockQuantity!) {
                                              ToastService.showError(context,"Out Of Stock");
                                              return;
                                            }

                                            final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                            // double finalPrice = product.discountDetails.isNotEmpty
                                            //     ? product.discountDetails.first.discountPrice
                                            //     : product.productPrice;
                                            await addToCartProvider.addNonCustomizableToCart(
                                              customerId: int.parse(customerIDS.toString()),
                                              storeId: int.parse(storeId.toString()),
                                              productId: product.productId,
                                              price: (currentCount + 1) *  product.productPrice,
                                              quantity: productcountprovider!.productCounts[product.productId] = currentCount + 1,
                                            );
                                            Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                                            Provider.of<Getallmycartdetailsprovider>(context, listen: false)
                                                .FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
                                            setState(() {});
                                          }
                                        }

                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(1),
                                        child: Icon(Icons.add,
                                            color: Colors.black,size:DeviceUtils.isTablet(context)?mediaQuery.width * 0.020: mediaQuery.width * 0.05)
                                      )),
                                ],
                              ),
                            ),
                          )
                              : SizedBox(
                            width:DeviceUtils.isTablet(context)?mediaQuery.width * 0.12 : mediaQuery.width * 0.225,
                            height:DeviceUtils.isTablet(context)?mediaQuery.height * 0.033 : mediaQuery.height * 0.04,
                            child: ElevatedButton(
                              onPressed: () async {
                                triggerVibration();
                                if (widget.isFromCreateEvent) {
                                  final hasDiscount = product.discountDetails.isNotEmpty;
                                  final discount = hasDiscount ? product.discountDetails.first : null;
                                  int currentCount =  eventProductCounts[product.productId]?.quantity ?? 0;
                                  if (currentCount >= product.stockQuantity!) {
                                    ToastService.showError(context,"Out Of Stock");
                                    return;
                                  }
                                  eventProductCounts[product.productId] = SelectedProductData(
                                    productId: product.productId,
                                    productName: product.productName,
                                    isVeg: product.isVeg,
                                    price: product.productPrice,
                                    discountedPrice: product.discountDetails.isNotEmpty
                                        ? product.discountDetails.first.discountPrice
                                        : null,
                                    quantity: 1,
                                    isPercentage: hasDiscount ? discount?.isPercentage : false,
                                    percentage: hasDiscount ? discount?.percentage : null,
                                    amount: hasDiscount ? discount?.amount : null,
                                    hasDiscount: product.discountDetails.isNotEmpty,
                                    stockQuantity: product.stockQuantity!,
                                  );
                                  setState(() {});
                                } else{
                                  if (customerIDS == null || customerIDS.toString().isEmpty) {
                                    Navigator.pop(context);
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(builder: (context) => LoginPage(onCompleted: () {})), (route) => false,
                                    );
                                    return;
                                  }

                                  if (product.isCustomizable || product.isToppingsCustomizable) {
                                    addProductId = product.productId;
                                    if (productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).isCustomizable == true) {
                                      _selectedIndex = productProvider.products.firstWhere((productmatch) => productmatch.productId ==
                                          addProductId).sizeDetails.indexWhere((test) => test.isDefault == true);
                                      amountSize(productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId)
                                          .sizeDetails.firstWhere((test) => test.isDefault == true).price);
                                    } else {
                                      _selectedIndex = 0;
                                      amountSize(productProvider.products.firstWhere((productmatch) => productmatch.productId == addProductId).productPrice);
                                    }
                                    visibility = true;
                                    setState(() {});
                                  } else {
                                    final addToCartProvider = Provider.of<NonAddToCartProvider>(context, listen: false);
                                    // double finalPrice = product.discountDetails.isNotEmpty
                                    //     ? product.discountDetails.first.discountPrice
                                    //     : product.productPrice;
                                    await addToCartProvider.addNonCustomizableToCart(
                                      customerId: int.parse(customerIDS.toString()),
                                      storeId: int.parse(storeId.toString()),
                                      productId: product.productId,
                                      price: product.productPrice,
                                      quantity: 1,
                                    );
                                    successLoad();
                                    Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(customerIDS.toString()));
                                    Provider.of<Getallmycartdetailsprovider>(context, listen: false)
                                        .FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 0, vertical: 0),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12),
                                  side: const BorderSide(
                                      color: Color(0xFFF36D27),
                                      width:
                                      1),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                'ADD',
                                style: AppTextStyles.body(
                                  fontSize:DeviceUtils.isTablet(context)?mediaQuery.width * 0.02: mediaQuery.width * 0.036,
                                  color: const Color(0xFFF36D27),
                                  fontWeight: FontWeight.w600,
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
            Transform.translate(
              offset: const Offset(0, -1),
              child: Divider(
                  height: mediaQuery.height * 0.01,
                  thickness: 1,
                  color: const Color(0xFFE7E7E7)),
            )
          ],
        );
      },
    );
  }

  ListView CategoryRowList(
      CategoryProvider provider,
      FilterProvider filterProvider,
      CategoryProvider categoryprovider,
      Size mediaQuery) {
    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      itemCount: provider.categories.length,
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        final category = provider.categories[index];
        return GestureDetector(
          onTap: () async {
            setState(() {
              selectedSortOption = null;
              selectedVegFilter = null;
              selectedOthers.clear();
            });
            selectedIndex = index;
            await Provider.of<ProductProvider>(context, listen: false)
                .fetchProductsByCategoryId(
                    provider.categories[index]['categoryId'],
                    int.parse(storeId.toString()),context);
            filteredProducts =
                Provider.of<ProductProvider>(context, listen: false).products;
            initialValue = filteredProducts;
            Provider.of<ProductCountProvider>(context, listen: false)
                .fetchProductCount(int.parse(customerIDS.toString()));
            filterProvider.fetchFiltersByCategoryId(
                categoryprovider.categories[selectedIndex]['categoryId']);
            setState(() {
              isNavigatedFromLandingPage = false;
            });
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.025),
                height: mediaQuery.height * 0.06,
                width: mediaQuery.height * 0.08,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEFE6),
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(
                      '${Baseurl.imageurl}${category['categoryImage']}',
                    ),
                    fit: BoxFit.cover,
                    onError: (error, _) => const AssetImage(
                      'assets/images/placeholder.png',
                    ),
                  ),
                ),
              ),
              SizedBox(height: mediaQuery.height * 0.01),
              SizedBox(
                width: mediaQuery.width * 0.40,
                height: mediaQuery.width * 0.024 * 2.8, // Adjusted height for two lines
                child: Text(
                  category['categoryName'],
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body(fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.018: mediaQuery.width * 0.027,fontWeight: FontWeight.w400,),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                ),
              ),
              if (selectedIndex == index)
                Container(
                  margin: EdgeInsets.only(top: mediaQuery.height * 0.008),
                  height: mediaQuery.height * 0.0029,
                  width: mediaQuery.width * 0.15,
                  color: Colors.orange,
                ),
            ],
          ),
        );
      },
      itemExtent:DeviceUtils.isTablet(context) ?  mediaQuery.width * 0.13:mediaQuery.width * 0.22,
    );
  }

  void _showDeletePopUp(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: mediaquery.width,
      )
          : null, // No constraints for non-tablet
      builder: (BuildContext context) {
        final mediaquery = MediaQuery.of(context).size;
        return GestureDetector(
          onTap: () {
            Navigator.of(context).pop();
          },
          behavior: HitTestBehavior.opaque,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 0,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: mediaquery.width,
                    height:DeviceUtils.isTablet(context)  ?mediaquery.height * 0.40: mediaquery.height * 0.34,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF6F6F6),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(25.0)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const VerticalSpacing(heightFactor: 0.02),
                        Text(
                          widget.isFromCreateEvent ?  'Clear Item' : 'Clear Cart',
                          style: AppTextStyles.title(
                            fontSize:DeviceUtils.isTablet(context) ?mediaquery.width * 0.025 : mediaquery.width * 0.04,
                          ),
                        ),
                        SizedBox(height: mediaquery.height * 0.01),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: mediaquery.width * 0.035),
                          child: Container(
                            padding: EdgeInsets.only(top:mediaquery.width * 0.03,bottom: mediaquery.width * 0.03
                          ,left:DeviceUtils.isTablet(context) ?mediaquery.width * 0.2 : mediaquery.width * 0.08,
                                right:DeviceUtils.isTablet(context) ?mediaquery.width * 0.2 : mediaquery.width * 0.08 ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFFFF),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  spreadRadius: 0,
                                  blurRadius: 0.99,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Image.asset(
                                  "Assets/cart.png",
                                  height: mediaquery.height * 0.14,
                                ),
                                SizedBox(height: mediaquery.height * 0.01),
                                Text(
                                  widget.isFromCreateEvent ? "Are you sure you want to clear your items?" : "Are you sure you want to clear your cart?",
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.title(
                                    fontSize:DeviceUtils.isTablet(context)?  mediaquery.width * 0.02:mediaquery.width * 0.036,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: mediaquery.height * 0.005),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEBEBEB),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                minimumSize: Size(
                                 DeviceUtils.isTablet(context) ?mediaquery.width * 0.30:   mediaquery.width * 0.32,
                                    DeviceUtils.isTablet(context) ?  mediaquery.height * 0.04:   mediaquery.height * 0.05),
                                elevation: 0,
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text(
                                "No",
                                style: AppTextStyles.title(
                                  fontSize:DeviceUtils.isTablet(context)?  mediaquery.width * 0.02: mediaquery.width * 0.038,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),

                            // Yes Button
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF2CE19),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                minimumSize: Size(
                                    DeviceUtils.isTablet(context) ?mediaquery.width * 0.30:   mediaquery.width * 0.32,
                                    DeviceUtils.isTablet(context) ?  mediaquery.height * 0.04:   mediaquery.height * 0.05),
                                elevation: 0,
                              ),
                              onPressed: () {
                                _deleteMethod();
                              },
                              child: Text(
                                "Yes",
                                style: AppTextStyles.title(
                                  fontSize:DeviceUtils.isTablet(context)?  mediaquery.width * 0.02: mediaquery.width * 0.038,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _deleteMethod() async {
    if (widget.isFromCreateEvent) {
      setState(() {
        eventProductCounts.clear();
      });
      Navigator.of(context).pop();
      ToastService.showSuccess(context,"Items cleared successfully.");
    } else {
      final deleteCartProvider = Provider.of<Deletemycartdetails>(context, listen: false);
      bool success = await deleteCartProvider.DeleteMyCartDetails(int.parse(customerIDS!), storeId!,context);
      if (success) {
        Provider.of<Getallmycartdetailsprovider>(context, listen: false)
            .FetchMyCartDetails(int.parse(Commonmethod.CustomerId), storeId!);
        successLoad();
        if (kDebugMode) {
          print('Cart items deleted successfully.');
        }
        Navigator.of(context).pop();
      } else {
        ToastService.showError(context,'Failed to delete cart items.');
      }
    }
  }

  void _showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      isDismissible: true,
      constraints: DeviceUtils.isTablet(context)
          ? BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      )
          : null,
      builder: (BuildContext context) {
        final mediaQuery = MediaQuery.of(context).size;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                color: Colors.transparent,
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 0,
                      child: GestureDetector(
                          onTap: () {},
                        child: Container(
                          width: mediaQuery.width,
                          height:DeviceUtils.isTablet(context) ?  mediaQuery.height * 0.50:mediaQuery.height * 0.55,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF6F6F6),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                  child: SingleChildScrollView(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: mediaQuery.width * 0.05,
                                      vertical: mediaQuery.height * 0.014,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Center(
                                          child: Text(
                                            'Filter & Sorting',
                                            style: AppTextStyles.body(
                                              fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.020 : mediaQuery.width * 0.04,
                                            ),
                                          ),
                                        ),
                                        const VerticalSpacing(heightFactor: 0.01),
                                        SectionWidget(
                                            mediaQuery: mediaQuery,
                                            title: "Sort by",
                                            hasFilters: Provider.of<FilterProvider>(context, listen: true).filters.isNotEmpty,
                                            children: Row(
                                              mainAxisAlignment:DeviceUtils.isTablet(context) ? MainAxisAlignment.start:MainAxisAlignment.spaceEvenly,
                                              children: [
                                                FilterButton(
                                                  mediaQuery: mediaQuery,
                                                  label: 'Price - low to high',
                                                  isSelected: selectedSortOption == 'Price - low to high',
                                                  onTap: () {
                                                    setModalState(() {
                                                      selectedSortOption = selectedSortOption == 'Price - low to high' ? '' : 'Price - low to high';
                                                    });
                                                  },
                                                ),
                                                SizedBox(width: DeviceUtils.isTablet(context) ?10:0,),
                                                FilterButton(
                                                  mediaQuery: mediaQuery,
                                                  label: 'Price - high to low',
                                                  isSelected: selectedSortOption ==
                                                      'Price - high to low',
                                                  onTap: () {
                                                    setModalState(() {
                                                      selectedSortOption =
                                                      selectedSortOption ==
                                                          'Price - high to low'
                                                          ? ''
                                                          : 'Price - high to low';
                                                    });
                                                  },
                                                ),
                                              ],
                                            )),
                                        const VerticalSpacing(heightFactor: 0.01),
                                        SectionWidget(
                                          mediaQuery: mediaQuery,
                                          title: "Veg & Non Veg Preference",
                                          hasFilters: Provider.of<FilterProvider>(context, listen: true).filters.isNotEmpty,
                                          children: Row(
                                            children: [
                                              FilterIconButtons(
                                                mediaQuery: mediaQuery,
                                                label: "Veg",
                                                isSelected: selectedVegFilter == "Veg",
                                                imagePath: 'Assets/CategoryPage/veg.png',
                                                onTap: () {
                                                  setModalState(() {
                                                    selectedVegFilter = selectedVegFilter == "Veg" ? '' : "Veg";
                                                  });
                                                },
                                              ),
                                              const SizedBox(width: 10),
                                              FilterIconButtons(
                                                mediaQuery: mediaQuery,
                                                label: "Non Veg",
                                                isSelected: selectedVegFilter == "Non Veg",
                                                imagePath: 'Assets/CategoryPage/nonveg.png',
                                                onTap: () {
                                                  setModalState(() {
                                                    selectedVegFilter = selectedVegFilter == "Non Veg" ? '' : "Non Veg";
                                                  });
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                        const VerticalSpacing(heightFactor: 0.01),
                                        SectionWidget(
                                          mediaQuery: mediaQuery,
                                          title: "Others",
                                          hasFilters: Provider.of<FilterProvider>(context, listen: true).filters.isNotEmpty,
                                          children: Wrap(
                                            spacing: mediaQuery.width * 0.02,
                                            runSpacing: mediaQuery.height * 0.01,
                                            children: Provider.of<FilterProvider>(context).filters.map((filter) {
                                              return OthersButton(
                                                mediaQuery: mediaQuery,
                                                label: filter.filterName,
                                                isSelected: selectedOthers.contains(filter.filterName),
                                                onTap: () {
                                                  setModalState(() {
                                                    if (selectedOthers.contains(filter.filterName)) {
                                                      selectedOthers.remove(filter.filterName);
                                                    } else {
                                                      selectedOthers.add(filter.filterName);
                                                    }
                                                  });
                                                },
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                              Container(
                                color: Colors.white,
                                margin: EdgeInsets.only(bottom: DeviceUtils.isTablet(context) ? 10: 0),
                                padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    SizedBox(width: DeviceUtils.isTablet(context) ? 30:0),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFEBEBEB),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(50)),
                                        padding: const EdgeInsets.symmetric(horizontal: 40),
                                        elevation: 0,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap, // shrink touch area
                                        minimumSize: Size(0, DeviceUtils.isTablet(context) ? 32 : 37),
                                      ),
                                      onPressed: () {
                                        setModalState(() {
                                          selectedSortOption = null;
                                          selectedVegFilter = null;
                                          selectedOthers.clear();
                                          applyFilterChanges();
                                        });
                                      },
                                      child: Text(
                                        'Clear Filter',
                                        style: AppTextStyles.body(
                                            fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.02: mediaQuery.width * 0.036,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    ),
                                    SizedBox(width: mediaQuery.width * 0.01),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFFFCE30),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(35)),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 40),
                                        elevation: 0,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        minimumSize: Size(0, DeviceUtils.isTablet(context) ? 32 : 37),
                                      ),
                                      onPressed: () {
                                        applyFilterChanges();
                                      },
                                      child: Text(
                                        'Apply Filter',
                                        style: AppTextStyles.body(
                                            fontSize:DeviceUtils.isTablet(context) ?mediaQuery.width * 0.02: mediaQuery.width * 0.036,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    ),
                                    SizedBox(width: DeviceUtils.isTablet(context) ? 30:0),

                                  ],
                                ),
                              )
                            ],
                          ),
                        )
                      ),
                    ),
                    Positioned(
                      top:DeviceUtils.isTablet(context) ? mediaQuery.height * 0.43: mediaQuery.height * 0.37,
                      left: (mediaQuery.width / 2) - 25,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Color(0xff484640),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void amountSize(double price) {
    amount = amount - sizePrice * productCountInstance;
    sizePrice = price;
    amount = amount + price * productCountInstance;
    setState(() {});
  }

  void recustomisable(double price) {
    reCustomizationAmount = reCustomizationAmount -
        reCustomizationProductSizePrice * reCustomizationProductCount;

    reCustomizationProductSizePrice = price;
    reCustomizationAmount =
        reCustomizationAmount + price * reCustomizationProductCount;
    // Provider.of<Customproductedit>(context,listen: false).productResponse!.product!.productDetails.productPrice = recustomizationproductsizeprice;
    setState(() {});
  }
}

