import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:invite_app/view/screens/support/support_controller.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import '../../../utils/helpers.dart';
import '../../../utils/themes/fonts.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SupportController>(
        init: SupportController(),
        builder: (controller) {
          return Scaffold(
            appBar: appBar("HelpAndSupport".tr),
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 60.h,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Text(
                      'InCaseYouHaveAnyIssueContactUs'.tr,
                      style: almaraiBoldGray.copyWith(
                          fontSize: 24.sp, height: 1.4),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    height: 40.h,
                  ),
                  ...controller.items.map((e) => Container(
                      margin: EdgeInsets.only(bottom: 20.h),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            launchURL(e.url);
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset('$assetsPath${e.icon}.svg'),
                                SizedBox(width: 12.w),
                                Text(
                                  e.name.tr,
                                  style: almaraiBold.copyWith(
                                      color: Colors.white, fontSize: 24.sp),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )))
                ],
              ),
            ),
          );
        });
  }
}
