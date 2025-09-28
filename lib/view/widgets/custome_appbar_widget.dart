import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../utils/themes/colors.dart';
import './back_btn_widget.dart';

import '../../utils/themes/fonts.dart';

class CustomeAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final String? title;
  final bool hasBackBtn;
  final Function()? onBackBtnTap;
  final double? height;

  const CustomeAppBarWidget(
      {super.key,
      this.title,
      this.hasBackBtn = true,
      this.onBackBtnTap,
      this.height});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: Text(
        title ?? '',
        style: almaraiBoldGray.copyWith(fontSize: 24.sp),
      ),
      automaticallyImplyLeading: false,
      leadingWidth: MediaQuery.of(context).size.width / 3,
      leading: hasBackBtn
          ? Row(
              children: [
                BackBtnWidget(
                  onTap: onBackBtnTap,
                ),
              ],
            )
          : null,
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(height ?? 85.h);
}
