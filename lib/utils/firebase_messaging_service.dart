import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'get_storage.dart';
import 'local_notifications_service.dart';

class FirebaseMessagingService {
  static FirebaseMessagingService? _instance;
  late FirebaseMessaging _fcm;
  LocalNotificationsService? _localNotificationsService;
  late GlobalKey<NavigatorState> navigatorKey;
  late final GetStorageUtil _getStorageUtil;

  FirebaseMessagingService._() {
    _fcm = FirebaseMessaging.instance;
    _localNotificationsService = LocalNotificationsService.instance;
    _getStorageUtil = GetStorageUtil();
  }

  // ||.. singleton pattern ..||
  static FirebaseMessagingService? get instance {
    if (_instance != null) return _instance;
    return _instance = FirebaseMessagingService._();
  }

  Future<String?> getToken() async {
    return _fcm.getToken();
  }

  Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
    try {
      this.navigatorKey = navigatorKey;
      _fcm.requestPermission();
      var fcmToken = await getToken(); ////"ASD12321323"; //

      print(' token init $fcmToken');
      _getStorageUtil.setFcmToken(fcmToken ?? '');
      print(' token init get : ${_getStorageUtil.getFcmToken()}');

      FirebaseMessaging.instance.getInitialMessage().then((message) async {
        if (message != null) {
          print(message.data);
        }
      });
      FirebaseMessaging.onMessage.listen((event) {
        print("onMessage: ${event.data} ${event.notification!.body}");
        _localNotificationsService!.showNotification(
          event.notification!.title!,
          event.notification!.body!,
          payload: jsonEncode(event.data),
        );
      });
      FirebaseMessaging.onMessageOpenedApp.listen((event) {
        print("onLaunch: $event");
      });
    } catch (err) {
      log('Error in init FirebaseMessaging');
    }
  }
}
