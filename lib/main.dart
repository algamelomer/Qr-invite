import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:invite_app/utils/helpers.dart';
import 'package:invite_app/utils/localizations.dart';
import 'package:invite_app/view/screens/splash/splash_screen.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:showcaseview/showcaseview.dart';
import '../utils/themes/colors.dart';
import 'dart:async';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {}
void main() {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await AppTranslations().loadTranslations();
    await GetStorage.init();
    await dotenv.load(fileName: ".env");
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    GetIt.instance.registerSingleton<GlobalKey<NavigatorState>>(
        GlobalKey<NavigatorState>());

    // Your existing FlutterError handler
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };

    // Your existing PlatformDispatcher handler
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    runApp(const MyApp());
  }, (error, stack) {
    // This block catches any errors that might have been missed
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // This widget is the root of your application.
  static const MethodChannel _channel = MethodChannel('deep_link_channel');

  @override
  void initState() {
    super.initState();
    _listenToDeepLink();
  }

  void _listenToDeepLink() {
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == "navigateToHome") {
        _navigateToHome();
      }
    });
  }

  // In _MyAppState

void _navigateToHome() {
  // Use the global key to access the navigator's state
  final navigatorState = GetIt.instance<GlobalKey<NavigatorState>>().currentState;

  // Check if the navigator is available before trying to use it
  if (navigatorState != null) {
    // Navigate to Home Screen
    navigatorState.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const SplashScreen(), // Change to your actual HomeScreen
      ),
      (route) => false,
    );
  } else {
    // Optional: Log an error if the navigator state is null for some reason
    print("Error: Navigator state is null, cannot navigate.");
    // You could also report this non-fatal issue to Crashlytics
  }
}

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GlobalLoaderOverlay(
          useDefaultLoading: false,
          overlayWidgetBuilder: (val) => SizedBox.expand(
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.black,
              ),
            ),
          ),
          child: ShowCaseWidget(
            builder: (context) => GetMaterialApp(
              debugShowCheckedModeBanner: false,
              translations: AppTranslations(),
              locale: const Locale('ar', 'AR'),
              fallbackLocale: const Locale('ar', 'AR'),
              supportedLocales: const [
                Locale('en', 'US'),
                Locale('ar', 'AR'),
              ],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              navigatorKey: GetIt.instance<GlobalKey<NavigatorState>>(),
              theme: ThemeData(
                fontFamily: 'Almarai',
                colorScheme: ColorScheme.fromSeed(
                    seedColor: Colors.black,
                    primary: Colors.black,
                    secondary: Colors.black),
                primarySwatch: Colors.black.getMaterialColorFromColor(),
                hintColor: Colors.black,
                scaffoldBackgroundColor: const Color(0xffFAFAFA),
                appBarTheme: AppBarTheme(
                  backgroundColor: appBarBGColor,
                  shadowColor: shadowColor,
                  elevation: 0,
                ),
                useMaterial3: false,
              ),
              home: const SplashScreen(),
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                      // FIX: Set the textScaler to 1.0 to fix dialog layout errors.
                      // We also use the modern `textScaler` property instead of the old `textScaleFactor`.
                      textScaler: TextScaler.linear(1.0),
                      alwaysUse24HourFormat: true),
                  child: child!,
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return ScreenUtilInit(
//         designSize: const Size(430, 932),
//         minTextAdapt: true,
//         splitScreenMode: true,
//         builder: (context, child) {
//           return GlobalLoaderOverlay(
//             useDefaultLoading: false,
//             overlayWidgetBuilder: (val) => const Center(
//               child: CircularProgressIndicator(
//                 color: Colors.black,
//               ),
//             ),
//             child: ShowCaseWidget(
//               builder: (context) => GetMaterialApp(
//                 debugShowCheckedModeBanner: false,
//                 translations: AppTranslations(),
//                 locale: const Locale('ar', 'AR'),
//                 fallbackLocale: const Locale('ar', 'AR'),
//                 supportedLocales: const [
//                   Locale('en', 'US'),
//                   Locale('ar', 'AR'),
//                 ],
//                 localizationsDelegates: const [
//                   GlobalMaterialLocalizations.delegate,
//                   GlobalWidgetsLocalizations.delegate,
//                   GlobalCupertinoLocalizations.delegate,
//                 ],
//                 // title: 'AppName'.tr,
//                 navigatorKey: GetIt.instance<GlobalKey<NavigatorState>>(),
//                 theme: ThemeData(
//                   fontFamily: 'Almarai',
//                   colorScheme: ColorScheme.fromSeed(
//                       seedColor: Colors.black,
//                       primary: Colors.black,
//                       secondary: Colors.black),
//                   primarySwatch: Colors.black.getMaterialColorFromColor(),
//                   hintColor: Colors.black,
//                   scaffoldBackgroundColor: const Color(0xffFAFAFA),
//                   appBarTheme: AppBarTheme(
//                     backgroundColor: appBarBGColor,
//                     shadowColor: shadowColor,
//                     elevation: 0,
//                   ),
//                   useMaterial3: false,
//                 ),
//                 home: const SplashScreen(),
//                 builder: (context, child) {
//                   return MediaQuery(
//                     data: MediaQuery.of(context).copyWith(
//                         textScaleFactor: 0.8, alwaysUse24HourFormat: true),
//                     child: child!,
//                   );
//                 },
//               ),
//             ),
//           );
//         });
//   }
// }

// import 'dart:async';
// import 'dart:io' show Platform;

// import 'package:flutter/material.dart';
// import 'package:flutter_clickpay_bridge/BaseBillingShippingInfo.dart';
// import 'package:flutter_clickpay_bridge/IOSThemeConfiguration.dart';
// import 'package:flutter_clickpay_bridge/PaymentSDKQueryConfiguration.dart';
// import 'package:flutter_clickpay_bridge/PaymentSDKSavedCardInfo.dart';
// import 'package:flutter_clickpay_bridge/PaymentSdkApms.dart';
// import 'package:flutter_clickpay_bridge/PaymentSdkConfigurationDetails.dart';
// import 'package:flutter_clickpay_bridge/PaymentSdkTokenFormat.dart';
// import 'package:flutter_clickpay_bridge/PaymentSdkTokeniseType.dart';
// import 'package:flutter_clickpay_bridge/flutter_clickpay_bridge.dart';

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatefulWidget {
//   @override
//   _MyAppState createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   String _instructions = 'Tap on "Pay" Button to try Clickpay plugin';

//   @override
//   void initState() {
//     super.initState();
//   }

//   PaymentSdkConfigurationDetails generateConfig() {
//     var billingDetails = BillingDetails("test test", "email@domain.com",
//         "+97311111111", "st. 12", "eg", "dubai", "dubai", "12345");
//     // var shippingDetails = ShippingDetails("John Smith", "email@domain.com",
//     //     "+97311111111", "st. 12", "eg", "dubai", "dubai", "12345");
//     List<PaymentSdkAPms> apms = [];
//     apms.add(PaymentSdkAPms.KNET_DEBIT);
//     apms.add(PaymentSdkAPms.APPLE_PAY);
//     var configuration = PaymentSdkConfigurationDetails(
//         profileId: "45415",
//         serverKey: "STJNMBD6D9-JJZNN2MJMW-ZDMJ9GLRLD",
//         clientKey: "CBKMTN-NKV766-9QQMN6-MD7PQP",
//         cartId: "8888",
//         cartDescription: "Flowers",
//         merchantName: "Flowers Store",
//         screentTitle: "Pay with Card",
//         amount: 1.0,
//         billingDetails: billingDetails,
//         forceShippingInfo: false,
//         currencyCode: "SAR",
//         merchantCountryCode: "SA",
//         alternativePaymentMethods: apms,
//         tokeniseType: PaymentSdkTokeniseType.USER_OPTIONAL,
//         tokenFormat: PaymentSdkTokenFormat.Hex32Format,
//         linkBillingNameWithCardHolderName: true);

//     var theme = IOSThemeConfigurations();
//     theme.secondaryColor = "000000";
//     theme.buttonColor = "000000";
//     theme.inputsCornerRadius = 10;
//     configuration.iOSThemeConfigurations = theme;
//     return configuration;
//   }

//   Future<void> queryPressed() async {
//     FlutterPaymentSdkBridge.queryTransaction(generateQueryConfig(), (event) {
//       setState(() {
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//         } else if (event["status"] == "error") {
//           // Handle error here.
//         } else if (event["status"] == "event") {
//           // Handle events here.
//         }
//       });
//     });
//   }

//   Future<void> payPressed() async {
//     FlutterPaymentSdkBridge.startCardPayment(generateConfig(), (event) {
//       setState(() {
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//           if (transactionDetails["isSuccess"]) {
//             print("successful transaction");
//             if (transactionDetails["isPending"]) {
//               print("transaction pending");
//             }
//           } else {
//             print("failed transaction");
//           }

//           // print(transactionDetails["isSuccess"]);
//         } else if (event["status"] == "error") {
//           print("failed: ${event}");
//           // Handle error here.
//         } else if (event["status"] == "event") {
//           // Handle events here.
//           print("failed: ${event}");
//         }
//       });
//     });
//   }

//   Future<void> payWithTokenPressed() async {
//     FlutterPaymentSdkBridge.startTokenizedCardPayment(
//         generateConfig(), "*Token*", "*TransactionReference*", (event) {
//       setState(() {
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//           if (transactionDetails["isSuccess"]) {
//             print("successful transaction");
//             if (transactionDetails["isPending"]) {
//               print("transaction pending");
//             }
//           } else {
//             print("failed transaction");
//           }

//           // print(transactionDetails["isSuccess"]);
//         } else if (event["status"] == "error") {
//           // Handle error here.
//         } else if (event["status"] == "event") {
//           // Handle events here.
//         }
//       });
//     });
//   }

//   Future<void> payWith3ds() async {
//     FlutterPaymentSdkBridge.start3DSecureTokenizedCardPayment(
//         generateConfig(),
//         PaymentSDKSavedCardInfo("4000 00## #### 0002", "Visa"),
//         "2C4654BC67A3E43CC6B591FE62857CB9", (event) {
//       setState(() {
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//           if (transactionDetails["isSuccess"]) {
//             print("successful transaction");
//             if (transactionDetails["isPending"]) {
//               print("transaction pending");
//             }
//           } else {
//             print("failed transaction");
//           }

//           // print(transactionDetails["isSuccess"]);
//         } else if (event["status"] == "error") {
//           // Handle error here.
//         } else if (event["status"] == "event") {
//           // Handle events here.
//         }
//       });
//     });
//   }

//   Future<void> payWithSavedCards() async {
//     FlutterPaymentSdkBridge.startPaymentWithSavedCards(generateConfig(), false,
//         (event) {
//       setState(() {
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//           if (transactionDetails["isSuccess"]) {
//             print("successful transaction");
//             if (transactionDetails["isPending"]) {
//               print("transaction pending");
//             }
//           } else {
//             print("failed transaction");
//           }

//           // print(transactionDetails["isSuccess"]);
//         } else if (event["status"] == "error") {
//           // Handle error here.
//         } else if (event["status"] == "event") {
//           // Handle events here.
//         }
//       });
//     });
//   }

//   Future<void> apmsPayPressed() async {
//     FlutterPaymentSdkBridge.startAlternativePaymentMethod(generateConfig(),
//         (event) {
//       setState(() {
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//         } else if (event["status"] == "error") {
//           // Handle error here.
//         } else if (event["status"] == "event") {
//           // Handle events here.
//         }
//       });
//     });
//   }

//   Future<void> applePayPressed() async {
//     var configuration = PaymentSdkConfigurationDetails(
//         profileId: "42781",
//         serverKey: "SKJNLMJZJ2-J6HRNZNLW2-GKMJ2KJBM2",
//         clientKey: "CQKMD2-7R276G-HRQ9QB-MMKMK6",
//         cartId: "12433",
//         cartDescription: "Flowers",
//         merchantName: "Flowers Store",
//         amount: 2.0,
//         currencyCode: "SAR",
//         merchantCountryCode: "SA",
//         merchantApplePayIndentifier: "merchant.clickpaysa.direct",
//         isDigitalProduct: true,
//         simplifyApplePayValidation: false);
//     FlutterPaymentSdkBridge.startApplePayPayment(configuration, (event) {
//       setState(() {
//         if (event["status"] == "success") {
//           // Handle transaction details here.
//           var transactionDetails = event["data"];
//           print(transactionDetails);
//         } else if (event["status"] == "error") {
//           // Handle error here.
//         } else if (event["status"] == "event") {
//           // Handle events here.
//         }
//       });
//     });
//   }

//   Widget applePayButton() {
//     if (Platform.isIOS) {
//       return TextButton(
//         onPressed: () {
//           applePayPressed();
//         },
//         child: Text('Pay with Apple Pay'),
//       );
//     }
//     return SizedBox(height: 0);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: AppBar(
//           title: const Text('Clickpay Plugin Example App'),
//         ),
//         body: Center(
//             child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: <Widget>[
//               Text('$_instructions'),
//               SizedBox(height: 16),
//               TextButton(
//                 onPressed: () {
//                   payPressed();
//                 },
//                 child: Text(
//                   'Pay with Card',
//                   style: TextStyle(
//                     color: _colorFromHex("#000000"),
//                   ),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () {
//                   payWithTokenPressed();
//                 },
//                 child: Text('Pay with Token'),
//               ),
//               TextButton(
//                 onPressed: () {
//                   payWith3ds();
//                 },
//                 child: Text('Pay with 3ds'),
//               ),
//               TextButton(
//                 onPressed: () {
//                   payWithSavedCards();
//                 },
//                 child: Text('Pay with saved cards'),
//               ),
//               SizedBox(height: 16),
//               TextButton(
//                 onPressed: () {
//                   apmsPayPressed();
//                 },
//                 child: Text('Pay with Alternative payment methods'),
//               ),
//               SizedBox(height: 16),
//               TextButton(
//                 onPressed: () {
//                   queryPressed();
//                 },
//                 child: Text('Query transaction'),
//               ),
//               SizedBox(height: 16),
//               applePayButton()
//             ])),
//       ),
//     );
//   }

//   Color _colorFromHex(String hexColor) {
//     final hexCode = hexColor.replaceAll('#', '');
//     return Color(int.parse('FF$hexCode', radix: 16));
//   }

//   PaymentSDKQueryConfiguration generateQueryConfig() {
//     return new PaymentSDKQueryConfiguration("SKJNLMJZJ2-J6HRNZNLW2-GKMJ2KJBM2",
//         "CQKMD2-7R276G-HRQ9QB-MMKMK6", "SA", "42781", "TST2423100181581");
//   }
// }
