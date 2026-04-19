class BookUpcomingEventModel{
  final int eventId;
  final int customerId;
  final int adultcount;
  final int childcount;

  BookUpcomingEventModel(
  {required this.eventId,required this.customerId,required this.adultcount,required this.childcount});

  Map<String, dynamic> toJson() {
    return {
      "eventId": this.eventId,
      "customerId": this.customerId,
      "adultcount": this.adultcount,
      "childcount": this.childcount,
    };
  }
}