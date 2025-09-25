import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:adjust_sdk/adjust.dart';
import 'package:adjust_sdk/adjust_event.dart';
import 'package:dio/dio.dart';
import 'package:flutter_clickpay_bridge/BaseBillingShippingInfo.dart';
import 'package:flutter_clickpay_bridge/IOSThemeConfiguration.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkApms.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkConfigurationDetails.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkLocale.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkTokenFormat.dart';
import 'package:flutter_clickpay_bridge/PaymentSdkTokeniseType.dart';
import 'package:flutter_clickpay_bridge/flutter_clickpay_bridge.dart';
import 'package:get/get.dart' hide MultipartFile;
import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:invite_app/models/name_view_setting_model.dart';
import 'package:invite_app/models/user.dart';
import 'package:invite_app/utils/adjust_tokens.dart';
import 'package:uuid/uuid.dart';
import '../models/api_response.dart';
import '../models/payment_response.dart';
import '../models/user_invitation_model.dart';
import '../utils/Api_Service.dart';
import '../utils/enums.dart';
import '../utils/get_storage.dart';
import '../utils/helpers.dart';
import '../models/contact_model.dart';
import '../models/invitation_item_model.dart';
import '../view/dialogs/message_dialog.dart';
import '../view/screens/message_screen.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

class InvitationProvider with ChangeNotifier {
  late PageController controller;
  late List<String> titels;
  late List<ContactModel> contacts;
  late int index;
  late int _paymentMethod;
  File? file;
  String? inviteName;
  late final InvitationMode invitationMode;
  final InvitationItemModel itemModel;
  bool _isBtnEnabled = false;
  bool loading = false;
  late final ApiServices apiServices;
  late final GetStorageUtil _getStorageUtil;
  BuildContext context;
  UserInvitation? userInvitation;
  PaymentResponse? paymentResponse;
  int? privateInvitationId;
  late GlobalKey<FormState> formkey;
  late final TextEditingController inviteNameTextController;
  late final TextEditingController invitationDateController;
  late final TextEditingController invitationTimeController;
  late final TextEditingController contactNameTextController;
  late final TextEditingController contactPhoneTextController;
  late final TextEditingController contactNoteTextController;
  late User user;
  // This attributes are used for the invitation type (standard or opening)
  String invitationType = 'standard';
  // For linear progress indicator
  bool isLoading = false;
  double progress = 0.0;
  Timer? timer;
  NameViewSettings? nameSetting;
  bool openingInvitation;

  InvitationProvider({
    required this.itemModel,
    required this.context,
    this.userInvitation,
    this.invitationMode = InvitationMode.create,
    this.privateInvitationId,
    this.openingInvitation = false,
  }) {
    apiServices = ApiServices();
    formkey = GlobalKey<FormState>();
    inviteNameTextController = TextEditingController();
    invitationDateController = TextEditingController();
    invitationTimeController = TextEditingController();
    contactNameTextController = TextEditingController();
    contactPhoneTextController = TextEditingController();
    contactNoteTextController = TextEditingController();
    _getStorageUtil = GetStorageUtil();
    user = _getStorageUtil.getUser();
    index = invitationMode == InvitationMode.create ? 0 : 1;
    _paymentMethod = 0;
    controller = PageController(
        initialPage: invitationMode == InvitationMode.create ? 0 : 1);
    titels = itemModel.maxDate == null
        ? openingInvitation
            ? [
                'UploadInvitation'.tr,
                'InvitationNameView'.tr,
                'AddPeople'.tr,
                'PayAndSend'.tr,
              ]
            : [
                'UploadInvitation'.tr,
                'AddPeople'.tr,
                'PayAndSend'.tr,
              ]
        : [
            'UploadInvitation'.tr,
            'AddPeople'.tr,
            'Send'.tr,
          ];
    contacts = [];
  }

  String getUUID() {
    return const Uuid().v1();
  }

