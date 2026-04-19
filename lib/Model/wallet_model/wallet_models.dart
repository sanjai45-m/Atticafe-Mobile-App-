import '../../app_imports.dart';

class WalletCard {
  final String walletId;
  final String customerFirstName;
  final String customerLastName;
  final String cardNumberLast4;
  final String amount;
  final String totalAmount;
  final String lastUpdatedDate;
  final double totalGiftCardAmount;

  WalletCard({
    required this.walletId,
    required this.customerFirstName,
    required this.customerLastName,
    required this.cardNumberLast4,
    required this.amount,
    required this.totalAmount,
    required this.lastUpdatedDate,
    required this.totalGiftCardAmount
  });

  factory WalletCard.fromJson(Map<String, dynamic> json) {
    return WalletCard(
      walletId: json['walletId'].toString(),
      customerFirstName: json["firstName"] ?? "",
      customerLastName: json["lastName"] ?? "",
      cardNumberLast4: json['cardNumberLast4'] ?? "",
      amount: '₹${(json['amount'] ?? 0).toStringAsFixed(2)}',
      totalAmount: '₹${(json['totalAmount'] ?? 0).toStringAsFixed(2)}',
      lastUpdatedDate: json['lastUpdatedDate'] != null
          ? _formatDate(json['lastUpdatedDate'])
          : 'N/A',
        totalGiftCardAmount: (json["totalGiftCardAmount"] ?? 0).toDouble()
    );
  }


}


String _formatDate(String dateString) {
  final dateTime = DateTime.parse(dateString);

  // Convert to 12-hour format
  final hour = dateTime.hour % 12;
  final displayHour = hour == 0 ? 12 : hour; // Handle midnight (0 becomes 12)
  final period = dateTime.hour < 12 ? 'AM' : 'PM';

  // Format minutes with leading zero if needed
  final minutes = dateTime.minute.toString().padLeft(2, '0');

  return 'Updated at $displayHour:$minutes $period on ${dateTime.day}/${dateTime.month}/${dateTime.year}';
}
