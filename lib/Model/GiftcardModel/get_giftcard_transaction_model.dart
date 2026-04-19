import 'package:intl/intl.dart';

class GiftCardTransactionModel{
  final int giftCardTransactionId;
  final int customerGiftCardDetailsId;
  final int giftCardId;
  final String giftCardName;
  final String transactionType;
  final String description;
  final String referenceNumber;
  final String createdDate;
  final double amount;

  GiftCardTransactionModel(
  {required this.giftCardTransactionId,
    required this.customerGiftCardDetailsId,
    required this.giftCardId,
    required this.giftCardName,
    required this.transactionType,
    required this.description,
    required this.referenceNumber,
    required this.createdDate,
    required this.amount});

  factory GiftCardTransactionModel.fromJson(Map<String, dynamic> json) {
    return GiftCardTransactionModel(
      giftCardTransactionId: json["giftCardTransactionId"],
      customerGiftCardDetailsId: json["customerGiftCardDetailsId"],
      giftCardId: json["giftCardId"],
      giftCardName: json["giftCardName"],
      transactionType: json["transactionType"],
      description: json["description"],
      referenceNumber: json["referenceNumber"],
      createdDate: _formatTransactionDate(json["createdDate"]),
      amount: (json["amount"] ?? 0).toDouble()
    );
  }
  static String _formatTransactionDate(String dateString) {
    try {
      final inputFormat = DateFormat('M/d/yyyy h:mm:ss a');
      final dateTime = inputFormat.parse(dateString);
      final outputFormat = DateFormat('MMM dd,yyyy hh:mm a');
      return outputFormat.format(dateTime);
    } catch (e) {
      return dateString;
    }
  }
}
