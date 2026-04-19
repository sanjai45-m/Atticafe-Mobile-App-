class RestoreStockToCart {
  final int storeId;
  final List<RestoreStockItem> products;

  RestoreStockToCart({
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
    return 'RestoreStockToCart(storeId: $storeId, products: $products)';
  }
}

class RestoreStockItem {
  final int productId;
  final int cartProductMapId;
  final int quantity;

  RestoreStockItem({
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
    return 'RestoreStockItem(productId: $productId, cartProductMapId: $cartProductMapId, quantity: $quantity)';
  }
}
