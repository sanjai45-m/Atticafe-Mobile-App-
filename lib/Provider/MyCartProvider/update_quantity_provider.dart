import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class Updatequantityapiprovider with ChangeNotifier {
  List<dynamic> updatecartquantity = [];

  Future<bool> UpdateCartQuantity(int cartProductMapId,int quantity,BuildContext context) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/AddToCart/UpdateMyCartQuantity/$cartProductMapId/$quantity");
      final headers = await jwtTokenAuthorise.getHeaders();

      var response = await http.post(
        url,
        headers: headers,
      );
      var responseBody = json.decode(response.body);

      if ( response.statusCode == 200) {
        updatecartquantity.add(responseBody);
        notifyListeners();
        return true;
      } else {
        ToastService.showError(context,responseBody['message'] ??'');
        return false;
      }
    } catch (e) {
      ToastService.showError(context,'An error occurred while Updating Cart Quantity');
      return false;
    }
  }
}