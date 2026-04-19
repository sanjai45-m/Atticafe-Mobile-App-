class CreateOrderIdModel{
  final double amount;
  final String currency;

  CreateOrderIdModel({required this.amount, required this.currency});

  Map<String, dynamic> toJson() {
    return {
      "amount": this.amount,
      "currency": this.currency,
    };
  }
}