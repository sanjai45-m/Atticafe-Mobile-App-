class GetGiftCardModel{
  final int giftCardId;
  final String giftCardName;
  final String description;
  final int giftCardCategoryId;
  final String giftCardCategoryName;
  final String giftCardImage;
  final int expiryMonth;
  final bool isOwnUsage;
  final bool isSharable;
  final int minAmount;
  final int maxAmount;

  GetGiftCardModel({required this.giftCardId,required this.giftCardName,required this.description,required this.giftCardCategoryId,
    required this.giftCardCategoryName,required this.giftCardImage,required this.expiryMonth,required this.isOwnUsage,required this.isSharable,
  required this.minAmount,required this.maxAmount});

  factory GetGiftCardModel.fromJson(Map<String, dynamic> json) {
    return GetGiftCardModel(
      giftCardId: json["giftCardId"],
      giftCardName: json["giftCardName"],
      description : json["description"],
      giftCardCategoryId: json["giftCardCategoryId"],
      giftCardCategoryName: json["giftCardCategoryName"],
      giftCardImage: json["giftCardImage"],
        expiryMonth: json["expiryMonth"],
      isOwnUsage: json["isOwnUsage"],
      isSharable: json["isSharable"],
      minAmount: json["minAmount"],
      maxAmount: json["maxAmount"]
    );
  }
}