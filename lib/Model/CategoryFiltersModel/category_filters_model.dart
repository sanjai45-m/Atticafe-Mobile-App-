class Filter {
  final int filterId;
  final String filterName;
  final String category;
  final int categoryId;

  Filter({
    required this.filterId,
    required this.filterName,
    required this.category,
    required this.categoryId,
  });

  factory Filter.fromJson(Map<String, dynamic> json) {
    return Filter(
      filterId: json['filterId'],
      filterName: json['fIlter'],
      category: json['category'],
      categoryId: json['categoryId'],
    );
  }
}
