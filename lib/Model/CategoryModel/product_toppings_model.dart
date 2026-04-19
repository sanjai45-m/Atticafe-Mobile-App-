class Topping {
  final int toppingMapId;
  final String productName;
  final String topping;
  final String toppingImage;
  final double price;

  Topping({
    required this.toppingMapId,
    required this.productName,
    required this.topping,
    required this.toppingImage,
    required this.price,
  });

  factory Topping.fromJson(Map<String, dynamic> json) {
    return Topping(
      toppingMapId: json['toppingMapId'] ?? 0,
      productName: json['productName'] ?? '',
      topping: json['topping'] ?? '',
      toppingImage: json['toppingImage'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}