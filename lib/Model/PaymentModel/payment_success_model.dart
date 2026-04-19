// models/payment_success.dart
class PaymentSuccess {
  final String paymentId;
  final String entity;
  final double amount;
  final String currency;
  final String status;
  final String invoiceId;
  final bool international;
  final String method;
  final int amountRefunded;
  final String refundStatus;
  final bool captured;
  final String description;
  final String cardId;
  final String bank;
  final String wallet;
  final String vpa;
  final String email;
  final String contact;
  final String notes;
  final int fee;
  final int tax;
  final String signature;
  final String transactionId;

  PaymentSuccess({
    required this.paymentId,
    required this.entity,
    required this.amount,
    required this.currency,
    required this.status,
    required this.invoiceId,
    required this.international,
    required this.method,
    required this.amountRefunded,
    required this.refundStatus,
    required this.captured,
    required this.description,
    required this.cardId,
    required this.bank,
    required this.wallet,
    required this.vpa,
    required this.email,
    required this.contact,
    required this.notes,
    required this.fee,
    required this.tax,
    required this.signature,
    required this.transactionId,
  });

  factory PaymentSuccess.fromJson(Map<String, dynamic> json) {
    return PaymentSuccess(
      paymentId: json['paymentId'],
      entity: json['entity'],
      amount: json['amount'],
      currency: json['currency'],
      status: json['status'],
      invoiceId: json['invoiceId'],
      international: json['international'],
      method: json['method'],
      amountRefunded: json['amountRefunded'],
      refundStatus: json['refundStatus'],
      captured: json['captured'],
      description: json['description'],
      cardId: json['cardId'],
      bank: json['bank'],
      wallet: json['wallet'],
      vpa: json['vpa'],
      email: json['email'],
      contact: json['contact'],
      notes: json['notes'],
      fee: json['fee'],
      tax: json['tax'],
      signature: json['signature'],
      transactionId: json['transactionId'],
    );
  }
}

// models/cart_request.dart
class CartProduct {
  final int productId;
  final int cartProductMapId;
  final double productPrice;
  final double? discountPrice;
  final List<int> toppingMapIds;
  final List<int> sizeMappingIds;
  final int quantity;

  CartProduct({
    required this.productId,
    required this.cartProductMapId,
    required this.productPrice,
    required this.discountPrice,
    required this.toppingMapIds,
    required this.sizeMappingIds,
    required this.quantity,
  });

  factory CartProduct.fromJson(Map<String, dynamic> json) {
    return CartProduct(
      productId: json['productId'],
      cartProductMapId: json['cartProductMapId'],
      productPrice: json['productPrice'],
      discountPrice: json['discountPrice'],
      toppingMapIds: List<int>.from(json['toppingMapIds']),
      sizeMappingIds: List<int>.from(json['sizeMappingIds']),
      quantity: json['quantity'],
    );
  }
}

class CartRequest {
  final List<CartProduct> products;
  final double price;

  CartRequest({required this.products, required this.price});

  factory CartRequest.fromJson(Map<String, dynamic> json) {
    return CartRequest(
      products: (json['products'] as List)
          .map((item) => CartProduct.fromJson(item))
          .toList(),
      price: json['price'],
    );
  }
}

// models/request_body.dart
class PaymentRequest {
  final PaymentSuccess paymentSuccess;
  final bool isWalletPayment;
  final bool isGiftCardPayment;
  final bool loyaltyPointApplied;
  final LoyaltyPointsModel loyaltyPointDetails;
  final GiftCardDetails giftCardDetails;
  final CartRequest cartRequest;
  final int storeId;
  final int cartId;
  final int customerId;
  final String orderType;

  PaymentRequest(
      {required this.paymentSuccess,
      required this.isWalletPayment,
      required this.isGiftCardPayment,
        required this.loyaltyPointApplied,
      required this.loyaltyPointDetails,
      required this.giftCardDetails,
      required this.cartRequest,
      required this.storeId,
      required this.cartId,
      required this.customerId,
      required this.orderType});

  factory PaymentRequest.fromJson(Map<String, dynamic> json) {
    return PaymentRequest(
        paymentSuccess: PaymentSuccess.fromJson(json['paymentSuccess']),
        isWalletPayment: json['isWalletPayment'],
        isGiftCardPayment: json['isGiftCardPayment'],
        loyaltyPointApplied: json['loyaltyPointApplied'],
        loyaltyPointDetails: LoyaltyPointsModel.fromJson(json['loyaltyPointDetails']),
        giftCardDetails: GiftCardDetails.fromJson(json['giftCardDetails']),
        cartRequest: CartRequest.fromJson(json['cartRequest']),
        storeId: json['storeId'],
        cartId: json['cartId'],
        customerId: json['customerId'],
        orderType: json['orderType']);
  }
}

class GiftCardDetails {
  final int customerId;
  final int giftCardId;

  GiftCardDetails({required this.customerId, required this.giftCardId});

  factory GiftCardDetails.fromJson(Map<String, dynamic> json) {
    return GiftCardDetails(
      customerId: json["customerId"],
      giftCardId:json["giftCardId"],
    );
  }
//
}

class LoyaltyPointsModel{
  final int customerId;
  final double billAmount;

  LoyaltyPointsModel({required this.customerId, required this.billAmount});

  factory LoyaltyPointsModel.fromJson(Map<String, dynamic> json) {
    return LoyaltyPointsModel(
      customerId: json["customerId"],
      billAmount:  (json["billAmount"] as num).toDouble(),
    );
  }
}