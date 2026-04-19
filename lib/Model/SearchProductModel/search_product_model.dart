SearchModel SearchModelData(Map<String, dynamic> str) =>
    SearchModel.fromJson(str);

class SearchModel {
  String? message;
  int? pageNumber;
  int? pageSize;
  int? totalRecords;
  List<Products>? products;

  SearchModel({
    this.message,
    this.pageNumber,
    this.pageSize,
    this.totalRecords,
    this.products,
  });

  SearchModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    pageNumber = json['pageNumber'];
    pageSize = json['pageSize'];
    totalRecords = json['totalRecords'];
    if (json['products'] != null) {
      products =
          json['products'].map<Products>((v) => Products.fromJson(v)).toList();
    }
  }

  Map<String, dynamic> toJson() => {
    'message': message,
    'pageNumber': pageNumber,
    'pageSize': pageSize,
    'totalRecords': totalRecords,
    'products': products?.map((v) => v.toJson()).toList(),
  };
}

class Products {
  int? productId;
  String? productName;
  String? productImage;
  double? productPrice;
  String? productCode;
  String? productDescription;
  String? kcal;
  int? categoryId;
  String? categoryName;
  int? subCategoryId;
  String? subCategoryName;
  List<SizeDetails>? sizeDetails;
  List<ToppingsDetails>? toppingsDetails;
  List<FilterDetails>? filterDetails;
  List<dynamic>? userRecTypeDetails;
  bool? isCustomizable;
  bool? isToppingsCustomizable;
  bool? isVeg;
  int? stockQuantity;
  List<DiscountDetails>? discountDetails;

  Products(
      {this.productId,
        this.productName,
        this.productImage,
        this.productPrice,
        this.productCode,
        this.productDescription,
        this.kcal,
        this.categoryId,
        this.categoryName,
        this.subCategoryId,
        this.subCategoryName,
        this.sizeDetails,
        this.toppingsDetails,
        this.filterDetails,
        this.userRecTypeDetails,
        this.isCustomizable,
        this.isToppingsCustomizable,
        this.isVeg,
        this.stockQuantity,
        this.discountDetails});

  Products.fromJson(Map<String, dynamic> json) {
    productId = json['productId'];
    productName = json['productName'];
    productImage = json['productImage'];
    productPrice = json['productPrice'];
    productCode = json['productCode'];
    productDescription = json['productDescription'];
    kcal = json['kcal'];
    categoryId = json['categoryId'];
    categoryName = json['categoryName'];
    subCategoryId = json['subCategoryId'];
    subCategoryName = json['subCategoryName'];
    sizeDetails = (json['sizeDetails'] as List?)
        ?.map((v) => SizeDetails.fromJson(v))
        .toList();
    toppingsDetails = (json['toppingsDetails'] as List?)
        ?.map((v) => ToppingsDetails.fromJson(v))
        .toList();
    filterDetails = (json['filterDetails'] as List?)
        ?.map((v) => FilterDetails.fromJson(v))
        .toList();
    userRecTypeDetails = json['userRecTypeDetails'] ?? [];
    isCustomizable = json['isCustomizable'];
    isToppingsCustomizable = json['isToppingsCustomizable'];
    isVeg = json['isVeg'];
    stockQuantity = json['stockQuantity'];
    discountDetails = (json['discountDetails'] as List?)
        ?.map((v) => DiscountDetails.fromJson(v))
        .toList() ??
        [];
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'productImage': productImage,
    'productPrice': productPrice,
    'productCode': productCode,
    'productDescription': productDescription,
    'kcal': kcal,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'subCategoryId': subCategoryId,
    'subCategoryName': subCategoryName,
    'sizeDetails': sizeDetails?.map((v) => v.toJson()).toList(),
    'toppingsDetails': toppingsDetails?.map((v) => v.toJson()).toList(),
    'filterDetails': filterDetails?.map((v) => v.toJson()).toList(),
    'userRecTypeDetails': userRecTypeDetails,
    'isCustomizable': isCustomizable,
    'isToppingsCustomizable': isToppingsCustomizable,
    'stockQuantity': stockQuantity,
    'isVeg': isVeg,
  };
}

class DiscountDetails {
  final int discountId;
  final String discountName;
  final double amount;
  final String percentage;
  final bool isPercentage;
  final double discountPrice;
  final int productDiscountMapId;

  DiscountDetails(
      {required this.discountId,
        required this.discountName,
        required this.amount,
        required this.percentage,
        required this.isPercentage,
        required this.discountPrice,
        required this.productDiscountMapId});

  factory DiscountDetails.fromJson(Map<String, dynamic> json) {
    return DiscountDetails(
      discountId: json["discountId"],
      discountName: json["discountName"],
      amount: (json["amount"] as num).toDouble(),
      percentage: json["percentage"],
      isPercentage: json["isPercentage"],
      discountPrice: (json["discountPrice"] as num).toDouble(),
      productDiscountMapId: json["productDiscountMapId"],
    );
  }
}

class SizeDetails {
  int? sizeId;
  int? sizeMappingId;
  String? sizeName;
  double? price;
  bool? isDefault;
  String? quantity;
  String? sizeImage;

  SizeDetails({
    this.sizeId,
    this.sizeMappingId,
    this.sizeName,
    this.price,
    this.isDefault,
    this.quantity,
    this.sizeImage,
  });

  SizeDetails.fromJson(Map<String, dynamic> json)
      : sizeId = json['sizeId'],
        sizeMappingId = json['sizeMappingId'],
        sizeName = json['sizeName'],
        price = json['price'],
        isDefault = json['isDefault'],
        quantity = json['quantity'],
        sizeImage = json['sizeImage'];

  Map<String, dynamic> toJson() => {
    'sizeId': sizeId,
    'sizeMappingId': sizeMappingId,
    'sizeName': sizeName,
    'price': price,
    'isDefault': isDefault,
    'quantity': quantity,
    'sizeImage': sizeImage,
  };
}

class ToppingsDetails {
  int? toppingId;
  int? toppingMappingId;
  String? toppingName;
  double? price;
  bool? isVeg;
  String? toppingsImage;

  ToppingsDetails({
    this.toppingId,
    this.toppingMappingId,
    this.toppingName,
    this.price,
    this.isVeg,
    this.toppingsImage,
  });

  ToppingsDetails.fromJson(Map<String, dynamic> json)
      : toppingId = json['toppingId'],
        toppingMappingId = json['toppingMappingId'],
        toppingName = json['toppingName'],
        price = json['price'],
        isVeg = json['isVeg'],
        toppingsImage = json['toppingsImage'];

  Map<String, dynamic> toJson() => {
    'toppingId': toppingId,
    'toppingMappingId': toppingMappingId,
    'toppingName': toppingName,
    'price': price,
    'isVeg': isVeg,
    'toppingsImage': toppingsImage,
  };
}

class FilterDetails {
  int? filterId;
  int? filterMappingId;
  String? filterName;

  FilterDetails({this.filterId, this.filterMappingId, this.filterName});

  FilterDetails.fromJson(Map<String, dynamic> json)
      : filterId = json['filterId'],
        filterMappingId = json['filterMappingId'],
        filterName = json['filterName'];

  Map<String, dynamic> toJson() => {
    'filterId': filterId,
    'filterMappingId': filterMappingId,
    'filterName': filterName,
  };
}