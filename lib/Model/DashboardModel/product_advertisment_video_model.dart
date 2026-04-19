class GetProductAdvertismentsVideoModels{
  final int productAdvertisementId;
  final String title;
  final String description;
  final String videoPath;
  final String? expiryDate;

  GetProductAdvertismentsVideoModels({required this.productAdvertisementId,required this.title,
    required this.description,required this.videoPath,required this.expiryDate});

  factory GetProductAdvertismentsVideoModels.fromJson(Map<String, dynamic> json) {
    return GetProductAdvertismentsVideoModels(
      productAdvertisementId: json["productAdvertisementId"],
      title: json["title"],
      description: json["description"],
      videoPath: json["videoPath"],
      expiryDate: json["expiryDate"] ?? "",
    );
  }
}