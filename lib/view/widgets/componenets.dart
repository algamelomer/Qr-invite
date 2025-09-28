import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:invite_app/utils/themes/colors.dart';
import 'package:invite_app/utils/themes/fonts.dart';

AppBar appBar(String title,
    {Function()? onBack, Color? backgroudColor, bool hasBackButton = true}) {
  return AppBar(
    backgroundColor: backgroudColor,
    centerTitle: true,
    title: Text(
      title,
      style:
          almaraiBoldGray.copyWith(fontSize: 24.sp), //, color: textBlackColor1
    ),
    elevation: 0,
    leadingWidth: Get.width / 3,
    toolbarHeight: 80.h,
    leading: hasBackButton
        ? GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              Get.back();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.arrow_back_ios, color: textGrayColor4),
                  Text(
                    'Back'.tr,
                    style: almaraiBoldGray.copyWith(fontSize: 24.sp),
                  ),
                ],
              ),
            ),
          )
        // Row(
        //     children: [
        //       SizedBox(width: 16.w),
        //       Container(
        //         decoration: BoxDecoration(
        //           color: Colors.white,
        //           borderRadius: BorderRadius.circular(12),
        //           border: Border.all(color: const Color(0xffC0C0C0)),
        //         ),
        //         child: IconButton(
        //           visualDensity: VisualDensity.compact,
        //           onPressed: onBack ??
        //               () {
        //                 Get.back();
        //               },
        //           icon: Icon(
        //             Icons.arrow_back_ios_new,
        //             size: 20.sp,
        //             color: textBlackColor1,
        //           ),
        //         ),
        //       ),
        //     ],
        //   )
        : null,
  );
}
