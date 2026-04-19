import 'dart:developer';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class jwtTokenAuthorise {
  static Future<Map<String, String>> getHeaders() async {
    final secureStorage = FlutterSecureStorage();

    String? token = await secureStorage.read(key: "jwtToken");

    if (token == null) {

      throw Exception('No JWT token found');
    }

    String decodedToken = Uri.decodeComponent(token);

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $decodedToken',
    };
  }
}