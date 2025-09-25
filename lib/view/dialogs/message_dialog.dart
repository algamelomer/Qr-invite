import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/utils/themes/colors.dart';

import '../../utils/themes/fonts.dart';

class MessageDialog extends StatefulWidget {
  final String? title;
  final String? message;
  final void Function()? onTap;

  const MessageDialog({
    super.key,
    this.title,
    this.message,
    this.onTap,
  });

  @override
  State<MessageDialog> createState() => _MessageDialogState();
}

class _MessageDialogState extends State<MessageDialog> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 40.0.w, vertical: 24.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 20.0),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Text(widget.title ?? 'Alert'.tr,
                      style: almaraiBold.copyWith(fontSize: 28.sp)),
                  SizedBox(
                    height: 32.h,
                  ),
                  Text(widget.message ?? '',
                      style: almaraiRegular.copyWith(color: textBlackColor1)),
                  SizedBox(
                    height: 12.h,
                  ),
                  Divider(
                    height: 30.h,
                  ),
                  InkWell(
                      onTap: widget.onTap ??
                          () {
                            Navigator.of(context).pop();
                          },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'OK'.tr,
                            style: almaraiRegular.copyWith(color: Colors.blue),
                          ),
                        ],
                      ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
