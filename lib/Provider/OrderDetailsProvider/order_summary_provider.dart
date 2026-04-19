import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../UrlConfig/baseurl.dart';
import '../../../UrlConfig/jwt.dart';
import '../../Model/OrderDetailsModel/order_summary_model.dart';

class GetOrderSummaryprovider with ChangeNotifier {
  List<Ordersummarymodel> getordersummary= [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> FetchOrderSummaryDetails(int Customerid,int Orderid) async {
    final url = "${Baseurl.Apiurl}api/Order/GetOrdersSummaryByCustomerId/$Customerid/$Orderid";
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        getordersummary = (data['orders'] as List)
            .map((item) => Ordersummarymodel.fromJson(item))
            .toList();
      } else {
        throw Exception(data['message']??'Failed to load Order Summary details');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Order Summary details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}