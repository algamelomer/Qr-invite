import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:flutter_clickpay_bridge/BaseBillingShippingInfo.dart';
import 'package:flutter_clickpay_bridge/IOSThemeConfiguration.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkApms.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkConfigurationDetails.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkLocale.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkTokenFormat.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkTokeniseType.dart';
import 'package:flutter_clickpay_bridge/flutter_clickpay_bridge.dart';
import 'package:get/get.dart' hide MultipartFile;
import 'package:invite_app/models/api_response.dart';
import 'package:invite_app/models/invitation_item_model.dart';
import 'package:invite_app/models/user_private_invitation_model.dart';
import 'package:invite_app/models/user.dart';
import 'package:invite_app/utils/Api_Service.dart';
import 'package:invite_app/utils/get_storage.dart';
import 'package:invite_app/view/dialogs/message_dialog.dart';
import 'package:uuid/uuid.dart';

class PrivatePackagesController extends GetxController {
  GetStorageUtil getStorageUtil = GetStorageUtil();
  List<InvitationItemModel> privateInvitations = [];
  List<UserPrivateInvitationModel> userPrivateInvitations = [];

  ApiServices apiServices = ApiServices();
  bool loading = false;

  @override
  void onInit() async {
    log("PrivatePackagesController: OnInit()");
    initData();
    super.onInit();
  }

  initData() async {
    loading = true;
    update();
    await getPrivateInvitationTypes();
    await getUserPrivateInvitations();
    loading = false;
    update();
  }

  bool isSubscribed(int id) {
    for (var element in userPrivateInvitations) {
      if (element.invitation.id == id && element.expiration.status) {
        return true;
      }
    }
    return false;
  }

  Future<void> getPrivateInvitationTypes() async {
    try {
      ApiResponse response = await apiServices.getPrivateInvitations();
      privateInvitations = response.data;
      log("Private Invitations Length: ${privateInvitations.length}");
    } on Exception catch (err) {
      log("getPrivateInvitationTypes $err");
    }
  }

  Future<void> getUserPrivateInvitations() async {
    try {
      ApiResponse response = await apiServices.getUserPrivateInvitations();
      userPrivateInvitations = response.data;
      log("User Private Invitations Length: ${userPrivateInvitations.length}");
    } on Exception catch (err) {
      log("getUserPrivateInvitations $err");
    }
  }

  PaymentSdkConfigurationDetails generateClickPayConfig() {
    User user = getStorageUtil.getUser();
    var billingDetails = BillingDetails(
      user.name ?? "",
      user.email ?? "",
      user.phone ?? "",
      user.name ?? "",
      "sa",
      "Saudi Arabia",
      "Saudi Arabia",
      "12345",
    );
    List<PaymentSdkAPms> apms = [];
    apms.add(PaymentSdkAPms.KNET_DEBIT);
    apms.add(PaymentSdkAPms.APPLE_PAY);
    var configuration = PaymentSdkConfigurationDetails(
      profileId: "45415",
      serverKey: "STJNMBD6D9-JJZNN2MJMW-ZDMJ9GLRLD",
      clientKey: "CBKMTN-NKV766-9QQMN6-MD7PQP",
      cartDescription: "PrivatePackageFees".tr,
      merchantName: "دعوة QR",
      screentTitle: "PrivatePackageFees".tr,
      billingDetails: billingDetails,
      forceShippingInfo: false,
      currencyCode: "SAR",
      merchantCountryCode: "SA",
      alternativePaymentMethods: apms,
      locale: PaymentSdkLocale.AR,
      tokeniseType: PaymentSdkTokeniseType.USER_OPTIONAL,
      tokenFormat: PaymentSdkTokenFormat.Hex32Format,
      linkBillingNameWithCardHolderName: true,
      merchantApplePayIndentifier: "merchant.clickpay.app",
      simplifyApplePayValidation: true,
    );

    return configuration;
  }

