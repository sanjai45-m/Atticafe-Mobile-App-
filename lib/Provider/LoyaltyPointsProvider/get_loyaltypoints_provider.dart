import 'dart:convert';
import '../../Model/LoyaltyPointModel/get_loyaltypoint_model.dart';
import '../../UrlConfig/jwt.dart';
import '../../app_imports.dart';
import 'package:http/http.dart' as http;

class GetLoyaltypointsProvider with ChangeNotifier {
  List<GetLoyaltyPointModel> getloyaltypoints = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Future<void> getLoyaltypoints(int customerId) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/CustomerLoyaltyPoint/GetCustomerLoyaltyPointByCustomerId/$customerId");
      final response = await http.get(url, headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final loyaltyPointData = data['loyaltyPoint'];
        if (loyaltyPointData != null) {
          final points = GetLoyaltyPointModel.fromJson(loyaltyPointData);
          getloyaltypoints = [points];
        } else {
          getloyaltypoints = [];
        }
      } else {
        throw Exception('Failed to load Loyalty point Details for customer $customerId');
      }
    } catch (error) {
      throw Exception(
          'An error occurred while fetching Loyalty point Details for customer $customerId.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}