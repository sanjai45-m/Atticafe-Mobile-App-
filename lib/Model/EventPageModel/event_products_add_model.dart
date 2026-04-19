class SelectedProductData {
  final int productId;
  final String productName;
  final bool isVeg;
  final double price;
  final double? discountedPrice;
  final int quantity;
  final bool? isPercentage;
  final String? percentage;
  final double? amount;
  final bool hasDiscount;
  final int stockQuantity;


  SelectedProductData({
    required this.productId,
    required this.productName,
    required this.isVeg,
    required this.price,
    this.discountedPrice,
    required this.quantity,
    this.isPercentage,
    this.percentage,
    this.amount,
    required this.hasDiscount,
    required this.stockQuantity
  });

  SelectedProductData copyWith({
    int? productId,
    String? productName,
    bool? isVeg,
    double? price,
    double? discountedPrice,
    int? quantity,
    bool? isPercentage,
    String? percentage,
    double? amount,
    bool? hasDiscount,
    int? stockQuantity,
  }) {
    return SelectedProductData(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      isVeg: isVeg ?? this.isVeg,
      price: price ?? this.price,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      quantity: quantity ?? this.quantity,
      isPercentage: isPercentage ?? this.isPercentage,
      percentage: percentage ?? this.percentage,
      amount: amount ?? this.amount,
      hasDiscount: hasDiscount ?? this.hasDiscount,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );

  }

}


