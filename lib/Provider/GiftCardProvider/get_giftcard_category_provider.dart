import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Model/GiftcardModel/giftcard_category_model.dart';
import '../../UrlConfig/jwt.dart';
import '../../app_imports.dart';

class GetGiftcardCategoryProvider with ChangeNotifier {
  List<GiftCardCategoryModel> getallgiftcardcategory = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> getGiftcardCategory() async {
    const url = "${Baseurl.Apiurl}api/GiftCardCategory/GetAllGiftCardCategory";
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        getallgiftcardcategory = (data['giftCardCategory'] as List)
            .map((item) => GiftCardCategoryModel.fromJson(item)).toList();
      } else {
        throw Exception(data['message']??'Failed to load Gift card Category');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Gift card Category.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}