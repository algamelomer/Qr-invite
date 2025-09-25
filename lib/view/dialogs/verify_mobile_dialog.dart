import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../utils/constants.dart';
import '../../utils/themes/fonts.dart';
import '../screens/auth/verify_mobile_screen.dart';
import '../widgets/custom_btn_widget.dart';
import '../widgets/icon_btn_widget.dart';

class VerifyMobileDialog extends StatelessWidget {
  const VerifyMobileDialog({super.key, this.action});
  final Function? action;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 15.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),

            // height: MediaQuery.of(context).size.height*0.4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 20.h,
                ),
                IconButtonWidget(
                  iconName: "whatsapp",
                  borderColor: Colors.black,
                  iconColor: Colors.black,
                ),
                SizedBox(
                  height: 20.h,
                ),
                Text(
                  'CodeHasBeenSend'.tr,
                  style: almaraiBold,
                ),
                SizedBox(
                  height: 14.h,
                ),
                Text(
                  'CheckYourWhatsapp'.tr,
                  style: almaraiBoldGray.copyWith(fontSize: 20.sp),
                ),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  alignment: Alignment.bottomCenter,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomBtnWidget(
                        padding: EdgeInsets.symmetric(
                            vertical: 10.h, horizontal: 5.w),
                        text: 'EnterOtpCode'.tr,
                        color: Colors.black,
                        textColor: Colors.white,
                        fontSize: 22.sp,
                        onTap: action ??
                            () {
                              //  Navigator.of(context).push(MaterialPageRoute(builder:(context)=>VerifyMobileScreen()));
                            },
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
