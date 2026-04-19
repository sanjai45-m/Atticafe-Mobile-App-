import 'dart:convert';
import 'dart:io';
import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:atticafe/UI/MyCartPage/ticket_shape_page.dart';
import 'package:atticafe/UI/WalletPage/add_money_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/GiftcardModel/get_giftcardby_customerid_model.dart';
import '../../Model/MyCartModel/mycart_details_model.dart';
import '../../Model/Payment/proceed_to_pay.dart';
import '../../Model/Payment/restore_stock_to_cart.dart';
import '../../Model/PaymentModel/payment_success_model.dart';
import '../../Model/SelectStoreModel/select_store_model.dart';
import '../../Model/wallet_model/wallet_models.dart';
import '../../Provider/CartProvider/create_orderid_provider.dart';
import '../../Provider/CartProvider/get_razorpay_key.dart';
import '../../Provider/LoyaltyPointsProvider/get_loyaltypoints_provider.dart';
import '../../Provider/MyCartProvider/cartdetails_with_gst_provider.dart';
import '../../Provider/MyCartProvider/payment_provider.dart';
import '../../Provider/MyCartProvider/update_outofstock_quantity_provider.dart';
import '../../Provider/MyCartProvider/update_quantity_provider.dart';
import '../../Provider/ProductProvider/product_count_provider.dart';
import '../../Provider/StoreLocationProvider/store_details_bycity_provider.dart';
import '../../Provider/payment/payment_state.dart';
import '../../Provider/payment/proceed_to_payProvider.dart';
import '../../Provider/payment/restore_stock_provider.dart';
import '../../Provider/wallet/wallet_provider.dart';
import '../../Provider/wallet/wallet_providers.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/loader.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../UrlConfig/baseurl.dart';
import '../../service/wallet_transaction_service.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../LandingPage/landing_page.dart';
import '../NavbarPage/globalnavbar_page.dart';
import '../OrderHistoryPage/ordersummary_page.dart';
import 'giftcard_offers_page.dart';


class MyCartScreen extends StatefulWidget {
  final GetGiftCardByCustomeridModel? selectedGiftCard;
  const MyCartScreen({super.key,this.selectedGiftCard});

  @override
  State<MyCartScreen> createState() => _MyCartScreenState();
}

