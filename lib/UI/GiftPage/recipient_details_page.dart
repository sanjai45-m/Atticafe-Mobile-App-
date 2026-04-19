import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../Model/GiftcardModel/GiftCardModel.dart';
import '../../Model/PaymentModel/payment_success_model.dart';
import '../../Provider/CartProvider/get_razorpay_key.dart';
import '../../Reuse/app_textstyle.dart';
import '../../Reuse/reuse_indicator.dart';
import '../../app_imports.dart';
import '../../toasterr/toasterr/toast_service.dart';
import '../WalletPage/wallet_details_page.dart';

class RecipientDetailsScreen extends StatefulWidget {
  final String title;
  final String imageName;
  final double amount;

  const RecipientDetailsScreen({
    required this.title,
    required this.imageName,
    required this.amount,
    super.key,
  });

  @override
  State<RecipientDetailsScreen> createState() => _RecipientDetailsScreenState();
}

class _RecipientDetailsScreenState extends State<RecipientDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController recipientNameController = TextEditingController();
  final TextEditingController recipientEmailController = TextEditingController();
  final TextEditingController recipientMobileController = TextEditingController();
  final TextEditingController senderNameController = TextEditingController();
  final TextEditingController senderMobileController = TextEditingController();
  final TextEditingController messageController = TextEditingController();


  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Recipient Details',
          style: AppTextStyles.title(
            fontSize: mediaQuery.width * 0.05,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            child:  SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: mediaQuery.height * 0.09,
              ),
              child: Padding(
                  padding: EdgeInsets.all(mediaQuery.width * 0.05),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(mediaQuery.width * 0.03),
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
                          child: Row(
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    child: CircleAvatar(
                                      radius: mediaQuery.width * 0.055,
                                      backgroundImage: const AssetImage('Assets/GiftPage/giftpay.png'),
                                    ),
                                  ),
                                  SizedBox(width: mediaQuery.width * 0.03),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Added Amount',
                                        style: TextStyle(fontSize: mediaQuery.width * 0.034, color: Colors.black),
                                      ),
                                      Text(
                                        '5000',
                                        style: TextStyle(
                                          fontSize: mediaQuery.width * 0.042,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Padding(
                                padding: EdgeInsets.only(bottom: mediaQuery.height * 0.028),
                                child: Text(
                                  'Change',
                                  style: TextStyle(color: const Color(0xFF25522C), fontSize: mediaQuery.width * 0.036,fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: mediaQuery.height * 0.02),
                        Text('Recipient Details', style: TextStyle(fontSize: mediaQuery.width * 0.044, fontWeight: FontWeight.bold),),
                        SizedBox(height: mediaQuery.height * 0.01),
                        _buildTextField('Name', 'Enter Name', mediaQuery,controller: recipientNameController),
                        SizedBox(height: mediaQuery.height * 0.02),
                        _buildTextField('Email ID', 'Enter Email ID', mediaQuery,controller: recipientEmailController,isEmail: true),
                        SizedBox(height: mediaQuery.height * 0.02),
                        _buildTextField('Mobile Number', '00000-00000', mediaQuery,controller: recipientMobileController,isNumber: true, maxLength: 10),
                        SizedBox(height: mediaQuery.height * 0.015),
                        Text('Sender Details',
                          style: TextStyle(fontSize: mediaQuery.width * 0.044, fontWeight: FontWeight.bold),),
                        SizedBox(height: mediaQuery.height * 0.015),
                        _buildTextField('Name', 'Enter name', mediaQuery,controller: senderNameController,),
                        SizedBox(height: mediaQuery.height * 0.02),
                        _buildTextField('Mobile Number', '00000-00000', mediaQuery,controller: senderMobileController,isNumber: true, maxLength: 10),
                        SizedBox(height: mediaQuery.height * 0.02),
                        _buildTextField('Message (Optional)', 'Add Message', mediaQuery,controller: messageController,isRequired: false, isMultiline: true, maxLength: 250),
                        SizedBox(height: mediaQuery.height * 0.02),
                      ],
                    ),)
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildStaticBottomRow(context,mediaQuery),
          ),
        ],
      ),
    );
  }


  Widget _buildStaticBottomRow(BuildContext context,Size mediaQuery) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical:mediaQuery.height * 0.018, horizontal: mediaQuery.height * 0.028),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: mediaQuery.width * 0.034,
                  color: Colors.black54,
                  fontWeight: FontWeight.normal,
                ),
              ),
              SizedBox(height:  mediaQuery.height * 0.003),
              Text(
                '₹5000.00',
                style: TextStyle(
                  fontSize: mediaQuery.width * 0.044,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () async   {
              if (!_formKey.currentState!.validate()) {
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
              final orderResponse = await createOrderProvider.createOrderId(keyId, keySecret, 1);

              if (orderResponse == null) {
                ToastService.showError(context,"Failed to create order.");
                return;
              }

              String orderId = orderResponse["id"];

              Razorpay razorpay = Razorpay();
              var options = {
                'key': keyId,
                'amount': 100,
                'order_id': orderId,
                'name': 'Le Atti Cafe',
                'retry': {'enabled': true, 'max_count': 1},
                'send_sms_hash': true,
                'prefill': {
                  'contact': 6385540443,
                  'email': ''
                },
                'external': {
                  'wallets': ['gpay', 'phonepe', 'paytm']
                }
              };

              razorpay.on(Razorpay.EVENT_PAYMENT_ERROR,
                  handlePaymentErrorResponse);
              razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (response) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => buildCustomCircularProgressIndicator(),
                );
                handlePaymentSuccessResponse();
              });
              razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET,
                  handleExternalWalletSelected);
              try {
                razorpay.open(options);
              } catch (e) {
                throw Exception('Razorpay Error: $e');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF2CE19),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric( horizontal: 24),
              elevation: 0,
            ),
            child: Text(
              'Make Payment',
              style: TextStyle(
                fontSize:mediaQuery.width * 0.039,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> handlePaymentErrorResponse(
      PaymentFailureResponse response) async {}

  Future<void> handlePaymentSuccessResponse() async {
    Navigator.pop(context); // Remove loading dialog

    // Simulate adding to wallet
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(
    //     builder: (_) => Walletdetailspage(
    //       giftCardData: GiftCardModel(
    //         title: widget.title,
    //         imageName: widget.imageName,
    //         amount: widget.amount,
    //       ),
    //     ),
    //   ),
    // );
  }


  void handleExternalWalletSelected(ExternalWalletResponse response) {
    ToastService.showError(context,response.walletName.toString());
  }

  Widget _buildTextField(
      String label,
      String placeholder,
      Size mediaQuery, {
        bool readOnly = false,
        bool isNumber = false,
        bool isMultiline = false,
        bool isEmail = false,
        bool isRequired = true,
        int maxLength = 50,
        TextEditingController? controller,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.body(
            fontSize: mediaQuery.width * 0.036,
            color: const Color(0xFF4A505B),
          ),
        ),
        SizedBox(height: mediaQuery.height * 0.005),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: isNumber
              ? TextInputType.number
              : (isEmail ? TextInputType.emailAddress : TextInputType.text),
          maxLines: isMultiline ? null : 1,
          maxLength: maxLength,
          inputFormatters: isNumber
              ? [FilteringTextInputFormatter.digitsOnly]
              : isEmail
              ? [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9@._%+-]'))]
              : [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]'))],

          validator: (value) {
            if (isRequired && (value == null || value.isEmpty)) {
              return 'Please enter the $label';
            }
            if (isEmail) {
              if (value!.contains('..')) return 'Email cannot contain consecutive dots';
              if ('@'.allMatches(value).length != 1) return 'Email must contain exactly one "@"';
              if (value.startsWith('@') || value.endsWith('@')) return 'Email cannot start or end with "@"';
              if (value.contains('.@')) return 'Dot cannot be right before "@"';
              final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+[a-zA-Z0-9]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
              if (!emailRegex.hasMatch(value)) return 'Enter a valid email (e.g., example@domain.com)';
            }
            if (isNumber && value!.length != 10) {
              return 'Phone number must be exactly 10 digits';
            }
            return null;
          },
          decoration: InputDecoration(
            counterText: '', // hides the character count
            hintText: placeholder,
            hintStyle: TextStyle(
                color: const Color(0xFF999999),
                fontSize: mediaQuery.width * 0.036,
                fontWeight: FontWeight.w400
            ),
            filled: true,
            fillColor: const Color(0xFFF6F6F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: mediaQuery.height * 0.01,
              horizontal: mediaQuery.width * 0.035,
            ),
          ),
          style: const TextStyle(color: Color(0xFF000000)),
        ),
      ],
    );
  }



}