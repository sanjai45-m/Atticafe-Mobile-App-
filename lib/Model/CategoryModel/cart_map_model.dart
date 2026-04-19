class CartResponse {
  String message;
  List<ProductDetailsGroup> productDetails;

  CartResponse({
    required this.message,
    required this.productDetails,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    return CartResponse(
      message: json['message'],
      productDetails: (json['productDetails'] as List)
          .map((item) => ProductDetailsGroup.fromJson(item))
          .toList(),
    );
  }
}

class ProductDetailsGroup {
  List<ProductDetail> details;

  ProductDetailsGroup({required this.details});

  factory ProductDetailsGroup.fromJson(Map<String, dynamic> json) {
    return ProductDetailsGroup(
      details: (json['details'] as List)
          .map((item) => ProductDetail.fromJson(item))
          .toList(),
    );
  }
}

class ProductDetail {
  int cartProductMapId;
  List<Product> products;

  ProductDetail({
    required this.cartProductMapId,
    required this.products,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      cartProductMapId: json['cartProductMapId'],
      products: (json['products'] as List)
          .map((item) => Product.fromJson(item))
          .toList(),
    );
  }
}

class Product {
  int productId;
  int? cartProductMapId;
  String productName;
  String productDescription;
  double productPrice;
  int categoryId;
  String categoryName;
  int? subCategoryId;
  String? subCategoryName;
  String kcal;
  String productImage;
  bool isCustomizable;
  bool isToppingsCustomizable;
  bool isVeg;
  int stockQuantity;
  int minimumStock;
  List<String> userRecType;
  int quantity;
  double price;
  List<SizeDetail> sizeDetails;
  List<ToppingDetail> toppingDetails;
  double productUnitPrice;

  Product({
    required this.productId,
    this.cartProductMapId,
    required this.productName,
    required this.productDescription,
    required this.productPrice,
    required this.categoryId,
    required this.categoryName,
    this.subCategoryId,
    this.subCategoryName,
    required this.kcal,
    required this.productImage,
    required this.isCustomizable,
    required this.isToppingsCustomizable,
    required this.isVeg,
    required this.stockQuantity,
    required this.minimumStock,
    required this.userRecType,
    required this.quantity,
    required this.price,
    required this.sizeDetails,
    required this.toppingDetails,
    required this.productUnitPrice,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: json['productId'],
      cartProductMapId: json['cartProductMapId'],
      productName: json['productName'],
      productDescription: json['productDescription'],
      productPrice: double.parse(json['productPrice'].toString()),
      categoryId: json['categoryId'],
      categoryName: json['categoryName'],
      subCategoryId: json['subCategoryId'],
      subCategoryName: json['subCategoryName'],
      kcal: json['kcal'],
      productImage: json['productImage'],
      isCustomizable: json['isCustomizable'],
      isToppingsCustomizable: json['isToppingsCustomizable'],
      isVeg: json['isVeg'],
      stockQuantity: json['stockQuantity'],
      minimumStock: json['minimumStock'],
      userRecType: List<String>.from(json['userRecType']),
      quantity: json['quantity'],
      price: double.parse(json['price'].toString()),
      sizeDetails: (json['sizeDetails'] as List)
          .map((item) => SizeDetail.fromJson(item))
          .toList(),
      toppingDetails: (json['toppingDetails'] as List)
          .map((item) => ToppingDetail.fromJson(item))
          .toList(),
        productUnitPrice:double.parse(json['productUnitPrice'].toString())
    );

  }
}

class SizeDetail {
  int sizeMappingId;
  String sizeName;
  double price;
  String sizeImage;
  bool isDefault;
  bool isSelected;

  SizeDetail({
    required this.sizeMappingId,
    required this.sizeName,
    required this.price,
    required this.sizeImage,
    required this.isDefault,
    required this.isSelected,
  });

  factory SizeDetail.fromJson(Map<String, dynamic> json) {
    return SizeDetail(
      sizeMappingId: json['sizeMappingId'],
      sizeName: json['sizeName'],
      price: double.parse(json['price'].toString()),
      sizeImage: json['sizeImage'],
      isDefault: json['isDefault'],
      isSelected: json['isSelected'],
    );
  }
}

class ToppingDetail {
  int toppingMapId;
  String toppingName;
  double price;
  String toppingsImage;
  bool isSelected;
  bool isVeg;

  ToppingDetail({
    required this.toppingMapId,
    required this.toppingName,
    required this.price,
    required this.toppingsImage,
    required this.isSelected,
    required this.isVeg,
  });

  factory ToppingDetail.fromJson(Map<String, dynamic> json) {
    return ToppingDetail(
      toppingMapId: json['toppingMapId'],
      toppingName: json['toppingName'],
      price: double.parse(json['price'].toString()),
      toppingsImage: json['toppingsImage'],
      isSelected: json['isSelected'],
      isVeg: json['isVeg'],
    );
  }
}
