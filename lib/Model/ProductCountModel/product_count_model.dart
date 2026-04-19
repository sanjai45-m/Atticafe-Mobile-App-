class ProductCount {
  final int customerId;
  final Map<int, int> productCounts;

  ProductCount({required this.customerId, required this.productCounts});

  // Factory constructor to parse JSON response
  factory ProductCount.fromJson(Map<String, dynamic> json) {
    final counts = Map<int, int>.from(json['productCounts']
        .map((key, value) => MapEntry(int.parse(key), value)));

    return ProductCount(
      customerId: json['customerId'],
      productCounts: counts,
    );
  }
}
