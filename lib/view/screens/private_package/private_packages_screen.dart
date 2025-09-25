import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/utils/themes/colors.dart';
import 'package:invite_app/view/screens/private_package/payment_methods_sheet.dart';
import 'package:invite_app/view/screens/private_package/private_packages_controller.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:invite_app/view/widgets/image_placeholder_component.dart';
import '../../../utils/themes/fonts.dart';

class PrivatePackagesScreen extends StatelessWidget {
  const PrivatePackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PrivatePackagesController>(
        init: PrivatePackagesController(),
        builder: (controller) {
          return Scaffold(
            appBar: appBar("timePackages".tr),
            body: SafeArea(
              child: controller.loading
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: 20.h),
                          Column(
                            children: List.generate(
                                controller.privateInvitations.length, (index) {
                              var item = controller.privateInvitations[index];
                              return Container(
                                height: 110.h,
                                margin: EdgeInsets.only(bottom: 12.h),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        offset: const Offset(0, 3),
                                        color: shadowColor,
                                        blurRadius: 6,
                                      ),
                                    ],
                                    borderRadius: BorderRadius.circular(10)),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 8.h, horizontal: 10.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            child: CachedNetworkImage(
                                              imageUrl: item.image,
                                              fit: BoxFit.cover,
                                              width: 80.w,
                                              height: 90.h,
                                              placeholder: (context, url) =>
                                                  ImagePlaceholderComponent(),
                                              errorWidget: (context, url,
                                                      error) =>
                                                  const Center(
                                                      child: Icon(Icons.error)),
                                            ),
                                          ),
                                          SizedBox(width: 10.w),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                SizedBox(height: 2.h),
                                                Text(
                                                    Get.locale?.languageCode ==
                                                            "en"
                                                        ? item.name.nameEn
                                                        : item.name.nameAr,
                                                    style: almaraiBold.copyWith(
                                                        fontSize: 22.sp)),
                                                Text(
                                                  "${item.prise} ${"sar".tr}",
                                                  style:
                                                      almaraiRegular.copyWith(
                                                          color: textGrayColor3,
                                                          fontSize: 20.sp),
                                                ),
                                                SizedBox(
                                                  height: 2.h,
                                                ),
                                                Text(
                                                  '${'validFor'.tr} ${item.maxDate!.tr}',
                                                  textAlign: TextAlign.end,
                                                  style:
                                                      almaraiRegular.copyWith(
                                                    color: Colors.black,
                                                    fontSize: 20.sp,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5.h,
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          controller.isSubscribed(item.id)
                                              ? Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 12.w,
                                                      vertical: 6.h),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    "subscribed".tr,
                                                    style: almaraiBold.copyWith(
                                                        fontSize: 18,
                                                        color: Colors.white),
                                                  ),
                                                )
                                              : GestureDetector(
                                                  behavior: HitTestBehavior
                                                      .translucent,
                                                  onTap: () {
                                                    if (Platform.isAndroid) {
                                                      controller
                                                          .payOrderCredit(item);
                                                    } else {
                                                      openPaymentBottomSheet(
                                                          item);
                                                    }
                                                  },
                                                  child: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 12.w,
                                                            vertical: 6.h),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Text(
                                                      "subscribe".tr,
                                                      style:
                                                          almaraiBold.copyWith(
                                                              fontSize: 18,
                                                              color:
                                                                  Colors.white),
                                                    ),
                                                  ),
                                                )
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          SizedBox(
                            height: 40.h,
                          ),
                        ],
                      ),
                    ),
            ),
          );
        });
  }
}
