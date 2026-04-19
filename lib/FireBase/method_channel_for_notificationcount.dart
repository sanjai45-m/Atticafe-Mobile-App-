import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class NotificationHelper extends ChangeNotifier {
  static const _channel = MethodChannel('com.example/notifications');
   int notecount =0;
   Future<int> getActiveNotificationCount() async {
    try {
      final int count = await _channel.invokeMethod<int>('getActiveNotificationCount') ?? 0;
      notecount=count;
      return count;
    } catch (e) {
      throw Exception('Error fetching notification count: $e');
      return 0;
    }finally{
      notifyListeners();
    }
  }

  Future<void> clearAllNotifications() async {
    try {
      await _channel.invokeMethod('clearAllNotifications');
      notecount = 0;
      notifyListeners();
    } catch (e) {
      throw Exception('Error clearing notifications: $e');
    }
  }

}