class _MyCartScreenState extends State<MyCartScreen>
    with WidgetsBindingObserver {
  bool isDineInSelected = true;
  final int currentIndex = 1;
  String? CustomerIDS;
  int? storeid;
  final bool _isExpanded = false;
  bool hasOutOfStock = false;
  final Map<int, bool> _expandedStates = {};
  String? username;
  String? email;
  String? phonenumber;
  String selectedPaymentMethod = "Razorpay";
  String? walletName;
  String? walletBalance;
  late Future<WalletCard> _walletFuture;
  final WalletApiService _walletApiService = WalletApiService();
  GetGiftCardByCustomeridModel? _selectedGiftCard;
  bool _isLoyaltyPointApplied = false;
  bool _isPaymentProcessing = false;
  bool _isRazorpayOpen = false;
  bool _storeIsOpen = true;
  int loyaltyPoints = 0;
  bool isMenuOpen = false;



  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _walletFuture = _walletApiService.fetchWalletDetails().then((data) => WalletCard.fromJson(data));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      InitialLoad();
      _loaddetails();
      await _checkStoreOpenStatus();
      final paymentState = Provider.of<PaymentState>(context, listen: false);
      await paymentState.loadPaymentState();
      _fetchLoyaltyPoints();
      checkAndRestoreStock(context);
    });
  }

  Future<Map<String, dynamic>> getPaymentState() async {
    final prefs = await SharedPreferences.getInstance();
    final isInProgress = prefs.getBool('isPaymentInProgress') ?? false;
    final paymentData = prefs.getString('paymentData');
;
    return {
      'isInProgress': isInProgress,
      'paymentData': paymentData != null ? json.decode(paymentData) : null,
    };
  }

  Future<void> savePaymentState(
      bool isInProgress, Map<String, dynamic>? paymentData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPaymentInProgress', isInProgress);

    if (paymentData != null && paymentData.isNotEmpty) {
      await prefs.setString('paymentData', json.encode(paymentData));

    } else {
      await prefs.remove('paymentData');

    }
  }

  void checkAndRestoreStock(BuildContext context) async {
    final paymentState = await getPaymentState();


    if (paymentState['isInProgress']) {
      final provider =
          Provider.of<Getallmycartdetailsprovider>(context, listen: false);
      final restoreStockProvider =
          Provider.of<RestoreStockProvider>(context, listen: false);

      final paymentData = paymentState['paymentData'];

      if (paymentData == null || paymentData.isEmpty) {

        return;
      }

      final storeId = paymentData['storeId'];
      final products = paymentData['products'];

      if (storeId == null || products == null || (products as List).isEmpty) {
        return;
      }

      final restoreStockRequest = RestoreStockToCart(
        storeId: storeId,
        products: products
            .map((product) => RestoreStockItem(
                  productId: product['productId'] ?? 0,
                  cartProductMapId: product['cartProductMapId'] ?? 0,
                  quantity:
                      product['quantity'] ?? 0,
                ))
            .toList(),
      );

      await restoreStockProvider.restoreStock(restoreStockRequest);
      await provider.FetchMyCartDetails(
          int.parse(CustomerIDS.toString()), storeId,);

      await savePaymentState(false, {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  //
  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   if (state == AppLifecycleState.resumed) {
  //     checkAndRestoreStock(context);
  //   }
  // }

  Future<void> _loaddetails() async {
    final FlutterSecureStorage secureStorage = FlutterSecureStorage();

     username = await secureStorage.read(key: "userName");
     email = await secureStorage.read(key: "email");
     phonenumber = await secureStorage.read(key: "mobileNumber");
  }

  Future<void> InitialLoad() async {
    CustomerIDS = Commonmethod.CustomerId;
    storeid = Commonmethod.storeidvalue;
    final provider = Provider.of<Getallmycartdetailsprovider>(context, listen: false);
    await provider.FetchMyCartDetails(
        int.parse(CustomerIDS.toString()), storeid!,isInitial: true);

    hasOutOfStock = false;
    for (var cartDetail in provider.getcartdetails) {
      for (var product in cartDetail.products) {
        if (product.stockQuantity == 0 ||
            product.stockQuantity < product.quantity) {
          hasOutOfStock = true;
          break;
        }
      }
      if (hasOutOfStock) break;
    }
  }

  Future<void> _fetchLoyaltyPoints() async {
    if (CustomerIDS != null) {
      final loyaltyProvider = Provider.of<GetLoyaltypointsProvider>(context, listen: false);
      await loyaltyProvider.getLoyaltypoints(int.parse(CustomerIDS!));
      if (!mounted) return;
      if (loyaltyProvider.getloyaltypoints.isNotEmpty) {
        setState(() {
          loyaltyPoints = loyaltyProvider.getloyaltypoints.first.points;
        });
      }
    }
  }

  String formatAddress(StoreAddress address) {
    return [
      address.building,
      address.street,
      address.area,
      address.place,
      address.state,
      address.country,
      address.pincode
    ].where((field) => field.isNotEmpty).join(', ');
  }

  Future<void> _checkStoreOpenStatus() async {
    final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
    final locationIdStr = await _secureStorage.read(key: 'selectedLocationId');
    final storeIdStr = await _secureStorage.read(key: 'storeID');

    if (locationIdStr == null || storeIdStr == null) {
      setState(() => _storeIsOpen = false);
      return;
    }

    final locationId = int.tryParse(locationIdStr);
    final selectedStoreId = int.tryParse(storeIdStr);
    if (locationId == null || selectedStoreId == null) {
      setState(() => _storeIsOpen = false);
      return;
    }

    final storeProvider = StoreProviderBycity();
    await storeProvider.fetchStoresByCity(locationId);
    final matchedStore = storeProvider.stores.firstWhere(
          (store) => store.storeId == selectedStoreId,
      orElse: () => Store(
        storeId: -1,
        storeName: '',
        isGSt: false,
        emailId: '',
        pointOfContact: '',
        contactNumber: 0,
        secondaryContactNumber: 0,
        description: '',
        storeAccounts: [],
        storeAddresses: [],
        storeIvs: [],
        storeTimings: [],
        storeAmenities: [],
      ),
    );

    if (matchedStore.storeId == -1 || matchedStore.storeTimings.isEmpty) {
      setState(() => _storeIsOpen = false);
      return;
    }

    final start = matchedStore.storeTimings.first.startTime;
    final end = matchedStore.storeTimings.first.endTime;

    final isOpen = _isStoreOpen(start, end);
    setState(() => _storeIsOpen = isOpen);
  }


  bool _isStoreOpen(String startTime, String endTime) {
    final now = DateTime.now();
    final nowTime = TimeOfDay.fromDateTime(now);

    final start = TimeOfDay.fromDateTime(DateTime.parse(startTime).toLocal());
    final end = TimeOfDay.fromDateTime(DateTime.parse(endTime).toLocal());

    final nowMinutes = nowTime.hour * 60 + nowTime.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }

  @override
  Widget build(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    final width = mediaquery.width;
    final height = mediaquery.height;

    return PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (!didPop) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LandingPage()),
                  (route) => false,
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            automaticallyImplyLeading: false,
            elevation: 0,
            title: Transform.translate(
              offset: const Offset(-14, 0),
              child: Text(
                'My Cart',
                style: AppTextStyles.title(
                  fontSize:DeviceUtils.isTablet(context) ?width * 0.035: width * 0.05,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            leading: Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.03),
              child: GestureDetector(
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LandingPage()),
                        (route) => false,
                  );
                },
                child: Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: width * 0.063,
                ),
              ),
            ),
          ),
          body: Consumer<Getallmycartdetailsprovider>(
              builder: (context, provider, child) {
                if (provider.isInitialLoading) {
                  return Center(child: LoaderWidget());
                }
                if (provider.value == "no data" ||
                    provider.getcartdetails.isEmpty ||
                    provider.getcartdetails.first.products.isEmpty) {
                  return Container(
                    color: Colors.white,
                    child: Center(
                      child: Column(
                        children: [
                          SizedBox(height: height * 0.2),
                          Image.asset(
                            'Assets/OrderHistoryPage/noorders.png',
                            height: DeviceUtils.isTablet(context)
                                ? height * 0.15
                                : height * 0.19,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: height * 0.013),
                          Padding(
                            padding:
                            EdgeInsets.symmetric(horizontal: width * 0.1),
                            child: Text(
                              "No Products Found",
                              style: AppTextStyles.body(
                                fontWeight: FontWeight.bold,
                                fontSize: DeviceUtils.isTablet(context)
                                    ? width * 0.020
                                    : width * 0.037,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Padding(
                            padding:
                            EdgeInsets.symmetric(horizontal: width * 0.1),
                            child: Text(
                              "Start your Atti Cafe journey today",
                              style: AppTextStyles.body(
                                color: Colors.grey,
                                fontSize: DeviceUtils.isTablet(context)
                                    ? width * 0.020
                                    : width * 0.032,
                                fontWeight: FontWeight.w400
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final mycart = provider.getcartdetails.isNotEmpty ? provider.getcartdetails.first : null;
                if (mycart == null) {
                  return Container(
                    color: Colors.white,
                    child: const Center(
                      child: LoaderWidget(),
                    ),
                  );
                }
                if (provider.cartBillDetails == null) {
                  return const Center(
                      child: Text('No cart bill details available.'));
                }

                return Stack(
                  children: [
                    Container(
                        color: const Color(0xFFF6F6F6),
                        child: Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: Padding(
                                  padding:
                                  EdgeInsets.only(bottom: height * 0.02),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                            top: height * 0.025,
                                            left: width * 0.05,
                                            right: width * 0.05,
                                            bottom: height * 0.01),
                                        child: Container(
                                          padding: EdgeInsets.all(
                                              mediaquery.width * 0.03),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                            BorderRadius.circular(8),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.1),
                                                spreadRadius: 0,
                                                blurRadius: 0.99,
                                                offset: const Offset(0, 0),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  _dineToggle(isDineInSelected,
                                                          () {
                                                        setState(() {
                                                          isDineInSelected = true;
                                                        });
                                                      }, () {
                                                        setState(() {
                                                          isDineInSelected = false;
                                                        });
                                                      }, mediaquery),
                                                ],
                                              ),
                                              SizedBox(height: height * 0.015),
                                              Padding(
                                                padding: EdgeInsets.only(left: width * 0.018,),
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      margin: EdgeInsets.only(top: height * 0.0001),
                                                      child: Image.asset(
                                                        'Assets/location.png',
                                                        width: DeviceUtils.isTablet(context)
                                                            ? mediaquery.width * 0.03
                                                            : mediaquery.width * 0.049,
                                                        height: DeviceUtils.isTablet(context)
                                                            ? mediaquery.height * 0.025
                                                            : mediaquery.height * 0.025,
                                                      ),
                                                    ),
                                                    SizedBox(width: width * 0.01),
                                                    Expanded(
                                                      child: Text(
                                                        provider.storeDetails != null &&
                                                            provider
                                                                .storeDetails!
                                                                .storeAddresses
                                                                .isNotEmpty
                                                            ? formatAddress(
                                                            provider
                                                                .storeDetails!
                                                                .storeAddresses
                                                                .first).trim()
                                                            : 'Address not available',
                                                        style: AppTextStyles.body(
                                                            fontWeight: FontWeight.w400,
                                                            fontSize: DeviceUtils.isTablet(context) ? width * 0.020 : width * 0.03,
                                                            color: const Color(0xff7E8392)
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: width * 0.047, vertical: height * 0.006),
                                        child: Text(
                                          'Items Added',
                                          style: AppTextStyles.title(
                                            fontSize: mediaquery.width * 0.039,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      _singleCardWithMultipleItems(context),
                                      if (loyaltyPoints>0)...[
                                        Padding(
                                          padding: EdgeInsets.symmetric(horizontal: width * 0.047, vertical: height * 0.006),
                                          child: Text(
                                            'Loyalty Points',
                                            style: AppTextStyles.title(fontSize:
                                            DeviceUtils.isTablet(context)
                                                ? mediaquery.width * 0.02 : mediaquery.width * 0.039,
                                              fontWeight: FontWeight.w600,),
                                          ),
                                        ),
                                        _loyaltypointSection(context),
                                      ],
                                      SizedBox(height: height * 0.011,),
                                      Padding(
                                        padding: EdgeInsets.only(left: width * 0.047, right: width * 0.047, bottom: height * 0.001),
                                        child: Text(
                                          'Bill Details',
                                          style: AppTextStyles.title(
                                            fontSize:
                                            DeviceUtils.isTablet(context)
                                                ? mediaquery.width * 0.02
                                                : mediaquery.width * 0.04,                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      _billDetails(
                                          context,
                                          provider.cartBillDetails!,
                                          mediaquery),
                                      // _selectedGiftCard == null ? _couponSection(context) : _selectedGiftCardSection(context),

                                    ],
                                  ),
                                ),
                              ),
                            ),
                            _bottomTotal(context, provider.cartBillDetails!, mediaquery),
                          ],
                        )),
                  ],
                );
              }),
        ));
  }

  void _SelectCard(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final mediaquery = MediaQuery.of(context).size;
        return Stack(
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                width: mediaquery.width,
                height: mediaquery.height * 0.5,
                padding: EdgeInsets.only(
                    top: mediaquery.height * 0.025,
                    left: mediaquery.width * 0.05,
                    right: mediaquery.width * 0.05,
                    bottom: mediaquery.height * 0.02),
                decoration: const BoxDecoration(
                  color: Color(0xFFF6F6F6),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: mediaquery.width * 0.27),
                        child: Text(
                          "Make Payment",
                          style: AppTextStyles.body(
                            fontSize: mediaquery.width * 0.045,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.01),
                      Container(
                        width: double.infinity,
                        height: mediaquery.height * 0.045,
                        decoration: BoxDecoration(
                          color: const Color(0xFF26532E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            "Pay using your registered atti cafe to earn rewards",
                            style: AppTextStyles.body(
                              color: Colors.white,
                              fontSize: mediaquery.width * 0.036,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.01),
                      Text(
                        "My Cards",
                        style: AppTextStyles.body(
                          fontSize: mediaquery.width * 0.04,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.01),
                      Container(
                        padding: EdgeInsets.only(
                            top: mediaquery.height * 0.012,
                            left: mediaquery.width * 0.018,
                            right: mediaquery.width * 0.018,
                            bottom: mediaquery.height * 0.012),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                'Assets/EventPage/eveimg.png',
                                width: mediaquery.width * 0.25,
                                height: mediaquery.height * 0.08,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(width: mediaquery.width * 0.03),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Sanjay Jaganathan",
                                    style: AppTextStyles.body(
                                      fontSize: mediaquery.width * 0.04,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: mediaquery.height * 0.008),
                                  RichText(
                                    text: TextSpan(
                                      text: "Current Balance ",
                                      style: AppTextStyles.body(
                                        fontSize: mediaquery.width * 0.038,
                                        color: Colors.grey,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: "₹236.00",
                                          style: AppTextStyles.body(
                                            fontSize: mediaquery.width * 0.038,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF166F39),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: mediaquery.height * 0.01),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF2CE19),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: mediaquery.width * 0.03,
                                          vertical: mediaquery.height * 0.0001),
                                      elevation: 0,
                                    ),
                                    onPressed: () {},
                                    child: Text(
                                      "Add Cash",
                                      style: AppTextStyles.body(
                                        color: Colors.black,
                                        fontSize: mediaquery.width * 0.038,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                  top: mediaquery.height * 0.0001),
                              child: const Icon(
                                Icons.check_box_outline_blank,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.01),
                      Text(
                        "Other Payment Methods",
                        style: AppTextStyles.body(
                          fontSize: mediaquery.width * 0.04,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: mediaquery.width * 0.01),
                      Container(
                        padding: EdgeInsets.only(
                            top: mediaquery.height * 0.012,
                            left: mediaquery.width * 0.018,
                            right: mediaquery.width * 0.018,
                            bottom: mediaquery.height * 0.012),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: mediaquery.width * 0.06,
                              backgroundColor: const Color(0xFFE1F1FD),
                              child: ClipOval(
                                child: Image.asset(
                                  'Assets/pm.png',
                                  fit: BoxFit.cover,
                                  width: mediaquery.width * 0.08,
                                  height: mediaquery.width * 0.08,
                                ),
                              ),
                            ),
                            SizedBox(width: mediaquery.width * 0.025),
                            Expanded(
                              child: Text(
                                "Pay using Other debit/Credit cards, UPI, Paytm, Amazon Pay or other payment methods",
                                style: AppTextStyles.body(
                                  fontSize: mediaquery.width * 0.038,
                                  color: Colors.black,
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
            ),
            // Close Icon
            Positioned(
              top: mediaquery.height * 0.42,
              left: (mediaquery.width / 2) - 25,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: mediaquery.width * 0.13,
                  height: mediaquery.height * 0.07,
                  decoration: const BoxDecoration(
                    color: Color(0xFF484640),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: mediaquery.width * 0.07,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showChooseAgain(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final mediaquery = MediaQuery.of(context).size;
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                width: mediaquery.width,
                height: mediaquery.height * 0.3,
                decoration: const BoxDecoration(
                  color: Color(0xFFF6F6F6),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25.0)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: mediaquery.width * 0.04,
                    vertical: mediaquery.height * 0.02,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(mediaquery.width * 0.03),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'Assets/CategoryPage/veg.png',
                                  fit: BoxFit.cover,
                                  width: mediaquery.width * 0.04,
                                  height: mediaquery.width * 0.04,
                                ),
                                SizedBox(width: mediaquery.width * 0.01),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: mediaquery.width * 0.01,
                                      vertical: mediaquery.height * 0.0023),
                                  decoration: BoxDecoration(
                                      color: const Color(0xFFFBF0BB),
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Text(
                                    "Bestseller",
                                    style: AppTextStyles.body(
                                        color: const Color(0xFF000000),
                                        fontSize: mediaquery.width * 0.025),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: mediaquery.height * 0.015),
                            Text(
                              'McAloo Tikki Burger',
                              style: AppTextStyles.body(
                                fontSize: mediaquery.width * 0.04,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.001),
                            Text(
                              'Lorem Ipsum is simply dummy text of the printing and typesetting industry',
                              style: GoogleFonts.roboto(
                                fontSize: mediaquery.width * 0.036,
                                color: Colors.grey[700],
                              ),
                            ),
                            SizedBox(height: mediaquery.height * 0.006),
                            const Text(
                              '₹ 299.00',
                              style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEBEBEB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: mediaquery.width * 0.06),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: Text(
                              'I’ll Choose Again',
                              style: AppTextStyles.body(
                                color: Colors.black,
                                fontSize: mediaquery.width * 0.043,
                              ),
                            ),
                          ),
                          SizedBox(width: mediaquery.width * 0.001),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF2CE19),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 35),
                              elevation: 0,
                            ),
                            onPressed: () {},
                            child: Text(
                              'Repeat Last',
                              style: AppTextStyles.body(
                                color: Colors.black,
                                fontSize: mediaquery.width * 0.043,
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
            Positioned(
              top: mediaquery.height * 0.62,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: mediaquery.width * 0.13,
                  height: mediaquery.height * 0.07,
                  decoration: const BoxDecoration(
                    color: Color(0xFF484640),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: mediaquery.width * 0.07,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _dineToggle(bool isDineInSelected, VoidCallback onDineInTap,
      VoidCallback onTakeawayTap, Size mediaquery) {
    return Padding(
      padding:  EdgeInsets.only(left: mediaquery.width * 0.016),
      child: Container(
        width: mediaquery.width * 0.81,
        height: mediaquery.height * 0.045,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Colors.grey.shade400,
            width: mediaquery.width * 0.001,
          ),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment:
                  isDineInSelected ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                width: mediaquery.width * 0.44,
                height: mediaquery.height * 0.05,
                decoration: BoxDecoration(
                  color: Color(0xffF2CE19),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onDineInTap,
                    child: Container(
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'Assets/OrderHistoryPage/dine.png',
                            width:DeviceUtils.isTablet(context) ?mediaquery.width * 0.03: mediaquery.width * 0.048,
                            height:DeviceUtils.isTablet(context) ? mediaquery.height * 0.04:mediaquery.height * 0.033,
                            color: isDineInSelected
                                ? Colors.black
                                : const Color(0xff7C7E8C),
                          ),
                          SizedBox(width: mediaquery.width * 0.02),
                          Text(
                            'Dine-in',
                            style: AppTextStyles.body(
                              color: isDineInSelected
                                  ? Colors.black
                                  : const Color(0xff7C7E8C),
                              fontWeight: FontWeight.w500,
                              fontSize: mediaquery.width * 0.038,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Takeaway option
                Expanded(
                  child: GestureDetector(
                    onTap: onTakeawayTap,
                    child: Container(
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'Assets/OrderHistoryPage/take.png',
                            width:DeviceUtils.isTablet(context) ?mediaquery.width * 0.03: mediaquery.width * 0.047,
                            height:DeviceUtils.isTablet(context) ? mediaquery.height * 0.04:mediaquery.height * 0.032,
                            color: !isDineInSelected
                                ? Colors.black
                                : Color(0xff7C7E8C),
                          ),
                          SizedBox(width: mediaquery.width * 0.02),
                          Text(
                            'Takeaway',
                            style: AppTextStyles.body(
                              color: !isDineInSelected
                                  ? Colors.black
                                  : Color(0xff7C7E8C),
                              fontWeight: FontWeight.w600,
                              fontSize: mediaquery.width * 0.038,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _singleCardWithMultipleItems(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    return Selector<Getallmycartdetailsprovider, List<Cart>>(
      selector: (_, provider) => provider.getcartdetails,
      builder: (context, cartDetails, child) {
        if (cartDetails.isEmpty) {
          return Center(
            child: Text(
              'No items in the cart.',
              style: AppTextStyles.body(
                fontSize: mediaquery.width * 0.045,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: mediaquery.width * 0.04),
          child: Container(
            margin: EdgeInsets.only(bottom: mediaquery.height * 0.013),
            decoration: BoxDecoration(
              color: Colors.white,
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
            child: Padding(
              padding: EdgeInsets.only(
                top: mediaquery.height * 0.015,
                bottom: mediaquery.height * 0.015,
                left: mediaquery.width * 0.015,
                right: mediaquery.width * 0.01,
              ),
              child: Column(
                children: cartDetails.expand((cart) {
                  return cart.products.map((product) {
                    double? discountPrice = product.discount.isNotEmpty
                        ? product.discount.first.discountPrice
                        : null;
                    bool? isPercentage = product.discount.isNotEmpty
                        ? product.discount.first.isPercentage
                        : null;
                    double? percentage = product.discount.isNotEmpty
                        ? product.discount.first.percentage
                        : null;
                    double? amount = product.discount.isNotEmpty
                        ? product.discount.first.amount
                        : null;
                    return _productItem(
                      ValueKey(product.cartProductMapId), // Add a unique key
                      product.productName,
                      product.productPrice,
                      product.quantity,
                      product.stockQuantity,
                      cartProductMapId: product.cartProductMapId,
                      showCustomization: product.isCustomizable,
                      sizeDetails: product.sizeDetails,
                      isToppingsCustomizable: product.isToppingsCustomizable,
                      toppingDetails: product.toppingDetails,
                      isVeg: product.isVeg,
                      discountPrice: discountPrice,
                      isPercentage: isPercentage,
                      percentage: percentage,
                      discountAmount: amount,
                    );
                  }).toList();
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _productItem(
    Key key,
    String title,
    double price,
    int quantity,
    int stockQuantity, {
    required int cartProductMapId,
    bool showCustomization = false,
    List<SizeDetail>? sizeDetails,
    bool isToppingsCustomizable = false,
    List<ToppingDetail>? toppingDetails,
    bool isVeg = true,
    double? discountPrice,
    bool? isPercentage,
    double? percentage,
    double? discountAmount,
  }) {
    final mediaquery = MediaQuery.of(context).size;
    final updateQuantityProvider =
        Provider.of<Updatequantityapiprovider>(context, listen: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                top: mediaquery.height * 0.001,
                left: mediaquery.width * 0.01,
              ),
              child: Image.asset(
                isVeg
                    ? 'Assets/CategoryPage/veg.png'
                    : 'Assets/CategoryPage/nonveg.png',
                width: DeviceUtils.isTablet(context)
                    ? mediaquery.width * 0.020
                    : mediaquery.width * 0.033,
                height: DeviceUtils.isTablet(context)
                    ? mediaquery.height * 0.020
                    : mediaquery.height * 0.033,
              ),
            ),
            SizedBox(width: mediaquery.width * 0.017),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AppTextStyles.body(
                            fontWeight: FontWeight.w500,
                            fontSize: DeviceUtils.isTablet(context)
                                ? mediaquery.width * 0.020
                                : mediaquery.width * 0.03,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (stockQuantity == 0 || stockQuantity < quantity)
                        Row(
                          children: [
                            Text(
                              'Out of Stock',
                              style: AppTextStyles.body(
                                color: Colors.red,
                                fontSize: DeviceUtils.isTablet(context)
                                    ? mediaquery.width * 0.020
                                    : mediaquery.width * 0.03,
                              ),
                            ),
                            InkWell(
                              child: Padding(
                                padding: EdgeInsets.only(left: mediaquery.width * 0.01,right: mediaquery.width * 0.02),
                                child:  Icon(Icons.cancel,size: mediaquery.width * 0.055,),
                              ),
                              onTap: () async {
                                bool success =
                                    await Provider.of<DeleteCartProvider>(context, listen: false)
                                        .updateCartQuantity(cartId: cartProductMapId, quantity: 0);
                                Provider.of<ProductCountProvider>(context, listen: false)
                                    .fetchProductCount(int.parse(CustomerIDS!));
                                if (success) {
                                  InitialLoad();
                                }
                              },
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            GestureDetector(
                              onTap: quantity > 0
                                  ? () async {
                                      triggerVibration();
                                      int newQuantity = quantity - 1;
                                      bool success =
                                          await updateQuantityProvider
                                              .UpdateCartQuantity(
                                        cartProductMapId,
                                        newQuantity,context
                                      );
                                      if (success) {
                                        final pro = Provider.of<
                                                Getallmycartdetailsprovider>(
                                            context,
                                            listen: false);
                                        pro.FetchMyCartDetails(
                                            int.parse(Commonmethod.CustomerId),
                                            Commonmethod.storeidvalue);
                                        hasOutOfStock = pro.getcartdetails.any(
                                            (cartDetail) => cartDetail.products
                                                .any((product) =>
                                                    product.stockQuantity ==
                                                        0 ||
                                                    product.stockQuantity <
                                                        product.quantity));
                                        Provider.of<ProductCountProvider>(
                                                context,
                                                listen: false)
                                            .fetchProductCount(
                                                int.parse(CustomerIDS!));
                                      }
                                    }
                                  : null,
                              child: Padding(
                                padding: EdgeInsets.only(
                                    left: mediaquery.width * 0.02),
                                child: Image.asset(
                                  'Assets/decrement.png',
                                  width: DeviceUtils.isTablet(context)
                                      ? mediaquery.width * 0.04
                                      : mediaquery.width * 0.06,
                                  height: DeviceUtils.isTablet(context)
                                      ? mediaquery.height * 0.025
                                      : mediaquery.height * 0.035,
                                ),
                              ),
                            ),
                            SizedBox(width:DeviceUtils.isTablet(context)  ?mediaquery.width * 0.01: mediaquery.width * 0.03),
                            SizedBox(
                              width: mediaquery.width * 0.06,
                              child: Center(
                                child: AnimatedFlipCounter(
                                  value: quantity.toDouble(),
                                  textStyle: AppTextStyles.body(
                                    fontSize: DeviceUtils.isTablet(context)
                                        ? mediaquery.width * 0.020
                                        : mediaquery.width * 0.033,        fontWeight: FontWeight.w500,                          ),
                                ),
                              ),
                            ),
                            SizedBox(width:DeviceUtils.isTablet(context)  ?mediaquery.width * 0.01: mediaquery.width * 0.03),
                            InkWell(
                              onTap: () async {
                                if (quantity < stockQuantity) {
                                  triggerVibration();
                                  int newQuantity = quantity + 1;
                                  bool success = await updateQuantityProvider
                                      .UpdateCartQuantity(
                                    cartProductMapId,
                                    newQuantity,context
                                  );
                                  if (success) {
                                    final pro = Provider.of<Getallmycartdetailsprovider>(context, listen: false);
                                    pro.FetchMyCartDetails(int.parse(Commonmethod.CustomerId), Commonmethod.storeidvalue);
                                    hasOutOfStock = pro.getcartdetails.any(
                                        (cartDetail) => cartDetail.products.any((product) => product.stockQuantity == 0 || product.stockQuantity < product.quantity));
                                    Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(CustomerIDS!));
                                  }
                                } else {
                                  ToastService.showError(context,"Out Of Stock");
                                }
                              },
                              child: Padding(
                                padding: EdgeInsets.only(
                                    right: mediaquery.width * 0.02),
                                child: Image.asset(
                                  'Assets/increment.png',
                                  width: DeviceUtils.isTablet(context)
                                      ? mediaquery.width * 0.04
                                      : mediaquery.width * 0.06,
                                  height: DeviceUtils.isTablet(context)
                                      ? mediaquery.height * 0.025
                                      : mediaquery.height * 0.035,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      if (discountPrice != null && discountPrice > 0)
                        Text(
                          '₹ ${price.toStringAsFixed(2)}',
                          style: AppTextStyles.body(
                            color: const  Color(0xff7C7E8C),
                            fontWeight: FontWeight.w600,
                            fontSize: DeviceUtils.isTablet(context)
                                ? mediaquery.width * 0.015
                                : mediaquery.width * 0.028,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      SizedBox(
                          width: discountPrice != null
                              ? mediaquery.width * 0.02
                              : 0),
                      Text(
                        '₹ ${discountPrice != null ? discountPrice.toStringAsFixed(2) : price.toStringAsFixed(2)}'
                        ' ${discountPrice != null ? (isPercentage == true ? "(${percentage?.toStringAsFixed(2)}% OFF)" : "(₹${discountAmount?.toStringAsFixed(2)} OFF)") : ""}',
                        style: AppTextStyles.body(
                          color: const Color(0xff00AA5B),
                          fontWeight: FontWeight.w600,
                          fontSize: DeviceUtils.isTablet(context)
                              ? mediaquery.width * 0.020
                              : mediaquery.width * 0.032,                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: mediaquery.height * 0.01),
        if ((isToppingsCustomizable &&
                toppingDetails != null &&
                toppingDetails.isNotEmpty) ||
            showCustomization &&
                ((sizeDetails != null && sizeDetails.isNotEmpty)))
          Transform.translate(
            offset: const Offset(25, -20),
            child: SizedBox(
              width: mediaquery.width * 0.89,
              child: Theme(
                data: Theme.of(context).copyWith(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  key: Key(cartProductMapId.toString()),
                  title: Text(
                    'Customization',
                    style: AppTextStyles.body(
                        color: Colors.grey, fontSize: mediaquery.width * 0.037),
                  ),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: EdgeInsets.zero,
                  initiallyExpanded: _expandedStates[cartProductMapId] ?? false,
                  collapsedShape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                    side: BorderSide.none,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                    side: BorderSide.none,
                  ),
                  trailing: Transform.translate(
                    offset: const Offset(-200, 0),
                    child: Icon(
                      _expandedStates[cartProductMapId] ?? false
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.grey,
                      size: mediaquery.width * 0.06,
                    ),
                  ),
                  onExpansionChanged: (expanded) {
                    setState(() {
                      _expandedStates[cartProductMapId] = expanded;
                    });
                  },
                  children: [
                    ...sizeDetails!
                        .where((size) => size.isSelected)
                        .map<Widget>((size) {
                      return _customizationDetail(
                          size.sizeName, size.price.toInt(), mediaquery);
                    }),
                    if (isToppingsCustomizable &&
                        toppingDetails != null &&
                        toppingDetails.isNotEmpty)
                      ...toppingDetails
                          .where((topping) => topping.isSelected)
                          .map<Widget>((topping) {
                        return _toppingDetail(topping.toppingName,
                            topping.price.toInt(), mediaquery);
                      }),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _toppingDetail(String name, int price, Size mediaquery) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: mediaquery.width * 0.05,
          vertical: mediaquery.height * 0.0034),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name,
              style: AppTextStyles.body(fontSize: mediaquery.width * 0.037)),
          Transform.translate(
            offset: const Offset(-20, 0),
            child: Text('₹ $price.00',
                style: AppTextStyles.body(
                    fontWeight: FontWeight.w500,
                    fontSize: mediaquery.width * 0.037)),
          )
        ],
      ),
    );
  }

  Widget _customizationDetail(String name, int price, Size mediaquery) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: mediaquery.width * 0.05,
          vertical: mediaquery.height * 0.0034),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name,
              style: AppTextStyles.body(fontSize: mediaquery.width * 0.037)),
          Transform.translate(
            offset: const Offset(-20, 0),
            child: Text('₹ $price.00',
                style: AppTextStyles.body(
                    fontWeight: FontWeight.w500,
                    fontSize: mediaquery.width * 0.037)),
          )
        ],
      ),
    );
  }

  Widget _billDetails(
      BuildContext context, CartBillDetails cartBillDetails, Size mediaquery) {
    final _loyaltyPointsProvider = Provider.of<GetLoyaltypointsProvider>(context);

    double loyaltyDiscount = 0.0;
    if (_isLoyaltyPointApplied && _loyaltyPointsProvider.getloyaltypoints.isNotEmpty) {
      final loyaltyPoints = _loyaltyPointsProvider.getloyaltypoints.first;
      final points = loyaltyPoints.points;
      final amountPerPoint = loyaltyPoints.amountPerPoints;
      loyaltyDiscount = points * amountPerPoint;

      if (loyaltyDiscount > cartBillDetails.total) {
        loyaltyDiscount = cartBillDetails.total;
      }
    }
    double totalAmount = cartBillDetails.total - loyaltyDiscount;

    if (totalAmount < 0) totalAmount = 0;
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: mediaquery.width * 0.04,
        vertical: mediaquery.height * 0.005,
      ),
      padding: EdgeInsets.only(
          top: mediaquery.height * 0.015,
          bottom: mediaquery.height * 0.015,
          left: mediaquery.width * 0.025,
          right: mediaquery.width * 0.025),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 0.5,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _billRow(mediaquery, 'Subtotal',
              '₹ ${cartBillDetails.subtotal.toStringAsFixed(2)}'),
          SizedBox(height: mediaquery.height * 0.007),

          // if (cartBillDetails.sgstValue > 0)
          //   ...[
          //     _billRow(
          //         mediaquery,
          //         'SGST (${cartBillDetails.sgstPercent.toStringAsFixed(0)}%)',
          //         '₹ ${cartBillDetails.sgstValue.toStringAsFixed(2)}'),
          //     SizedBox(height: mediaquery.height * 0.007),
          //   ],
          //
          // if (cartBillDetails.cgstValue > 0)
          //   ...[
          //     _billRow(
          //         mediaquery,
          //         'CGST (${cartBillDetails.cgstPercent.toStringAsFixed(0)}%)',
          //         '₹ ${cartBillDetails.cgstValue.toStringAsFixed(2)}'),
          //     SizedBox(height: mediaquery.height * 0.007),
          //   ],

          // Conditionally show GST if greater than 0
          if (cartBillDetails.gstValue > 0) ...[
            _billRow(
                mediaquery,
                'GST (SGST ${cartBillDetails.sgstPercent.toStringAsFixed(0)}% + CGST ${cartBillDetails.cgstPercent.toStringAsFixed(0)}%)',
                '₹ ${cartBillDetails.gstValue.toStringAsFixed(2)}',
                color: const Color(0xFF000000)),
            SizedBox(height: mediaquery.height * 0.005),
          ],
          if (_isLoyaltyPointApplied && loyaltyDiscount > 0) ...[
            _billRow(
              mediaquery,
              'Loyalty Point Applied',
              '- ₹ ${loyaltyDiscount.toStringAsFixed(2)}',
              color: Color(0xff00AA5B),
            ),
            SizedBox(height: mediaquery.height * 0.005),
          ],

          Padding(
            padding: EdgeInsets.symmetric(vertical: mediaquery.height * 0.01),
            child: _dashedDivider(),
          ),
          _billRow(mediaquery, 'Total Amount',
              '₹ ${totalAmount.toStringAsFixed(2)}',
              isBold: true),
        ],
      ),
    );
  }

  Widget _billRow(Size mediaquery, String label, String value,
      {bool isBold = false, Color? color, double? fontSize}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.body(
            fontSize: fontSize ??
                (DeviceUtils.isTablet(context)
                    ? mediaquery.width * 0.020
                    : mediaquery.width * 0.032),
            color: color ?? const Color(0xFF383A3E),
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.body(
            fontSize: fontSize ??
                (DeviceUtils.isTablet(context)
                    ? (isBold
                    ? mediaquery.width * 0.025
                    : mediaquery.width * 0.023)
                    : (isBold
                    ? mediaquery.width * 0.033
                    : mediaquery.width * 0.032)),
            color: isBold ? Colors.black : const Color(0xFF383A3E),
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _dashedDivider() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 12.0;
        const dashSpace = 8.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.grey.shade300),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _loyaltypointSection(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;
    return InkWell(
        onTap: () {
          setState(() {
            _isLoyaltyPointApplied = !_isLoyaltyPointApplied;
          });
        },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: mediaquery.width * 0.04,
          vertical: mediaquery.height * 0.001,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: mediaquery.width * 0.03,
          vertical: mediaquery.height * 0.011,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 0,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset(
                  'Assets/star.png',
                  fit: BoxFit.cover,
                  width: mediaquery.width * 0.07,
                  height: mediaquery.width * 0.07,
                ),
                SizedBox(width: mediaquery.width * 0.02),
                Text(
                  'Apply Loyalty Point',
                  style: AppTextStyles.body(
                    fontSize: mediaquery.width * 0.035,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            Container(
              width: mediaquery.width * 0.05,
              height: mediaquery.width * 0.05,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isLoyaltyPointApplied ? Colors.green : Colors.grey,
                  width: 2,
                ),
              ),
              child: _isLoyaltyPointApplied
                  ? Center(
                child: Container(
                  width: mediaquery.width * 0.025,
                  height: mediaquery.width * 0.025,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green,
                  ),
                ),
              )
                  : const SizedBox.shrink(),
            )

          ],
        ),
      )
    );
  }

  Widget _couponSection(
    BuildContext context,
  ) {
    final mediaquery = MediaQuery.of(context).size;
    return GestureDetector(
        onTap: () async {
          final selectedGiftCard = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GiftcardOffersPage(
                customerId: int.parse(CustomerIDS!),
                initialSelectedCardId: _selectedGiftCard?.giftCardId,
              ),
            ),
          );

          if (selectedGiftCard != null) {
            setState(() {
              _selectedGiftCard = selectedGiftCard;
            });
          }
        },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: mediaquery.width * 0.04,
          vertical: mediaquery.height * 0.01,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: mediaquery.width * 0.03,
          vertical: mediaquery.height * 0.013,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 0,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            Row(
              children: [
                Image.asset(
                  'Assets/OfferPage/off.png',
                  fit: BoxFit.cover,
                  width: mediaquery.width * 0.05,
                  height: mediaquery.width * 0.05,
                ),
                SizedBox(width: mediaquery.width * 0.02),
                Text(
                  'Apply Offer',
                  style: AppTextStyles.body(
                    fontSize: mediaquery.width * 0.037,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: mediaquery.width * 0.045,
              color: Colors.grey,
            ),
          ],
        ),
      )
    );
  }

  Widget _selectedGiftCardSection(BuildContext context) {
    final mediaquery = MediaQuery.of(context).size;

    return InkWell(
      onTap: () async {
        final selectedGiftCard = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GiftcardOffersPage(
              customerId: int.parse(CustomerIDS!),
              initialSelectedCardId: _selectedGiftCard?.giftCardId,
            ),
          ),
        );

        if (selectedGiftCard != null) {
          setState(() {
            _selectedGiftCard = selectedGiftCard;
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Container(
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 5),
          child: PhysicalShape(
            color: Colors.white,
            elevation: 7,
            shadowColor: Colors.white.withOpacity(0.5),
            clipper: ShapeBorderClipper(shape: TicketShape(cornerRadius: 6)),
            child: Padding(
              padding: const EdgeInsets.only(left: 12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: 12),
                  Container(
                    width: 20,
                    height: double.infinity, // Stretch full height
                    decoration: BoxDecoration(
                      color: Color(0xff4CD964),
                      borderRadius: BorderRadius.circular(1),
                    ),
                    child: Center(
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Text(
                          '30% OFF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(1),
                    child: Image.network(
                      Baseurl.imageurl + (_selectedGiftCard?.giftCardCategoryImage ?? ''),
                      height:mediaquery.height* 0.058,
                      width: mediaquery.width * 0.19,
                      fit: BoxFit.fill,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _selectedGiftCard?.giftCardName ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Gift Card Applied',
                          style: TextStyle(
                            color: Color(0xff4CD964),
                            fontSize: 10,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),

                      ],
                    ),
                  ),
                  Image.asset(
                    'Assets/arrow.png',
                    width: mediaquery.width * 0.04,
                    height: mediaquery.height * 0.017,
                  ),
                  SizedBox(width: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomTotal(
      BuildContext context, CartBillDetails cartBillDetails, Size mediaquery) {
    final _loyaltyPointsProvider = Provider.of<GetLoyaltypointsProvider>(context);

    double loyaltyDiscount = 0.0;
    if (_isLoyaltyPointApplied && _loyaltyPointsProvider.getloyaltypoints.isNotEmpty) {
      final loyaltyPoints = _loyaltyPointsProvider.getloyaltypoints.first;
      final points = loyaltyPoints.points;
      final amountPerPoint = loyaltyPoints.amountPerPoints;
      loyaltyDiscount = points * amountPerPoint;
      if (loyaltyDiscount > cartBillDetails.total) {
        loyaltyDiscount = cartBillDetails.total;
      }
    }

    double totalAmount = cartBillDetails.total - loyaltyDiscount;
    if (totalAmount < 0) totalAmount = 0;
    final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
    String _capitalize(String? text) {
      if (text == null || text.isEmpty) return '';
      return text[0].toUpperCase() + text.substring(1);
    }

    final walletProvider = Provider.of<WalletProviders>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      walletProvider.fetchWalletDetails(int.parse(CustomerIDS.toString()));
    });

    _secureStorage.write(key: "stored_total", value: cartBillDetails.total.toString());
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: mediaquery.width * 0.002,
        vertical: mediaquery.height * 0.015,
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: mediaquery.width * 0.06, vertical: mediaquery.height * 0.005),
            decoration: const BoxDecoration(
              color: Color(0xFFDDE7DC),
            ),
            child: Row(
              children: [
                Text(
                  'Total Amount',
                  style: AppTextStyles.body(fontWeight: FontWeight.w500,fontSize: mediaquery.width * 0.033),
                ),
                const Spacer(),
                Text(
                  '₹ ${totalAmount.toStringAsFixed(2)}',
                  style: AppTextStyles.body(
                      fontWeight: FontWeight.bold,
                      fontSize: DeviceUtils.isTablet(context)
                          ? mediaquery.width * 0.03
                          : mediaquery.width * 0.037),
                ),
              ],
            ),
          ),
          SizedBox(height: mediaquery.height * 0.006),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: mediaquery.width * 0.05,
            ),
            child: Consumer<WalletProviders>(
              builder: (context, wallet, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: mediaquery.width * 0.02),
                      child: GestureDetector(
                        onTap: () {},
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: DeviceUtils.isTablet(context) ? mediaquery.width * 0.3 : mediaquery.width * 0.4,
                              child: DropdownButtonHideUnderline(
                                child: PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    setState(() {
                                      isMenuOpen = false;
                                    });
                                    if (value == "giftcard") {
                                      final selectedGiftCard = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => GiftcardOffersPage(
                                            customerId: int.parse(CustomerIDS!),
                                            initialSelectedCardId: _selectedGiftCard?.giftCardId,
                                          ),
                                        ),
                                      );
                                      setState(() {
                                        _selectedGiftCard = selectedGiftCard;
                                        selectedPaymentMethod = selectedGiftCard != null ? "giftcard" : "Razorpay";
                                      });
                                    } else {
                                      setState(() {
                                        selectedPaymentMethod = value;
                                      });
                                    }
                                  },
                                  onCanceled: () {
                                    setState(() {
                                      isMenuOpen = false;
                                    });
                                  },
                                  onOpened: () {
                                    setState(() {
                                      isMenuOpen = true;
                                    });
                                  },
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  color: Colors.white,
                                  offset: Offset(0, -mediaquery.height * 0.21),
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'Razorpay',
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'Assets/pay.png',
                                            width: mediaquery.width * 0.06,
                                            height: mediaquery.height * 0.06,
                                          ),
                                          SizedBox(width: mediaquery.width * 0.015),
                                          FittedBox(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Pay with Razorpay',
                                                  style: AppTextStyles.body(
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: DeviceUtils.isTablet(context)
                                                        ? mediaquery.width * 0.020
                                                        : mediaquery.width * 0.0305,
                                                    color: Colors.black, // black text
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'giftcard',
                                      child: SizedBox(
                                        width: mediaquery.width * 0.4,
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Image.asset(
                                              'Assets/gift.png',
                                              width: mediaquery.width * 0.06,
                                              height: mediaquery.height * 0.06,
                                            ),
                                            SizedBox(width: mediaquery.width * 0.018),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _selectedGiftCard?.giftCardName ?? "GiftCard",
                                                    style: AppTextStyles.body(
                                                      fontWeight: FontWeight.w500,
                                                      fontSize: DeviceUtils.isTablet(context)
                                                          ? mediaquery.width * 0.020
                                                          : mediaquery.width * 0.0305,
                                                      color: Colors.black,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  if (_selectedGiftCard?.amount != null)
                                                    RichText(
                                                      text: TextSpan(
                                                        children: [
                                                          TextSpan(
                                                            text: 'Balance ',
                                                            style: TextStyle(
                                                              color: Colors.black,
                                                              fontSize: DeviceUtils.isTablet(context)
                                                                  ? mediaquery.width * 0.020
                                                                  : mediaquery.width * 0.028,
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text: '₹${_selectedGiftCard!.amount!.toStringAsFixed(2)}',
                                                            style: TextStyle(
                                                              color: Color(0xff00AA5B),
                                                              fontWeight: FontWeight.w600,
                                                              fontSize: DeviceUtils.isTablet(context)
                                                                  ? mediaquery.width * 0.020
                                                                  : mediaquery.width * 0.028,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'E-wallet',
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'Assets/Navbar/wallet.png',
                                            width: mediaquery.width * 0.06,
                                            height: mediaquery.height * 0.06,
                                            color: const Color(0xff498AFA),
                                          ),
                                          SizedBox(width: mediaquery.width * 0.015),
                                          FittedBox(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Pay with Wallet',
                                                  style: AppTextStyles.body(
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: DeviceUtils.isTablet(context)
                                                        ? mediaquery.width * 0.020
                                                        : mediaquery.width * 0.0305,
                                                    color: Colors.black, // black text
                                                  ),
                                                ),
                                                RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: 'Balance ',
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                          fontSize: DeviceUtils.isTablet(context)
                                                              ? mediaquery.width * 0.020
                                                              : mediaquery.width * 0.028,
                                                        ),
                                                      ),
                                                      TextSpan(
                                                        text: '₹${wallet.walletTotalAmount?.toStringAsFixed(2) ?? "0.00"}',
                                                        style: TextStyle(
                                                          color: Color(0xff00AA5B),
                                                          fontWeight: FontWeight.w600,
                                                          fontSize: DeviceUtils.isTablet(context)
                                                              ? mediaquery.width * 0.020
                                                              : mediaquery.width * 0.028,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )

                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Pay with',
                                              style: AppTextStyles.body(
                                                fontWeight: FontWeight.normal,
                                                fontSize: DeviceUtils.isTablet(context)
                                                    ? mediaquery.width * 0.018
                                                    : mediaquery.width * 0.031,
                                                color: Colors.black,
                                              ),
                                            ),
                                            Container(
                                              width: double.infinity,
                                              child: Text(
                                                selectedPaymentMethod == 'giftcard'
                                                    ? (_selectedGiftCard?.giftCardName ?? "GiftCard")
                                                    : selectedPaymentMethod == 'Razorpay'
                                                    ? "Razorpay"
                                                    : selectedPaymentMethod == 'E-wallet'
                                                    ? "Wallet"
                                                    : "Select Payment Method",
                                                style: AppTextStyles.body(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: DeviceUtils.isTablet(context)
                                                      ? mediaquery.width * 0.020
                                                      : mediaquery.width * 0.033,
                                                  color: Colors.black,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),

                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: mediaquery.width * 0.043,
                                        height: mediaquery.height * 0.043,
                                        child: Image.asset(
                                          isMenuOpen ? 'Assets/down.png' : 'Assets/up.png',
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Transform.translate(
                      offset: const Offset(0, 5),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF2CE19),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        onPressed:(_isPaymentProcessing || _isRazorpayOpen) ? null :  () async {

                          if (_isPaymentProcessing || _isRazorpayOpen) return;
                          setState(() {
                            _isPaymentProcessing = true;
                          });
                          if (totalAmount == 0) {
                            final provider = Provider.of<Getallmycartdetailsprovider>(context, listen: false);
                            await provider.FetchMyCartDetails(int.parse(CustomerIDS.toString()), storeid!);

                            bool hasOutOfStock = provider.getcartdetails.any(
                                  (cartDetail) => cartDetail.products.any(
                                    (product) => product.stockQuantity == 0 || product.stockQuantity < product.quantity,
                              ),
                            );
                            if (hasOutOfStock) {
                              ToastService.showError(context,"Some items are out of stock!");
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              return;
                            }
                            double cartTotal = _isLoyaltyPointApplied ? totalAmount: provider.cartBillDetails!.total;
                            double giftCardBalance = _selectedGiftCard?.amount ?? 0;

                            // if (cartTotal > giftCardBalance) {
                            //   Commonmethod.failuretoaster("Insufficient gift card balance");
                            //   return;
                            // }

                            final request = ProceedToPayRequest(
                              storeId: storeid!,
                              products: provider.getcartdetails
                                  .map(
                                    (cartDetail) => cartDetail.products
                                    .map(
                                      (product) => ProductItem(
                                    productId: product.productId,
                                    cartProductMapId:
                                    product.cartProductMapId,
                                    quantity: product.quantity,
                                  ),
                                )
                                    .toList(),
                              )
                                  .expand((x) => x)
                                  .toList(),
                            );

                            final paymentProvider = Provider.of<ProceedToPayProvider>(context,listen: false);

                            await paymentProvider.proceedToPay(request);


                            if (!paymentProvider.isInStock) {
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              return;
                            }

                            if (kDebugMode) {
                              print(
                                  "Request Payload: ${json.encode(request.toJson())}");
                            }

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => buildCustomCircularProgressIndicator()
                            );
                            final paymentRequest = PaymentRequest(
                              paymentSuccess: PaymentSuccess(
                                paymentId: "PAY_${DateTime.now().millisecondsSinceEpoch}",
                                entity: "",
                                amount: cartTotal,
                                currency: "INR",
                                status: "captured",
                                method: "loyalty_point",
                                signature: "",
                                invoiceId: "",
                                international: false,
                                amountRefunded: 0,
                                refundStatus: "",
                                captured: true,
                                description: "",
                                cardId: "",
                                bank: "",
                                wallet: "",
                                vpa: "",
                                email: "",
                                contact: "",
                                notes: "",
                                fee: 0,
                                tax: 0,
                                transactionId: '',
                              ),
                              isWalletPayment: false,
                              isGiftCardPayment:  false,
                              loyaltyPointApplied: true,
                              loyaltyPointDetails: LoyaltyPointsModel(customerId: _loyaltyPointsProvider.getloyaltypoints.first.customerId,
                                  billAmount: loyaltyDiscount),
                              giftCardDetails: GiftCardDetails(customerId:  _selectedGiftCard?.customerId ?? 0,
                                  giftCardId:  _selectedGiftCard?.giftCardId ?? 0),
                              cartRequest: CartRequest(
                                products: provider.getcartdetails[0].products
                                    .map((value) {
                                  return CartProduct(
                                    productId: value.productId,
                                    cartProductMapId: value.cartProductMapId,
                                    productPrice: value.productPrice,
                                    discountPrice: value.discount.isNotEmpty
                                        ? value.discount.first.discountPrice
                                        : null,
                                    toppingMapIds: value.toppingDetails
                                        .map((top) => top.toppingMapId)
                                        .toList(),
                                    sizeMappingIds: value.sizeDetails
                                        .map((top) => top.sizeMappingId)
                                        .toList(),
                                    quantity: value.quantity,
                                  );
                                }).toList(),
                                price: cartTotal,
                              ),
                              storeId: int.parse(storeid.toString()),
                              cartId: provider.getcartdetails[0].cartId,
                              customerId: int.parse(CustomerIDS.toString()),
                              orderType:
                              isDineInSelected ? "Dine-in" : "Takeaway",
                            );

                            final paymentProviders = Provider.of<PaymentProvider>(context, listen: false);
                            bool isSuccess = await paymentProviders.submitPaymentDetails(paymentRequest);
                            Navigator.pop(context);
                            if (isSuccess && (paymentProviders.orderId != null && paymentProviders.orderId! > 0)) {
                              Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(CustomerIDS!));

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrderSummaryPage(
                                    customerId: int.parse(CustomerIDS!),
                                    orderId: paymentProviders.orderId ?? 0,
                                  ),
                                ),
                              );
                              InitialLoad();
                            }else {
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              ToastService.showError(context,"${paymentProviders.responseMessage}");
                            }
                            setState(() {
                              _isPaymentProcessing = false;
                            });
                          }
                          else if (selectedPaymentMethod == 'E-wallet') {
                            final paymentState = Provider.of<PaymentState>(
                                context,
                                listen: false);
                            final provider =
                            Provider.of<Getallmycartdetailsprovider>(
                                context,
                                listen: false);
                            final walletTransactionService = WalletTransactionService();

                            await provider.FetchMyCartDetails(
                                int.parse(CustomerIDS.toString()), storeid!);

                            // Check for out-of-stock items
                            bool hasOutOfStock = provider.getcartdetails.any(
                                  (cartDetail) => cartDetail.products.any(
                                    (product) =>
                                product.stockQuantity == 0 ||
                                    product.stockQuantity < product.quantity,
                              ),
                            );

                            if (hasOutOfStock) {
                              ToastService.showError(context,
                                  "Some items are out of stock!");
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              return;
                            }

                            double cartTotal = _isLoyaltyPointApplied ? totalAmount: provider.cartBillDetails!.total;
                            double walletBalance = wallet.walletTotalAmount!;

                            if (cartTotal > walletBalance) {

                              showPaymentBottomSheet(context,
                                ('${_capitalize(wallet.customerFirstName)} ${_capitalize(wallet.customerLastName)}').trim(),
                                wallet.walletAmount!.toStringAsFixed(2),
                              );
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              return;
                            }

                            final request = ProceedToPayRequest(
                              storeId: storeid!,
                              products: provider.getcartdetails
                                  .map(
                                    (cartDetail) => cartDetail.products
                                    .map(
                                      (product) => ProductItem(
                                    productId: product.productId,
                                    cartProductMapId:
                                    product.cartProductMapId,
                                    quantity: product.quantity,
                                  ),
                                )
                                    .toList(),
                              )
                                  .expand((x) => x)
                                  .toList(),
                            );

                            final paymentProvider =
                            Provider.of<ProceedToPayProvider>(context,
                                listen: false);

                            await paymentProvider.proceedToPay(request);


                            if (!paymentProvider.isInStock) {
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              return;
                            }

                            if (kDebugMode) {
                              print(
                                  "Request Payload: ${json.encode(request.toJson())}");
                            }

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => buildCustomCircularProgressIndicator()
                            );
                            final paymentRequest = PaymentRequest(
                              paymentSuccess: PaymentSuccess(
                                paymentId: "WALLET_${DateTime.now().millisecondsSinceEpoch}",
                                entity: "wallet",
                                amount: cartTotal,
                                currency: "INR",
                                status: "captured",
                                method: "wallet",
                                signature: "",
                                invoiceId: "",
                                international: false,
                                amountRefunded: 0,
                                refundStatus: "",
                                captured: true,
                                description: "",
                                cardId: "",
                                bank: "",
                                wallet: "Paid via Wallet",
                                vpa: "",
                                email: "",
                                contact: "",
                                notes: "",
                                fee: 0,
                                tax: 0,
                                transactionId: '',
                              ),
                              isWalletPayment: true,
                              isGiftCardPayment:  _selectedGiftCard != null,
                              loyaltyPointApplied: _isLoyaltyPointApplied,
                              loyaltyPointDetails: _isLoyaltyPointApplied
                                  ? LoyaltyPointsModel(
                                customerId: _loyaltyPointsProvider.getloyaltypoints.first.customerId,
                                billAmount: loyaltyDiscount,
                              )
                                  : LoyaltyPointsModel(
                                customerId: 0,
                                billAmount: 0,
                              ),
                              giftCardDetails: GiftCardDetails(customerId:  _selectedGiftCard?.customerId ?? 0,
                                  giftCardId:  _selectedGiftCard?.giftCardId ?? 0),
                              cartRequest: CartRequest(
                                products: provider.getcartdetails[0].products
                                    .map((value) {
                                  return CartProduct(
                                    productId: value.productId,
                                    cartProductMapId: value.cartProductMapId,
                                    productPrice: value.productPrice,
                                    discountPrice: value.discount.isNotEmpty
                                        ? value.discount.first.discountPrice
                                        : null,
                                    toppingMapIds: value.toppingDetails
                                        .map((top) => top.toppingMapId)
                                        .toList(),
                                    sizeMappingIds: value.sizeDetails
                                        .map((top) => top.sizeMappingId)
                                        .toList(),
                                    quantity: value.quantity,
                                  );
                                }).toList(),
                                price: cartTotal,
                              ),
                              storeId: int.parse(storeid.toString()),
                              cartId: provider.getcartdetails[0].cartId,
                              customerId: int.parse(CustomerIDS.toString()),
                              orderType:
                              isDineInSelected ? "Dine-in" : "Takeaway",
                            );

                            final paymentProviders = Provider.of<PaymentProvider>(context, listen: false);
                            bool isSuccess = await paymentProviders.submitPaymentDetails(paymentRequest);
                            Navigator.pop(context);
                            if (isSuccess && (paymentProviders.orderId != null && paymentProviders.orderId! > 0)) {
                              Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(CustomerIDS!));

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrderSummaryPage(
                                    customerId: int.parse(CustomerIDS!),
                                    orderId: paymentProviders.orderId ?? 0,
                                  ),
                                ),
                              );
                              InitialLoad();
                            }else {
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              ToastService.showError(context,"${paymentProviders.responseMessage}");
                            }
                            setState(() {
                              _isPaymentProcessing = false;
                            });
                          }
                          else if (selectedPaymentMethod == 'giftcard') {
                            final provider = Provider.of<Getallmycartdetailsprovider>(context, listen: false);
                            await provider.FetchMyCartDetails(int.parse(CustomerIDS.toString()), storeid!);
                            bool hasOutOfStock = provider.getcartdetails.any(
                                  (cartDetail) => cartDetail.products.any(
                                    (product) =>
                                product.stockQuantity == 0 ||
                                    product.stockQuantity < product.quantity,
                              ),
                            );

                            if (hasOutOfStock) {
                              ToastService.showError(context,
                                  "Some items are out of stock!");
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              return;
                            }
                            double cartTotal = _isLoyaltyPointApplied ? totalAmount: provider.cartBillDetails!.total;
                            double giftCardBalance = _selectedGiftCard?.amount ?? 0;

                            // if (cartTotal > giftCardBalance) {
                            //   Commonmethod.failuretoaster("Insufficient gift card balance");
                            //   return;
                            // }

                            final request = ProceedToPayRequest(
                              storeId: storeid!,
                              products: provider.getcartdetails
                                  .map(
                                    (cartDetail) => cartDetail.products
                                    .map(
                                      (product) => ProductItem(
                                    productId: product.productId,
                                    cartProductMapId:
                                    product.cartProductMapId,
                                    quantity: product.quantity,
                                  ),
                                )
                                    .toList(),
                              )
                                  .expand((x) => x)
                                  .toList(),
                            );

                            final paymentProvider = Provider.of<ProceedToPayProvider>(context,listen: false);

                            await paymentProvider.proceedToPay(request);


                            if (!paymentProvider.isInStock) {
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              return;
                            }

                            if (kDebugMode) {
                              print(
                                  "Request Payload: ${json.encode(request.toJson())}");
                            }

                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => buildCustomCircularProgressIndicator()
                            );
                            final paymentRequest = PaymentRequest(
                              paymentSuccess: PaymentSuccess(
                                paymentId: "GIFT_${DateTime.now().millisecondsSinceEpoch}",
                                entity: "gift_card",
                                amount: cartTotal,
                                currency: "INR",
                                status: "captured",
                                method: "gift_card",
                                signature: "",
                                invoiceId: "",
                                international: false,
                                amountRefunded: 0,
                                refundStatus: "",
                                captured: true,
                                description: "",
                                cardId: "",
                                bank: "",
                                wallet: "",
                                vpa: "",
                                email: "",
                                contact: "",
                                notes: "",
                                fee: 0,
                                tax: 0,
                                transactionId: '',
                              ),
                              isWalletPayment: false,
                              isGiftCardPayment:  _selectedGiftCard != null,
                              loyaltyPointApplied: _isLoyaltyPointApplied,
                              loyaltyPointDetails: _isLoyaltyPointApplied
                                  ? LoyaltyPointsModel(
                                customerId: _loyaltyPointsProvider.getloyaltypoints.first.customerId,
                                billAmount: loyaltyDiscount,
                              )
                                  : LoyaltyPointsModel(
                                customerId: 0,
                                billAmount: 0,
                              ),
                              giftCardDetails: GiftCardDetails(customerId:  _selectedGiftCard?.customerId ?? 0,
                                  giftCardId:  _selectedGiftCard?.giftCardId ?? 0),
                              cartRequest: CartRequest(
                                products: provider.getcartdetails[0].products
                                    .map((value) {
                                  return CartProduct(
                                    productId: value.productId,
                                    cartProductMapId: value.cartProductMapId,
                                    productPrice: value.productPrice,
                                    discountPrice: value.discount.isNotEmpty
                                        ? value.discount.first.discountPrice
                                        : null,
                                    toppingMapIds: value.toppingDetails
                                        .map((top) => top.toppingMapId)
                                        .toList(),
                                    sizeMappingIds: value.sizeDetails
                                        .map((top) => top.sizeMappingId)
                                        .toList(),
                                    quantity: value.quantity,
                                  );
                                }).toList(),
                                price: cartTotal,
                              ),
                              storeId: int.parse(storeid.toString()),
                              cartId: provider.getcartdetails[0].cartId,
                              customerId: int.parse(CustomerIDS.toString()),
                              orderType:
                              isDineInSelected ? "Dine-in" : "Takeaway",
                            );

                            final paymentProviders = Provider.of<PaymentProvider>(context, listen: false);
                            bool isSuccess = await paymentProviders.submitPaymentDetails(paymentRequest);
                            Navigator.pop(context);
                            if (isSuccess && (paymentProviders.orderId != null && paymentProviders.orderId! > 0)) {
                              Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(CustomerIDS!));

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OrderSummaryPage(
                                    customerId: int.parse(CustomerIDS!),
                                    orderId: paymentProviders.orderId ?? 0,
                                  ),
                                ),
                              );
                              InitialLoad();
                            }else {
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              ToastService.showError(context,"${paymentProviders.responseMessage}");

                            }
                            setState(() {
                              _isPaymentProcessing = false;
                            });
                          }
                          else {
                            final paymentState = Provider.of<PaymentState>(context, listen: false);
                            final provider = Provider.of<Getallmycartdetailsprovider>(context, listen: false);

                            // Set payment in progress

                            await provider.FetchMyCartDetails(
                                int.parse(CustomerIDS.toString()), storeid!);
                            final razorpaykey = Provider.of<GetRazorpayKey>(
                                context,
                                listen: false);
                            await razorpaykey.fetchRazorpayKey(context);
                            // Check for out-of-stock items
                            bool hasOutOfStock = provider.getcartdetails.any(
                                  (cartDetail) => cartDetail.products.any(
                                    (product) =>
                                product.stockQuantity == 0 ||
                                    product.stockQuantity < product.quantity,
                              ),
                            );

                            if (hasOutOfStock) {
                              setState(() {});
                              ToastService.showError(context,
                                  "Some items are out of stock!");
                              setState(() {
                                _isPaymentProcessing = false;
                              });
                              paymentState.setPaymentInProgress(
                                  false);
                              return;
                            }

                            // Prepare the request body for the API call
                            final request = ProceedToPayRequest(
                              storeId: storeid!,
                              products: provider.getcartdetails
                                  .map(
                                    (cartDetail) => cartDetail.products
                                    .map(
                                      (product) => ProductItem(
                                    productId: product.productId,
                                    cartProductMapId:
                                    product.cartProductMapId,
                                    quantity: product.quantity,
                                  ),
                                )
                                    .toList(),
                              )
                                  .expand((x) => x)
                                  .toList(),
                            );

                            if (kDebugMode) {
                              print(
                                  "Request Payload: ${json.encode(request.toJson())}");
                            }
                            paymentState.setPaymentInProgress(true);
                            await savePaymentState(true, request.toJson());

                            // Call the proceedToPay API
                            final paymentProvider = Provider.of<ProceedToPayProvider>(context, listen: false);
                            await paymentProvider.proceedToPay(request);

                            if (kDebugMode) {
                              print(
                                  "API Response - isInStock: ${paymentProvider.isInStock}");
                            }

                            // Check the API response
                            if (paymentProvider.isInStock) {
                              if (razorpaykey.razorpayKey == null ||
                                  razorpaykey.razorpayKey!.trim().isEmpty) {
                                setState(() {
                                  _isPaymentProcessing = false;
                                });
                                ToastService.showError(context,"Payment Initiation failed. Please try again.");
                                return;
                              }

                              double storedAmount = double.tryParse(await _secureStorage.read(key: "stored_total") ?? "0") ?? 0;
                              int razorpayAmount = (cartBillDetails.total * 100).toInt();
                              int expectedAmount = (storedAmount * 100).toInt();

                              if (razorpayAmount != expectedAmount) {
                                setState(() {
                                  _isPaymentProcessing = false;
                                });
                                ToastService.showError(context,
                                    "Payment amount mismatch! Transaction blocked.");
                                return;
                              }

                              String? keyId = razorpaykey.razorpayKey;
                              String? keySecret = razorpaykey.razorpaykeysecret;

                              if (keyId == null || keySecret == null) {
                                setState(() {
                                  _isPaymentProcessing = false;
                                });
                                ToastService.showError(context,"Failed to get Razorpay keys.");
                                return;
                              }

                              final createOrderProvider =
                              Provider.of<CreateOrderidProvider>(context,
                                  listen: false);
                              final orderResponse =
                              await createOrderProvider.createOrderId(
                                  keyId, keySecret, cartBillDetails.total);

                              if (orderResponse == null) {
                                setState(() {
                                  _isPaymentProcessing = false;
                                });
                                ToastService.showError(context,
                                    "Failed to create order.");
                                return;
                              }

                              String orderId = orderResponse["id"];

                              // Proceed with Razorpay payment
                              Razorpay razorpay = Razorpay();
                              razorpay.clear();
                              setState(() {
                                _isRazorpayOpen = true;
                              });
                              var options = {
                                'key': keyId,
                                'amount': razorpayAmount,
                                'order_id': orderId,
                                'name': 'Le Atti Cafe',
                                'retry': {'enabled': true, 'max_count': 1},
                                'send_sms_hash': true,
                                'prefill': {
                                  'contact': phonenumber,
                                  'email': email
                                },
                                'external': {
                                  'wallets': ['gpay', 'phonepe', 'paytm']
                                }
                              };

                              razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (response) {
                                setState(() {
                                  _isRazorpayOpen = false;
                                });
                                handlePaymentErrorResponse(response,isWallet: false);
                                paymentState.setPaymentInProgress(false); // Reset payment state
                                savePaymentState(false, {}); // Clear payment state
                                checkAndRestoreStock(context); // Immediately attempt restoration
                              });
                              razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS,
                                      (response) async {
                                        setState(() {
                                          _isRazorpayOpen = false;
                                          _isPaymentProcessing = false;
                                        });

                                        try{
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (context) => buildCustomCircularProgressIndicator()
                                      );
                                      await handlePaymentSuccessResponse(response,isWallet: false);
                                      paymentState.setPaymentInProgress(false);
                                      savePaymentState(false, {});
                                    } catch (e, stackTrace) {
                                          setState(() {_isPaymentProcessing = false;});
                                      Navigator.pop(context);
                                      ToastService.showError(context,"Something went wrong after payment.");
                                    }
                                  });
                              razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET,
                                      (response) {
                                        setState(() {
                                          _isRazorpayOpen = false;
                                          _isPaymentProcessing = false;
                                        });
                                    handleExternalWalletSelected(response);
                                    paymentState.setPaymentInProgress(false); // Reset payment state
                                    savePaymentState(false, {}); // Clear payment state
                                    checkAndRestoreStock(context); // Immediately attempt restoration
                                  });

                              try {
                                razorpay.open(options);
                              } catch (e) {
                                setState(() {
                                  _isRazorpayOpen = false;
                                  _isPaymentProcessing = false;
                                });
                                ToastService.showError(context,"Razorpay Error: $e");
                                paymentState.setPaymentInProgress(false);
                                savePaymentState(false, {});
                              }
                            } else {
                                  setState(() {
                                    _isRazorpayOpen = false;
                                    _isPaymentProcessing = false;
                                  });
                                  ToastService.showError(context, paymentProvider.errorMessage.isNotEmpty
                                      ? paymentProvider.errorMessage
                                      : "Something went wrong!");

                              paymentState.setPaymentInProgress(false); // Reset payment state
                              savePaymentState(false, {}); // Clear payment state
                            }
                          }
                        },
                        child: Text(
                          'Proceed to Pay',
                          style: GoogleFonts.inter(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            fontSize: DeviceUtils.isTablet(context)
                                ? mediaquery.width * 0.025
                                : mediaquery.width * 0.035,                          ),
                        ),
                      ),
                    )
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> handlePaymentErrorResponse(
      PaymentFailureResponse response, {required bool isWallet}) async {

    setState(() {
      _isRazorpayOpen = false;
      _isPaymentProcessing = false;
    });

    final provider = Provider.of<Getallmycartdetailsprovider>(context, listen: false);
    final paymentState = Provider.of<PaymentState>(context, listen: false);

    String errorMessage = response.message ?? "Payment failed. Please try again.";
    if (!paymentState.isPaymentInProgress)
      paymentState.setPaymentInProgress(true);

    if (response.message == "undefined") {
      RestoreStockToCart restoreStockRequest = RestoreStockToCart(
        storeId: storeid!,
        products: provider.getcartdetails
            .map((cartDetail) => cartDetail.products
                .map((product) => RestoreStockItem(
                      productId: product.productId,
                      cartProductMapId: product.cartProductMapId,
                      quantity: product.quantity,
                    ))
                .toList())
            .expand((x) => x)
            .toList(),
      );

      // Call the RestoreStockProvider to restore stock
      final restoreStockProvider = Provider.of<RestoreStockProvider>(context, listen: false);
      await restoreStockProvider.restoreStock(restoreStockRequest);

      // Fetch updated cart details
      await provider.FetchMyCartDetails(
          int.parse(CustomerIDS.toString()), storeid!);
    }
    final paymentRequest = PaymentRequest(
      paymentSuccess: PaymentSuccess(
        paymentId: "",
        entity: "",
        amount: provider.cartBillDetails!.total,
        currency: "",
        status: "",
        invoiceId: "",
        international: false,
        method: "",
        amountRefunded: 0,
        refundStatus: "",
        captured: true,
        description: "",
        cardId: "",
        bank: "",
        wallet: "",
        vpa: "",
        email: "",
        contact: "",
        notes: "",
        fee: 0,
        tax: 0,
        signature: "",
        transactionId: "",
      ),
      isWalletPayment: isWallet,
      isGiftCardPayment:  _selectedGiftCard != null,
      loyaltyPointApplied: true,
      loyaltyPointDetails: LoyaltyPointsModel(customerId: 0, billAmount:0),
      giftCardDetails: GiftCardDetails(customerId:  _selectedGiftCard?.customerId ?? 0,
          giftCardId:  _selectedGiftCard?.giftCardId ?? 0),
      cartRequest: CartRequest(
        products: provider.getcartdetails[0].products.map((value) {
          return CartProduct(
            productId: value.productId,
            cartProductMapId: value.cartProductMapId,
            productPrice: value.productPrice,
            toppingMapIds: value.toppingDetails.map((top) {
              return top.toppingMapId;
            }).toList(),
            sizeMappingIds: value.sizeDetails.map((top) {
              return top.sizeMappingId;
            }).toList(),
            quantity: value.quantity,
            discountPrice: value.discount.isNotEmpty
                ? value.discount.first.discountPrice
                : 0.0,
          );
        }).toList(),
        price: provider.cartBillDetails!.total,
      ),
      storeId: int.parse(storeid.toString()),
      cartId: provider.getcartdetails[0].cartId,
      customerId: int.parse(CustomerIDS.toString()),
      orderType: isDineInSelected ? "Dine-in" : "Takeaway",
    );
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    await paymentProvider.submitPaymentDetails(paymentRequest);

    ToastService.showError(context,"Payment Cancelled");
  }

  Future<void> handlePaymentSuccessResponse(
      PaymentSuccessResponse response, {required bool isWallet}) async {
    final provider = Provider.of<Getallmycartdetailsprovider>(context, listen: false);
    final loyaltyPointsProvider = Provider.of<GetLoyaltypointsProvider>(context, listen: false);
    double loyaltyDiscount = 0.0;
    int customerId = 0;
    if (_isLoyaltyPointApplied && loyaltyPointsProvider.getloyaltypoints.isNotEmpty) {
      final loyalty = loyaltyPointsProvider.getloyaltypoints.first;
      customerId = loyalty.customerId;
      loyaltyDiscount = loyalty.points * loyalty.amountPerPoints;
      if (loyaltyDiscount > provider.cartBillDetails!.total) {
        loyaltyDiscount = provider.cartBillDetails!.total;
      }
    }
    final paymentRequest = PaymentRequest(
        paymentSuccess: PaymentSuccess(
          paymentId: response.paymentId!,
          entity: "",
          amount: provider.cartBillDetails!.total,
          currency: "",
          status: "captured",
          invoiceId: "",
          international: false,
          method: "",
          amountRefunded: 0,
          refundStatus: "",
          captured: true,
          description: "",
          cardId: "",
          bank: "",
          wallet: "",
          vpa: "",
          email: "",
          contact: "",
          notes: "",
          fee: 0,
          tax: 0,
          signature: response.signature == null ? "" : response.signature!,
          transactionId: "",
        ),
        isWalletPayment: isWallet,
        isGiftCardPayment:  _selectedGiftCard != null,
        loyaltyPointApplied: _isLoyaltyPointApplied,
        loyaltyPointDetails: LoyaltyPointsModel(
          customerId: customerId,
          billAmount: loyaltyDiscount,
        ),
        giftCardDetails: GiftCardDetails(customerId:  _selectedGiftCard?.customerId ?? 0,
            giftCardId:  _selectedGiftCard?.giftCardId ?? 0),
        cartRequest: CartRequest(
          products: provider.getcartdetails[0].products.map((value) {
            return CartProduct(
                productId: value.productId,
                cartProductMapId: value.cartProductMapId,
                productPrice: value.productPrice,
                discountPrice: value.discount.isNotEmpty
                    ? value.discount.first.discountPrice
                    : null,
                toppingMapIds: value.toppingDetails.map((top) {
                  return top.toppingMapId;
                }).toList(),
                sizeMappingIds: value.sizeDetails.map((top) {
                  return top.sizeMappingId;
                }).toList(),
                quantity: value.quantity);
          }).toList(),
          price: provider.cartBillDetails!.total,
        ),
        storeId: int.parse(storeid.toString()),
        cartId: provider.getcartdetails[0].cartId,
        customerId: int.parse(CustomerIDS.toString()),
        orderType: isDineInSelected ? "Dine-in" : "Takeaway");

    final paymentProviders = Provider.of<PaymentProvider>(context, listen: false);
    bool isSuccess = await paymentProviders.submitPaymentDetails(paymentRequest);
    Navigator.pop(context);
    if (isSuccess && (paymentProviders.orderId != null && paymentProviders.orderId! > 0)) {
      Provider.of<ProductCountProvider>(context, listen: false).fetchProductCount(int.parse(CustomerIDS!));

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderSummaryPage(
            customerId: int.parse(CustomerIDS!),
            orderId: paymentProviders.orderId ?? 0,
          ),
        ),
      );
      InitialLoad();
    }else {
      setState(() {
        _isRazorpayOpen = false;
        _isPaymentProcessing = false;
      });
      ToastService.showError(context,"${paymentProviders.responseMessage}");
    }
  }

  void handleExternalWalletSelected(ExternalWalletResponse response) {
    print(response.toString());
    ToastService.showError(context,response.walletName.toString());
  }
}

void showPaymentBottomSheet(BuildContext context, String name, String amount) {
  final mediaquery = MediaQuery.of(context).size;
  String _capitalize(String? text) {
    if (text == null || text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1);
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      return GestureDetector(
        onTap: () {
          Navigator.of(context).pop();
        },
        behavior: HitTestBehavior.opaque,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Bottom Sheet
            Positioned(
              bottom: 0,
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: mediaquery.width,
                  padding: EdgeInsets.symmetric(
                    horizontal: mediaquery.width * 0.04,
                    vertical: mediaquery.height * 0.02,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(25.0)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Make Payment",
                        style: TextStyle(
                          fontSize: mediaquery.width * 0.045,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.012),
                      Container(
                        padding: EdgeInsets.all(mediaquery.width * 0.025),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(mediaquery.width * 0.025),
                          color: Colors.green,
                        ),
                        child: Text(
                          "Your wallet doesn’t have enough funds to complete this payment. Please recharge to proceed.",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontSize: mediaquery.width * 0.03,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.018),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "My Cards",
                          style: TextStyle(
                            fontSize: mediaquery.width * 0.031,
                            fontWeight: FontWeight.w900,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                      SizedBox(height: mediaquery.height * 0.015),
                      Container(
                        padding: EdgeInsets.all(mediaquery.width * 0.03),
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(mediaquery.width * 0.03),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                  mediaquery.width * 0.02),
                              child: Image.asset(
                                'Assets/card.png',
                                width: mediaquery.width * 0.15,
                                height: mediaquery.height * 0.05,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(width: mediaquery.width * 0.03),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _capitalize(name),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: mediaquery.width * 0.036,
                                    ),
                                  ),
                                  SizedBox(height: mediaquery.height * 0.005),
                                  Text(
                                    "Current Balance ₹$amount",
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontSize: mediaquery.width * 0.033,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF2CE19),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                            mediaquery.width * 0.025),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: mediaquery.width * 0.03,
                                          vertical: mediaquery.height * 0.0001),
                                      minimumSize: Size(mediaquery.width * 0.15, mediaquery.height * 0.04  ),
                                    ),

                                    onPressed: () {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) => AddMoneyPage(
                                            customerName: name,
                                            currentBalance: amount,
                                            onSuccessNavigate: () {
                                              Navigator.pushAndRemoveUntil(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        const MyCartScreen()),
                                                (route) => false,
                                              );
                                              QuickAlert.show(
                                                context: context,
                                                type: QuickAlertType.success,
                                                text: 'Wallet Added  Successfully!',
                                                autoCloseDuration:
                                                    const Duration(seconds: 3),
                                              );
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      "Add Cash",
                                      style: TextStyle(
                                        fontSize: mediaquery.width * 0.031,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // SizedBox(height: mediaquery.height * 0.03),
                      // Align(
                      //   alignment: Alignment.centerLeft,
                      //   child: Text(
                      //     "Other Payment Methods",
                      //     style: TextStyle(
                      //       fontSize: mediaquery.width * 0.031,
                      //       fontWeight: FontWeight.w900,
                      //       color: Colors.grey[800],
                      //     ),
                      //   ),
                      // ),
                      // SizedBox(height: mediaquery.height * 0.015),
                      // Container(
                      //   padding: EdgeInsets.all(mediaquery.width * 0.03),
                      //   decoration: BoxDecoration(
                      //     borderRadius:
                      //         BorderRadius.circular(mediaquery.width * 0.03),
                      //     color: Colors.grey[100],
                      //   ),
                      //   child: Row(
                      //     children: [
                      //       Icon(
                      //         Icons.account_balance_wallet_rounded,
                      //         color: Colors.blue,
                      //         size: mediaquery.width * 0.06,
                      //       ),
                      //       SizedBox(width: mediaquery.width * 0.03),
                      //       Expanded(
                      //         child: Text(
                      //           "Pay using Other debit/Credit cards, UPI, Paytm, Amazon Pay or other payment methods",
                      //           style: TextStyle(
                      //             fontSize: mediaquery.width * 0.031,
                      //             color: Colors.grey[800],
                      //             fontWeight: FontWeight.w500,
                      //           ),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      // SizedBox(height: mediaquery.height * 0.01),
                    ],
                  ),
                ),
              ),
            ),

            // Floating Close Button
            Positioned(
              top: mediaquery.height * 0.58,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: mediaquery.width * 0.12,
                  height: mediaquery.height * 0.07,
                  decoration: const BoxDecoration(
                    color: Color(0xFF484640),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: mediaquery.width * 0.06,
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
