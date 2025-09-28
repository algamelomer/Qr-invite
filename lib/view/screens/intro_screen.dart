import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../utils/constants.dart';
import '../../utils/themes/fonts.dart';
import '../widgets/custom_btn_widget.dart';
import '../../models/intro_item_model.dart';
import '../../utils/themes/colors.dart';
import 'auth/login_screen.dart';
import 'bottom_navigation_screens/bottom_navigation_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  late List<IntroItemModel> items;
  int index = 0;
  late PageController _controller;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _controller = PageController();
    items = [
      const IntroItemModel(
          id: 1,
          img: '1',
          title: 'دعوة QR سهّلها عليك',
          description:
              'صارت مناسبتك منظمة أكثر، بدقة أكبر، وبسهولة تختصر عليك الكثير!'),
      const IntroItemModel(
          id: 2,
          img: '2',
          title: 'خيارات إرسال متعددة',
          description:
              'ارفع تصميم بطاقة دعوتك على التطبيق وهو يوصّلها عنك ، ترسل بطاقة الدخول متضمّنة الباركود إلى جهات اتصالك واتساب قبل المناسبة ، بحيث يسمح للمدعو بالدخول'),
      const IntroItemModel(
          id: 3,
          img: '3',
          title: 'أمان عالي',
          description:
              'يُستخدم رمز الاستجابة السريعة QR مرة واحدة فقط، وتتم مطابقته مع البيانات المسجلة'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(top: 32.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => BottomNavigationScreen()));
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 10.h,
                      ),
                      Text(
                        'Skip'.tr,
                        style: almaraiBoldGray.copyWith(
                            fontSize: 22.sp,
                            decoration: TextDecoration.underline),
                      ),
                      // Container(
                      //   margin: EdgeInsetsDirectional.only(start: 20.w, end: 5.w),
                      //   child: Icon(
                      //     Icons.arrow_forward_ios,
                      //     color: textGrayColor4,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 80.h,
              ),
              Expanded(
                child: PageView.builder(
                    controller: _controller,
                    itemCount: items.length,
                    scrollDirection: Axis.horizontal,
                    onPageChanged: (index) {
                      this.index = index;
                      setState(() {});
                    },
                    itemBuilder: (context, index) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            child: Image.asset(
                              '${assetsPath}${items[index].img}.png',
                              height: MediaQuery.of(context).size.height * 0.3,
                              width: MediaQuery.of(context).size.width * 0.6,
                            ),
                          ),
                          SizedBox(
                            height: 30.h,
                          ),
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.only(top: 40.h) +
                                  EdgeInsets.symmetric(horizontal: 20.w),
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(32),
                                      topRight: Radius.circular(32))),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    items[index].title,
                                    style: almaraiBold,
                                  ),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        items[index].description,
                                        textAlign: TextAlign.center,
                                        style: almaraiBoldGray.copyWith(
                                            fontSize: 22.sp, height: 1.5),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
              ),
              Container(
                color: Colors.white,
                padding: EdgeInsets.only(top: 30.h) +
                    EdgeInsets.symmetric(horizontal: 20.w),
                width: double.infinity,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(bottom: 30.0.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ...items.map((e) => InkWell(
                                onTap: () {
                                  index = items.indexOf(e);
                                  _controller.jumpToPage(index);
                                  setState(() {});
                                },
                                child: Container(
                                  height: 5.h,
                                  width: 30.w,
                                  margin: EdgeInsets.symmetric(horizontal: 5.w),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3),
                                      color: index == items.indexOf(e)
                                          ? Colors.black
                                          : iconColor2),
                                ),
                              ))
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 30.0.h),
                      child: CustomBtnWidget(
                          text:
                              index == items.length - 1 ? 'Done'.tr : 'Next'.tr,
                          onTap: () {
                            if (index < items.length - 1) {
                              index++;
                              _controller.jumpToPage(index);
                              setState(() {});
                            } else if (index == items.length - 1) {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) =>
                                      BottomNavigationScreen()));
                            }
                          }),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
