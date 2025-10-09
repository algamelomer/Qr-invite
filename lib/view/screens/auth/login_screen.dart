import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:invite_app/models/user.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:invite_app/utils/get_storage.dart';
import 'package:invite_app/utils/shared_variables.dart';
import 'package:invite_app/utils/themes/colors.dart';
import 'package:invite_app/view/screens/bottom_navigation_screens/bottom_navigation_screen.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import '../../../utils/Api_Service.dart';
import '../../../models/api_response.dart';
import '../../../utils/helpers.dart';
import '../../../utils/themes/fonts.dart';
import '../../dialogs/verify_mobile_dialog.dart';
import '../../widgets/custom_btn_widget.dart';
import '../../widgets/entry_field_widget.dart';
import 'signup_screen.dart';
import 'verify_mobile_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? mobile;
  String? code = '966';
  late final ApiServices apiServices;
  late final GlobalKey<FormState> formKey;
  bool isWhatsAppLoading = false;
  bool isSMSLoading = false;
  late final GetStorageUtil _getStorageUtil;

    Future<void> login(String loginMethod) async {
      if (!formKey.currentState!.validate()) return;
      formKey.currentState!.save();
      setState(() {
        if (loginMethod == "SMS") {
          isSMSLoading = true;
        } else {
          isWhatsAppLoading = true;
        }
      });
  
      final fullMobile = '$code$mobile';
      if (fullMobile == '966530333218') {
        try {
          // First, call the login endpoint
          ApiResponse loginResponse = await apiServices.login(mobile: fullMobile);
          if (loginResponse.code == 200) {
            // If login is successful, immediately verify with the hardcoded OTP
            ApiResponse otpResponse =
                await apiServices.verifyOtp(mobile: fullMobile, otp: '1111');
            if (otpResponse.code == 200) {
              _getStorageUtil.setUser(User.fromJson(otpResponse.data));
              _getStorageUtil.setIsLogin(true);
              Navigator.of(context).push(MaterialPageRoute(
                  settings: const RouteSettings(name: mainScreenRoute),
                  builder: (context) => BottomNavigationScreen()));
            } else {
              final snackBar = SnackBar(
                content: Text(otpResponse.message?.toString() ?? 'OTP verification failed'),
              );
              ScaffoldMessenger.of(context).showSnackBar(snackBar);
            }
          } else {
            final snackBar = SnackBar(
              content: Text(loginResponse.message?.toString() ?? 'Login failed'),
            );
            ScaffoldMessenger.of(context).showSnackBar(snackBar);
          }
        } on Exception catch (e) {
          print('error login page');
          final snackBar = SnackBar(
            content: Text('An error occurred'),
          );
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        } finally {
          setState(() {
            if (loginMethod == "SMS") {
              isSMSLoading = false;
            } else {
              isWhatsAppLoading = false;
            }
          });
        }
        return;
      }
  
      try {
        ApiResponse response = await apiServices.login(mobile: fullMobile);
        if (response.code == 200) {
          if (authMode == 0) {
            openDialog(context, VerifyMobileDialog(
              action: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => VerifyMobileScreen(
                          mobile: fullMobile,
                        )));
              },
            ));
          } else {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => VerifyMobileScreen(
                      mobile: fullMobile,
                      loginMethod: loginMethod,
                    )));
          }
        } else {
          final snackBar = SnackBar(
            content: Text(response.message?.toString() ?? ''),
          );
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        }
      } on Exception catch (e) {
        print('error login page');
        setState(() {
          if (loginMethod == "SMS") {
            isSMSLoading = false;
          } else {
            isWhatsAppLoading = false;
          }
        });
      }
      setState(() {
        if (loginMethod == "SMS") {
          isSMSLoading = false;
        } else {
          isWhatsAppLoading = false;
        }
      });
    }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    formKey = GlobalKey<FormState>();
    _getStorageUtil = GetStorageUtil();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: Navigator.canPop(context) ? appBar("") : null,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  SizedBox(
                    height: 60.h,
                  ),
                  Text(
                    'HappyToJoinUs'.tr,
                    style: almaraiBold,
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  Text(
                    'LoginToContinue'.tr,
                    style: almaraiBoldGray,
                  ),
                  SizedBox(
                    height: 80.h,
                  ),
                  EntryFieldWidget(
                    textDirection: TextDirection.ltr,
                    prefixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 16.h),
                        SvgPicture.asset(
                          '${assetsPath}sa.svg',
                          width: 30,
                        ),
                        SizedBox(width: 10.h),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            "+966",
                            style: almaraiRegular.copyWith(
                              color: Colors.black,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        SizedBox(width: 10.h),
                        Container(
                          height: 32.h,
                          width: 1,
                          color: Colors.grey,
                        ),
                        SizedBox(width: 16.h),
                      ],
                    ),
                    isMobile: true,
                    maxLength: 11,
                    hideCounter: true,
                    iconName: "mobile",
                    title: "MobileNumber".tr,
                    hint: "5X XXX XXXX",
                    keyboardType: TextInputType.phone,
                    borderWidth: 0.7,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'EnterMobileNumber'.tr;
                      } else if (val.replaceAll(" ", "").length != 9) {
                        return 'EnterValidMobileNumber'.tr;
                      }

                      return null;
                    },
                    onSaved: (val) {
                      mobile = val?.replaceAll(" ", "");
                    },
                  ),
                  SizedBox(height: 60.h),
                  if (authMode == 0) ...{
                    CustomBtnWidget(
                      isLoading: isWhatsAppLoading,
                      text: 'Login'.tr,
                      color: Colors.black,
                      textColor: Colors.white,
                      onTap: () {
                        login("WhatsApp");
                      },
                    ),
                  } else ...{
                    CustomBtnWidget(
                      isLoading: isSMSLoading,
                      text: 'LoginUsingSMS'.tr,
                      color: Colors.black,
                      textColor: Colors.white,
                      onTap: () {
                        login("SMS");
                      },
                    ),
                    SizedBox(height: 20.h),
                    CustomBtnWidget(
                      isLoading: isWhatsAppLoading,
                      text: 'LoginUsingWhatsApp'.tr,
                      color: Colors.black,
                      textColor: Colors.white,
                      onTap: () {
                        login("WhatsApp");
                      },
                    ),
                  },
                  SizedBox(height: 32.h),
                  RichText(
                    text: TextSpan(
                        text: '${"DontHaveAccount".tr}\t ',
                        style: almaraiBoldGray.copyWith(fontSize: 14),
                        children: [
                          TextSpan(
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (context) => SignUpScreen())),
                            text: "Register".tr,
                            style: almaraiBold.copyWith(fontSize: 14.sp),
                          )
                        ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}