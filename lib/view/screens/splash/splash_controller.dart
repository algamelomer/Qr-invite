import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:invite_app/models/api_response.dart';
import 'package:invite_app/models/init_data_model.dart';
import 'package:invite_app/utils/Api_Service.dart';
import 'package:invite_app/utils/adjust_tokens.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:invite_app/utils/firebase_messaging_service.dart';
import 'package:invite_app/utils/get_storage.dart';
import 'package:invite_app/utils/local_notifications_service.dart';
import 'package:invite_app/utils/shared_variables.dart';
import 'package:invite_app/view/dialogs/message_dialog.dart';
import 'package:invite_app/view/screens/bottom_navigation_screens/bottom_navigation_screen.dart';
import 'package:invite_app/view/screens/intro_screen.dart';
import 'package:adjust_sdk/adjust.dart';
import 'package:adjust_sdk/adjust_config.dart';

class SplashController extends GetxController {
  GetStorageUtil getStorageUtil = GetStorageUtil();
  ApiServices apiServices = ApiServices();

  @override
  void onInit() async {
    log("SplashController: OnInit()");
    super.onInit();
  }

  @override
  void onReady() {
    initialize();
    super.onReady();
  }

  void initialize() async {
    try {
      GlobalKey<NavigatorState> globalKey =
          GetIt.instance<GlobalKey<NavigatorState>>();
      LocalNotificationsService.instance!.init(globalKey);
      FirebaseMessagingService.instance!.init(globalKey);
      _requestLocationPermission();
      initAdjust();
      ApiResponse response = await apiServices.getInitData();
      InitDataModel initDataModel = response.data;
      authMode = initDataModel.authMode;
      if (getStorageUtil.isLogin() || !getStorageUtil.getIsFirstTimeOpenApp()) {
        Get.offAll(() => BottomNavigationScreen());
      } else {
        Get.offAll(() => const IntroScreen());
      }
    } on Exception catch (err) {
      log("initialize $err");
      Get.dialog(
        MessageDialog(
          message: 'generalErrorMessage',
        ),
      );
    }
  }

  Future<void> getFCMToken() async {
    String? fcmToken = await FirebaseMessaging.instance.getToken();
    log("FCM Token: $fcmToken");
    if (fcmToken != null) {
      GetStorageUtil getStorageUtil = GetStorageUtil();
      getStorageUtil.setFcmToken(fcmToken);
    }
  }

  Future<void> _requestLocationPermission() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // Test if location services are enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high, // Set the desired accuracy here
          timeLimit: Duration(seconds: 3),
        ),
      );
      userLat = position.latitude;
      userLng = position.longitude;
    } catch (err) {
      Position? location = await Geolocator.getLastKnownPosition();
      if (location != null) {
        userLat = location.latitude;
        userLng = location.longitude;
      }
    }
  }

  initAdjust() {
    AdjustConfig config =
        AdjustConfig(AdjustTokens.appToken, AdjustEnvironment.production);
    //AdjustConfig(AdjustTokens.appToken, AdjustEnvironment.sandbox);
    config.logLevel = AdjustLogLevel.verbose; // enable all logs
    config.deferredDeeplinkCallback = (String? uri) {
      debugPrint('[Adjust]: Received deferred deeplink: ${uri!}');
    };
    config.isCoppaComplianceEnabled = true;
    Adjust.initSdk(config);
  }
}
