import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';

import '../../Model/CategoryModel/product_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  Future<void> fetchProductsByCategoryId(int categoryId,int storeid,BuildContext context) async {
    _isLoading = true;
    notifyListeners();
    final url = Uri.parse(Baseurl.Apiurl+'api/Product/GetProductsByCategoryId/'+categoryId.toString()+"/"+storeid.toString());
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(url,headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
          final List<dynamic> productsData = data['products'];
          _products = productsData
              .map<Product>((productJson) => Product.fromJson(productJson))
              .toList();

      } else {
        ToastService.showError(context,'Failed to fetch products');
      }
    } catch (e) {
      throw Exception("Error fetching products: $e");
    }

    _isLoading = false;
    notifyListeners();
  }
}



// class ProductProvider with ChangeNotifier {
//   List<Product> _products = [];
//   bool _isLoading = false;
//
//   List<Product> get products => _products;
//   bool get isLoading => _isLoading;
//
//   Future<void> fetchProductsByCategoryId(int categoryId, int storeId) async {
//     _isLoading = true;
//     notifyListeners();
//
//     const String mockResponse = '''
//   {
//       "statusCode": 200,
//       "message": "Products fetched successfully.",
//       "products": [
//           {
//               "productId": 1,
//               "productName": "DUM TEA",
//               "productImage": "/productImages/PR0001_20250225120054.webp",
//               "productPrice": 20.000,
//               "productCode": "PR0001",
//               "productDescription": "DUM TEA",
//               "kcal": "2",
//               "categoryName": "Tea",
//               "subCategoryName": "",
//               "sizeDetails": [],
//               "toppingsDetails": [],
//               "filterDetails": [
//                   {
//                       "filterId": 2,
//                       "filterMappingId": 0,
//                       "filterName": "Hot"
//                   }
//               ],
//               "userRecTypeDetails": [],
//               "isCustomizable": false,
//               "isToppingsCustomizable": false,
//               "isVeg": true,
//               "stockQuantity": 88,
//               "minimumStock": 100,
//               "isGlobalPrice": false
//               // Removed discountDetails from this product
//           },
//           {
//               "productId": 2,
//               "productName": "GINGER TEA",
//               "productImage": "/productImages/PR0002_20250225120108.webp",
//               "productPrice": 25.000,
//               "productCode": "PR0002",
//               "productDescription": "GINGER TEA",
//               "kcal": "2",
//               "categoryName": "Tea",
//               "subCategoryName": "",
//               "sizeDetails": [],
//               "toppingsDetails": [],
//               "filterDetails": [
//                   {
//                       "filterId": 2,
//                       "filterMappingId": 1,
//                       "filterName": "Hot"
//                   }
//               ],
//               "userRecTypeDetails": [],
//               "isCustomizable": false,
//               "isToppingsCustomizable": false,
//               "isVeg": true,
//               "stockQuantity": 92,
//               "minimumStock": 100,
//               "isGlobalPrice": false,
//               "discountDetails": [
//                   {
//                       "discountId": 1,
//                       "discountName": "summer offer",
//                       "amount": 0.000,
//                       "percentage": "6.50%",
//                       "isPercentage": true,
//                       "discountPrice": 80.000,
//                       "productDiscountMapId": 2
//                   }
//               ]
//           }
//       ]
//   }
//   ''';
//
//     try {
//       final data = json.decode(mockResponse);
//       if (data['statusCode'] == 200) {
//         final List<dynamic> productsData = data['products'];
//         _products = productsData.map<Product>((productJson) => Product.fromJson(productJson)).toList();
//       }
//     } catch (e) {
//       debugPrint("Error loading mock products: $e");
//     }
//
//     _isLoading = false;
//     notifyListeners();
//   }
//
// }
