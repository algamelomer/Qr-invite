import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:invite_app/view/dialogs/message_dialog.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import '../../models/api_response.dart';
import '../../models/history_item_model.dart';
import '../../models/user.dart';
import '../../utils/Api_Service.dart';
import '../../utils/constants.dart';
import '../../utils/get_storage.dart';
import '../../utils/helpers.dart';
import '../../utils/themes/fonts.dart';
import '../dialogs/bank_account_dialog.dart';
import '../../utils/themes/colors.dart';
import '../widgets/custom_container_widget.dart';
import '../widgets/custome_appbar_widget.dart';
import '../widgets/error_component.dart';

class MarketingScreen extends StatefulWidget {
  const MarketingScreen({super.key});

  @override
  State<MarketingScreen> createState() => _MarketingScreenState();
}

class _MarketingScreenState extends State<MarketingScreen> {
  late final ApiServices apiServices;
  late ApiResponse response;
  late Future future;
  Future<void> getMarketerHistory() async {
    try {
      response = await apiServices.getMarketerHistory();
    } on Exception catch (e) {
      print('error getUserNotifications');
      print(e);
      rethrow;
    }
  }

  @override
  void initState() {
    super.initState();
    _getStorageUtil = GetStorageUtil();
    user = _getStorageUtil.getUser();
    apiServices = ApiServices();
    future = getMarketerHistory();
  }

  Future<void> refresh() async {
    setState(() {
      future = getMarketerHistory();
    });
  }

