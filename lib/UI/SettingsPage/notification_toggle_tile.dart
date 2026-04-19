import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:app_settings/app_settings.dart';

  class NotificationToggleTile extends StatefulWidget {
    const NotificationToggleTile({super.key});

    @override
    State<NotificationToggleTile> createState() => _NotificationToggleTileState();
  }

  class _NotificationToggleTileState extends State<NotificationToggleTile> with WidgetsBindingObserver {
    final FlutterSecureStorage secureStorage = FlutterSecureStorage();
    bool _notificationEnabled = false;

    @override
    void initState() {
      super.initState();
      WidgetsBinding.instance.addObserver(this);
      _loadNotificationSetting();
    }

    @override
    void dispose() {
      WidgetsBinding.instance.removeObserver(this);
      super.dispose();
    }

    @override
    void didChangeAppLifecycleState(AppLifecycleState state) {
      if (state == AppLifecycleState.resumed && mounted) {
        _checkNotificationPermission();
      }
    }


    Future<void> _loadNotificationSetting() async {
      String? value = await secureStorage.read(key: 'notification_enabled');
      if (value != null) {
        setState(() {
          _notificationEnabled = value == 'true';
        });
      } else {
        _checkNotificationPermission();
      }
    }

    Future<void> _checkNotificationPermission() async {
      final status = await Permission.notification.status;
      setState(() {
        _notificationEnabled = status.isGranted;
      });
    }
    void _handleNotificationToggle(bool value) async {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
    }


    @override
    Widget build(BuildContext context) {
      final mediaQuery = MediaQuery.of(context).size;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.04),
        child: Row(
          children: [
            const Text("Notifications"),
            const Spacer(),
            Transform.scale(
              scale: 0.7,
              child: Material(
                type: MaterialType.transparency,
                child: SwitchTheme(
                  data: SwitchThemeData(
                    thumbColor: MaterialStateProperty.all(Colors.white),
                    trackColor: MaterialStateProperty.resolveWith<Color>((states) {
                      return states.contains(MaterialState.selected)
                          ? const Color(0xFFF36D27)
                          : const Color(0xFFF2F4F7);
                    }),
                    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                    trackOutlineWidth: WidgetStateProperty.all(0.0),
                  ),
                  child: Switch(
                    value: _notificationEnabled,
                    onChanged: _handleNotificationToggle,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
