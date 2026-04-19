class GetBookedSlots{
  final int slotId;
  final String time;
  final int total;
  final int booked;
  final int available;

  GetBookedSlots(
  {required this.slotId,required this.time,required this.total,required this.booked,required this.available});

  factory GetBookedSlots.fromJson(Map<String, dynamic> json) {
    return GetBookedSlots(
      slotId: json["slotId"],
      time: json["time"],
      total: json["total"],
      booked: json["booked"],
      available: json["available"],
    );
  }
//
}