import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:invite_app/models/invitation_item_model.dart';
import 'package:invite_app/utils/themes/fonts.dart';
import 'package:invite_app/view/screens/private_package/private_packages_controller.dart';

openPaymentBottomSheet(InvitationItemModel item) {
  Get.bottomSheet(
    GetBuilder<PrivatePackagesController>(builder: (controller) {
      return ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: Get.height * 0.75, minWidth: Get.width),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Container(
                  width: 36.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                      color: const Color(0x667F7F7F),
                      borderRadius: BorderRadius.circular(8))),
              const SizedBox(height: 16),
              Flexible(
                  child: SafeArea(
                      child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 12.h),
                    if (Platform.isIOS) ...{
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          Get.back();
                          controller.payOrderApplePay(item);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          margin: EdgeInsets.only(bottom: 20.h),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(200),
                            border: Border.all(
                              color: Colors.grey,
                              width: 0.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color(0x08000000),
                                  blurRadius: 60,
                                  spreadRadius: 0,
                                  offset: Offset(6, 6)),
                            ],
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "apple_pay".tr,
                                  style: almaraiBold.copyWith(fontSize: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    },
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        Get.back();
                        controller.payOrderCredit(item);
                      },
                      child: Container(
                        alignment: Alignment.center,
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(200),
                          border: Border.all(
                            color: Colors.grey,
                            width: 0.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x08000000),
                                blurRadius: 60,
                                spreadRadius: 0,
                                offset: Offset(6, 6)),
                          ],
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "credit_card".tr,
                                style: almaraiBold.copyWith(fontSize: 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ))),
            ],
          ));
    }),
    backgroundColor: Colors.white,
    elevation: 5,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(16.sp),
        topRight: Radius.circular(16.sp),
      ),
    ),
    enableDrag: true,
    isScrollControlled: true,
  );
}
