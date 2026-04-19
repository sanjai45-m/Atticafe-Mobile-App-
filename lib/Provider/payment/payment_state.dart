import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app_imports.dart';

class PaymentState with ChangeNotifier {
  bool _isPaymentInProgress = false;

  bool get isPaymentInProgress => _isPaymentInProgress;

  Future<void> setPaymentInProgress(bool value) async {
    _isPaymentInProgress = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPaymentInProgress', value);
  }

  Future<void> loadPaymentState() async {
    final prefs = await SharedPreferences.getInstance();
    _isPaymentInProgress = prefs.getBool('isPaymentInProgress') ?? false;
    notifyListeners();

  }

}