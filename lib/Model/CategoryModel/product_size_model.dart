class SizeModel {
  final int sizeMapId;
  final String productName;
  final String size;
  final String sizeImage;
  final double price;

  SizeModel({
    required this.sizeMapId,
    required this.productName,
    required this.size,
    required this.sizeImage,
    required this.price,
  });

  factory SizeModel.fromJson(Map<String, dynamic> json) {
    return SizeModel(
      sizeMapId: json['sizeMapId'] as int,
      productName: json['productName'] as String,
      size: json['size'] as String,
      sizeImage: json['sizeImage'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }
}

class SizesResponse {

  final String message;
  final List<SizeModel> sizes;

  SizesResponse({

    required this.message,
    required this.sizes,
  });

  factory SizesResponse.fromJson(Map<String, dynamic> json) {
    return SizesResponse(
      message: json['message'] as String,
      sizes: (json['sizes'] as List)
          .map((item) => SizeModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
