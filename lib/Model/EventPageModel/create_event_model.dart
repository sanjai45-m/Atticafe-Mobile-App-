class CreateEventModel{
  final String eventType;
  final int storeId;
  final String eventDate;
  final int adultCount;
  final int childCount;
  final int slotId;
  final List<SelectEventProducts>? products;
  final String? cgstPercentage;
  final String? sgstPercentage;
  final double? subTotal;
  final double? gst;

  CreateEventModel(
      { required this.eventType,
        required this.storeId,
        required this.eventDate,
        required this.adultCount,
        required this.childCount,
        required this.slotId,
        this.cgstPercentage,
        this.sgstPercentage,
        this.products,
        this.subTotal,
        this.gst
      });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      "eventType": eventType,
      "storeId": storeId,
      "eventDate": eventDate,
      "adultCount": adultCount,
      "childCount": childCount,
      "slotId": slotId,
      "cgstPercentage":cgstPercentage,
      "sgstPercentage":sgstPercentage,
      "subTotal": subTotal,
      "gst": gst
    };

    if (products != null && products!.isNotEmpty) {
      data["products"] = products!.map((product) => product.toJson()).toList();
    }

    return data;
  }
}

class SelectEventProducts{
  final int productID;
  final int quantity;
  final double productPrice;
  final double discountPrice;
  final String DiscountPercentage;
  final double Amount;
  final bool IsPercentage;

  SelectEventProducts({required this.productID,required this.quantity,
    required this.productPrice,required this.discountPrice,required this.DiscountPercentage,required this.Amount,required this.IsPercentage});

  Map<String, dynamic> toJson() {
    return {
      "productID": this.productID,
      "quantity": this.quantity,
      "productPrice": this.productPrice,
      "discountPrice":this.discountPrice,
      "DiscountPercentage": this.DiscountPercentage,
      "Amount" : this.Amount,
      "IsPercentage" : this.IsPercentage
    };
  }
}