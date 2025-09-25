import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';
import 'package:awesome_bottom_bar/widgets/inspired/inspired.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../models/user.dart';
import '../../../utils/constants.dart';
import '../../../utils/enums.dart';
import '../../../utils/get_storage.dart';
import '../../../utils/themes/fonts.dart';

import '../../../utils/themes/colors.dart';
import '../../dialogs/edit_profile_dialog.dart';
import '../../widgets/login_plcaeholder_widget.dart';
import './screens/home_screen.dart';
import './screens/my_invitations_screen.dart';
import './screens/my_notification_screen.dart';
import './screens/my_profile_screen.dart';

class BottomNavigationScreen extends StatefulWidget {
  final int? index;
  BottomNavigationScreen({super.key, this.index = 1});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.index!);
    index = widget.index!;
    _getStorageUtil = GetStorageUtil();

    Future.delayed(Duration.zero, () {
      if (_getStorageUtil.isLogin()) {
        user = _getStorageUtil.getUser();
        print('user verified ${user.userVerified}');
        print('user name ${user.name}');
        if (user.userVerified == null) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => WillPopScope(
              onWillPop: () async => false,
              child: EditProfileDialog(
                mode: ProfileMode.complete,
              ),
            ),
          );
        }
      }
    });
  }

  late final GetStorageUtil _getStorageUtil;
  late User user;
  late int index;
  late PageController _pageController;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        child: PageView(
          controller: _pageController,
          allowImplicitScrolling: false,
          physics: NeverScrollableScrollPhysics(),
          children: [
            _getStorageUtil.isLogin()
                ? MyInvitationsScreen()
                : LoginPlcaeholderWidget(
                    icon: Icons.menu,
                  ),
            HomeScreen(),
            _getStorageUtil.isLogin()
                ? MyNotificationsScreen()
                : LoginPlcaeholderWidget(
                    icon: Icons.notifications,
                  ),
            MyProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: BottomBarInspiredOutside(
        height: MediaQuery.of(context).viewPadding.bottom > 0 ? 64.sp : 50.sp,
        items: [
          TabItem(icon: Icons.menu, title: 'MyInvitations'.tr),
          TabItem(
            icon: Icons.home,
            title: 'Home'.tr,
          ),
          TabItem(
            icon: Icons.notifications,
            title: 'MyNotifications'.tr,
          ),
          TabItem(
            icon: Icons.person,
            title: 'MyAccount'.tr,
          ),
        ],
        backgroundColor: Colors.white,
        colorSelected: Colors.white,
        color: Colors.grey,
        indexSelected: index,
        onTap: (int index) {
          _pageController.jumpToPage(
            index,
          );

          setState(() {
            this.index = index;
            print('bottom tapped $index');
          });
        },
        top: -15,
        animated: true,
        itemStyle: ItemStyle.circle,
        isAnimated: true,
        chipStyle: const ChipStyle(
          drawHexagon: false,
          background: Colors.black,
          size: 40,
        ),
        iconSize: 35.sp,
        titleStyle:
            almaraiBold.copyWith(color: textGrayColor8, fontSize: 14.sp),
      ),
    );
  }
}
