
class Cart {
  final int cartId;
  final int storeId;
  final int customerId;
  final double price;
  final String createdDate;
  final bool status;
  final List<ProductModel> products;
  Cart({
    required this.cartId,
    required this.storeId,
    required this.customerId,
    required this.price,
    required this.createdDate,
    required this.status,
    required this.products,
  });
  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      cartId: json["cartId"],
      storeId: json["storeId"],
      customerId: json["customerId"],
      price: (json["price"] as num).toDouble(),
      createdDate: json["createdDate"],
      status: json["status"],
      products: (json['products'] as List)
          .map((data) => ProductModel.fromJson(data))
          .toList(),);}}

class ProductModel {
  final int productId;
  final int cartProductMapId;
  final String productName;
  final String productDescription;
  final double productPrice;
  final int categoryId;
  final String categoryName;
  final int? subCategoryId;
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
  final List<SizeDetail> sizeDetails;
  final List<ToppingDetail> toppingDetails;
  final double productUnitPrice;
  final List<DiscountDetails> discount;

  ProductModel({
    required this.productId,
    required this.cartProductMapId,
    required this.productName,
    required this.productDescription,
    required this.productPrice,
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
    required this.sizeDetails,
    required this.toppingDetails,
    required this.productUnitPrice,
    required this.discount
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: json["productId"],
      cartProductMapId: json["cartProductMapId"],
      productName: json["productName"],
      productDescription: json["productDescription"],
      productPrice:  (json["productPrice"] as num).toDouble(),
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
      quantity: json["quantity"],
      price: (json["price"] as num).toDouble(),
      sizeDetails: (json['sizeDetails'] as List?)?.map((data) => SizeDetail.fromJson(data)).toList() ?? [],
      toppingDetails:(json['toppingDetails'] as List ?)
          ?.map((data) => ToppingDetail.fromJson(data)).toList() ?? [],
      productUnitPrice: (json["productUnitPrice"] as num).toDouble(),
      discount: (json['discount'] as List)
          .map((item) => DiscountDetails.fromJson(item))
          .toList(),
    );
  }
}
class DiscountDetails{
  final int discountId;
  final String discountName;
  final double amount;
  final double percentage;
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
      percentage: (json["percentage"] as num).toDouble(),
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
  final String sizeImage;
  final double price;
  final bool isDefault;
  final bool isSelected;

  SizeDetail({
    required this.sizeId,
    required this.sizeMappingId,
    required this.sizeName,
    required this.sizeImage,
    required this.price,
    required this.isDefault,
    required this.isSelected,
  });

  factory SizeDetail.fromJson(Map<String, dynamic> json) {
    return SizeDetail(
      sizeId: json["sizeId"],
      sizeMappingId: json["sizeMappingId"],
      sizeName: json["sizeName"],
      sizeImage: json["sizeImage"],
      price:  (json["price"] as num).toDouble(),
      isDefault: json["isDefault"],
      isSelected: json["isSelected"],
    );
  }
}
class ToppingDetail {
  final int toppingId;
  final int toppingMapId;
  final String toppingName;
  final String toppingsImage;
  final double price;
  final bool isSelected;
  final bool isVeg;

  ToppingDetail({
    required this.toppingId,
    required this.toppingMapId,
    required this.toppingName,
    required this.toppingsImage,
    required this.price,
    required this.isSelected,
    required this.isVeg,
  });

  factory ToppingDetail.fromJson(Map<String, dynamic> json) {
    return ToppingDetail(
      toppingId: json["toppingId"],
      toppingMapId: json["toppingMapId"],
      toppingName: json["toppingName"],
      toppingsImage: json["toppingsImage"],
      price: (json["price"] as num).toDouble(),
      isSelected: json["isSelected"],
      isVeg: json["isVeg"],
    );
  }
}
class Stores {
  final int storeId;
  final String storeName;
  final String emailId;
  final String pointOfContact;
  final int contactNumber;
  final int secondaryContactNumber;
  final String description;
  final List<StoreAccounts> storeAccounts;
  final List<StoreAddress> storeAddresses;
  final List<StoreIvs> storeIvs;
  final List<StoreTimings> storeTimings;
  final List<StoreAmenities> storeAmenities;

  Stores(
      {
        required this.storeId,
        required this.storeName,
        required this.emailId,
        required this.pointOfContact,
        required this.contactNumber,
        required this.secondaryContactNumber,
        required this.description,
        required  this.storeAccounts,
        required this.storeAddresses,
        required this.storeIvs,
        required this.storeTimings,
        required this.storeAmenities
      });