  late final GetStorageUtil _getStorageUtil;
  late User user;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(
        "ManageMarketer".tr,
        backgroudColor: greyBGColor,
      ),
      body: Container(
        padding: EdgeInsets.only(top: 20.h),
        color: greyBGColor,
        child: FutureBuilder(
            future: future,
            builder: (context, snapshot) {
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.symmetric(horizontal: 20.0.w),
                      child: CustomContainer(
                        // padding: EdgeInsets.all(25) - EdgeInsets.only(top: 25),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              openDialog(context, BankAccountDialog());
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  '${assetsPath}money.svg',
                                  height: 20.h,
                                ),
                                SizedBox(
                                  width: 5.w,
                                ),
                                Text(
                                  'MyAccount'.tr,
                                  style: almaraiBold.copyWith(
                                    fontSize: 22.sp,
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0.w),
                      child: CustomContainer(
                        padding: EdgeInsets.all(25.sp),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  '${assetsPath}info.svg',
                                  width: 15.w,
                                  height: 15.h,
                                ),
                                SizedBox(
                                  width: 5.w,
                                ),
                                Text(
                                  'CurrentBalance'.tr,
                                  style: almaraiBoldGray.copyWith(
                                    fontSize: 24.sp,
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              height: 25.h,
                            ),
                            Text(
                              'RS'.trParams(
                                  {"balance": '${user.wallet ?? '0'}'}),
                              style: almaraiBold.copyWith(fontSize: 36.sp),
                            ),
                            SizedBox(
                              height: 25.h,
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Container(
                                height: 50.h,
                                decoration: BoxDecoration(
                                    border: Border.all(
                                      color: iconColor3,
                                    ),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      if (user.iban == null) {
                                        openDialog(
                                            context,
                                            MessageDialog(
                                              message: 'AddBankAccount'.tr,
                                            ));
                                        return;
                                      }
                                      Clipboard.setData(ClipboardData(
                                              text: "${user.url}"))
                                          .then((_) {
                                        showSnackBar('CopiedToYourClipboard'.tr,
                                            context);
                                      });
                                    },
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 14.w),
                                            child: Text(
                                              '${user.url}',
                                              style: almaraiRegular.copyWith(
                                                  fontSize: 20),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 50.w,
                                          decoration: BoxDecoration(
                                              color: Colors.black,
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          child: Center(
                                            child: Icon(
                                              Icons.copy,
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0.w) +
                          EdgeInsets.only(top: 12.h),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomContainer(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 15.h),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      height: 20.h,
                                    ),
                                    SizedBox(
                                      height: Get.width / 4,
                                      width: Get.width / 4,
                                      child: CircularProgressIndicator(
                                        color: Colors.green,
                                        value: (user.userHasPayment
                                                    ?.toDouble() ??
                                                0 /
                                                    (user.userHasPayment == 0
                                                        ? 1
                                                        : user.userHasPayment
                                                                ?.toDouble() ??
                                                            1))
                                            .toDouble(),
                                        strokeWidth: 10,
                                        backgroundColor: greyBGColor,
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                height: 20.h,
                                                width: 20.w,
                                                decoration: BoxDecoration(
                                                  color: greenColor1,
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 8.w,
                                              ),
                                              Text(
                                                '(${user.userHasPayment})',
                                                style: almaraiRegular,
                                                textAlign: TextAlign.center,
                                              ),
                                              SizedBox(
                                                width: 2.w,
                                              ),
                                              FittedBox(
                                                child: Text(
                                                  'Buy'.tr,
                                                  style: almaraiRegular,
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 12.h,
                                          ),
                                          Row(
                                            children: [
                                              Container(
                                                height: 20.h,
                                                width: 20.w,
                                                decoration: BoxDecoration(
                                                  color: greyBGColor,
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 8.w,
                                              ),
                                              Text(
                                                '(${user.referralCount})',
                                                style: almaraiRegular,
                                                textAlign: TextAlign.center,
                                              ),
                                              SizedBox(
                                                width: 2.w,
                                              ),
                                              FittedBox(
                                                  child: Text(
                                                'Registered'.tr,
                                                style: almaraiRegular,
                                                textAlign: TextAlign.center,
                                              )),
                                            ],
                                          ),
                                        ],
                                      ),

                                      // Row(
                                      //   crossAxisAlignment:
                                      //       CrossAxisAlignment.end,
                                      //   children: [
                                      //     Expanded(
                                      //       child: Column(
                                      //         mainAxisAlignment:
                                      //             MainAxisAlignment.end,
                                      //         children: [
                                      //           Container(
                                      //             height: 20.h,
                                      //             width: 20.w,
                                      //             decoration: BoxDecoration(
                                      //               color: greenColor1,
                                      //               borderRadius:
                                      //                   BorderRadius.circular(
                                      //                       5),
                                      //             ),
                                      //           ),
                                      //           Text(
                                      //             '(${user.userHasPayment})',
                                      //             style: almaraiRegular,
                                      //             textAlign: TextAlign.center,
                                      //           ),
                                      //           FittedBox(
                                      //               child: Text(
                                      //             'Buy'.tr,
                                      //             style: almaraiRegular,
                                      //             textAlign: TextAlign.center,
                                      //           )),
                                      //         ],
                                      //       ),
                                      //     ),
                                      //     SizedBox(
                                      //       width: 5.w,
                                      //     ),
                                      //     Expanded(
                                      //       child: Column(
                                      //         mainAxisAlignment:
                                      //             MainAxisAlignment.end,
                                      //         children: [
                                      //           Container(
                                      //             height: 20.h,
                                      //             width: 20.w,
                                      //             decoration: BoxDecoration(
                                      //               color: greyBGColor,
                                      //               borderRadius:
                                      //                   BorderRadius.circular(
                                      //                       5),
                                      //             ),
                                      //           ),
                                      //           Text(
                                      //             '(${user.referralCount})',
                                      //             style: almaraiRegular,
                                      //             textAlign: TextAlign.center,
                                      //           ),
                                      //           FittedBox(
                                      //               child: Text(
                                      //             'Registered'.tr,
                                      //             style: almaraiRegular,
                                      //             textAlign: TextAlign.center,
                                      //           )),
                                      //         ],
                                      //       ),
                                      //     ),

                                      //   ],
                                      // ),
                                    ),
                                    SizedBox(
                                      height: 20.h,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 20.w,
                            ),
                            Expanded(
                                child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CustomContainer(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      // SvgPicture.asset(
                                      //   '${assetsPath}cart.svg',
                                      //   height: 30.h,
                                      //   width: 30.w,
                                      // ),
                                      Icon(
                                        Icons.monetization_on_outlined,
                                        size: 24,
                                      ),
                                      SizedBox(
                                        height: 5.h,
                                      ),
                                      Text(
                                        '${user.sumReferralPayment}',
                                        style: almaraiBold.copyWith(
                                            fontSize: 24.sp),
                                      ),
                                      SizedBox(
                                        height: 5.h,
                                      ),
                                      FittedBox(
                                          child: Text(
                                        'Earnings'.tr,
                                        style: almaraiRegular.copyWith(
                                            fontSize: 21.sp),
                                        textAlign: TextAlign.center,
                                      )),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 10.h,
                                ),
                                CustomContainer(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      SvgPicture.asset(
                                        '${assetsPath}user.svg',
                                        height: 30.h,
                                        width: 30.w,
                                      ),
                                      SizedBox(
                                        height: 5.h,
                                      ),
                                      Text(
                                        '${user.referralCount}',
                                        style: almaraiBold.copyWith(
                                            fontSize: 24.sp),
                                      ),
                                      SizedBox(
                                        height: 5.h,
                                      ),
                                      FittedBox(
                                          child: Text(
                                        'User'.tr,
                                        style: almaraiRegular.copyWith(
                                            fontSize: 21.sp),
                                        textAlign: TextAlign.center,
                                      )),
                                    ],
                                  ),
                                ),
                              ],
                            ))
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.0.w) +
                          EdgeInsets.only(top: 32.h),
                      child: snapshot.connectionState == ConnectionState.waiting
                          ? const Center(child: CircularProgressIndicator())
                          : snapshot.hasError
                              ? ErrorComponent(
                                  onTryAgainTap: () {
                                    setState(() {
                                      future = getMarketerHistory();
                                    });
                                  },
                                )
                              : (response.data as List).isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.history_outlined,
                                            size: 80.w,
                                          ),
                                          SizedBox(
                                            height: 20.h,
                                          ),
                                          Text(
                                            'HistoryIsEmpty'.tr,
                                            style: almaraiBold.copyWith(
                                                fontSize: 24.sp),
                                          ),
                                          SizedBox(
                                            height: 14.h,
                                          ),
                                          Text(
                                            'YourTransactionsWillAppearHere'.tr,
                                            style: almaraiBoldGray.copyWith(
                                                fontSize: 20.sp),
                                          ),
                                        ],
                                      ),
                                    )
                                  : CustomContainer(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 8.0.h, horizontal: 20.w),
                                      child: Column(
                                        children: [
                                          Text('History'.tr,
                                              style: almaraiBoldGray),
                                          SizedBox(
                                            height: 10.h,
                                          ),
                                          ListView.separated(
                                            shrinkWrap: true,
                                            physics:
                                                NeverScrollableScrollPhysics(),
                                            itemCount: (response.data
                                                    as List<HistoryItem>)
                                                .length,
                                            itemBuilder: (contex, index) =>
                                                HistoryItemWidget(
                                              item: (response.data
                                                  as List<HistoryItem>)[index],
                                            ),
                                            separatorBuilder: (contex, index) =>
                                                Divider(
                                              height: 5.h,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                    ),
                  ),
                ],
              );
            }),
      ),
    );
  }
}

class HistoryItemWidget extends StatelessWidget {
  final HistoryItem item;
  const HistoryItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            '${formatDate(item.createdAt)}',
            style: almaraiRegular.copyWith(fontSize: 18.sp),
          ),
          SizedBox(
            height: 10.h,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.type == 0 ? 'Withdrawal'.tr : 'Deposit'.tr,
                style: almaraiBold.copyWith(fontSize: 18.sp),
              ),
              Text(
                item.value ?? '',
                style: almaraiBold.copyWith(fontSize: 18.sp),
              ),
            ],
          )
        ],
      ),
    );
  }
}
