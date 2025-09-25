import 'package:get/get.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/utils/enums.dart';
import 'package:invite_app/view/screens/privacy/privacy_screen.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../models/api_response.dart';
import '../../models/user.dart';
import '../../utils/Api_Service.dart';
import '../../utils/get_storage.dart';
import '../../utils/helpers.dart';
import '../screens/html_content_screen.dart';
import '../widgets/custom_btn_widget.dart';

import '../../utils/themes/colors.dart';
import '../../utils/themes/fonts.dart';
import '../widgets/entry_field_widget.dart';

class EditProfileDialog extends StatefulWidget {
  final ProfileMode mode;
  const EditProfileDialog({super.key, this.mode = ProfileMode.update});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late final GlobalKey<FormState> formKey;

  late final GetStorageUtil _getStorageUtil;
  late final User user;
  late final ApiServices apiServices;
  bool isLoading = false;
  final ValueNotifier<bool> isAgree = ValueNotifier<bool>(false);

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    formKey = GlobalKey<FormState>();
    _getStorageUtil = GetStorageUtil();
    user = _getStorageUtil.getUser();
    apiServices = ApiServices();
  }

  Future<void> update() async {
    if (!formKey.currentState!.validate() || (email == null && name == null)) {
      return;
    }

    try {
      context.loaderOverlay.show();

      ApiResponse response = await apiServices.updateProfile(
          name: name ?? user.name,
          email: email ?? user.email,
          mobile: user.phone);
      if (response.code == 200) {
        _getStorageUtil.setUser(
            user.copyWith(name: name ?? user.name, email: email ?? user.email));
        Navigator.of(context).pop(true);
        //  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (BuildContext context) => const LoginScreen()), (route) => false);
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

  Future<void> complete() async {
    print('complete data');
    if (!formKey.currentState!.validate() || !isAgree.value) return;

    try {
      context.loaderOverlay.show();

      ApiResponse response = await apiServices.completeProfile(
        name: name ?? user.name,
        email: email ?? user.email,
      );
      if (response.code == 200) {
        print('user verivied dialog 11${(response.data as User).userVerified}');

        _getStorageUtil
            .setUser((response.data as User).copyWith(token: user.token));
        print('user verivied dialog ${user.userVerified}');
        Navigator.of(context).pop(true);
        //  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (BuildContext context) => const LoginScreen()), (route) => false);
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

  String? name;
  String? email;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 24.0),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadiusDirectional.only(
                              bottomEnd: Radius.circular(12)),
                          color: iconColor,
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          widget.mode == ProfileMode.complete
                              ? 'CompletePersonalAccount'.tr
                              : 'PersonalData'.tr,
                          style: almaraiBoldGray.copyWith(fontSize: 22.sp),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.0.w, vertical: 10.h),
                        child: Column(
                          children: [
                            EntryFieldWidget(
                              iconName: 'person',
                              title: '',
                              hint: 'YourNewName'.tr,
                              validator: (val) {
                                if (email == null &&
                                    (val == null || val.isEmpty)) {
                                  return 'EnterFullName'.tr;
                                }
                                return null;
                              },
                              onChanged: (val) {
                                name = val;
                              },
                            ),
                            EntryFieldWidget(
                              iconName: 'email',
                              keyboardType: TextInputType.emailAddress,
                              title: '',
                              hint: 'YourEmail'.tr,
                              validator: (val) {
                                if (name == null &&
                                    (val == null || val.isEmpty)) {
                                  return 'EnterEmailAddress'.tr;
                                } else if (val!.isNotEmpty &&
                                    !validateEmail(val)) {
                                  return 'EnterValidEmailAddress'.tr;
                                }
                                return null;
                              },
                              onChanged: (val) {
                                email = val;
                              },
                            ),
                            if (widget.mode == ProfileMode.complete)
                              Padding(
                                padding: EdgeInsets.only(top: 10.0.h),
                                child: Row(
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
                                              // materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              // visualDensity: VisualDensity(horizontal: -2, vertical: -2),
                                            ),
                                          );
                                        }),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                            text: "AgreeFor".tr,
                                            style: almaraiRegular.copyWith(
                                                color: textGrayColor4,
                                                fontSize: 18.sp),
                                            children: [
                                              TextSpan(
                                                text: "TermsAndConditions".tr,
                                                style: almaraiRegular.copyWith(
                                                    fontSize: 20.sp,
                                                    color: Colors.black),
                                                recognizer:
                                                    TapGestureRecognizer()
                                                      ..onTap = () =>
                                                          Navigator.of(context)
                                                              .push(
                                                            MaterialPageRoute(
                                                                builder:
                                                                    (context) =>
                                                                        const PrivacyScreen()),
                                                          ),
                                              )
                                            ]),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: CustomBtnWidget(
                                  isLoading: isLoading,
                                  text: widget.mode == ProfileMode.complete
                                      ? 'Continue'.tr
                                      : 'Change'.tr,
                                  onTap: widget.mode == ProfileMode.complete
                                      ? complete
                                      : update),
                            ),
                            if (widget.mode == ProfileMode.complete)
                              Padding(
                                padding: EdgeInsets.only(bottom: 20.0.h),
                                child: Text(
                                  'PleaseCompletePersonalAccountToContinue'.tr,
                                  style:
                                      almaraiRegular.copyWith(color: redColor1),
                                ),
                              )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
