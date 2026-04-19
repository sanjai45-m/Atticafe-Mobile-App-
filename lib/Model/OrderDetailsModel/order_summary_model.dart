class Ordersummarymodel {
  final int orderId;
  final int storeId;
  final String storeName;
  final int customerId;
  final double totalPrice;
  final double subTotal;
  final String orderDate;
  final String orderStatus;
  final gstdetails gstDetails;
  final List<Productordersummarydetails> products;


  Ordersummarymodel({
    required this.orderId,
    required this.storeId,
    required this.storeName,
    required this.customerId,
    required this.totalPrice,
    required this.subTotal,
    required this.orderDate,
    required this.orderStatus,
    required this.gstDetails,
    required this.products,
  });

  factory Ordersummarymodel.fromJson(Map<String, dynamic> json) {
    return Ordersummarymodel(
      orderId:json["orderId"],
      storeId:json["storeId"],
      storeName: json["storeName"],
      customerId:json["customerId"],
      totalPrice: (json["totalPrice"] as num).toDouble(),
      subTotal: (json["subTotal"] as num).toDouble(),
      orderDate: json["orderDate"],
      orderStatus: json["orderStatus"],
      gstDetails: gstdetails.fromJson(json["gstDetails"]),
      products: (json['products'] as List).map((data) => Productordersummarydetails.fromJson(data)).toList(),
    );
  }
}

class DiscountDetails{
  final double discountPrice;
  final double amount;
  final double percentage;
  final bool isPercentage;

  DiscountDetails(
      {
        required this.discountPrice,
        required this.amount,
        required this.percentage,
        required this.isPercentage,
      });

  factory DiscountDetails.fromJson(Map<String, dynamic> json) {
    return DiscountDetails(
      discountPrice: (json["discountPrice"] as num?)?.toDouble() ?? 0.0,
      amount: (json["amount"] as num?)?.toDouble() ?? 0.0,
      percentage: (json["percentage"] as num?)?.toDouble() ?? 0.0,
      isPercentage: json["isPercentage"] ?? false,
    );
  }

}

class gstdetails{
  final int gstId;
  final double totalGst;
  final double gstPercentage;
  final double cgst;
  final double cgstPercentage;
  final double sgst;
  final double sgstPercentage;

  gstdetails({
    required this.gstId, required this.totalGst,required this.gstPercentage, required this.cgst,
    required this.cgstPercentage, required this.sgst,required this.sgstPercentage
});

  factory gstdetails.fromJson(Map<String, dynamic> json) {
    return gstdetails(
      gstId: json["gstId"],
      totalGst: (json["totalGst"] as num).toDouble(),
      gstPercentage: (json["gstPercentage"] as num).toDouble(),
      cgst: (json["cgst"] as num).toDouble(),
      cgstPercentage: (json["cgstPercentage"] as num).toDouble(),
      sgst: (json["sgst"] as num).toDouble(),
      sgstPercentage: (json["sgstPercentage"] as num).toDouble(),
    );
  }
//
}

class Productordersummarydetails{
  final int productId;
  final String productName;
  final String productDescription;
  final double productPrice;
  final double productUnitPrice;
  final int categoryId;
  final String categoryName;
  final int subCategoryId;
  final String subCategoryName;
  final String kcal;
  final String productImage;
  final bool isCustomizable;
  final bool isToppingsCustomizable;
  final bool isVeg;
  final int stockQuantity;
  final int minimumStock;
  final List<String> userRecType;
  final int quantity;
  final double price;
  final String orderType;
  final int orderQuantity;
  final OrderSummaryStoreAddress storeAddress;
  final List<OrderSummarySizeDetail> sizeDetails;
  final List<OrderSummaryToppingDetail> toppingDetails;
  final List<DiscountDetails> discount;

  Productordersummarydetails({
    required this.productId,
    required this.productName,
    required this.productDescription,
    required this.productPrice,
    required this.productUnitPrice,
    required this.categoryId,
    required this.categoryName,
    required this.subCategoryId,
    required this.subCategoryName,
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
    required this.orderType,
    required this.orderQuantity,
    required this.storeAddress,
    required this.sizeDetails,
    required this.toppingDetails,
    required this.discount
  });