  factory Stores.fromJson(Map<String, dynamic> json) {
    return Stores(
      storeId:json["storeId"],
      storeName: json["storeName"],
      emailId: json["emailId"],
      pointOfContact: json["pointOfContact"],
      contactNumber: json["contactNumber"],
      secondaryContactNumber: json["secondaryContactNumber"],
      description: json["description"],
      storeAccounts:(json['storeAccounts'] as List)
          .map((data) => StoreAccounts.fromJson(data))
          .toList(),
      storeAddresses: (json['storeAddresses'] as List)
          .map((data) => StoreAddress.fromJson(data))
          .toList(),
      storeIvs: (json['storeIvs'] as List)
          .map((data) => StoreIvs.fromJson(data))
          .toList(),
      storeTimings:(json['storeTimings'] as List)
          .map((data) => StoreTimings.fromJson(data))
          .toList(),
      storeAmenities:(json['storeAmenities'] as List)
          .map((data) => StoreAmenities.fromJson(data))
          .toList(),
    );
  }
}
class StoreAccounts{
  final int storeAccountId;
  final String accountNumber;
  final String bankName;
  final String ifsccode;
  final String accountHolder;
  final int storeId;
  final String storeName;

  StoreAccounts({
    required this.storeAccountId,required this.accountNumber,required this.bankName,
    required this.ifsccode,required this.accountHolder,required this.storeId,required this.storeName
  });

  factory StoreAccounts.fromJson(Map<String, dynamic> json) {
    return StoreAccounts(
      storeAccountId: json["storeAccountId"],
      accountNumber:json["accountNumber"],
      bankName: json["bankName"],
      ifsccode: json["ifsccode"],
      accountHolder: json["accountHolder"],
      storeId:json["storeId"],
      storeName: json["storeName"],
    );
  }
}
class StoreAddress{
  final int storeAddressId;
  final int locationId;
  final String locationName;
  final String building;
  final String street;
  final String area;
  final String place;
  final String landmark;
  final String state;
  final String country;
  final String pincode;
  final String latitude;
  final String longitude;


  StoreAddress( {
    required this.storeAddressId,required this.locationId, required this.locationName,required this.building,required this.street,required this.area,
    required this.place,required this.landmark,required this.state,required this.country,required this.pincode,
    required this.latitude,required this.longitude
  });

  factory StoreAddress.fromJson(Map<String, dynamic> json) {
    return StoreAddress(
      storeAddressId:json["storeAddressId"],
      locationId:json["locationId"],
      locationName:json["locationName"],
      building: json["building"],
      street: json["street"],
      area: json["area"],
      place: json["place"],
      landmark: json["landmark"],
      state: json["state"],
      country: json["country"],
      pincode: json["pincode"],
      latitude: json["latitude"],
      longitude: json["longitude"],
    );
  }
}
class StoreIvs{
  final int storeIvId;
  final String storeName;
  final String image;
  final String video;
  final String title;
  final String description;
  final String details;

  StoreIvs({
    required this.storeIvId,required this.storeName,required this.image,required this.video,required this.title,
    required this.description,required this.details
  });

  factory StoreIvs.fromJson(Map<String, dynamic> json) {
    return StoreIvs(
      storeIvId:json["storeIvId"],
      storeName: json["storeName"],
      image: json["image"],
      video: json["video"],
      title: json["title"],
      description: json["description"],
      details: json["details"],
    );
  }

}
class StoreTimings{
  final int storeTimingId;
  final String storeName;
  final int storeId;
  final String startTime;
  final String endTime;

  StoreTimings({
    required this.storeTimingId,required this.storeName,required this.storeId,required this.startTime,
    required this.endTime
  });

  factory StoreTimings.fromJson(Map<String, dynamic> json) {
    return StoreTimings(
      storeTimingId:json["storeTimingId"],
      storeName: json["storeName"],
      storeId: json["storeId"],
      startTime: json["startTime"],
      endTime: json["endTime"],
    );
  }
}
class StoreAmenities{
  final int storeAmenitiesId;
  final int storeId;
  final String storename;
  final int amenityId;
  final String storeAmenities;
  StoreAmenities({
    required this.storeAmenitiesId,required this.storeId,required this.storename,
    required this.amenityId,required this.storeAmenities
  });

  factory StoreAmenities.fromJson(Map<String, dynamic> json) {
    return StoreAmenities(
      storeAmenitiesId:json["storeAmenitiesId"],
      storeId: json["storeId"],
      storename: json["storename"],
      amenityId: json["amenityId"],
      storeAmenities: json["storeAmenities"],
    );
  }
//
}
class CartBillDetails {
  final double subtotal;
  final double total;
  final double sgstPercent;
  final double sgstValue;
  final double cgstPercent;
  final double cgstValue;
  final double gstPercent;
  final double gstValue;

  CartBillDetails({
    required this.subtotal,
    required this.total,
    required this.sgstPercent,
    required this.sgstValue,
    required this.cgstPercent,
    required this.cgstValue,
    required this.gstPercent,
    required this.gstValue,
  });

  factory CartBillDetails.fromJson(Map<String, dynamic> json) {
    return CartBillDetails(
      subtotal: (json["subtotal"] as num).toDouble(),
      total: (json["total"] as num).toDouble(),
      sgstPercent: (json["sgstPercent"] as num).toDouble(),
      sgstValue: (json["sgstValue"] as num).toDouble(),
      cgstPercent: (json["cgstPercent"] as num).toDouble(),
      cgstValue: (json["cgstValue"] as num).toDouble(),
      gstPercent: (json["gstPercent"] as num).toDouble(),
      gstValue: (json["gstValue"] as num).toDouble(),
    );
  }
//
}
