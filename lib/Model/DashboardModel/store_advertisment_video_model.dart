class GetStoreAdvertismentsVideoModels{
  final int storeAdvertisementId;
  final String title;
  final String description;
  final String videoPath;
  final String? expiryDate;

  GetStoreAdvertismentsVideoModels({required this.storeAdvertisementId,required this.title,
    required this.description,required this.videoPath,required this.expiryDate});

  factory GetStoreAdvertismentsVideoModels.fromJson(Map<String, dynamic> json) {
    return GetStoreAdvertismentsVideoModels(
      storeAdvertisementId: json["storeAdvertisementId"],
      title: json["title"],
      description: json["description"],
      videoPath: json["videoPath"],
      expiryDate: json["expiryDate"] ?? "",
    );
  }
}