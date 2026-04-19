class QuotePageModel{
  final int welcomePageId;
  final String slogan;
  final String image;
  final String time;

  QuotePageModel({
    required this.welcomePageId, required this.slogan, required this.image, required this.time
});

  factory QuotePageModel.fromJson(Map<String, dynamic> json) {
    return QuotePageModel(
      welcomePageId: json["welcomePageId"] ?? 0,
      slogan: json["slogan"] ?? "",
      image: json["image"]?? "",
      time: json["time"] ?? "",
    );
  }
}