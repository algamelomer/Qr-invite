import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/themes/fonts.dart';

class CustomAlertDialog extends StatefulWidget {
  final String? title;
  final String? content;
  final String? confirmText;
  final String? cancelText;
  const CustomAlertDialog({
    super.key,
    this.title,
    this.content,
    this.confirmText,
    this.cancelText,
  });

  @override
  _CustomAlertDialogState createState() => _CustomAlertDialogState();
}

class _CustomAlertDialogState extends State<CustomAlertDialog> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      titleTextStyle: almaraiBold.copyWith(fontSize: 24.sp),
      contentTextStyle: almaraiRegular.copyWith(
        color: Colors.black,
      ),
      titlePadding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 20.w),
      contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
      actionsPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
      title: Text(
        widget.title ?? '',
      ),
      content: Text(
        widget.content ?? '',
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: Text(widget.cancelText ?? 'No'.tr.toUpperCase(),
              style: almaraiRegular.copyWith(color: Colors.blue)),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          child: Text(
            widget.confirmText ?? 'Yes'.tr.toUpperCase(),
            style: almaraiRegular.copyWith(color: Colors.blue),
          ),
        ),
      ],
    );
  }
}
