class GiftCardPaymentRequestModel{
  final int CustomerId;
  final int GiftCardID;
  final double Amount;
  final String ReferenceNumber;

  GiftCardPaymentRequestModel(
  {required this.CustomerId,required this.GiftCardID,required this.Amount,required this.ReferenceNumber});

  Map<String, dynamic> toJson() {
    return {
      "CustomerId": this.CustomerId,
      "GiftCardID": this.GiftCardID,
      "Amount": this.Amount,
      "ReferenceNumber": this.ReferenceNumber,
    };
  }
}