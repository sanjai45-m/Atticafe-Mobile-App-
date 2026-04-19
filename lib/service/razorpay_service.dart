import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayService {
  late Razorpay _razorpay;

  void openCheckout({
    required BuildContext context,
    required String razorpayKey,
    required int amount,
    required String orderId,
    required String customerName,
    required Function({
      required String paymentId,
      required String? orderId,
      required String? signature,
    }) onSuccess,
    required VoidCallback onFailure,
  }) {
    _razorpay = Razorpay();

    var options = {
      'key': razorpayKey,
      'orderId': orderId,
      'amount': amount, // in paise
      'name': 'Le Atti Cafe',
      'description': 'Add to Wallet',
      'retry': {'enabled': true, 'max_count': 1},
      'send_sms_hash': true,
      'prefill': {'name': customerName},
      'external': {
        'wallets': ['gpay', 'phonepe', 'paytm']
      }
    };

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS,
        (PaymentSuccessResponse response) {
      onSuccess(
        paymentId: response.paymentId ?? '',
        orderId: response.orderId,
        signature: response.signature,
      );
      dispose(); // clean up listeners
    });

    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR,
        (PaymentFailureResponse response) {
      onFailure();
      dispose();
    });

    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET,
        (ExternalWalletResponse response) {
    });

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Razorpay Exception: $e");
    }
  }

  void dispose() {
    _razorpay.clear();
  }
}
