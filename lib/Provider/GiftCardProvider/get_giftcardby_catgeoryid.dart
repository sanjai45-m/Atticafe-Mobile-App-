import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/GiftcardModel/get_giftcardbyid_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetGiftcardbyCatgeoryidProvider with ChangeNotifier {
  List<GetGiftCardModel> getgiftcardbyid = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> getGiftcardbyCatgeoryid(int GiftCardCategoryId,{bool filterForWallet = false}) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/GiftCard/GetAllGiftCardsByCategoryId/$GiftCardCategoryId");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final giftCardsData = data['giftCards'];
        if (giftCardsData != null && giftCardsData is List) {
          getgiftcardbyid = giftCardsData
              .map((item) => GetGiftCardModel.fromJson(item))
              .toList();
          if (filterForWallet) {
            getgiftcardbyid = getgiftcardbyid
                .where((card) => card.isOwnUsage == true )
                .toList();
          }
        } else {
          getgiftcardbyid = [];
        }
      } else {
        throw Exception('Failed to load Gift card Details By Category Id $GiftCardCategoryId');
      }

    } catch (error) {
      throw Exception('An error occurred while fetching Gift card Details By Category Id $GiftCardCategoryId');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

