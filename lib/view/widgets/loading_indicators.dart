import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:invite_app/utils/themes/colors.dart';
import 'package:invite_app/utils/themes/fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget loadingIndicator() {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SpinKitDoubleBounce(
          color: textGrayColor1,
          size: 36,
        ),
        SizedBox(height: 16.h),
        Text(
          'processingRequest'.tr,
          style: almaraiBold.copyWith(color: textBlackColor1, fontSize: 24.sp),
        )
      ],
    ),
  );
}
