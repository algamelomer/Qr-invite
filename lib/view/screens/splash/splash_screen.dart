import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:invite_app/utils/themes/colors.dart';
import 'package:invite_app/utils/themes/fonts.dart';
import 'package:invite_app/view/screens/splash/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(
      init: SplashController(),
      builder: (context) {
        return Scaffold(
          // backgroundColor: textBlackColor1,
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  '${assetsPath}splash.jpg',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                bottom: 24.h,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: SpinKitThreeBounce(
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              )
              // Container(
              //   color: textBlackColor1,
              //   alignment: AlignmentDirectional.center,
              //   child: Column(
              //     mainAxisAlignment: MainAxisAlignment.center,
              //     children: [
              //       const Spacer(),
              //       Image.asset(
              //         '${assetsPath}test.png',
              //         width: Get.width * .65,
              //         fit: BoxFit.contain,
              //       ),
              //       SizedBox(height: 4.sp),
              //       Text(
              //         "تنظيم مناسبتك؟ ازهلها عليّ",
              //         style: almaraiBold.copyWith(
              //             color: textGrayColor5, fontSize: 20.sp),
              //       ),
              //       const Spacer(),
              //       SpinKitThreeBounce(
              //         color: Colors.white,
              //         size: 20.sp,
              //       ),
              //       SizedBox(height: 24.sp),
              //     ],
              //   ),
              // ),
            ],
          ),
        );
      },
    );
  }
}