  PaymentSdkConfigurationDetails generateClickPayConfig() {
    initLinearProgress();

    user = _getStorageUtil.getUser();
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
//     clickpay_profile_id=45162
// clickpay_server_key=SKJNMBD6GD-JKDBDBDHJ2-TNRLR699NT
// clickpay_currency=SAR
    var configuration = PaymentSdkConfigurationDetails(
      profileId: "45415",
      serverKey: "STJNMBD6D9-JJZNN2MJMW-ZDMJ9GLRLD",
      clientKey: "CBKMTN-NKV766-9QQMN6-MD7PQP",
      cartDescription: "InvitationFees".tr,
      merchantName: "دعوة QR",
      screentTitle: "InvitationFees".tr,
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
    hideLinearProgress();
    return configuration;
  }

  Future<void> clickPayCreditCard(PaymentSdkConfigurationDetails config) async {
    FlutterPaymentSdkBridge.startCardPayment(config, (event) async {
      var data = event["data"];
      if (event["status"] == "success" && event["data"]['isSuccess']) {
        log("Payment Success: $event");
        // Get.dialog(MessageDialog(message: 'PaymentSuccess'.tr));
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
        // Adjust Event of Purchase Here   CridetCard Pay
        AdjustEvent purchaseEvent = AdjustEvent(AdjustTokens.purchaseToken);
        purchaseEvent.setRevenue(config.amount ?? 0, 'SAR');
        Adjust.trackEvent(purchaseEvent);
        // Create Invitation
        await createInvitation();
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
        // Adjust Event of Purchase Here  Apple Pay
        AdjustEvent purchaseEvent = AdjustEvent(AdjustTokens.purchaseToken);
        purchaseEvent.setRevenue(config.amount ?? 0, 'SAR');
        Adjust.trackEvent(purchaseEvent);

        // Create Invitation
        await createInvitation();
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

  payOrderCredit() async {
    // Generate UUID and Call API to register data with UUID
    String uuid = getUUID();
    bool isPaymentInitiated = await initializePayment(uuid);
    log("Payment Initiation Status: $isPaymentInitiated");

    if (isPaymentInitiated) {
      PaymentSdkConfigurationDetails config = generateClickPayConfig();
      config.cartId = uuid;
      config.amount = contacts.length * (double.tryParse(itemModel.prise) ?? 0);
      // Pay using payclick
      clickPayCreditCard(config);
    }
  }

  PayFreeOrder() async {
    // Generate UUID and Call API to register data with UUID
    String uuid = getUUID();
    bool isPaymentInitiated = await initializePayment(uuid);
    if (isPaymentInitiated) {
      await recordPaymentStatus({
        "data": {
          "payment_uuid": uuid,
          "id_payment": uuid,
          "message": "success",
          "status": 200,
          "payment_return_response": '',
        },
        "status": 200
      });
      await createInvitation();
    }
  }

  fillInvitationData(UserInvitation invitationInformation) async {
    debugPrint('============ in call fillInvitationData()============');
    invitationDateController.text = invitationInformation.invitationDate!;
    String formattedTime =
        invitationInformation.invitationTime!.substring(0, 5);
    invitationTimeController.text = formattedTime;
    inviteName = invitationInformation.name!;
    final imageUrl = invitationInformation.invitationImage;
    file = await downloadImage(imageUrl);
    // invitationType = 'standard';
    invitationType = invitationInformation.invitationType ?? 'standard';
  }

  Future<File> downloadImage(String url) async {
    final dio = Dio();
    final dir = await getTemporaryDirectory();
    final String filePath = '${dir.path}/${url.split('/').last}';
    await dio.download(url, filePath);
    return File(filePath);
  }

  payOrderApplePay() async {
    // Generate UUID and Call API to register data with UUID
    String uuid = getUUID();
    bool isPaymentInitiated = await initializePayment(uuid);
    log("Payment Initiation Status: $isPaymentInitiated");
    if (isPaymentInitiated) {
      PaymentSdkConfigurationDetails config = generateClickPayConfig();
      config.cartId = uuid;
      config.amount = contacts.length * (double.tryParse(itemModel.prise) ?? 0);
      // Pay using payclick
      clickPayApplePay(config);
    }
  }

  getFormattedDateTime(DateTime date, String format) {
    return DateFormat(format,
            null) //, 'ar_SA' Get.locale?.languageCode == "ar" ? 'ar_SA' :
        .format(date);
  }

  int get paymentMethod => _paymentMethod;
  set paymentMethod(int index) {
    _paymentMethod = index;
    notifyListeners();
  }

  bool get isBtnEnabled => _isBtnEnabled;
  set isBtnEnabled(bool val) {
    _isBtnEnabled = val;
    notifyListeners();
  }

  void updateContactList(List<ContactModel> list) {
    contacts = [...list];
    if (openingInvitation) {
      if (index == 1 && contacts.isNotEmpty) {
        _isBtnEnabled = true;
      }
    } else {
      if (index == 0 && contacts.isNotEmpty) {
        _isBtnEnabled = true;
      }
    }
    notifyListeners();
  }

  void addPerson(
      {String? id, String? mobileNumber, String? name, String? note}) {
    if (mobileNumber != null &&
        mobileNumber.startsWith('966') &&
        mobileNumber.length > 3 &&
        mobileNumber.substring(3, 4) != '5') {
      openDialog(
          context,
          MessageDialog(
            message: 'ThisPhoneShoukdStartwith5'.tr,
          ));
      return;
    }
    if (contacts.any((element) {
      String lastNineStr1 = element.mobileNumber.length >= 9
          ? element.mobileNumber.substring(element.mobileNumber.length - 9)
          : element.mobileNumber;
      String? lastNineStr2 = mobileNumber!.length >= 9
          ? mobileNumber.substring(mobileNumber.length - 9)
          : mobileNumber;

      return lastNineStr1 == lastNineStr2;
    })) {
      openDialog(
          context,
          MessageDialog(
            message: 'ThisPhoneIsAlreadyUsed'.tr,
          ));
      contactPhoneTextController.clear();
      contactNameTextController.clear();
      contactNoteTextController.clear();
      return;
    }
    contacts.add(ContactModel(
      id: id ?? contacts.length.toString(),
      mobileNumber: mobileNumber ?? '',
      name: name ?? '',
      note: note ?? '',
    ));
    if (openingInvitation) {
      if (index == 2 && contacts.isNotEmpty) {
        _isBtnEnabled = true;
      }
    } else {
      if (index == 1 && contacts.isNotEmpty) {
        _isBtnEnabled = true;
      }
    }

    contactPhoneTextController.clear();
    contactNameTextController.clear();
    contactNoteTextController.clear();
    notifyListeners();
  }

  void removePerson(String id) {
    contacts.removeWhere((element) => element.id == id);
    if (openingInvitation) {
      if (index == 2 && contacts.isNotEmpty) {
        _isBtnEnabled = true;
      }
    } else {
      if (index == 1 && contacts.isNotEmpty) {
        _isBtnEnabled = true;
      }
    }
    notifyListeners();
  }

  void pickInvitationFile() async {
    file = await pickFile();
    if (file != null) {
      int sizeInBytes = file!.lengthSync();
      double sizeInMb = sizeInBytes / (1024 * 1024);
      if (sizeInMb > 15) {
        Get.dialog(
          MessageDialog(
            message: 'MaxFileSize'.tr,
          ),
        );
        removeInvitationFile();
        return;
      }
    }
    isUploadInvitationCompleted();
  }

  void isUploadInvitationCompleted() {
    isBtnEnabled = (inviteName != null && inviteName!.isNotEmpty) &&
        invitationDateController.text.isNotEmpty &&
        invitationTimeController.text.isNotEmpty &&
        file != null;
    notifyListeners();
  }

  void removeInvitationFile() async {
    file = null;
    isBtnEnabled = false;
    notifyListeners();
  }

  void moveTo(int index) {
    if (this.index == 0 && (file == null && userInvitation == null)) {
      return;
    } else if (this.index == 1) {
      _isBtnEnabled = true;
    } else if (this.index == 2 && index == 3 && contacts.isEmpty) {
      return;
    } else if (index == 2 && contacts.isEmpty) {
      _isBtnEnabled = false;
    } else if (this.index == 2 && index == 1 && index == 0) {
      _isBtnEnabled = true;
    }
    this.index = index;
    controller.jumpToPage(index);
    notifyListeners();
  }

  Future<bool> initializePayment(String uuid) async {
    try {
      Map<String, dynamic> data = {
        'invitation_id': itemModel.id.toString(),
        'name': inviteName,
        'number_invitees': contacts.length,
        'total_price': user.phone == '966531333006' ||
                user.phone == '966530000000' ||
                user.phone == '966595191981'
            ? 0
            : contacts.length * (num.tryParse(itemModel.prise) ?? 0),
        'user_invitation_id': userInvitation?.id,
        'invitation_date': invitationDateController.text,
        'invitation_time': invitationTimeController.text,
        'file': file == null ? null : await MultipartFile.fromFile(file!.path),
        'payment_uuid': uuid,
        'text': invitationType == 'opening'
            ? {
                'color': nameSetting!.colorHex,
                'size': nameSetting!.fontSize,
                'font': nameSetting!.fontFamily,
                'x': nameSetting!.x,
                'y': nameSetting!.y,
                'width': nameSetting!.imageWidth,
                'height': nameSetting!.imageHeight,
              }
            : {},
      };
      initLinearProgress();
      ApiResponse response = await apiServices.initializePayment(data);

      if (response.code == 200) {
        userInvitation = response.data.userInvitation;
        return true;
      } else {
        var snackBar = SnackBar(
          content: Text('generalErrorMessage'.tr),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
        return false;
      }
    } catch (err) {
      log("Error: initializePayment() $err");
      return false;
    } finally {
      hideLinearProgress();
    }
  }

  initLinearProgress() {
    isLoading = true;
    progress = 0;
    notifyListeners();
    timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      progress += 0.1; // Simulate progress
      if (progress >= 1.0) {
        progress = 1.0;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  hideLinearProgress() {
    if (timer != null) timer?.cancel();
    isLoading = false;
    progress = 1.0;
    notifyListeners();
  }

  Future<void> createInvitation() async {
    try {
      initLinearProgress();

      Map<String, dynamic> data = {};
      for (int i = 0; i < contacts.length; i++) {
        var code = DateTime.now().microsecondsSinceEpoch.toString();
        var qr = (await widgetToQrImageData1(code, context));
        var file = MultipartFile.fromBytes(qr!,
            filename: "${contacts[i].mobileNumber}.png");
        data.addAll({
          'phone[$i]': removeNonDigits(contacts[i].mobileNumber),
          'name[$i]': contacts[i].name ?? '',
          'note[$i]': contacts[i].note ?? '',
          'code[$i]': code,
          'qr[$i]': file,
        });
      }
      data.addAll({'invitation_type': invitationType});
      ApiResponse response = await apiServices.createInvitation(
          userInvitation!.id.toString(), data);
      if (response.code == 200) {
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => MessageScreen()),
            (route) => false);
      } else {
        var snackBar = SnackBar(
          content: Text('generalErrorMessage'.tr),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    } catch (err) {
      log("Error: createInvitation() $err");
    } finally {
      hideLinearProgress();
    }
  }

  Future<void> createPrivateInvitation() async {
    try {
      initLinearProgress();
      Map<String, dynamic> data = {
        'invitation_id': itemModel.id.toString(),
        'invitation_name': inviteName,
        'number_invitees': contacts.length,
        'invitation_date': invitationDateController.text,
        'invitation_time': invitationTimeController.text,
        'file': file == null ? null : await MultipartFile.fromFile(file!.path),
      };
      for (int i = 0; i < contacts.length; i++) {
        var code = DateTime.now().microsecondsSinceEpoch.toString();
        var qr = (await widgetToQrImageData1(code, context));
        var file = MultipartFile.fromBytes(qr!,
            filename: "${contacts[i].mobileNumber}.png");
        data.addAll({
          'phone[$i]': removeNonDigits(contacts[i].mobileNumber),
          'name[$i]': contacts[i].name ?? '',
          'note[$i]': contacts[i].note ?? '',
          'code[$i]': code,
          'qr[$i]': file,
        });
      }

      ApiResponse response = await apiServices.createPrivateInviations(
          (privateInvitationId ?? userInvitation!.id).toString(), data);
      if (response.code == 200) {
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
                builder: (context) => MessageScreen(isPrivateInvitation: true)),
            (route) => false);
      } else {
        var snackBar = SnackBar(
          content: Text('generalErrorMessage'.tr),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    } catch (err) {
      log("Error: createInvitation() $err");
    } finally {
      hideLinearProgress();
    }
  }

  Future<void> recordPaymentStatus(Map<String, dynamic> data) async {
    try {
      initLinearProgress();
      await apiServices.onPaymentCompleted(data);
    } catch (err) {
      log("Error: recordPaymentStatus() $err");
    } finally {
      hideLinearProgress();
    }
  }

  void saveNameViewSettings(NameViewSettings nameSetting) async {
    this.nameSetting = nameSetting;
    debugPrint(
        '=============== Text Setting is Font Family ${nameSetting.fontFamily} Font color ${nameSetting.colorHex} Font Size ${nameSetting.fontSize} Text Alignment X: ${nameSetting.x}  Y: ${nameSetting.y} Width: ${nameSetting.imageWidth} Height: ${nameSetting.imageHeight}   =============');
  }
}
