import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Model/DigitalMarketingModel/getall_digitalmarketing_model.dart';
import '../../UrlConfig/jwt.dart';
import '../../app_imports.dart';

class GetallDigitalmarketingProvider with ChangeNotifier {
  List<GetDigitalMarketingModel> getalldigitalmarketing = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchAllDigitalMarketing() async {
    const url = "${Baseurl.Apiurl}api/DigitalMarketing/GetAllDigitalMarketing";
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        getalldigitalmarketing = (data['digitalMarketing'] as List)
            .map((item) => GetDigitalMarketingModel.fromJson(item))
            .toList();
      } else {
        throw Exception(data['message']??'Failed to load Digital Marketing details');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Digital Marketing details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}