import 'dart:convert';
import '../../UrlConfig/jwt.dart';
import '../../app_imports.dart';
import 'package:http/http.dart' as http;

class GetRazorpayKey with ChangeNotifier {
  bool isLoading = false;
  String? razorpayKey;
  String? razorpaykeysecret;

  Future<void> fetchRazorpayKey(BuildContext context) async {
    isLoading = true;
    notifyListeners();
    final url = Uri.parse("${Baseurl.Apiurl}api/Payment/GetKey");
    final headers = await jwtTokenAuthorise.getHeaders();
    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        razorpayKey = data['key'];
        razorpaykeysecret = data['secret'];

        if (razorpayKey == null || razorpayKey!.trim().isEmpty) {
          razorpayKey = 'rzp_live_LhRuuuRJRTuDGV';
        }
      }else {
        throw Exception('Error: Unexpected status code ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching Razorpay key: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}