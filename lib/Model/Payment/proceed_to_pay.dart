class ProceedToPayRequest {
  final int storeId;
  final List<ProductItem> products;

  ProceedToPayRequest({
    required this.storeId,
    required this.products,
  });

  Map<String, dynamic> toJson() {
    return {
      'storeId': storeId,
      'products': products.map((product) => product.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'ProceedToPayRequest(storeId: $storeId, products: $products)';
  }
}

class ProductItem {
  final int productId;
  final int cartProductMapId;
  final int quantity;

  ProductItem({
    required this.productId,
    required this.cartProductMapId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'cartProductMapId': cartProductMapId,
      'quantity': quantity,
    };
  }

  @override
  String toString() {
    return 'ProductItem(productId: $productId, cartProductMapId: $cartProductMapId, quantity: $quantity)';
  }
}
class ProceedToPayResponse {
  final bool isInStock;

  ProceedToPayResponse({
    required this.isInStock,
  });

  factory ProceedToPayResponse.fromJson(Map<String, dynamic> json) {
    return ProceedToPayResponse(
      isInStock: json['isInStock'] ?? false,
    );
  }
}