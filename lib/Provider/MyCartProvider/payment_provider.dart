import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/PaymentModel/payment_success_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';


class PaymentProvider with ChangeNotifier {
  bool _isLoading = false;
  String _responseMessage = '';
  int? _orderId;

  bool get isLoading => _isLoading;
  String get responseMessage => _responseMessage;
  int? get orderId => _orderId;

  Future<bool> submitPaymentDetails(PaymentRequest paymentRequest) async {
     String Apiurl =  '${Baseurl.Apiurl}api/Payment/Process';

    _isLoading = true;
    notifyListeners();

    try {
      final body = jsonEncode({
        "paymentSuccess": {
          "paymentId": paymentRequest.paymentSuccess.paymentId,
          "entity": paymentRequest.paymentSuccess.entity,
          "amount": paymentRequest.paymentSuccess.amount,
          "currency": paymentRequest.paymentSuccess.currency,
          "status": paymentRequest.paymentSuccess.status,
          "invoiceId": paymentRequest.paymentSuccess.invoiceId,
          "international": paymentRequest.paymentSuccess.international,
          "method": paymentRequest.paymentSuccess.method,
          "amountRefunded": paymentRequest.paymentSuccess.amountRefunded,
          "refundStatus": paymentRequest.paymentSuccess.refundStatus,
          "captured": paymentRequest.paymentSuccess.captured,
          "description": paymentRequest.paymentSuccess.description,
          "cardId": paymentRequest.paymentSuccess.cardId,
          "bank": paymentRequest.paymentSuccess.bank,
          "wallet": paymentRequest.paymentSuccess.wallet,
          "vpa": paymentRequest.paymentSuccess.vpa,
          "email": paymentRequest.paymentSuccess.email,
          "contact": paymentRequest.paymentSuccess.contact,
          "notes": paymentRequest.paymentSuccess.notes,
          "fee": paymentRequest.paymentSuccess.fee,
          "tax": paymentRequest.paymentSuccess.tax,
          "signature": paymentRequest.paymentSuccess.signature,
          "transactionId": paymentRequest.paymentSuccess.transactionId,
        },
        "isWalletPayment":paymentRequest.isWalletPayment,
        "isGiftCardPayment":paymentRequest.isGiftCardPayment,
        "loyaltyPointApplied":paymentRequest.loyaltyPointApplied,
        "loyaltyPointDetails":{
          "customerId":paymentRequest.loyaltyPointDetails.customerId,
          "billAmount":paymentRequest.loyaltyPointDetails.billAmount
        },
        "giftCardDetails":{
          "customerId":paymentRequest.giftCardDetails.customerId,
          "giftCardId":paymentRequest.giftCardDetails.giftCardId
        },
        "cartRequest": {
          "products": paymentRequest.cartRequest.products.map((product) {
            return {
              "productId": product.productId,
              "cartProductMapId": product.cartProductMapId,
              "productPrice": product.productPrice,
              "discountPrice": product.discountPrice,
              "toppingMapIds": product.toppingMapIds,
              "sizeMappingIds": product.sizeMappingIds,
              "quantity": product.quantity,
            };
          }).toList(),
          "price": paymentRequest.cartRequest.price,
        },
        "storeId": paymentRequest.storeId,
        "cartId": paymentRequest.cartId,
        "customerId": paymentRequest.customerId,
        "orderType": paymentRequest.orderType
      });
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.post(
        Uri.parse(Apiurl),
        headers: headers,
        body: body,
      );
      var responseBody = json.decode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        _responseMessage = responseBody['message'] ??  "Payment details submitted successfully.";
        _orderId = int.tryParse(responseBody['order']['orderId'].toString());
        return true;
      } else {
        _responseMessage =  responseBody['message'];
        return false;
      }
    } catch (error) {
      _responseMessage = "$error";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
