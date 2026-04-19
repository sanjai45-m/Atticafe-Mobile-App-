import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class WalletTransactionService {
  Future<bool> processWalletTransaction({
    required String amount,
    required String transactionType,
    required String transactionReference,
    required String performedBy,
  }) async {
    final String customerId = Commonmethod.CustomerId;
    final String storeId = Commonmethod.storeidvalue.toString();
    try {
      final headers = await jwtTokenAuthorise.getHeaders();

      final uri = Uri.parse('${Baseurl.Apiurl}api/Wallet/ProcessWalletTransaction');

      final body = json.encode({
        "customerId": customerId,
        "amount": amount,
        "transactionType": transactionType,
        "transactionReference": transactionReference,
        "performedBy": performedBy,
        "StoreId" : storeId
      });

      final response = await http.post(
        uri,
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: body,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        // Check if the API returns a success flag in response
        if (responseData['isSuccess'] != null) {
          return responseData['isSuccess'] as bool;
        }
        return true; // Assume success if no explicit flag
      } else {
        // Handle API-specific error messages
        final errorMessage = responseData['message'] ??
            'Failed to process transaction (Status: ${response.statusCode})';
        throw Exception(errorMessage);
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } on FormatException catch (e) {
      throw Exception('Invalid response format: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: ${e.toString()}');
    }
  }
}