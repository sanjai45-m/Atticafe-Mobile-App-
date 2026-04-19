// transaction_model.dart
import 'package:intl/intl.dart';

class Transaction {
  final String transactionNumber;
  final String transactionDate;
  final String transactionType;
  final String status;
  final double amount;
  final String formattedAmount;
  final String amountColor;
  final String referenceId;
  final String description;
  final String? storeName;

  Transaction({
    required this.transactionNumber,
    required this.transactionDate,
    required this.transactionType,
    required this.status,
    required this.amount,
    required this.formattedAmount,
    required this.amountColor,
    required this.referenceId,
    required this.description,
    this.storeName,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      transactionNumber: json['transactionNumber']?.toString() ?? '',
      transactionDate: _formatTransactionDate(json['transactionDate']),
      transactionType: json['transactionType']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      formattedAmount: json['formattedAmount']?.toString() ?? '',
      amountColor: json['amountColor']?.toString() ?? 'green',
      referenceId: json['referenceId']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      storeName: json['storeName']?.toString(),
    );
  }

  static String _formatTransactionDate(String dateString) {
    try {
      final dateTime = DateTime.parse(dateString);
      return DateFormat('MMM dd,yyyy hh:mm a').format(dateTime);
    } catch (e) {
      return dateString;
    }
  }
}