import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../utils/helpers.dart';
import '../../widgets/custom_container_widget.dart';
import '../../../providers/invitation_provider.dart';
import '../../../utils/themes/colors.dart';
import '../../../utils/themes/fonts.dart';

class PayScreen extends StatefulWidget {
  const PayScreen({super.key});

  @override
  State<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends State<PayScreen> {
  late List<String> paymentMethods;
  late InvitationProvider provider;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    provider = Provider.of<InvitationProvider>(context, listen: false);

    paymentMethods = ['master-card', 'visa', 'apple-pay'];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InvitationProvider>(builder: (_, provider1, __) {
      return SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15.h),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                        offset: Offset(0, 3), blurRadius: 6, color: shadowColor)
                  ]),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PayDetails'.tr,
                      style: almaraiBold.copyWith(
                          color: textBlackColor1, fontSize: 28.sp),
                    ),
                    SizedBox(
                      height: 30.h,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ContactsInvitedCount'.tr,
                                style:
                                    almaraiBoldGray.copyWith(fontSize: 24.sp),
                              ),
                              SizedBox(
                                height: 20.h,
                              ),
                              Text(
                                'PricePerInvite'.tr,
                                style:
                                    almaraiBoldGray.copyWith(fontSize: 24.sp),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.contacts.length.toString(),
                              textAlign: TextAlign.start,
                              style: almaraiBoldGray.copyWith(fontSize: 24.sp),
                            ),
                            SizedBox(
                              height: 20.h,
                            ),
                            Text(
                              'RS'.trParams({
                                "balance":
                                    '${provider.itemModel.prise.split('.').first}'
                              }),
                              style: almaraiBoldGray.copyWith(fontSize: 24.sp),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ]),
            ),
            SizedBox(
              height: 20.h,
            ),
            CustomContainer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total'.tr,
                    style: almaraiBold.copyWith(
                        color: textBlackColor1, fontSize: 24.sp),
                  ),
                  Row(
                    children: [
                      // Text(
                      //   '( ${provider.itemModel.prise.split('.').first} X ',
                      //   style: almaraiRegular.copyWith(fontSize: 18.sp,color: textGrayColor4),
                      // ),
                      // Text(
                      //   '${provider.contacts.length} ) = ',
                      //   style: almaraiRegular.copyWith(fontSize: 18.sp,color: textGrayColor4),
                      // ),
                      Text(
                        'RS'.trParams({
                          "balance":
                              '${(provider.contacts.length * num.parse(provider.itemModel.prise)).toInt()}'
                        }),
                        style: almaraiBold.copyWith(
                            color: textBlackColor1, fontSize: 24.sp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
