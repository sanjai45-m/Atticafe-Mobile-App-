
import 'dart:convert';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../UrlConfig/jwt.dart';

class ProductResponse {
  final String message;
  final Products? product;

  ProductResponse({
    required this.message,
    this.product,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      message: json['message'],
      product: json['product'] != null ? Products.fromJson(json['product']) : null,
    );
  }
}

class Products {
  final int cartProductMapId;
  final ProductDetails productDetails;

  Products({
    required this.cartProductMapId,
    required this.productDetails,
  });

  factory Products.fromJson(Map<String, dynamic> json) {
    return Products(
      cartProductMapId: json['cartProductMapId'],
      productDetails: ProductDetails.fromJson(json['productDetails']),
    );
  }
}

class ProductDetails {
  final int productId;
  final String productName;
  final String productDescription;
  double? productPrice;
  final List<SizeDetail> sizeDetails;
  final List<ToppingDetail> toppingDetails;
  final int quantity;

  ProductDetails({
    required this.productId,
    required this.productName,
    required this.productDescription,
    this.productPrice,
    required this.sizeDetails,
    required this.toppingDetails,
    required this.quantity,
  });

  factory ProductDetails.fromJson(Map<String, dynamic> json) {
    return ProductDetails(
      productId: json['productId'],
      productName: json['productName'],
      productDescription: json['productDescription'],
      productPrice: (json['productPrice'] as num?)?.toDouble(),
      sizeDetails: (json['sizeDetails'] as List)
          .map((e) => SizeDetail.fromJson(e))
          .toList(),
      toppingDetails: (json['toppingDetails'] as List)
          .map((e) => ToppingDetail.fromJson(e))
          .toList(),
      quantity: json['quantity'],
    );
  }
}

class SizeDetail {
  final int sizeId;
  final int sizeMappingId;
  final String sizeName;
  final String sizeImage;
  final double price;
  final bool? isDefault;
  final String? Quantity;
  final bool isSelected;

  SizeDetail({
    required this.sizeId,
    required this.sizeMappingId,
    required this.sizeName,
    required this.sizeImage,
    required this.price,
    this.isDefault,
    required this.Quantity,
    required this.isSelected,
  });

  factory SizeDetail.fromJson(Map<String, dynamic> json) {
    return SizeDetail(
      sizeId: json['sizeId'],
      sizeMappingId: json['sizeMappingId'],
      sizeName: json['sizeName'],
      sizeImage: json['sizeImage'],
      price: (json['price'] as num).toDouble(),
      isDefault: json['isDefault'],
      Quantity: json['quantity'],
      isSelected: json['isSelected'],
    );
  }
}

class ToppingDetail {
  final int toppingsId;
  final int toppingsMapId;
  final String toppingsName;
  final double price;
  final bool isSelected;

  ToppingDetail({
    required this.toppingsId,
    required this.toppingsMapId,
    required this.toppingsName,
    required this.price,
    required this.isSelected,
  });

  factory ToppingDetail.fromJson(Map<String, dynamic> json) {
    return ToppingDetail(
      toppingsId: json['toppingsId'],
      toppingsMapId: json['toppingsMapId'],
      toppingsName: json['toppingsName'],
      price: (json['price'] as num).toDouble(),
      isSelected: json['isSelected'],
    );
  }
}
// Path to the models
class Customproductedit extends ChangeNotifier{
  ProductResponse? _productResponse;

  void clearProdusctResponse() {
    _productResponse = null;
    notifyListeners();
  }
  ProductResponse? get productResponse => _productResponse;

  Future<void> getProductByCartProductMapId(int id) async {
    final headers = await jwtTokenAuthorise.getHeaders();
    final url = Uri.parse("${Baseurl.Apiurl}api/Product/GetProductByCartProductMapId/$id");

    try {
      final response = await http.get(url,headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        _productResponse = ProductResponse.fromJson(json);

        notifyListeners();
      } else {
        throw Exception("Failed to load product: ${response.statusCode}");
      }
    } catch (e) {

      throw Exception("Error fetching product: $e");
    }
  }
}