  Future<void> clickPayCreditCard(PaymentSdkConfigurationDetails config) async {
    FlutterPaymentSdkBridge.startCardPayment(config, (event) async {
      var data = event["data"];
      if (event["status"] == "success" && event["data"]['isSuccess']) {
        log("Payment Success: $event");
        await recordPaymentStatus({
          "data": {
            "payment_uuid": config.cartId,
            "id_payment": data['transactionReference'],
            "message": "success",
            "status": 200,
            "payment_return_response": jsonEncode(data),
          },
          "status": 200
        });
        initData();
      } else {
        log("Payment Error: $event");
        Get.dialog(MessageDialog(message: 'paymentFailedMessage'.tr));
        await recordPaymentStatus({
          "data": {
            "payment_uuid": config.cartId,
            "message": "fail",
            "status": 400,
            "payment_return_response": jsonEncode(data),
          },
          "status": 400
        });
      }
    });
  }

  Future<void> clickPayApplePay(PaymentSdkConfigurationDetails config) async {
    var theme = IOSThemeConfigurations();
    theme.secondaryColor = "000000";
    theme.buttonColor = "000000";
    theme.inputsCornerRadius = 10;
    config.iOSThemeConfigurations = theme;
    FlutterPaymentSdkBridge.startApplePayPayment(config, (event) async {
      var data = event["data"];
      if (event["status"] == "success" && event["data"]['isSuccess']) {
        log("Payment Success: $event");
        // Record Success
        await recordPaymentStatus({
          "data": {
            "payment_uuid": config.cartId,
            "id_payment": data['transactionReference'],
            "message": "success",
            "status": 200,
            "payment_return_response": jsonEncode(data),
          },
          "status": 200
        });
        initData();
      } else {
        log("Payment Error: $event");
        Get.dialog(MessageDialog(message: 'paymentFailedMessage'.tr));
        await recordPaymentStatus({
          "data": {
            "payment_uuid": config.cartId,
            "message": "fail",
            "status": 400,
            "payment_return_response": jsonEncode(data),
          },
          "status": 400
        });
      }
    });
  }

  payOrderCredit(InvitationItemModel item) async {
    // Generate UUID and Call API to register data with UUID
    String uuid = getUUID();
    bool isPaymentInitiated = await initializePrivatePayment(uuid, item);
    log("Payment Initiation Status: $isPaymentInitiated");
    if (isPaymentInitiated) {
      PaymentSdkConfigurationDetails config = generateClickPayConfig();
      config.cartId = uuid;
      config.amount = double.tryParse(item.prise);
      // Pay using payclick
      clickPayCreditCard(config);
    }
  }

  payOrderApplePay(InvitationItemModel item) async {
    // Generate UUID and Call API to register data with UUID
    String uuid = getUUID();
    bool isPaymentInitiated = await initializePrivatePayment(uuid, item);
    log("Payment Initiation Status: $isPaymentInitiated");
    if (isPaymentInitiated) {
      PaymentSdkConfigurationDetails config = generateClickPayConfig();
      config.cartId = uuid;
      config.amount = double.tryParse(item.prise);
      // Pay using payclick
      clickPayApplePay(config);
    }
  }

  String getUUID() {
    return const Uuid().v1();
  }

  Future<bool> initializePrivatePayment(
      String uuid, InvitationItemModel item) async {
    try {
      Map<String, dynamic> data = {
        'invitation_id': item.id.toString(),
        'total_price': item.prise,
        'payment_uuid': uuid,
      };
      ApiResponse response = await apiServices.initializePrivatePayment(data);

      if (response.code == 200) {
        return true;
      } else {
        Get.snackbar("", 'generalErrorMessage'.tr);
        return false;
      }
    } catch (err) {
      log("Error: initializePayment() $err");
      return false;
    }
  }

  Future<void> recordPaymentStatus(Map<String, dynamic> data) async {
    try {
      await apiServices.onPaymentCompleted(data);
    } catch (err) {
      log("Error: recordPaymentStatus() $err");
    }
  }
}
