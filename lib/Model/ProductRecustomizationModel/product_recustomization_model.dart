class ReCartProductRequest {
  int cartProductMapId;
  int quantity;
  double price;
  List<int> toppingMapIds;
  List<int> sizeMappingIds;

  ReCartProductRequest({
    required this.cartProductMapId,
    required this.quantity,
    required this.price,
    required this.toppingMapIds,
    required this.sizeMappingIds,
  });

  Map<String, dynamic> toJson() {
    return {
      "cartProductMapId": cartProductMapId,
      "quantity": quantity,
      "price": price,
      "toppingMapIds": toppingMapIds,
      "sizeMappingIds": sizeMappingIds,
    };
  }
}
