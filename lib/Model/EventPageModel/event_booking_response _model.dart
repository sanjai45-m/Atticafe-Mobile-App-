class EventBookingResponseModel {
  final String message;
  final EventBooking  eventBooking;

  EventBookingResponseModel({
    required this.message,
    required this.eventBooking,
  });

  factory EventBookingResponseModel.fromJson(Map<String, dynamic> json) {
    return EventBookingResponseModel(
      message: json['message'],
      eventBooking: EventBooking.fromJson(json['eventBooking']),
    );
  }

}

class EventBooking {
  final int eventBookingId;
  final int eventId;
  final int customerId;
  final int adultCount;
  final int childCount;

  EventBooking({
    required this.eventBookingId,
    required this.eventId,
    required this.customerId,
    required this.adultCount,
    required this.childCount,
  });

  factory EventBooking.fromJson(Map<String, dynamic> json) {
    return EventBooking(
      eventBookingId: json['eventBookingId'],
      eventId: json['eventId'],
      customerId: json['customerId'],
      adultCount: json['adultCount'],
      childCount: json['childCount'],
    );
  }
}
