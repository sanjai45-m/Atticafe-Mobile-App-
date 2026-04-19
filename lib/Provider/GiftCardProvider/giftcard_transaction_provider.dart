import 'dart:convert';

import '../../Model/GiftcardModel/get_giftcard_transaction_model.dart';
import '../../UrlConfig/jwt.dart';
import '../../app_imports.dart';
import 'package:http/http.dart' as http;

class GiftcardTransactionProvider with ChangeNotifier {
  List<GiftCardTransactionModel> giftcardtransaction = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> giftcardTransaction(int customerGiftCardDetailsId) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/GiftCard/GetAllGiftCardTransaction/$customerGiftCardDetailsId");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final giftCardsData = data['trasactions'];
        if (giftCardsData != null && giftCardsData is List) {
          giftcardtransaction = giftCardsData
              .map((item) => GiftCardTransactionModel.fromJson(item))
              .toList();
        } else {
          giftcardtransaction = [];
        }
      } else {
        throw Exception('Failed to load Gift card Details By Customer Id $customerGiftCardDetailsId');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Gift card Details By Customer Id $customerGiftCardDetailsId');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}