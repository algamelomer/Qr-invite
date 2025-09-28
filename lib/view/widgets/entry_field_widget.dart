import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:invite_app/utils/iban_formatter.dart';
import 'package:invite_app/utils/mobile_formatter.dart';
import '../../utils/constants.dart';
import '../../utils/themes/fonts.dart';

class EntryFieldWidget extends StatelessWidget {
  final String? iconName;
  final String? title;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final void Function(String?)? onSaved;
  final void Function()? onTap;
  final void Function(String?)? onChanged;
  final TextEditingController? controller;
  final bool rowHint;
  final bool isMobile;
  final bool isPhoneFormat;
  final bool isDigitOnly;
  final bool allowPaste;
  final bool isIBAN;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsets? contentPadding;
  final double? borderWidth;
  final String? suffixText;
  final int? maxLength;
  final bool hideCounter;
  final bool readOnly;
  final TextDirection? textDirection;
  const EntryFieldWidget({
    super.key,
    this.iconName,
    this.title,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.onTap,
    this.onSaved,
    this.onChanged,
    this.controller,
    this.rowHint = false,
    this.isMobile = false,
    this.isPhoneFormat = false,
    this.isDigitOnly = false,
    this.isIBAN = false,
    this.allowPaste = false,
    this.prefixIcon,
    this.suffixIcon,
    this.contentPadding,
    this.borderWidth,
    this.suffixText,
    this.maxLength,
    this.hideCounter = false,
    this.readOnly = false,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(start: 15.w),
                child: Text(
                  title ?? '',
                  style: textFieldTitleStyle,
                ),
              ),
              SizedBox(
                height: 20.h,
              ),
            ],
          ),
        Directionality(
          textDirection: textDirection ??
              (Get.locale?.languageCode == "en"
                  ? TextDirection.ltr
                  : TextDirection.rtl),
          child: TextFormField(
            onTap: onTap,
            readOnly: readOnly,
            inputFormatters: isIBAN
                ? [
                    FilteringTextInputFormatter.allow(RegExp(r'[saSA0-9]')),
                    CardNumberFormatter([4, 4, 4, 4, 4, 4])
                  ]
                : isMobile || isPhoneFormat
                    ? [
                        FilteringTextInputFormatter.digitsOnly,
                        FilteringTextInputFormatter.deny(RegExp('^0+')),
                        MobileFormatter([2, 3, 4])
                      ]
                    : isDigitOnly
                        ? [
                            FilteringTextInputFormatter.digitsOnly,
                          ]
                        : null,
            toolbarOptions: allowPaste
                ? ToolbarOptions(
                    copy: true, paste: true, cut: true, selectAll: true)
                : null,
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            onSaved: onSaved,
            onChanged: onChanged,
            textAlignVertical: TextAlignVertical.center,
            // textAlign: Get.locale?.languageCode == "ar"
            //     ? TextAlign.end
            //     : TextAlign.start,
            // textDirection: Get.locale?.languageCode == "ar"
            //     ? TextDirection.ltr
            //     : TextDirection.ltr,
            cursorColor: Colors.black,
            style: almaraiRegular.copyWith(
              color: Colors.black,
              fontSize: 18,
            ),
            maxLength: maxLength,
            decoration: InputDecoration(
              // hintTextDirection: Get.locale?.languageCode == "ar"
              //     ? TextDirection.ltr
              //     : TextDirection.ltr,
              focusColor: Colors.black,
              hoverColor: Colors.black,
              suffixText: suffixText,
              counter: hideCounter
                  ? Container()
                  : validator == null
                      ? Container()
                      : null,
              // prefixIconConstraints: BoxConstraints(maxWidth: 300),
              prefixIcon: prefixIcon ??
                  (iconName == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: SvgPicture.asset(
                            '$assetsPath${this.iconName}.svg',
                            height: 10.h,
                            width: 10.w,
                          ),
                        )),
              suffixIcon: suffixIcon,
              border: OutlineInputBorder(
                borderSide:
                    BorderSide(color: Colors.grey, width: borderWidth ?? 1),
                borderRadius: BorderRadius.circular(12),
              ),
              fillColor: Colors.black,
              focusedBorder: OutlineInputBorder(
                borderSide:
                    BorderSide(color: Colors.grey, width: borderWidth ?? 1),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide:
                    BorderSide(color: Colors.grey, width: borderWidth ?? 1),
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: contentPadding ??
                  EdgeInsets.symmetric(vertical: 20.h, horizontal: 22.w),
              // isCollapsed: true,
              hintText: hint,
              hintStyle: almaraiRegular.copyWith(fontSize: 18.sp),
            ),
          ),
        ),
      ],
    );
  }
}
