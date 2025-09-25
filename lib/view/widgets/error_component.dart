import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../utils/constants.dart';

class ErrorComponent extends StatelessWidget {
  final Function onTryAgainTap;

  ErrorComponent({
    required this.onTryAgainTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
        child: Container(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SvgPicture.asset(
                  '${assetsPath}error.svg',
                ),
                SizedBox(
                  height: 20.h,
                ),
                Text('SomethingWentWrong'.tr,
                    style: TextStyle(
                        fontSize: 24.sp, color: Colors.redAccent[400])),
                SizedBox(
                  height: 20.h,
                ),
                InkWell(
                  onTap: onTryAgainTap as void Function()?,
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.4,
                    alignment: Alignment.center,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      color: Theme.of(context).primaryColor,
                    ),
                    child: Text('TryAgain'.tr,
                        style: TextStyle(fontSize: 18.sp, color: Colors.white)),
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
