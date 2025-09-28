import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../widgets/custom_btn_widget.dart';
import '../../utils/constants.dart';
import '../../utils/themes/colors.dart';
import '../../utils/themes/fonts.dart';
import 'bottom_navigation_screens/bottom_navigation_screen.dart';

class MessageScreen extends StatefulWidget {
  bool isPrivateInvitation = false;
  MessageScreen({super.key, this.isPrivateInvitation = false});

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('${assetsPath}done.svg'),
            SizedBox(
              height: 30.h,
            ),
            Text(
              'Thanks'.tr,
              style: almaraiBold.copyWith(color: textGrayColor9),
            ),
            SizedBox(
              height: 14.h,
            ),
            Text(
              widget.isPrivateInvitation
                  ? 'InvitationsSendSuccessfully'.tr
                  : 'PaymentCompletedSuccessfully'.tr,
              style: almaraiBold.copyWith(color: textGrayColor9),
            ),
            SizedBox(
              height: 50.h,
            ),
            CustomBtnWidget(
                text: 'ManageMyInvitations'.tr,
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                          settings: const RouteSettings(name: mainScreenRoute),
                          builder: (context) => BottomNavigationScreen(
                                index: 0,
                              )),
                      (route) => false);
                }),
          ],
        ),
      ),
    );
  }
}
