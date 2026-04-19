class GetGiftCardByCustomeridModel{
  final int customerGiftCardDetailsId;
  final int giftCardId;
  final String giftCardName;
  final int giftCardCategory;
  final String giftCardCategoryName;
  final String description;
  final String giftCardCategoryImage;
  final int customerId;
  final String firstName;
  final String lastName;
  final double amount;
  final String createdDate;

  GetGiftCardByCustomeridModel({required this.customerGiftCardDetailsId, required this.giftCardId,required this.giftCardName,required this.giftCardCategory,
    required this.giftCardCategoryName,required this.description,required this.giftCardCategoryImage,
    required this.customerId,required this.firstName,required this.lastName,required this.amount,required this.createdDate});

  factory GetGiftCardByCustomeridModel.fromJson(Map<String, dynamic> json) {
    return GetGiftCardByCustomeridModel(
        customerGiftCardDetailsId: json["customerGiftCardDetailsId"],
        giftCardId: json["giftCardId"],
        giftCardName: json["giftCardName"],
        giftCardCategory: json["giftCardCategory"],
        giftCardCategoryName: json["giftCardCategoryName"],
        description : json["description"],
        giftCardCategoryImage: json["giftCardCategoryImage"],
        customerId: json["customerId"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        amount: (json["amount"] ?? 0).toDouble(),
        createdDate : json["createdDate"]
    );
  }
}