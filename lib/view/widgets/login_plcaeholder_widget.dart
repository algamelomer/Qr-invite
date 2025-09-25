import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:invite_app/view/widgets/custom_container_widget.dart';

import '../../utils/themes/fonts.dart';
import '../screens/auth/login_screen.dart';

class LoginPlcaeholderWidget extends StatelessWidget {
  final IconData? icon;
  final String? desc;
  const LoginPlcaeholderWidget({super.key, this.icon, this.desc});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: CustomContainer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    icon ?? Icons.login_outlined,
                    size: 80.w,
                  ),
                  SizedBox(
                    height: 30.h,
                  ),
                  Text(
                    desc ?? 'LoginRequiredToShow'.tr,
                    style: almaraiBold.copyWith(fontSize: 24.sp),
                  ),
                  SizedBox(
                    height: 30.h,
                  ),
                  ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => LoginScreen()));
                      },
                      child: Text(
                        'Login'.tr,
                        style: TextStyle(color: Colors.white),
                      ))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
