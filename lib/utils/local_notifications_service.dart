import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationsService {
  static LocalNotificationsService? _instance;
  late GlobalKey<NavigatorState> navigatorKey;
  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  int _id = 0;

  // ||.. private constructor ..||
  LocalNotificationsService._() {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  }

  // ||.. singleton pattern ..||
  static LocalNotificationsService? get instance {
    if (_instance != null) return _instance;
    return _instance = LocalNotificationsService._();
  }

  //init.
  Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
    this.navigatorKey = navigatorKey;
    await _initLocalNotifications();
  }

  // local notifications init.
  Future<void> _initLocalNotifications() async {
    try {
      // initialise the plugin. app_icon needs to be a added as a drawable resource to the Android head project
      var initializationSettingsAndroid =
          const AndroidInitializationSettings('@mipmap/ic_launcher');
      var initializationSettingsIOS = const DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      var initializationSettings = InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS);
      await _flutterLocalNotificationsPlugin.initialize(initializationSettings,
          onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse);
    } catch (err) {
      log('Error in _initLocalNotifications()');
    }
  }

  void _onDidReceiveNotificationResponse(
      NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;
    if (payload != null) {
      Map<String, dynamic> data = jsonDecode(payload) as Map<String, dynamic>;

      debugPrint('notification payload: $payload');
    }
  }

  // show notification.
  void showNotification(String title, String message,
      {required String payload}) {
    _flutterLocalNotificationsPlugin.show(
      ++_id,
      title,
      message,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'daewaqrId',
          'daewaqr',
          //'this is for app notifications.',
          enableVibration: true,
          importance: Importance.max,
          priority: Priority.max,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          categoryIdentifier: 'plainCategory',
        ),
      ),
      payload: payload,
    );
  }
}
