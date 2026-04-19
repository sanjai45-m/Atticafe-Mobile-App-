// transaction_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class TransactionApiService {
  Future<List<dynamic>> fetchTransactions() async {
    final String customerId = Commonmethod.CustomerId;
    try {
      final headers = await jwtTokenAuthorise.getHeaders();

      final uri = Uri.parse('${Baseurl.Apiurl}api/Wallet/GetWalletTransactionHistory')
          .replace(queryParameters: {
        'customerId': customerId,
      });


      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        if (decoded is Map<String, dynamic> && decoded.containsKey('transactions')) {
          return decoded['transactions'] as List<dynamic>;
        } else {
          throw Exception('Unexpected response structure');
        }
      } else {
        throw Exception(
          'Failed to load transactions. Status code: ${response.statusCode}. Response: ${response.body}',
        );
      }
    } catch (e) {

      throw Exception('Failed to connect to the server: $e');
    }
  }
}
