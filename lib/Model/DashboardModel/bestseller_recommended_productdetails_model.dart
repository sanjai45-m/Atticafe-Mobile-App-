class GetBestProductDetails {
  final int productId;
  final String productName;
  final String productImage;
  final double productPrice;
  final String productCode;
  final String productDescription;
  final String kcal;
  final int categoryId;
  final String categoryName;
  final int subCategoryId;
  final String subCategoryName;
  final List<SizeDetail> sizeDetails;
  final List<ToppingDetail> toppingsDetails;
  final List<FilterDetail> filterDetails;
  final List<UserRecDetail> userRecTypeDetails;
  final bool isCustomizable;
  final bool isToppingsCustomizable;
  final bool isVeg;
  final bool isGlobalPrice;
  final int? stockQuantity;
  final int? minimumStock;
  final int totalQuantitySold;
  final List<DiscountDetails> discountDetails;

  GetBestProductDetails({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.productPrice,
    required this.productCode,
    required this.productDescription,
    required this.kcal,
    required this.categoryId,
    required this.categoryName,
    required this.subCategoryId,
    required this.subCategoryName,
    required this.sizeDetails,
    required this.toppingsDetails,
    required this.filterDetails,
    required this.userRecTypeDetails,
    required this.isCustomizable,
    required this.isToppingsCustomizable,
    required this.isVeg,
    required this.isGlobalPrice,
    required this.stockQuantity,
    required this.minimumStock,
    required this.totalQuantitySold,
    required this.discountDetails
  });

  factory GetBestProductDetails.fromJson(Map<String, dynamic> json) {
    return GetBestProductDetails(
      productId: json['productId'],
      productName: json['productName'],
      productImage: json['productImage'],
      productPrice: (json['productPrice'] as num).toDouble(),
      productCode: json['productCode'],
      productDescription: json['productDescription'],
      kcal: json['kcal'],
      categoryId: json['categoryId'],
      categoryName: json['categoryName'],
      subCategoryId: json['subCategoryId'],
      subCategoryName: json['subCategoryName'],
      sizeDetails: (json['sizeDetails'] as List?)?.map((size) => SizeDetail.fromJson(size))
          .toList() ?? [],
      toppingsDetails: (json['toppingsDetails'] as List?)?.map((topping) => ToppingDetail.fromJson(topping))
          .toList() ?? [],
      filterDetails: (json['filterDetails'] as List?)?.map((filter) => FilterDetail.fromJson(filter))
          .toList() ?? [],
      userRecTypeDetails: (json['userRecTypeDetails'] as List?)?.map((item) => UserRecDetail.fromJson(item))
          .toList() ?? [],
      isCustomizable: json['isCustomizable'],
      isToppingsCustomizable: json['isToppingsCustomizable'],
      isVeg: json['isVeg'],
      isGlobalPrice: json['isGlobalPrice'],
      stockQuantity: json['stockQuantity'],
      minimumStock: json['minimumStock'],
      totalQuantitySold: json['totalQuantitySold'],
      discountDetails: (json['discountDetails'] as List)
          .map((item) => DiscountDetails.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
      'sizeDetails': sizeDetails.map((size) => size.toJson()).toList(),
      'toppingsDetails': toppingsDetails.map((topping) => topping.toJson()).toList(),
      'filterDetails': filterDetails.map((filter) => filter.toJson()).toList(),
      'userRecTypeDetails': userRecTypeDetails.map((userRec) => userRec.toJson()).toList(),
      'isCustomizable': isCustomizable,
      'isToppingsCustomizable': isToppingsCustomizable,
      'isVeg': isVeg,
      'isGlobalPrice': isGlobalPrice,
      'stockQuantity': stockQuantity,
      'minimumStock': minimumStock,
      'totalQuantitySold': totalQuantitySold,
    };
  }
}

class DiscountDetails{
  final int discountId;
  final String discountName;
  final double amount;
  final String percentage;
  final bool isPercentage;
  final double discountPrice;
  final int productDiscountMapId;

  DiscountDetails(
      {
        required this.discountId,
        required this.discountName,
        required this.amount,
        required this.percentage,
        required this.isPercentage,
        required this.discountPrice,
        required this.productDiscountMapId
      });

  factory DiscountDetails.fromJson(Map<String, dynamic> json) {
    return DiscountDetails(
      discountId: json["discountId"],
      discountName: json["discountName"],
      amount:  (json["amount"] as num).toDouble(),
      percentage: json["percentage"],
      isPercentage: json["isPercentage"],
      discountPrice:  (json["discountPrice"] as num).toDouble(),
      productDiscountMapId: json["productDiscountMapId"],
    );
  }
}

class SizeDetail {
  final int sizeId;
  final int sizeMappingId;
  final String sizeName;
  final double price;
  final bool isDefault;
  final String quantity;
  final String sizeImage;

  SizeDetail({
    required this.sizeId,
    required this.sizeMappingId,
    required this.sizeName,
    required this.price,
    required this.isDefault,
    required this.quantity,
    required this.sizeImage,
  });

  factory SizeDetail.fromJson(Map<String, dynamic> json) {
    return SizeDetail(
      sizeId: json['sizeId'],
      sizeMappingId: json['sizeMappingId'],
      sizeName: json['sizeName'],
      price: (json['price'] as num).toDouble(),
      isDefault: json['isDefault'],
      quantity: json['quantity'],
      sizeImage: json['sizeImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sizeId': sizeId,
      'sizeMappingId': sizeMappingId,
      'sizeName': sizeName,
      'price': price,
      'isDefault': isDefault,
      'quantity': quantity,
      'sizeImage': sizeImage,
    };
  }
}

class ToppingDetail {
  final int toppingId;
  final int toppingMappingId;
  final String toppingName;
  final double price;
  final bool isVeg;
  final String toppingsImage;

  ToppingDetail({
    required this.toppingId,
    required this.toppingMappingId,
    required this.toppingName,
    required this.price,
    required this.isVeg,
    required this.toppingsImage,
  });

  factory ToppingDetail.fromJson(Map<String, dynamic> json) {
    return ToppingDetail(
      toppingId: json['toppingId'],
      toppingMappingId: json['toppingMappingId'],
      toppingName: json['toppingName'],
      price: (json['price'] as num).toDouble(),
      isVeg: json['isVeg'],
      toppingsImage: json['toppingsImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'toppingId': toppingId,
      'toppingMappingId': toppingMappingId,
      'toppingName': toppingName,
      'price': price,
      'isVeg': isVeg,
      'toppingsImage': toppingsImage,
    };
  }
}

class FilterDetail {
  final int filterId;
  final int filterMappingId;
  final String filterName;

  FilterDetail({
    required this.filterId,
    required this.filterMappingId,
    required this.filterName,
  });

  factory FilterDetail.fromJson(Map<String, dynamic> json) {
    return FilterDetail(
      filterId: json['filterId'],
      filterMappingId: json['filterMappingId'],
      filterName: json['filterName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filterId': filterId,
      'filterMappingId': filterMappingId,
      'filterName': filterName,
    };
  }
}

class UserRecDetail {
  final int userRecTypeId;
  final int userRecTypeMapId;
  final String userRecTypeName;

  UserRecDetail({
    required this.userRecTypeId,
    required this.userRecTypeMapId,
    required this.userRecTypeName,
  });

  factory UserRecDetail.fromJson(Map<String, dynamic> json) {
    return UserRecDetail(
      userRecTypeId: json['userRecTypeId'],
      userRecTypeMapId: json['userRecTypeMapId'],
      userRecTypeName: json['userRecTypeName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userRecTypeId': userRecTypeId,
      'userRecTypeMapId': userRecTypeMapId,
      'userRecTypeName': userRecTypeName,
    };
  }
}
