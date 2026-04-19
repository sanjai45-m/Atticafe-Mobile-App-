class Orderhistorymodel {
  final int orderId;
  final int storeId;
  final String storeName;
  final int customerId;
  final double totalPrice;
  final String orderDate;
  final String orderStatus;
  final List<Productorderdetails> products;

  Orderhistorymodel({
    required this.orderId,
    required this.storeId,
    required this.storeName,
    required this.customerId,
    required this.totalPrice,
    required this.orderDate,
    required this.orderStatus,
    required this.products,
  });

  factory Orderhistorymodel.fromJson(Map<String, dynamic> json) {
    return Orderhistorymodel(
      orderId:json["orderId"],
      storeId:json["storeId"],
      storeName: json["storeName"],
      customerId:json["customerId"],
      totalPrice: (json["totalPrice"] as num).toDouble(),
      orderDate: json["orderDate"],
      orderStatus: json["orderStatus"],
      products: (json['products'] as List).map((data) => Productorderdetails.fromJson(data)).toList(),
    );
  }
}
class Productorderdetails{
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
  final OrderStoreAddress storeAddress;
  final List<OrderSizeDetail> sizeDetails;
  final List<OrderToppingDetail> toppingDetails;

  Productorderdetails({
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
    required this.storeAddress,
    required this.sizeDetails,
    required this.toppingDetails,
  });

  factory Productorderdetails.fromJson(Map<String, dynamic> json) {
    return Productorderdetails(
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
      storeAddress: OrderStoreAddress.fromJson(json["storeAddress"]),
      sizeDetails:(json['sizeDetails'] as List).map((data) => OrderSizeDetail.fromJson(data)).toList(),
      toppingDetails: (json['toppingDetails'] as List).map((data) => OrderToppingDetail.fromJson(data)).toList(),
    );
  }
}

class OrderStoreAddress {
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

  OrderStoreAddress({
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

  factory OrderStoreAddress.fromJson(Map<String, dynamic> json) {
    return OrderStoreAddress(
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

class OrderSizeDetail {
  final int sizeId;
  final int sizeMappingId;
  final String sizeName;
  final String sizeImage;
  final double price;
  final bool isDefault;
  final bool isSelected;

  OrderSizeDetail({
    required this.sizeId,
    required this.sizeMappingId,
    required this.sizeName,
    required this.sizeImage,
    required this.price,
    required this.isDefault,
    required this.isSelected,
  });

  factory OrderSizeDetail.fromJson(Map<String, dynamic> json) {
    return OrderSizeDetail(
      sizeId:json["sizeId"],
      sizeMappingId: json["sizeMappingId"],
      sizeName: json["sizeName"],
      sizeImage: json["sizeImage"],
      price: (json["price"] as num).toDouble(),
      isDefault: json["isDefault"],
      isSelected: json["isSelected"],
    );
  }
}

class OrderToppingDetail {
  final int toppingId;
  final int toppingMapId;
  final String toppingName;
  final String toppingsImage;
  final double price;
  final bool isSelected;
  final bool isVeg;

  OrderToppingDetail({
    required this.toppingId,
    required this.toppingMapId,
    required this.toppingName,
    required this.toppingsImage,
    required this.price,
    required this.isSelected,
    required this.isVeg,
  });

  factory OrderToppingDetail.fromJson(Map<String, dynamic> json) {
    return OrderToppingDetail(
      toppingId:json["toppingId"],
      toppingMapId: json["toppingMapId"],
      toppingName: json["toppingName"],
      toppingsImage: json["toppingsImage"],
      price:(json["price"] as num).toDouble(),
      isSelected: json["isSelected"],
      isVeg: json["isVeg"],
    );
  }
}