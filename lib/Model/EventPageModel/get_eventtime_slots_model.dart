class GetEventTimeSlotsModel{
  final int slotId;
  final String slot;

  GetEventTimeSlotsModel({required this.slotId, required this.slot});

  factory GetEventTimeSlotsModel.fromJson(Map<String, dynamic> json) {
    return GetEventTimeSlotsModel(
      slotId: json["slotId"],
      slot: json["slot"],
    );
  }

}