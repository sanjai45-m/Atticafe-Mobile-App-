class CancelEventModel {
  final String reason;

  CancelEventModel({required this.reason});

  Map<String, dynamic> toJson() {
    return {
      "reason": this.reason,
    };
  }
}
