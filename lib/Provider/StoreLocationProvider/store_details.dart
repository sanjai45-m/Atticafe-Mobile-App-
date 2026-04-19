// import 'dart:convert';
// import 'package:atticafe/UrlConfig/jwt.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import '../../Model/Store.dart';
//
//
// class StoreProvider with ChangeNotifier {
//   List<Store> _stores = [];
//   bool _isLoading = false;
//
//   List<Store> get stores => _stores;
//   bool get isLoading => _isLoading;
//
//   Future<void> fetchStores() async {
//     const url = "https://atticafebackend.aastratech.com/api/Store/GetAllStores";
//
//     _isLoading = true;
//     notifyListeners();
//
//     final headers = await jwtTokenAuthorise.getHeaders();
//     try {
//       final response = await http.get(Uri.parse(url),headers: headers);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['statusCode'] == 200) {
//           _stores = (data['stores'] as List)
//               .map((store) => Store.fromJson(store))
//               .toList();
//         }
//       } else {
//         print("Failed to fetch data: ${response.body}");
//       }
//     } catch (error) {
//       print("Error fetching stores: $error");
//     }
//
//     _isLoading = false;
//     notifyListeners();
//   }
// }
