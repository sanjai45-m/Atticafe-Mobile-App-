class GetNotificationModel{
  final int orderId;
  final int customerId;
  final String customer;
  final String notificationTitle;
  final String notificationBody;
  final String createdDate;
  final bool isRead;

  GetNotificationModel({
    required this.orderId,required this.customerId,required this.customer,
    required this.notificationTitle,required this.notificationBody,required this.createdDate,
    required this.isRead
});

  factory GetNotificationModel.fromJson(Map<String, dynamic> json) {
    return GetNotificationModel(
      orderId: json["orderId"],
      customerId: json["customerId"],
      customer: json["customer"],
      notificationTitle: json["notificationTitle"],
      notificationBody: json["notificationBody"],
      createdDate: json["createdDate"],
      isRead: json["isRead"]
    );
  }
}