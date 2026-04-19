import 'dart:io';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseInitialize {
  bool _isNotificationPageOpen = false;
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final FirebaseMessaging _firebaseInstance = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =

  FlutterLocalNotificationsPlugin();
  FirebaseInitialize() {
    _initialize();
  }

  Future<void> _initialize() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (Platform.isIOS) {
        return;
      }

      if (message.notification != null) {
        _showNotification(message);
      }
    });

    String? token = await _firebaseInstance.getToken();
    Commonmethod.firetoken = token ?? "";

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin =

    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid,iOS: initializationSettingsDarwin,);
    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && !_isNotificationPageOpen) {
          _isNotificationPageOpen = true;
          navigatorKey.currentState?.pushNamed('/notifications').then((_) {
            _isNotificationPageOpen = false;
          });
        }

      },


    );
    if (Platform.isIOS) {
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (!_isNotificationPageOpen) {
        _isNotificationPageOpen = true;
        navigatorKey.currentState?.pushNamed('/notifications').then((_) {
          _isNotificationPageOpen = false;
        });
      }
    });
  }

  Future<void> _showNotification(RemoteMessage message) async {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'default_channel_id',
      'Default Channel',
      channelDescription: 'Channel for default notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    final DarwinNotificationDetails iOSPlatformChannelSpecifics =
    const DarwinNotificationDetails();
    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,iOS: iOSPlatformChannelSpecifics,
    );
    // Show the notification
    await _localNotificationsPlugin.show(
        message.notification.hashCode, // Unique ID
        message.notification?.title,
        message.notification?.body,
        platformChannelSpecifics,
        payload: 'notifications');

  }
}