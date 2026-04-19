class GetSubctageorymodel{
  final int subCategoryId;
  final String subCategoryName;
  final String description;
  final String subCategoryImage;
  final int categoryId;
  GetSubctageorymodel({
    required this.subCategoryId, required this.subCategoryName,
    required this.description, required this.subCategoryImage, required this.categoryId
  });
  factory GetSubctageorymodel.fromJson(Map<String, dynamic> json) {
    return GetSubctageorymodel(
      subCategoryId: json["subCategoryId"] ?? 0,
      subCategoryName: json["subCategoryName"] ?? "N/A",
      description: json["description"] ?? "N/A",
      subCategoryImage: json["subCategoryImage"] ?? "N/A",
      categoryId: json["categoryId"]?? 0,
    );
  }
//
}