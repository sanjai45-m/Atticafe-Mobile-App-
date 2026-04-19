import 'package:atticafe/UI/WalletPage/wallet_details_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../Provider/wallet/wallet_service_transaction.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/consts.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../app_imports.dart';
import '../../service/wallet_transaction_service.dart';
import '../../toasterr/toasterr/toast_service.dart';

class AddMoneyPage extends StatefulWidget {
  final String customerName;
  final String currentBalance;
  final VoidCallback? onSuccessNavigate;


  const AddMoneyPage({
    super.key,
    required this.customerName,
    required this.currentBalance,
    this.onSuccessNavigate,
  });
  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isPaymentProcessing = false;
  bool _isRazorpayOpen = false;
  String? email;
  String? phonenumber;

  double _textWidth = 50.0;
  // final FocusNode _focusNode = FocusNode();
  // bool _isFocused = false;
  void addQuickAmount(int amount) {
    _controller.text = amount.toString();
    setState(() {});
  }

  String _capitalize(String? text) {
    if (text == null || text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  void initState() {
    super.initState();
    _loadCustomerId();
    _controller.addListener(_updateTextWidth);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.addListener(() {
        if (!_controller.text.startsWith("₹")) {
          String text = _controller.text.replaceAll("₹", "");
          _controller.value = _controller.value.copyWith(
            text: "₹$text",
            selection: TextSelection.collapsed(offset: ("₹$text").length),
          );
        }
      });
    });
  }

  Future<void>  _loadCustomerId() async {
    final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
    email = await _secureStorage.read(key: "email");
    phonenumber = await _secureStorage.read(key: "mobileNumber");
  }