  factory Productordersummarydetails.fromJson(Map<String, dynamic> json) {
    return Productordersummarydetails(
      productId:json["productId"],
      productName: json["productName"],
      productDescription: json["productDescription"],
      productPrice: (json["productPrice"] as num).toDouble(),
      productUnitPrice: (json["productUnitPrice"] as num).toDouble(),
      categoryId: json["categoryId"],
      categoryName: json["categoryName"],
      subCategoryId: json["subCategoryId"],
      subCategoryName: json["subCategoryName"],
      kcal: json["kcal"],
      productImage: json["productImage"],
      isCustomizable: json["isCustomizable"],
      isToppingsCustomizable: json["isToppingsCustomizable"],
      isVeg: json["isVeg"],
      stockQuantity: json["stockQuantity"],
      minimumStock: json["minimumStock"],
      userRecType: List<String>.from(json["userRecType"]),
      quantity:json["quantity"],
      price: (json["price"] as num).toDouble(),
      orderType: json["orderType"],
      orderQuantity: json["orderQuantity"],
      storeAddress: OrderSummaryStoreAddress.fromJson(json["storeAddress"]),
      sizeDetails:(json['sizeDetails'] as List).map((data) => OrderSummarySizeDetail.fromJson(data)).toList(),
      toppingDetails: (json['toppingDetails'] as List).map((data) => OrderSummaryToppingDetail.fromJson(data)).toList(),
      discount: (json['discount'] as List)
          .map((item) => DiscountDetails.fromJson(item))
          .toList(),
    );
  }
}

class OrderSummaryStoreAddress {
  final int storeAddressId;
  final int storeId;
  final String storeName;
  final String state;
  final String country;
  final String landmark;
  final String building;
  final String street;
  final String area;
  final String district;
  final String pincode;
  final String place;
  final String longitude;
  final String latitude;
  final int phone;

  OrderSummaryStoreAddress({
    required this.storeAddressId,
    required this.storeId,
    required this.storeName,
    required this.state,
    required this.country,
    required this.landmark,
    required this.building,
    required this.street,
    required this.area,
    required this.district,
    required this.pincode,
    required this.place,
    required this.longitude,
    required this.latitude,
    required this.phone,
  });

  factory OrderSummaryStoreAddress.fromJson(Map<String, dynamic> json) {
    return OrderSummaryStoreAddress(
      storeAddressId:json["storeAddressId"],
      storeId: json["storeId"],
      storeName: json["storeName"],
      state: json["state"],
      country: json["country"],
      landmark: json["landmark"],
      building: json["building"],
      street: json["street"],
      area: json["area"],
      district: json["district"],
      pincode: json["pincode"],
      place: json["place"],
      longitude: json["longitude"],
      latitude: json["latitude"],
      phone:json["phone"],
    );
  }
}

class OrderSummarySizeDetail {
  final int sizeId;
  final int sizeMappingId;
  final String sizeName;
  final String sizeImage;
  final double price;
  final bool isDefault;
  final bool isSelected;

  OrderSummarySizeDetail({
    required this.sizeId,
    required this.sizeMappingId,
    required this.sizeName,
    required this.sizeImage,
    required this.price,
    required this.isDefault,
    required this.isSelected,
  });

  factory OrderSummarySizeDetail.fromJson(Map<String, dynamic> json) {
    return OrderSummarySizeDetail(
      sizeId:json["sizeId"],
      sizeMappingId: json["sizeMappingId"],
      sizeName: json["sizeName"],
      sizeImage: json["sizeImage"],
      price: (json["price"] as num).toDouble(),
      isDefault: json["isDefault"],
      isSelected: json["isSelected"],
    );
  }
//
}

class OrderSummaryToppingDetail {
  final int toppingId;
  final int toppingMapId;
  final String toppingName;
  final String toppingsImage;
  final double price;
  final bool isSelected;
  final bool isVeg;

  OrderSummaryToppingDetail({
    required this.toppingId,
    required this.toppingMapId,
    required this.toppingName,
    required this.toppingsImage,
    required this.price,
    required this.isSelected,
    required this.isVeg,
  });

  factory OrderSummaryToppingDetail.fromJson(Map<String, dynamic> json) {
    return OrderSummaryToppingDetail(
      toppingId:json["toppingId"],
      toppingMapId: json["toppingMapId"],
      toppingName: json["toppingName"],
      toppingsImage: json["toppingsImage"],
      price:(json["price"] as num).toDouble(),
      isSelected: json["isSelected"],
      isVeg: json["isVeg"],
    );
  }
//
}