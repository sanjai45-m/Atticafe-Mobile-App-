class GetLoyaltyPointModel{
  final int rewardPointId;
  final int loyaltyPointsId;
  final int customerId;
  final String customerName;
  final int points;
  final double billAmount;
  final int pointsPerBillAmount;
  final String description;
  final double amountPerPoints;
  final double walletAmount;

  GetLoyaltyPointModel(
  {
    required this.rewardPointId,
    required this.loyaltyPointsId,
    required this.customerId,
    required this.customerName,
    required this.points,
    required this.billAmount,
    required this.pointsPerBillAmount,
    required this.description,
    required this.amountPerPoints,
    required this.walletAmount
});

  factory GetLoyaltyPointModel.fromJson(Map<String, dynamic> json) {
    return GetLoyaltyPointModel(
      rewardPointId: json["rewardPointId"],
      loyaltyPointsId: json["loyaltyPointsId"],
      customerId: json["customerId"],
      customerName: json["customerName"],
      points: json["points"],
      billAmount:  (json["billAmount"] as num).toDouble(),
      pointsPerBillAmount: json["pointsPerBillAmount"],
      description: json["description"],
      amountPerPoints: (json["amountPerPoints"] as num).toDouble(),
      walletAmount:  (json["walletAmount"] as num).toDouble(),
    );
  }
}