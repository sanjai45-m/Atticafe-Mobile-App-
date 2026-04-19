class AddToCartRequest {
  final List<Productadd> products;
  final double price;

  AddToCartRequest({
    required this.products,
    required this.price,
  });

  factory AddToCartRequest.fromJson(Map<String, dynamic> json) {
    return AddToCartRequest(
      products: List<Productadd>.from(
        json['products'].map((product) => Productadd.fromJson(product)),
      ),
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'products': products.map((product) => product.toJson()).toList(),
      'price': price,
    };
  }
}

class Productadd {
  final int productId;
  final int cartProductMapId;
  final double productPrice;
  final List<int> toppingMapIds;
  final List<int> sizeMappingIds;
  final int quantity;

  Productadd({
    required this.productId,
    required this.cartProductMapId,
    required this.productPrice,
    required this.toppingMapIds,
    required this.sizeMappingIds,
    required this.quantity,
  });
  factory Productadd.fromJson(Map<String, dynamic> json) {
    return Productadd(
      productId: json['productId'],
      cartProductMapId: json['cartProductMapId'],
      productPrice: (json['productPrice'] as num).toDouble(),
      toppingMapIds: List<int>.from(json['toppingMapIds']),
      sizeMappingIds: List<int>.from(json['sizeMappingIds']),
      quantity: json['quantity'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'cartProductMapId': cartProductMapId,
      'productPrice': productPrice,
      'toppingMapIds': toppingMapIds,
      'sizeMappingIds': sizeMappingIds,
      'quantity': quantity,
    };
  }
}
