import 'package:adjust_sdk/adjust.dart';
import 'package:adjust_sdk/adjust_event.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:invite_app/utils/adjust_tokens.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:invite_app/view/screens/privacy/privacy_screen.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import '../../../models/api_response.dart';
import '../../../utils/Api_Service.dart';
import '../../../utils/helpers.dart';
import '../../../utils/themes/colors.dart';
import '../../../utils/themes/fonts.dart';
import '../../dialogs/verify_mobile_dialog.dart';
import '../../widgets/custom_btn_widget.dart';
import '../../widgets/entry_field_widget.dart';
import 'verify_mobile_screen.dart';

class SignUpScreen extends StatefulWidget {
  SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final ValueNotifier<bool> isAgree = ValueNotifier<bool>(false);
  String? name;
  String? mobile;
  String? email;
  String? code = '966';

  late final ApiServices apiServices;
  late final GlobalKey<FormState> formKey;
  bool isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    formKey = GlobalKey<FormState>();
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();
    if (!isAgree.value) {
      return;
    }
    setState(() {
      isLoading = true;
    });
    try {
      ApiResponse response = await apiServices.register(
          mobile: '$code$mobile', email: email, name: name);
      if (response.code == 200) {
        print('Adjust Register Event is Trigerred');
        // Adjust Event of Register Here
        AdjustEvent registerEvent = AdjustEvent(AdjustTokens.registrationToken);
        Adjust.trackEvent(registerEvent);

        openDialog(context, VerifyMobileDialog(
          action: () {
            Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => VerifyMobileScreen(
                      mobile: '$code$mobile',
                    )));
          },
        ));
      } else {
        final snackBar = SnackBar(
          content: Text(response.message?.toString() ?? ''),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(""),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                SizedBox(height: 60.h),
                Text(
                  'CreateNewAccount'.tr,
                  style: almaraiBold,
                ),
                SizedBox(height: 20.h),
                RichText(
                  text: TextSpan(
                      text: "AlredyHaveAccount".tr,
                      style: almaraiBoldGray.copyWith(fontSize: 14),
                      children: [
                        TextSpan(
                          text: "  ",
                          style: almaraiBold.copyWith(fontSize: 14.sp),
                        ),
                        TextSpan(
                          text: "Login".tr,
                          style: almaraiBold.copyWith(fontSize: 14.sp),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => Navigator.of(context).pop(),
                        )
                      ]),
                ),
                SizedBox(height: 48.h),
                EntryFieldWidget(
                  iconName: "person",
                  title: "Name".tr,
                  hint: "YourFullName".tr,
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'EnterFullName'.tr;
                    }

                    return null;
                  },
                  onSaved: (val) {
                    name = val;
                  },
                ),
                SizedBox(height: 32.h),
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
                  iconName: "mobile",
                  title: "MobileNumber".tr,
                  hint: "5X XXX XXXX",
                  maxLength: 11,
                  hideCounter: true,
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
                SizedBox(height: 32.h),
                EntryFieldWidget(
                  iconName: "email",
                  title: "Email".tr,
                  hint: "YourEmail".tr,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'EnterEmailAddress'.tr;
                    } else if (!validateEmail(val)) {
                      return 'EnterValidEmailAddress'.tr;
                    }

                    return null;
                  },
                  onSaved: (val) {
                    email = val;
                  },
                ),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    ValueListenableBuilder<bool>(
                        valueListenable: isAgree,
                        builder: (_, val, __) {
                          return Container(
                            height: 20.h,
                            width: 20.w,
                            margin: EdgeInsetsDirectional.only(
                                end: 10.w, start: 10.w),
                            child: Checkbox(
                              value: val,
                              onChanged: (val) {
                                isAgree.value = val!;
                              },
                            ),
                          );
                        }),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                            text: "AgreeFor".tr,
                            style: almaraiRegular.copyWith(
                                color: textGrayColor4, fontSize: 14.sp),
                            children: [
                              TextSpan(
                                text: "TermsAndConditions".tr,
                                style: almaraiRegular.copyWith(
                                    fontSize: 14.sp, color: Colors.black),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                const PrivacyScreen()),
                                      ),
                              )
                            ]),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 72.h),
                CustomBtnWidget(
                  isLoading: isLoading,
                  text: 'SignUp'.tr,
                  color: Colors.black,
                  textColor: Colors.white,
                  onTap: () {
                    register();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
