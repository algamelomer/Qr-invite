import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../utils/themes/fonts.dart';
import '../widgets/custom_btn_widget.dart';

import '../../utils/themes/colors.dart';

class LogOutDialog extends StatelessWidget {
  const LogOutDialog({super.key, required this.action});
  final Function action;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 24.0),
      child: SingleChildScrollView(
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
                    IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: Icon(
                          Icons.cancel_outlined,
                          color: Colors.black,
                        )),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 30.0.w, vertical: 20.h),
                      child: Column(
                        children: [
                          Text(
                            'YourAboutToLeave'.tr,
                            style: almaraiBold.copyWith(color: textBlackColor1),
                          ),
                          SizedBox(
                            height: 10.h,
                          ),
                          Text(
                            'ThisWillGetYouToLeave'.tr,
                            style: almaraiBoldGray,
                          ),
                          SizedBox(
                            height: 20.h,
                          ),
                          Row(
                            children: [
                              CustomBtnWidget(
                                text: 'Exit'.tr,
                                padding: EdgeInsets.symmetric(
                                    vertical: 10.h, horizontal: 15.w),
                                onTap: () {
                                  action();
                                },
                                hasBorder: false,
                                color: redColor1,
                              ),
                              CustomBtnWidget(
                                text: 'Cancel'.tr,
                                onTap: () {
                                  Navigator.of(context).pop();
                                },
                                hasBorder: false,
                                color: Colors.white,
                                textColor: textGrayColor1,
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
