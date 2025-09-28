// import 'package:dio/dio.dart';
// import 'package:get/get.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// import 'package:flutter_clickpay_bridge/BaseBillingShippingInfo.dart';
// import 'package:flutter_clickpay_bridge/PaymentSdkApms.dart';
// import 'package:flutter_clickpay_bridge/PaymentSdkConfigurationDetails.dart';
// import 'package:flutter_clickpay_bridge/PaymentSdkLocale.dart';
// import 'package:flutter_clickpay_bridge/flutter_clickpay_bridge.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:flutter_stripe/flutter_stripe.dart' hide BillingDetails;
// import 'package:invite_app/utils/constants.dart';
//
//
// abstract class PaymentManager{
//
//   static Future<void>makePayment(int amount,{String currency='SAR'})async{
//     try {
//       String clientSecret=await _getClientSecret((amount*100).toString(), currency);
//       await _initializePaymentSheet(clientSecret);
//       await Stripe.instance.presentPaymentSheet();
//     } catch (error) {
//       throw Exception(error.toString());
//     }
//   }
//
//   static Future<void>_initializePaymentSheet(String clientSecret)async{
//     await Stripe.instance.initPaymentSheet(
//       paymentSheetParameters: SetupPaymentSheetParameters(
//         paymentIntentClientSecret: clientSecret,
//         merchantDisplayName: "daewaqr",
//       ),
//     );
//   }
//
//   static Future<String> _getClientSecret(String amount,String currency)async{
//     Dio dio=Dio();
//     var response= await dio.post(
//       'https://api.stripe.com/v1/payment_intents',
//       options: Options(
//         headers: {
//           'Authorization': 'Bearer $stripeSecretKey',
//           'Content-Type': 'application/x-www-form-urlencoded'
//         },
//       ),
//       data: {
//         'amount': amount,
//         'currency': currency,
//       },
//     );
//     return response.data["client_secret"];
//   }
// static Future <void> payClick (
//     {
//       required String cartId,
//       required String inivteName,
//       required num amount,
//       void Function(String? ref)? onSuccess,
//       void Function()? onFail})async{
//
//     BillingDetails? billingDetails =
//     BillingDetails("", "email@domain.com",
//         "+97150111111", "st. 12", "SA", "dubai", "dubai", "12345");
//     List<PaymentSdkAPms> apms = [];
//    // apms.add(PaymentSdkAPms.KNET_DEBIT);
//    // apms.add(PaymentSdkAPms.APPLE_PAY);
//     PaymentSdkConfigurationDetails configuration = PaymentSdkConfigurationDetails(
//         profileId: dotenv.env['PAY_CLICK_PROFILE_ID'],
//         serverKey: dotenv.env['PAY_CLICK_SERVER_KEY'],
//         clientKey: dotenv.env['PAY_CLICK_CLIENT_KEY'],
//         cartId: cartId,
//         cartDescription: inivteName,
//         merchantName: "AppName".tr,
//         screentTitle: "PayAndSend".tr,
//         amount: amount.toDouble(),
//         showBillingInfo: false,
//         forceShippingInfo: false,
//         currencyCode: "SAR",
//         merchantCountryCode: "SA",
//         billingDetails: billingDetails,
//       //  alternativePaymentMethods: apms,
//         linkBillingNameWithCardHolderName: true,
//       locale: PaymentSdkLocale.DEFAULT,
//
//
//      );
//     try{
//       await FlutterPaymentSdkBridge.startCardPayment(configuration, (event) {
//
//         print('payment callbak ${event.toString()}');
//         print('payment callbak ${event["data"]}');
//         print('payment callbak ${event["message"]}');
//         print('payment callbak ${event["status"]}');
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//           if(onSuccess!=null){
//             FirebaseCrashlytics.instance.recordError(event["data"],StackTrace.current,fatal: true,information: [
//               (event["data"] as Map).containsKey('transactionReference')??'',
//             ]);
//             onSuccess(event["data"]['transactionReference']);
//
//           }
//         } else if (event["status"] == "error") {
//           // Handle error here.
//         //  throw Exception('error payment');
//           if(onFail!=null) {
//             onFail();
//           }
//         } else if (event["status"] == "event") {
//           // Handle events here.
//           print('error payment event');
//           if(onFail!=null) {
//             onFail();
//           }
//
//           //throw Exception('error payment');
//
//         }
//       }
//
//       );
//     }
//     on Exception catch (e){
//       print('Exception pament $e');
//       rethrow;
//     }
//
//
//   }
// }