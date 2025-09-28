import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/themes/colors.dart';

import '../../utils/constants.dart';
import '../../utils/themes/fonts.dart';
import '../screens/auth/verify_mobile_screen.dart';
import '../widgets/custom_btn_widget.dart';
import '../widgets/icon_btn_widget.dart';

class CheckQrResultDialog extends StatelessWidget {
  final bool isAllowed;
  final String? message;
  const CheckQrResultDialog({
    super.key,
    required this.isAllowed,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),

            // height: MediaQuery.of(context).size.height*0.4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 20.h,
                ),
                SvgPicture.asset(
                  '${assetsPath}${isAllowed ? "allowed" : "not-allowed"}.svg',
                  height: 80.h,
                  width: 80.h,
                ),
                SizedBox(
                  height: 20.h,
                ),
                Text(
                  message != null
                      ? message ?? ''
                      : isAllowed
                          ? 'AllowedToEnter'.tr
                          : 'NotAllowedToEnter'.tr,
                  style: almaraiBold.copyWith(
                      color: isAllowed ? greenColor1 : redColor1),
                ),
                SizedBox(
                  height: 14.h,
                ),
                Text(
                  isAllowed
                      ? 'CheckedAndRegistered'.tr
                      : 'SorryWeCantAllowYouToEnter'.tr,
                  style: almaraiBoldGray,
                ),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 30.h),
                  alignment: Alignment.bottomCenter,
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomBtnWidget(
                          text: 'ContinueChecking'.tr,
                          padding: EdgeInsets.symmetric(
                            vertical: 15.h,
                          ),
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 20.w,
                      ),
                      Expanded(
                        child: CustomBtnWidget(
                          padding: EdgeInsets.symmetric(
                            vertical: 15.h,
                          ),
                          text: 'Exit'.tr,
                          color: Colors.white,
                          textColor: Colors.black,
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
