import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:app_settings/app_settings.dart';

class LocationToggleTile extends StatefulWidget {
  const LocationToggleTile({super.key});

  @override
  State<LocationToggleTile> createState() => _LocationToggleTileState();
}

class _LocationToggleTileState extends State<LocationToggleTile> with WidgetsBindingObserver {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();
  bool _locationEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadLocationSetting();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _checkLocationPermission();
    }
  }

  Future<void> _loadLocationSetting() async {
    String? value = await secureStorage.read(key: 'location');
    if (value != null) {
      setState(() {
        _locationEnabled = value == 'true';
      });
    } else {
      _checkLocationPermission();
    }
  }

  Future<void> _checkLocationPermission() async {
    final status = await Permission.location.status;

    setState(() {
      _locationEnabled = status.isGranted;
    });
  }

  void _handleLocationToggle(bool value) async {
    if (value) {
      final status = await Permission.location.request();
      if (status.isGranted) {
        await secureStorage.write(key: 'location', value: 'true');
        setState(() {
          _locationEnabled = true;
        });
      }
    } else {
      await AppSettings.openAppSettings(type: AppSettingsType.settings);

    }
  }


  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context).size;
    final width = mediaQuery.width;
    final height = mediaQuery.height;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mediaQuery.width * 0.04),
      child: Row(
        children: [
          const Text("Location"),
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
                  value: _locationEnabled,
                  onChanged: _handleLocationToggle,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
              ),
            ),
          ),
        ],
      ),
    );;
  }
}
