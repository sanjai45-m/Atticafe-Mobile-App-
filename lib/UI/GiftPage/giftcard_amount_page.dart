import 'package:atticafe/UI/GiftPage/recipient_details_page.dart';
import 'package:atticafe/app_imports.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../Model/GiftcardModel/giftCard_payment_model.dart';
import '../../Provider/GiftCardProvider/giftcard_payment_provider.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../WalletPage/wallet_details_page.dart';

class GiftCardAmountPage extends StatefulWidget {
  final int giftCardId;
  final String title;
  final String imageName;
  final int minAmount;
  final int maxAmount;

  

  const GiftCardAmountPage({super.key,required this.giftCardId, required this.title, required this.imageName,required this.minAmount,required this.maxAmount});

  @override
  State<GiftCardAmountPage> createState() => _GiftCardAmountPageState();
}

class _GiftCardAmountPageState extends State<GiftCardAmountPage> {
  String? Customerid;
  String? email;
  String? phonenumber;
  bool _isPaymentProcessing = false;
  bool _isRazorpayOpen = false;
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCustomerId();
    _amountController.text = "₹${widget.minAmount}";
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _amountController.addListener(() {
        if (!_amountController.text.startsWith("₹")) {
          String text = _amountController.text.replaceAll("₹", "");
          _amountController.value = _amountController.value.copyWith(
            text: "₹$text",
            selection: TextSelection.collapsed(offset: ("₹$text").length),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void>  _loadCustomerId() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    String? storedCustomerID = await _secureStorage.read(key: "customerID");
    email = await _secureStorage.read(key: "email");
    phonenumber = await _secureStorage.read(key: "mobileNumber");
    setState(() {
      Customerid = storedCustomerID ?? '';
    });
  }


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Transform.translate(
            offset: const Offset(-12, 0),
            child: Text(
              'Gift card Amount',
              style: AppTextStyles.title(
                fontSize:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.035: MediaQuery.of(context).size.width * 0.048,
              ),
            ),
          ),
          leading: Padding(
            padding: EdgeInsets.symmetric(horizontal:MediaQuery.of(context).size.width * 0.03),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              iconSize:MediaQuery.of(context).size.width * 0.063,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        body: Container(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.only(
                top: size.height * 0.012,
                left: size.width * 0.04,
                right: size.width * 0.04),
            child: Column(
              children: [
                Card(
                  color: const Color(0xFFF6F6F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26.0),
                  ),
                  shadowColor: Colors.white.withOpacity(0.3),
                  child: Padding(
                    padding: EdgeInsets.only(
                        top: size.height * 0.02, bottom: size.height * 0.02),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: size.height * 0.17,
                            width: size.width * 0.62,
                            child: Image.network(
                              Baseurl.imageurl + widget.imageName,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                        SizedBox(height: size.height * 0.02),
                        Text(
                          'Enter Gift Card Amount',
                          style: TextStyle(
                            fontSize: size.width * 0.039,
                            fontWeight: FontWeight.normal,
                            color: Color(0xff212529),
                          ),
                        ),
                        SizedBox(height: size.height * 0.0001),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: size.width * 0.2),
                          child: TextField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            textAlign: TextAlign.center,
                            onChanged: (value) {
                              if (!value.startsWith("₹")) {
                                _amountController.value = TextEditingValue(
                                  text: "₹ $value",
                                  selection: TextSelection.collapsed(offset: value.length + 1),
                                );
                              }
                            },
                            style: TextStyle(
                              fontSize: size.width * 0.073,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            decoration: InputDecoration(
                              hintText: '₹ ${widget.minAmount}',
                              border: InputBorder.none,
                              hintStyle: TextStyle(
                                fontSize: size.width * 0.082,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: size.height * 0.01),
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildAmountChip('200', size),
                              _buildAmountChip('500', size),
                              _buildAmountChip('1000', size),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: EdgeInsets.only(bottom: size.height * 0.02),
                  child: Container(
                    padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:10,right: DeviceUtils.isTablet(context) ?  180:10),
                    width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
                    height: size.height * 0.0474,
                    child: ElevatedButton(
                      onPressed:  (_isPaymentProcessing || _isRazorpayOpen) ? null : ()async {
                        FocusScope.of(context).unfocus();
                        if (_isPaymentProcessing || _isRazorpayOpen) return;
                      setState(() {
                        _isPaymentProcessing = true;
                      });

                      try{
                        final rawAmount = _amountController.text.replaceAll("₹", "").trim();
                        final amount = double.tryParse(rawAmount) ?? 0.0;

                        if (amount < widget.minAmount || amount > widget.maxAmount) {
                          ToastService.showError(context,'Please enter an amount between ₹${widget.minAmount} and ₹${widget.maxAmount}');
                          return;
                        }

                        final razorpaykey = Provider.of<GetRazorpayKey>(context,listen: false);
                        await razorpaykey.fetchRazorpayKey(context);

                        if (razorpaykey.razorpayKey == null || razorpaykey.razorpayKey!.trim().isEmpty) {
                          ToastService.showError(context,"Payment Initiation failed. Please try again.");
                          return;
                        }

                        String? keyId = razorpaykey.razorpayKey;
                        String? keySecret = razorpaykey.razorpaykeysecret;

                        if (keyId == null || keySecret == null) {
                          ToastService.showError(context,"Failed to get Razorpay keys.");
                          return;
                        }

                        final createOrderProvider = Provider.of<CreateOrderidProvider>(context, listen: false);
                        final orderResponse = await createOrderProvider.createOrderId(keyId, keySecret, amount.toDouble());

                        if (orderResponse == null) {
                          ToastService.showError(context,"Failed to create order.");
                          return;
                        }

                        String orderId = orderResponse["id"];

                        Razorpay razorpay = Razorpay();
                        razorpay.clear();
                        setState(() {
                          _isRazorpayOpen = true;
                        });
                        var options = {
                          'key': keyId,
                          'amount': amount,
                          'order_id': orderId,
                          'name': 'Le Atti Cafe',
                          'retry': {'enabled': true, 'max_count': 1},
                          'send_sms_hash': true,
                          'prefill': {
                            'contact': phonenumber,
                            'email':email
                          },
                          'external': {
                            'wallets': ['gpay', 'phonepe', 'paytm']
                          }
                        };

                        razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentErrorResponse);
                        razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (response) async {
                          setState(() {
                            _isRazorpayOpen = false;
                          });

                          try {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => buildCustomCircularProgressIndicator(),
                            );
                            await handlePaymentSuccessResponse(response);
                          } catch (e, stackTrace) {
                            debugPrint("Error in onPaymentSuccess: $e\n$stackTrace");
                            Navigator.pop(context);
                            ToastService.showError(context,"Something went wrong after payment.");
                          }
                        });
                        razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWalletSelected);
                        try {
                          razorpay.open(options);
                        } catch (e) {
                          setState(() {
                            _isRazorpayOpen = false;
                          });

                          throw Exception('Razorpay Error: $e');
                        }
                      } catch (e) {
                        ToastService.showError(context,"An error occurred: $e");
                      } finally {
                        setState(() {
                          _isPaymentProcessing = false;
                        });
                      }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFCE30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                        padding: EdgeInsets.symmetric(vertical: size.height * 0.0098,),
                        elevation: 0,
                      ),
                      child: Text(
                        'Continue',
                        style: AppTextStyles.body(
                          fontSize: DeviceUtils.isTablet(context)
                              ? size.width * 0.03
                              : size.width * 0.038,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF000000),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Future<void> handlePaymentErrorResponse(PaymentFailureResponse response) async {
    setState(() {
      _isRazorpayOpen = false;
    });
    ToastService.showError(context,"Payment Cancelled");
  }


  Future<void> handlePaymentSuccessResponse( PaymentSuccessResponse response) async {
    final GiftCardPaymentRequest = GiftCardPaymentRequestModel(
        CustomerId: int.parse(Customerid!), GiftCardID: widget.giftCardId,
      Amount: double.parse(_amountController.text.replaceAll("₹", "").trim()), ReferenceNumber:response.paymentId!,
    );
    final paymentProvider = Provider.of<GiftcardPaymentProvider>(context, listen: false);
    final giftCardProvider = Provider.of<GetGiftcardbyCustomerid>(context, listen: false);
    bool success = await paymentProvider.giftcardPayment(GiftCardPaymentRequest);

    if (success) {
      await Future.delayed(const Duration(seconds: 1));
      await giftCardProvider.getGiftcardbyCustomerid(int.parse(Customerid!));

      final latestCard = giftCardProvider.getgiftcardbycustid.reduce((a, b) {
        final format = DateFormat("M/d/yyyy h:mm:ss a");
        final aDate = format.parse(a.createdDate);
        final bDate = format.parse(b.createdDate);
        return aDate.isAfter(bDate) ? a : b;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WalletDetailsPage(initialGiftCardId: latestCard.giftCardId),
        ),
      );

      ToastService.showSuccess(context,"Gift Card Purchased Successfully");
    } else {
      ToastService.showError(context,"Gift Card Payment failed!");
    }

  }


  void handleExternalWalletSelected(ExternalWalletResponse response) {

    ToastService.showError(context,response.walletName.toString());
  }

  Widget _buildAmountChip(String amount, Size size) {
    return GestureDetector(
      onTap: () {
        setState(() {
          int amt = int.parse(amount);
          if (amt < widget.minAmount) amt = widget.minAmount;
          if (amt > widget.maxAmount) amt = widget.maxAmount;
          _amountController.text = "₹$amt";
        });

      },
      child: Container(
        margin: EdgeInsets.only(left: size.width * 0.025),
        padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.05, vertical: size.height * 0.01),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0).withOpacity(1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '₹ $amount',
          style: TextStyle(
            color: const Color(0xFF3B3C47),
            fontWeight: FontWeight.w600,
            fontSize: size.width * 0.036,
          ),
        ),
      ),
    );
  }
}