  void _updateTextWidth() {
    final text = _controller.text.isEmpty ? "0" : _controller.text;

    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    setState(() {
      _textWidth = textPainter.width + 20;
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_updateTextWidth);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Transform.translate(
          offset: const Offset(-12, 0),
          child: Text(
            "Add Money",
            style: AppTextStyles.title(
              fontSize:DeviceUtils.isTablet(context) ?size.width * 0.035: size.width * 0.048,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.03),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            iconSize: size.width * 0.063,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: Column(
        children: [
          // Card Box
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'Assets/card.png',
                        width: size.width * 0.17,
                        height: size.height * 0.055,
                        fit: BoxFit.fill,
                      ),
                    ),
                    SizedBox(width: size.width * 0.04),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_capitalize(widget.customerName), style:  TextStyle(fontWeight: FontWeight.bold, fontSize: size.width * 0.038)),
                        SizedBox(height: size.height * 0.004,),
                        RichText(
                          text: TextSpan(
                            children: [
                               TextSpan(
                                text: 'Current Balance ',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: size.width * 0.036,
                                  fontWeight: FontWeight.w400
                                ),
                              ),
                              TextSpan(
                                text: '${widget.currentBalance}',
                                style:  TextStyle(
                                  color: const Color(0xff00AA5B),
                                  fontSize: size.width * 0.036,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        )

                      ],
                    )
                  ],
                ),
                 SizedBox(height: size.width * 0.05), Text("Enter Wallet Amount",
                    style: TextStyle(fontSize: size.width * 0.04,color: Color(0xff212529,),fontWeight: FontWeight.w400)),
                SizedBox(height: size.width * 0.01),
                TextField(
                  controller: _controller,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: TextStyle(
                    fontSize: size.width * 0.082,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  decoration:  InputDecoration(
                    hintText: '₹ 0',
                    hintStyle: TextStyle(
                      fontSize: size.width * 0.082,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    border: InputBorder.none,
                  ),
                ),
                SizedBox(height: size.width * 0.03),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildAmountChip('200', size),
                    SizedBox(width: size.width * 0.03),
                    _buildAmountChip('500', size),
                    SizedBox(width: size.width * 0.03),
                    _buildAmountChip('1000', size),
                  ],
                ),

              ],
            ),
          ),

          const Spacer(),

          Container(
            padding: EdgeInsets.only(left:DeviceUtils.isTablet(context) ?  180:20,right: DeviceUtils.isTablet(context) ?  180:20),
            width:DeviceUtils.isTablet(context) ?MediaQuery.of(context).size.width * 0.9: double.infinity,
            height: size.height * 0.0474,
            child: ElevatedButton(
              onPressed:  (_isPaymentProcessing || _isRazorpayOpen) ? null : () async {
                FocusScope.of(context).unfocus();
                if (_isPaymentProcessing || _isRazorpayOpen) return;
                setState(() {
                  _isPaymentProcessing = true;
                });

                try{
                  String amountText = _controller.text.replaceAll('₹', '').trim();
                  double? amount = double.tryParse(amountText);

                  if (amount == null || amount <= 0 || amount < 1 || amount > 20000) {
                    ToastService.showError(context, "Enter an amount between ₹1 and ₹20,000");
                    return;
                  }

                  final razorpaykey = Provider.of<GetRazorpayKey>(context, listen: false);
                  await razorpaykey.fetchRazorpayKey(context);

                  String? keyId = razorpaykey.razorpayKey;
                  String? keySecret = razorpaykey.razorpaykeysecret;

                  final createOrderProvider = Provider.of<CreateOrderidProvider>(context, listen: false);
                  final orderResponse = await createOrderProvider.createOrderId(keyId!, keySecret!, amount);

                  if (orderResponse == null) {
                    ToastService.showError(context,"Failed to create order.");
                    return;
                  }

                  int amountInPaise = (amount * 100).toInt();
                  String orderId = orderResponse["id"];


                  Razorpay razorpay = Razorpay();
                  razorpay.clear();
                  setState(() {
                    _isRazorpayOpen = true;
                  });

                  var options = {
                    'key': keyId,
                    'order_id': orderId,
                    'amount': amountInPaise,
                    'name': 'Le Atti Cafe',
                    'description': 'Add to Wallet',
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

                  razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS,
                          (PaymentSuccessResponse response) async {
                        setState(() {
                          _isRazorpayOpen = false;
                        });

                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => buildCustomCircularProgressIndicator(),
                        );

                        final walletTransactionService = WalletTransactionService();
                        final transactionApiService = TransactionApiService();

                        try {
                          final success = await walletTransactionService.processWalletTransaction(
                            amount: amount.toStringAsFixed(2),
                            transactionType: "CREDIT",
                            transactionReference: response.paymentId!,
                            performedBy: widget.customerName,
                          );

                          Navigator.pop(context); // Close loader

                          if (success) {
                            final newTransactions = await transactionApiService.fetchTransactions();

                            QuickAlert.show(
                              context: context,
                              type: QuickAlertType.success,
                              text: 'Transaction Completed Successfully!',
                              autoCloseDuration: const Duration(seconds: 3),
                            );

                            if (widget.onSuccessNavigate != null) {
                              widget.onSuccessNavigate!();
                            } else {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const WalletDetailsPage()),
                                    (route) => false,
                              );
                            }
                          }
                        } catch (e) {
                          Navigator.pop(context); // Close loader
                          ToastService.showError(context,"Transaction Failed: ${e.toString()}");
                        }
                        razorpay.clear(); // Clean up listeners
                      });

                  razorpay.on(Razorpay.EVENT_PAYMENT_ERROR,
                          (PaymentFailureResponse response) {
                        setState(() {
                          _isRazorpayOpen = false;
                        });

                        debugPrint("❌ Payment Failed: ${response.message}");
                        ToastService.showError(context,"Payment Cancelled");
                        razorpay.clear();
                      });

                  razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET,
                          (ExternalWalletResponse response) {
                        setState(() {
                          _isRazorpayOpen = false;
                        });

                        debugPrint("👜 External Wallet selected: ${response.walletName}");
                      });

                  try {
                    razorpay.open(options);
                  } catch (e) {
                    setState(() {
                      _isRazorpayOpen = false;
                    });

                    debugPrint(" Razorpay Error: $e");
                  }
                }catch (e) {

                  ToastService.showError(context,"An error occurred: $e");
                } finally {
                  setState(() {
                    _isPaymentProcessing = false;
                  });
                }
              },

              style: ElevatedButton.styleFrom(
                backgroundColor:  Color(0xFFFFCE30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(35),
                ),
                padding: EdgeInsets.symmetric(
                    vertical: DeviceUtils.isTablet(context)
                        ? size.height * 0.01
                        : size.height * 0.001),
                elevation: 0,
              ),
              child:  Text("Continue",
                style: AppTextStyles.body(
                  fontSize: DeviceUtils.isTablet(context)
                      ? size.width * 0.03
                      : size.width * 0.038,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF000000),
                ),),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAmountChip(String amount, Size size) {
    return SizedBox(
      height: size.height * 0.043,
      child: ActionChip(
        label: Text(
          '₹ $amount',
          style: TextStyle(
            color: Colors.black,
            fontSize: size.width * 0.04,
          ),
        ),
        backgroundColor: Color(0xffF0F0F0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
        onPressed: () {
          addQuickAmount(int.parse(amount));
        },
      ),
    );
  }
}