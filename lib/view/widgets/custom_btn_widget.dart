import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/constants.dart';

import '../../utils/themes/colors.dart';

class CustomBtnWidget extends StatefulWidget {
  final String? text;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final double? width;
  final Function onTap;
  final double height;
  final double? borderRadius;
  final double? fontSize;
  final bool hasBorder;
  final bool isEnabled;
  bool isLoading;
  final String? iconName;
  final EdgeInsets? padding;
  final Widget? footer;
  CustomBtnWidget({
    required this.text,
    this.isLoading = false,
    this.color,
    this.borderColor,
    this.width,
    this.textColor,
    this.height = 65,
    required this.onTap,
    this.hasBorder = true,
    this.isEnabled = true,
    this.iconName,
    this.padding,
    this.fontSize,
    this.borderRadius = 10,
    this.footer,
  }) {
    this.isLoading = isLoading ?? false;
  }

  @override
  _CustomBtnWidgetState createState() => _CustomBtnWidgetState();
}

class _CustomBtnWidgetState extends State<CustomBtnWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: !widget.hasBorder
            ? null
            : Border.all(
                color: !widget.isEnabled
                    ? iconColor
                    : widget.borderColor ?? Colors.black),
        borderRadius: BorderRadius.circular(widget.borderRadius!),
        color: !widget.isEnabled
            ? iconColor
            : widget.isLoading
                ? Colors.grey
                : widget.color ?? Colors.black,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: !widget.isEnabled
              ? null
              : widget.isLoading
                  ? null
                  : widget.onTap as void Function()?,
          borderRadius: BorderRadius.circular(widget.borderRadius!),
          child: Container(
            padding: widget.padding ??
                EdgeInsets.symmetric(vertical: 20.h, horizontal: 15.w),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (widget.iconName != null)
                      Container(
                          height: 25.h,
                          width: 25.w,
                          margin: EdgeInsetsDirectional.only(end: 5.w),
                          child: SvgPicture.asset(
                            '$assetsPath${widget.iconName}.svg',
                            fit: BoxFit.scaleDown,
                          )),
                    Text(
                      widget.text!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Almarai',
                        color: !widget.isEnabled
                            ? Colors.white
                            : widget.textColor ?? Colors.white,
                        fontSize: widget.fontSize ?? 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.isLoading) ...{
                      SizedBox(width: 12.w),
                      SizedBox(
                        width: 20.sp,
                        height: 20.sp,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    }
                  ],
                ),
                if (widget.footer != null) widget.footer!
              ],
            ),
          ),
        ),
      ),
    );
  }
}
