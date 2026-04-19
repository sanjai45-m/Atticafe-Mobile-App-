class GetEventBookingIdModel{
  final int eventBookingId;
  final int eventId;
  final int customerId;
  final String customer;
  final int adultCount;
  final int childCount;
  final String bookingStatus;

  GetEventBookingIdModel({required this.eventBookingId,required this.eventId,required this.customerId,
    required this.customer,required this.adultCount,required this.childCount,required this.bookingStatus});

  factory GetEventBookingIdModel.fromJson(Map<String, dynamic> json) {
    return GetEventBookingIdModel(
      eventBookingId: json["eventBookingId"],
      eventId:json["eventId"],
      customerId: json["customerId"],
      customer: json["customer"],
      adultCount:json["adultCount"],
      childCount: json["childCount"],
      bookingStatus: json["bookingStatus"],
    );
  }
//
}