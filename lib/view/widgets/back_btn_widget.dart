import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../utils/themes/colors.dart';
import '../../utils/themes/fonts.dart';

class BackBtnWidget extends StatelessWidget {
  final Function()? onTap;

  const BackBtnWidget({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ??
          () {
            Navigator.pop(context);
          },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.arrow_back_ios, color: textGrayColor4),
            Text(
              'Back'.tr,
              style: almaraiBoldGray.copyWith(fontSize: 24.sp),
            ),
          ],
        ),
      ),
    );
  }
}
