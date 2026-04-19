class GiftCardCategoryModel{
  final int giftCardCategoryId;
  final String giftCardCategoryName;
  final bool status;
  final int createdBy;
  final String createdDate;
  final int updatedBy;
  final String updatedDate;

  GiftCardCategoryModel({
    required this.giftCardCategoryId,
    required this.giftCardCategoryName,
    required this.status,
    required this.createdBy,
    required this.createdDate,
    required this.updatedBy,
    required this.updatedDate
});

  factory GiftCardCategoryModel.fromJson(Map<String, dynamic> json) {
    return GiftCardCategoryModel(
      giftCardCategoryId: json["giftCardCategoryId"],
      giftCardCategoryName: json["giftCardCategoryName"],
      status: json["status"],
      createdBy: json["createdBy"],
      createdDate: json["createdDate"],
      updatedBy: json["updatedBy"],
      updatedDate: json["updatedDate"],
    );
  }
}