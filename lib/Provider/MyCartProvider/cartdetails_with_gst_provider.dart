import 'dart:convert';
import 'package:atticafe/UrlConfig/jwt.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/MyCartModel/mycart_details_model.dart';
import '../../UrlConfig/baseurl.dart';

class Getallmycartdetailsprovider with ChangeNotifier {
  List<Cart> getcartdetails = [];
  String value="";
  Stores? storeDetails;
  CartBillDetails? cartBillDetails;
  bool isLoading = false;
  bool isInitialLoading = false;

  Future<String> FetchMyCartDetails(int customerId, int storeId, {bool isInitial = false}) async {
    if (isInitial) {
      isInitialLoading = true;
      notifyListeners();
    }

    if (isInitial) {
      value = "no data";
    }



    final headers = await jwtTokenAuthorise.getHeaders();
    final url = Uri.parse("${Baseurl.Apiurl}api/AddToCart/GetCartWithGSTDetails/$customerId/$storeId");

    try {
      final response = await http.get(url, headers: headers);
      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        value = "data";

        final cartDetailsList = data['cartDetails']['cartDetails'] as List;
        getcartdetails = cartDetailsList.map((item) => Cart.fromJson(item)).toList();
        storeDetails = Stores.fromJson(data['cartDetails']['store']);
        cartBillDetails = CartBillDetails.fromJson(data['cartDetails']['cartBillDetails']);

      } else {
        value = "no data";
        throw Exception(data['message'] ?? 'Failed to load My Cart Details');
      }
    } catch (error) {
      value = "no data";

    }

    if (isInitial) {
      isInitialLoading = false;
    }

    notifyListeners();
    return value;
  }
}

