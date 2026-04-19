class CreatedEventsModel{
  final int customerEventId;
  final int customerId;
  final String eventType;
  final int adultCount;
  final int childCount;
  final String eventDate;
  final int slotId;
  final String slot;
  final String approvalStatus;
  final String? reason;
  final String storeName;
  final String landmark;
  final String building;
  final String street;
  final String area;
  final String place;
  final String district;
  final String pincode;
  final String state;
  final String image;
  final double? subTotal;
  final double? gst;
  final double? total;
  final List<productdetails>? products;
  final gstdetails? gstDetail;

  CreatedEventsModel(
      {required this.customerEventId,
        required this.customerId,
        required this.eventType,
        required this.adultCount,
        required this.childCount,
        required this.eventDate,
        required this.slotId,
        required this.slot,
        required this.approvalStatus,
        this.reason,
        required this.storeName,
        required this.landmark,
        required this.building,
        required this.street,
        required this.area,
        required this.place,
        required this.district,
        required this.pincode,
        required this.state,
        required this.image,
        this.subTotal,
        this.gst,
        this.total,
      this.products,this.gstDetail,});

  factory CreatedEventsModel.fromJson(Map<String, dynamic> json) {
    return CreatedEventsModel(
      customerEventId: json["customerEventId"],
      customerId: json["customerId"],
      eventType: json["eventType"],
      adultCount: json["adultCount"],
      childCount: json["childCount"],
      eventDate: json["eventDate"],
      approvalStatus: json["approvalStatus"],
      slotId: json["slotId"],
      slot: json["slot"],
      reason: json["reason"],
      storeName: json["storeName"],
      landmark: json["landmark"],
      building: json["building"],
      street: json["street"],
      area: json["area"],
      place: json["place"],
      district: json["district"],
      pincode: json["pincode"],
      state: json["state"],
      image: json["image"],
      subTotal: double.parse(json['subTotal'].toString()),
      gst: double.parse(json['gst'].toString()),
      total: double.parse(json['total'].toString()),
      products: (json['products'] as List?)
          ?.map((item) => productdetails.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      gstDetail: json['gstDetail'] != null
          ? gstdetails.fromJson(json['gstDetail'])
          : null,
    );
  }
}

  class productdetails{
    final int productId;
    final String productName;
    final bool isVeg;
    final String productImage;
    final int productQuantity;
    final double productPrice;
    final List<discountdetails>? discountDetails;

  productdetails(
  {required this.productId, required this.productName,required this.isVeg, required this.productImage,required this.productQuantity, required this.productPrice,required this.discountDetails});

  factory productdetails.fromJson(Map<String, dynamic> json) {
    return productdetails(
      productId: json["productId"],
      productName: json["productName"],
      isVeg: json["isVeg"],
      productImage: json["productImage"],
      productQuantity: json["productQuantity"],
      productPrice: double.parse(json['productPrice'].toString()),
      discountDetails: (json['discountDetails'] as List)
          .map((item) => discountdetails.fromJson(item))
          .toList(),
    );
  }
}

class discountdetails{
  final double discountPrice;
  final double amount;
  final double percentage;
  final bool isPercentage;

  discountdetails(
  { required this.discountPrice,required this.amount,required this.percentage,required this.isPercentage});

  factory discountdetails.fromJson(Map<String, dynamic> json) {
    return discountdetails(
      discountPrice: double.parse(json['discountPrice'].toString()),
      amount: double.parse(json['amount'].toString()),
      percentage: double.parse(json['percentage'].toString()),
      isPercentage: json["isPercentage"],
    );
  }
}

class gstdetails{
  final int gstId;
  final double gstPercentage;
  final double cgstPercentage;
  final double sgstPercentage;

  gstdetails({
    required this.gstId, required this.gstPercentage,
    required this.cgstPercentage, required this.sgstPercentage
  });

  factory gstdetails.fromJson(Map<String, dynamic> json) {
    return gstdetails(
      gstId: json["gstId"],
      gstPercentage: double.parse(json['gstPercentage'].toString()),
      cgstPercentage: double.parse(json['cgstPercentage'].toString()),
      sgstPercentage: double.parse(json['sgstPercentage'].toString()),
    );
  }
}