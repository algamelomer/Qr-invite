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
    return Consumer<InvitationProvider>(builder: (_, provider, __) {
      // =======================================================================
      // 1. CALCULATE PRICES
      // =======================================================================
      final contactsCount = provider.contacts.length;
      // Safely parse the price and discount values from the provider
      final originalPrice = num.tryParse(provider.itemModel.prise) ?? 0;
      final discountPercent =
          provider.itemModel.discount; // This is an int (e.g., 20)

      // Perform the calculations
      final subtotal = contactsCount * originalPrice;
      final discountAmount = subtotal * (discountPercent / 100);
      final finalTotal = subtotal - discountAmount;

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
                              contactsCount.toString(),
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
            // =======================================================================
            // 2. UPDATE THE TOTALS CONTAINER
            // =======================================================================
            CustomContainer(
              child: discountPercent > 0
                  // IF there is a discount, show a detailed breakdown
                  ? Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Subtotal'.tr,
                              style: almaraiRegular.copyWith(
                                  color: textGrayColor4, fontSize: 20.sp),
                            ),
                            Text(
                              'RS'.trParams(
                                  {"balance": subtotal.toStringAsFixed(2)}),
                              style: almaraiRegular.copyWith(
                                color: textGrayColor4,
                                fontSize: 20.sp,
                                decoration:
                                    TextDecoration.lineThrough, // Strikethrough
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Discount'.trParams(
                                  {"percent": discountPercent.toString()}),
                              style: almaraiRegular.copyWith(
                                  color: Colors.green, fontSize: 20.sp),
                            ),
                            Text(
                              '- ${'RS'.trParams({
                                    "balance": discountAmount.toStringAsFixed(2)
                                  })}',
                              style: almaraiRegular.copyWith(
                                  color: Colors.green, fontSize: 20.sp),
                            ),
                          ],
                        ),
                        Divider(
                          height: 24.h,
                          color: Colors.grey.shade300,
                          thickness: 1,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total'.tr,
                              style: almaraiBold.copyWith(
                                  color: textBlackColor1, fontSize: 24.sp),
                            ),
                            Text(
                              'RS'.trParams(
                                  {"balance": finalTotal.toStringAsFixed(2)}),
                              style: almaraiBold.copyWith(
                                  color: textBlackColor1, fontSize: 24.sp),
                            ),
                          ],
                        ),
                      ],
                    )
                  // ELSE, show the original simple total
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total'.tr,
                          style: almaraiBold.copyWith(
                              color: textBlackColor1, fontSize: 24.sp),
                        ),
                        Text(
                          'RS'.trParams(
                              {"balance": subtotal.toStringAsFixed(2)}),
                          style: almaraiBold.copyWith(
                              color: textBlackColor1, fontSize: 24.sp),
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
