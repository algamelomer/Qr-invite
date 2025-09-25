import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:invite_app/view/screens/privacy/privacy_screen.dart';
import 'package:invite_app/view/screens/private_package/private_packages_screen.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../../../models/app_locale.dart';
import '../../../../models/user.dart';
import '../../auth/login_screen.dart';
import '../../../../models/api_response.dart';
import '../../../../utils/Api_Service.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/get_storage.dart';
import '../../../dialogs/alert_dialog.dart';
import '../../../widgets/custome_appbar_widget.dart';
import '../../../../utils/helpers.dart';
import '../../../../utils/themes/colors.dart';
import '../../../../utils/themes/fonts.dart';
import '../../../dialogs/edit_profile_dialog.dart';
import '../../Marketing_screen.dart';
import '../../support/help_and_support_screen.dart';
import '../../html_content_screen.dart';
import '../bottom_navigation_screen.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  late final GetStorageUtil _getStorageUtil;
  User? user;
  late final ApiServices apiServices;
  late List<AppLocal> locales;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getStorageUtil = GetStorageUtil();
    if (_getStorageUtil.isLogin()) {
      user = _getStorageUtil.getUser();
      apiServices = ApiServices();
      print(user?.token);
    }
    locales = [
      const AppLocal(name: 'عربي', local: Locale('ar', 'SA')),
      AppLocal(name: 'En', local: Locale('en', 'US')),
    ];
  }

  Future<void> logout() async {
    context.loaderOverlay.show();

    try {
      ApiResponse response = await apiServices.logout();
      if (response.code == 200) {
        _getStorageUtil.logout();
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
                settings: const RouteSettings(name: mainScreenRoute),
                builder: (context) => BottomNavigationScreen()),
            (route) => false);
      } else {
        final snackBar = SnackBar(
          content: Text(response.message?.toString() ?? ''),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
      context.loaderOverlay.hide();
    } on Exception catch (e) {
      print('error login page');
      context.loaderOverlay.hide();
    }
  }

  Future<void> deleteAccount() async {
    context.loaderOverlay.show();

    try {
      ApiResponse response = await apiServices.deleteAccount();
      if (response.code == 200) {
        _getStorageUtil.logout();
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
                settings: const RouteSettings(name: mainScreenRoute),
                builder: (context) => BottomNavigationScreen()),
            (route) => false);
      } else {
        final snackBar = SnackBar(
          content: Text(response.message?.toString() ?? ''),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
      context.loaderOverlay.hide();
    } on Exception catch (e) {
      print('error login page');
      context.loaderOverlay.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(
        'MyAccount'.tr,
        hasBackButton: false,
        // height: 60.h,
      ),
      body: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: 20.w) + EdgeInsets.only(top: 50.h),
        child: Column(
          children: [
            if (_getStorageUtil.isLogin())
              ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12)),
                child: Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadiusDirectional.only(
                                  bottomEnd: Radius.circular(12)),
                              color: iconColor,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              'PersonalData'.tr,
                              style: almaraiBoldGray.copyWith(fontSize: 18.sp),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              openDialog(
                                      context,
                                      EditProfileDialog(
                                          //  mode: ProfileMode.complete,
                                          ))
                                  .then((value) {
                                if (value != null) {
                                  if ((value as bool) == true) {
                                    print('claos dialog $value');
                                    setState(() {
                                      user = _getStorageUtil.getUser();
                                    });
                                  }
                                }
                              });
                            },
                            child: Container(
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadiusDirectional.only(
                                    bottomStart: Radius.circular(12)),
                                color: Colors.black,
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8, horizontal: 30),
                              child: Text(
                                'Edit'.tr,
                                style: almaraiBold.copyWith(
                                    fontSize: 16.sp, color: textGrayColor5),
                              ),
                            ),
                          )
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                              start: 10.w, end: 40.w),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${'Name'.tr}",
                                    style: almaraiBold.copyWith(
                                        fontSize: 18.sp,
                                        color: textBlackColor1),
                                  ),
                                  Text(
                                    user?.name ?? "",
                                    style: almaraiBoldGray,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 20.h,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${'Email'.tr}",
                                    style: almaraiBold.copyWith(
                                        fontSize: 18.sp,
                                        color: textBlackColor1),
                                  ),
                                  Text(
                                    user?.email ?? "",
                                    style: almaraiBoldGray,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            Divider(
              color: borderGrayColor3,
              thickness: 2,
            ),
            if (_getStorageUtil.isLogin()) ...{
              SettingsItemWidget(
                title: 'ShareAndWin'.tr,
                iconName: 'marketing',
                onTap: () {
                  Navigator.of(context)
                      .push(MaterialPageRoute(
                          builder: (context) => const MarketingScreen()))
                      .then((value) => setState(() {}));
                },
              ),
              // TODO: Check if user can see private packages
              if (_getStorageUtil.getUser().subscription == "vip")
                SettingsItemWidget(
                  title: 'timePackages'.tr,
                  iconName: 'packages',
                  onTap: () {
                    Navigator.of(context)
                        .push(MaterialPageRoute(
                            builder: (context) =>
                                const PrivatePackagesScreen()))
                        .then((value) => setState(() {}));
                  },
                ),
            },
            SettingsItemWidget(
              title: 'Language'.tr,
              iconName: 'lang',
              hasTail: false,
              tail: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ...locales.map((e) => InkWell(
                              onTap: () async {
                                //                 SharedPreferences.getInstance().then((prefs) {
                                // var currentLanguage =
                                //     prefs.getString(MemoryCashedVariables.languageCode);
                                // if (currentLanguage == 'en') {
                                //   prefs.setString(MemoryCashedVariables.languageCode, 'ar');
                                //   SharedVariables.appLanguage = 'ar';
                                //   registerCustomWebEngageEvent(
                                //       eventName: 'Language Selected',
                                //       attributes: {'Language': 'ar'});
                                // } else {
                                //   prefs.setString(MemoryCashedVariables.languageCode, 'en');
                                //   SharedVariables.appLanguage = 'en';
                                //   registerCustomWebEngageEvent(
                                //       eventName: 'Language Selected',
                                //       attributes: {'Language': 'en'});
                                // }
                                Get.updateLocale(Locale(e.local.languageCode));
                                // });
                                // await context.setLocale(e.local);
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Get.locale?.languageCode ==
                                            e.local.languageCode
                                        ? Colors.black
                                        : Colors.white,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                      vertical: 5.h, horizontal: 10.w),
                                  child: Center(
                                    child: Text(
                                      e.name,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Get.locale?.languageCode ==
                                                e.local.languageCode
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ))
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SettingsItemWidget(
              title: 'HelpAndSupport'.tr,
              iconName: 'support',
              onTap: () {
                Navigator.of(context)
                    .push(MaterialPageRoute(
                        builder: (context) => const HelpAndSupportScreen()))
                    .then((value) => setState(() {}));
              },
            ),
            SettingsItemWidget(
              title: 'TermsAndConditions'.tr,
              iconName: 'info',
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const PrivacyScreen()));
              },
            ),
            if (_getStorageUtil.isLogin())
              SettingsItemWidget(
                title: 'LogOut'.tr,
                hasTail: false,
                color: redColor1,
                iconName: 'logout',
                onTap: () {
                  openDialog(
                      context,
                      CustomAlertDialog(
                        title: 'LogOut'.tr,
                        content: 'ConfirmLogout'.tr,
                      )).then((val) {
                    if (val != null) {
                      if (val as bool) {
                        logout();
                      }
                    }
                  });
                },
              ),
            if (_getStorageUtil.isLogin())
              SettingsItemWidget(
                title: 'DeleteAccount'.tr,
                hasTail: false,
                color: redColor1,
                iconName: 'delete_acount',
                onTap: () {
                  openDialog(
                      context,
                      CustomAlertDialog(
                        title: 'DeleteAccount'.tr,
                        content: 'DeleteAccountConfirmation'.tr,
                      )).then((val) {
                    if (val != null) {
                      if (val as bool) {
                        deleteAccount();
                      }
                    }
                  });
                },
              ),
            if (!_getStorageUtil.isLogin())
              SettingsItemWidget(
                title: 'Login'.tr,
                hasTail: false,
                iconName: 'person',
                onTap: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => LoginScreen()));
                },
              )
          ],
        ),
      ),
    );
  }
}

class SettingsItemWidget extends StatelessWidget {
  final String? title;
  final String iconName;
  final bool hasTail;
  final Color? color;
  final Function()? onTap;
  final Widget? tail;
  const SettingsItemWidget({
    super.key,
    this.title,
    required this.iconName,
    this.hasTail = true,
    this.onTap,
    this.color,
    this.tail,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(bottom: 5),
        decoration: BoxDecoration(
            border:
                Border(bottom: BorderSide(color: borderGrayColor3, width: 2))),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              margin: const EdgeInsetsDirectional.only(end: 16),
              // decoration: BoxDecoration(
              //   color: iconColor,
              //   borderRadius: BorderRadius.circular(8),
              // ),
              child: SvgPicture.asset(
                '${assetsPath}$iconName.svg',
                fit: BoxFit.fill,
                height: 25.h,
                width: 25.w,
              ),
            ),
            Expanded(
                child: Text(
              this.title ?? '',
              style: almaraiBoldGray.copyWith(color: color, fontSize: 20.sp),
            )),
            if (hasTail)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: textGrayColor4,
              ),
            if (tail != null) tail!
          ],
        ),
      ),
    );
  }
}
