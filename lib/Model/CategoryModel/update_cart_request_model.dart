class UpdateCartRequest {
  final List<ProductRecustomization> products;
  final double price;

  UpdateCartRequest({
    required this.products,
    required this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      "products": products.map((product) => product.toJson()).toList(),
      "price": price,
    };
  }

  factory UpdateCartRequest.fromJson(Map<String, dynamic> json) {
    return UpdateCartRequest(
      products: (json['products'] as List)
          .map((item) => ProductRecustomization.fromJson(item))
          .toList(),
      price: double.parse(json['price'].toString()),
    );
  }
}

class ProductRecustomization {
  final int productId;
  final int cartProductMapId;
  final double productPrice;
  final List<int> toppingMapIds;
  final List<int> sizeMappingIds;
  final int quantity;

  ProductRecustomization({
    required this.productId,
    required this.cartProductMapId,
    required this.productPrice,
    required this.toppingMapIds,
    required this.sizeMappingIds,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      "productId": productId,
      "cartProductMapId": cartProductMapId,
      "productPrice": productPrice,
      "toppingMapIds": toppingMapIds,
      "sizeMappingIds": sizeMappingIds,
      "quantity": quantity,
    };
  }

  factory ProductRecustomization.fromJson(Map<String, dynamic> json) {
    return ProductRecustomization(
      productId: json['productId'],
      cartProductMapId: json['cartProductMapId'],
      productPrice: double.parse(json['productPrice'].toString()),
      toppingMapIds: List<int>.from(json['toppingMapIds']),
      sizeMappingIds: List<int>.from(json['sizeMappingIds']),
      quantity: json['quantity'],
    );
  }
}
