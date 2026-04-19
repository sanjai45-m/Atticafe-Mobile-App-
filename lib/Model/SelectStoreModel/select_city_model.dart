class SelectCityModels{
  final int locationId;
  final String locationName;
  final String locationImage;
  final String description;

  SelectCityModels(
  {
    required this.locationId,required this.locationName,required this.locationImage,required this.description
});

  factory SelectCityModels.fromJson(Map<String, dynamic> json) {
    return SelectCityModels(
      locationId: json["locationId"],
      locationName: json["locationName"],
      locationImage: json["locationImage"],
      description: json["description"],
    );
  }
}