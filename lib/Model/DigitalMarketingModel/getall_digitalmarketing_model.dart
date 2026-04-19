
class GetDigitalMarketingModel{
  final int digitalMarketingId;
  final int categoryId;
  final String categoryName;
  final String title;
  final String description;
  final String highlightPoints;
  final String innerImage;
  final String bannerImage;
  final String popupImage;
  final String topImage;
  final String startDate;
  final String endDate;
  final int digitalMarketingType;
  final String digitalMarketingTypeName;
  final bool discountApplicable;
  final bool globalStoreOffer;
  final List<StoreDetail> stores;
  final List<productDetail> products;
  final List<discountDetail> discounts;
  final List<giftcardDetail> giftCards;

  GetDigitalMarketingModel(
  {
    required this.digitalMarketingId,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    required this.description,
    required this.highlightPoints,
    required this.innerImage,
    required this.bannerImage,
    required this.popupImage,
    required this.topImage,
    required this.startDate,
    required this.endDate,
    required this.digitalMarketingType,
    required this.digitalMarketingTypeName,
    required this.discountApplicable,
    required this.globalStoreOffer,
    required this.stores,
    required this.products,
    required this.discounts,
    required this.giftCards
});

  factory GetDigitalMarketingModel.fromJson(Map<String, dynamic> json) {
    return GetDigitalMarketingModel(
      digitalMarketingId: json["digitalMarketingId"],
      categoryId: json["categoryId"],
      categoryName: json["categoryName"],
      title: json["title"],
      description: json["description"],
      highlightPoints: json["highlightPoints"],
      innerImage: json["innerImage"],
      bannerImage: json["bannerImage"],
      popupImage: json["popupImage"],
      topImage: json["topImage"],
      startDate: json["startDate"],
      endDate: json["endDate"],
      digitalMarketingType: json["digitalMarketingType"],
      digitalMarketingTypeName: json["digitalMarketingTypeName"],
      discountApplicable: json["discountApplicable"],
      globalStoreOffer: json["globalStoreOffer"],
        stores: (json['stores'] as List ?)?.map((data) => StoreDetail.fromJson(data)).toList() ?? [],
        products: (json['products'] as List?)?.map((data) => productDetail.fromJson(data)).toList() ?? [],
        discounts: (json['discounts'] as List?)?.map((data) => discountDetail.fromJson(data)).toList() ?? [],
        giftCards: (json['giftCards'] as List?)?.map((data) => giftcardDetail.fromJson(data)).toList() ?? []
    );
  }
}
class StoreDetail{
  final int storeId;
  final String storeName;
  final int contactnumber;
  final storeaddress address;
  final String starttime;
  final String endtime;

  StoreDetail({required this.storeId, required this.storeName,required this.contactnumber,required this.address,required this.starttime,required this.endtime});

  factory StoreDetail.fromJson(Map<String, dynamic> json) {
    return StoreDetail(
      storeId: json["storeId"],
      storeName: json["storeName"],
      contactnumber : json["contactnumber"],
      address: storeaddress.fromJson(json["address"]),
      starttime: json["starttime"],
      endtime: json["endtime"],
    );
  }
}

class storeaddress{
  final int storeAddressId;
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

  storeaddress({
    required this.storeAddressId,required this.building,required this.street,required this.area,
    required this.place,required this.landmark,required this.state,required this.country,required this.pincode,
    required this.latitude,required this.longitude,
  });

  factory storeaddress.fromJson(Map<String, dynamic> json) {
    return storeaddress(
      storeAddressId:json["storeAddressId"],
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

class productDetail{
  final int productId;
  final int categoryId;
  final String productName;
  final String productImage;
  final String productDescription;
  final double productPrice;

  productDetail({required this.productId,required this.categoryId, required this.productName,required this.productImage,required this.productDescription,required this.productPrice});

  factory productDetail.fromJson(Map<String, dynamic> json) {
    return productDetail(
      productId:json["productId"],
      categoryId : json["categoryId"],
      productName: json["productName"],
      productImage: json["productImage"],
      productDescription: json["productDescription"],
      productPrice:  (json["productPrice"] as num).toDouble(),
    );
  }
}
class discountDetail{
  final int discountId;
  final String discountName;
  final bool isPercentage;
  final double amount;
  final String percentage;

  discountDetail({required this.discountId, required this.discountName,required this.isPercentage, required this.amount, required this.percentage});

  factory discountDetail.fromJson(Map<String, dynamic> json) {
    return discountDetail(
      discountId: json["discountId"],
      discountName: json["discountName"],
      isPercentage: json["isPercentage"],
      amount:  (json["amount"] as num).toDouble(),
      percentage: json["percentage"],
    );
  }
}
class giftcardDetail{
  final int giftCardId;
  final String giftCardName;
  final String giftCardImage;
  final String gifCardDescription;
  final int giftCardcategoryid;
  final String giftCardcategoryname;

  giftcardDetail({required this.giftCardId, required this.giftCardName, required this.giftCardImage , required this.gifCardDescription,required this.giftCardcategoryid,required this.giftCardcategoryname});

  factory giftcardDetail.fromJson(Map<String, dynamic> json) {
    return giftcardDetail(
      giftCardId: json["giftCardId"],
      giftCardName: json["giftCardName"],
      giftCardImage: json["giftCardImage"],
      gifCardDescription: json["gifCardDescription"],
      giftCardcategoryid: json["giftCardcategoryid"],
      giftCardcategoryname: json["giftCardcategoryname"],
    );
  }
}