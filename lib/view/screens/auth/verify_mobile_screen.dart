import 'package:adjust_sdk/adjust.dart';
import 'package:adjust_sdk/adjust_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:invite_app/utils/adjust_tokens.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../../../models/user.dart';
import '../../../models/api_response.dart';
import '../../../utils/Api_Service.dart';
import '../../../utils/get_storage.dart';
import '../../widgets/timer_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/themes/colors.dart';
import '../../../utils/themes/fonts.dart';
import '../../widgets/custom_btn_widget.dart';
import '../bottom_navigation_screens/bottom_navigation_screen.dart';

class VerifyMobileScreen extends StatefulWidget {
  final String? mobile;
  String? loginMethod = "WhatsApp";
  VerifyMobileScreen({super.key, this.mobile, this.loginMethod});

  @override
  State<VerifyMobileScreen> createState() => _VerifyMobileScreenState();
}

class _VerifyMobileScreenState extends State<VerifyMobileScreen> {
  bool isEnabled = false;
  bool isResendEnabled = false;
  bool isLoading = false;
  bool isWrongOtp = false;

  late final ApiServices apiServices;
  late final GetStorageUtil _getStorageUtil;
  late String? otp;
  late final TextEditingController textEditingController;
  Future<void> verify() async {
    setState(() {
      isLoading = true;
    });
    try {
      ApiResponse response =
          await apiServices.verifyOtp(mobile: widget.mobile, otp: otp ?? '');
      if (response.code == 200) {
        print('Adjust Login Event is Trigerred');
        // Adjust Event of Login Here
        AdjustEvent loginEvent = AdjustEvent(AdjustTokens.loginToken);
        loginEvent.addCallbackParameter(
            'UserName', User.fromJson(response.data).name.toString());
        Adjust.trackEvent(loginEvent);

        _getStorageUtil.setUser(User.fromJson(response.data));
        _getStorageUtil.setIsLogin(true);
        print(response.data);

        Navigator.of(context).push(MaterialPageRoute(
            settings: const RouteSettings(name: mainScreenRoute),
            builder: (context) => BottomNavigationScreen()));
      } else {
        textEditingController.clear();
        isWrongOtp = true;

        final snackBar = SnackBar(
          content: Text('WrongOtp'.tr),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    } on Exception catch (e) {
      print('error login page');
      setState(() {
        isLoading = false;
      });
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> resendOtp() async {
    context.loaderOverlay.show();

    try {
      ApiResponse response = await apiServices.resendOtp(
        mobile: widget.mobile,
      );
      if (response.code == 200) {
        //otp=response.data;
        setState(() {
          isResendEnabled = false;
        });
      } else {
        final snackBar = SnackBar(
          content: Text(response.message?.toString() ?? ''),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
      context.loaderOverlay.hide();
    } on Exception catch (e) {
      print('error login page');
      context.loaderOverlay.hide();
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    _getStorageUtil = GetStorageUtil();
    textEditingController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(""),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 60.h),
              Text(
                'VerificationCode'.tr,
                style: almaraiBold,
              ),
              SizedBox(height: 20.h),
              Text(
                widget.loginMethod == "WhatsApp"
                    ? 'EnterOtpCodeSentToYourWhatsapp'.tr
                    : 'EnterOtpCodeSentToYourMobile'.tr,
                style: almaraiBoldGray.copyWith(fontSize: 18.sp),
              ),
              SizedBox(height: 10.h),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  widget.mobile ?? '',
                  style: almaraiBold.copyWith(fontSize: 18.sp),
                ),
              ),
              SizedBox(height: 30.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: PinCodeTextField(
                        controller: textEditingController,
                        keyboardType: TextInputType.number,
                        appContext: context,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        length: 4,
                        onChanged: (value) {
                          setState(() {
                            isEnabled = false;
                          });
                        },
                        onCompleted: (val) {
                          otp = val;
                          setState(() {
                            isEnabled = true;
                          });
                        },
                        validator: (val) {
                          if (val == null || val.isNotEmpty) {
                            return '';
                          }
                          return null;
                        },
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          selectedColor: Colors.black,
                          //fieldOuterPadding: const EdgeInsets.all(8),
                          borderRadius: BorderRadius.circular(10),
                          fieldHeight: 65.h,
                          fieldWidth: 65.w,
                          activeColor: Colors.black,
                          activeFillColor: Colors.white,
                          inactiveColor:
                              isWrongOtp ? Colors.red : borderInactiveColor,
                          inactiveFillColor: Colors.white,
                          selectedFillColor: Colors.white,

                          borderWidth: 1,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'ResendOtpCode'.tr,
                            style: almaraiBoldGray,
                          ),
                          const SizedBox(width: 5),
                          if (!isResendEnabled)
                            TimerWiget(
                              duration: const Duration(seconds: 60),
                              onCompleted: () {
                                isResendEnabled = true;
                                setState(() {});
                              },
                            ),
                          if (isResendEnabled)
                            InkWell(
                              onTap: () {
                                resendOtp();
                              },
                              child: Text(
                                'Resend'.tr,
                                style: almaraiBold.copyWith(fontSize: 18.sp),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 100.h),
              CustomBtnWidget(
                isLoading: isLoading,
                text: 'Submit'.tr,
                isEnabled: isEnabled,
                color: Colors.black,
                textColor: Colors.white,
                onTap: () {
                  verify();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
