import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class WalletApiService {
  Future<Map<String, dynamic>> fetchWalletDetails() async {
    final String customerIds = Commonmethod.CustomerId;
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final uri = Uri.parse('${Baseurl.Apiurl}api/Wallet/GetWalletCardDetails')
          .replace(queryParameters: {
        'customerId': customerIds,
      });
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
            'Failed to load wallet details. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to the server: $e');
    }
  }
}
