import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:invite_app/models/user_private_invitation_model.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:invite_app/view/screens/event_hall_screen.dart';
import 'package:invite_app/view/widgets/error_component.dart';
import 'package:showcaseview/showcaseview.dart';
import '../../../../models/partner_hall.dart';
import '../../../../models/api_response.dart';
import '../../../../utils/Api_Service.dart';
import '../../../../utils/get_storage.dart';
import '../../../../utils/helpers.dart';
import '../../../../utils/themes/colors.dart';
import '../../../../models/invitation_item_model.dart';
import '../../../../utils/themes/fonts.dart';
import '../../../dialogs/alert_dialog.dart';
import '../../../widgets/image_placeholder_component.dart';
import '../../create_invitation_screens/create_invitation_screen.dart';
import '../../auth/login_screen.dart';
import '../../partner_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin<HomeScreen> {
  late final ApiServices apiServices;
  late List<PartnerHall> partnerHalls;
  late List<InvitationItemModel> invitationItemModels;
  late List<InvitationItemModel> openingInvitationItemModels;
  List<UserPrivateInvitationModel> privateInvitations = [];
  late Future future;
  GlobalKey showCase = GlobalKey();
  late final GetStorageUtil _getStorageUtil;
  bool showPrivateInvitations = false;

  bool isFirstTimeOpenApp = true;

  Future<void> getData() async {
    try {
      isFirstTimeOpenApp = _getStorageUtil.getIsFirstTimeOpenApp();
      await getInvitationTypes();
      // await getOpeningInvitationTypes();

      if (_getStorageUtil.isLogin()) {
        if (_getStorageUtil.getUser().subscription == "vip") {
          await getUserPrivateInvitation();
        }
      }

      await getHalls();
      _getStorageUtil.setIsFirstTimeOpenApp(false);
    } on Exception catch (e) {
      print('error  page $e');

      rethrow;
    }
  }

  Future<void> getInvitationTypes() async {
    try {
      ApiResponse response = await apiServices.getInvitations();
      invitationItemModels = response.data;
      print('API Response data: ${response.data}');
      print('Invitations Data Length: ${invitationItemModels.length}');
    } on Exception catch (e) {
      print('Error getting invitations: $e');
      rethrow;
    }
  }

  // Future<void> getOpeningInvitationTypes() async {
  //   try {
  //     // ================ Change the API call to get opening invitations ============
  //     ApiResponse response = await apiServices.getOpeningInvitations();
  //     openingInvitationItemModels = response.data;
  //   } on Exception catch (e) {
  //     rethrow;
  //   }
  // }

  Future<void> getUserPrivateInvitation() async {
    try {
      ApiResponse response = await apiServices.getUserPrivateInvitations();
      privateInvitations = response.data;
      if (privateInvitations.isNotEmpty) {
        for (var item in privateInvitations) {
          if (item.expiration.status == true) {
            showPrivateInvitations = true;
            break;
          }
        }
      }
      log("Private Invitations Length: ${privateInvitations.length}");
    } on Exception catch (e) {
      rethrow;
    }
  }

  Future<void> getHalls() async {
    try {
      ApiResponse response = await apiServices.getHalls();
      partnerHalls = response.data;
    } on Exception catch (e) {
      print('error halls page');
      rethrow;
    }
  }

  @override
  void initState() {
    apiServices = ApiServices();
    _getStorageUtil = GetStorageUtil();
    future = getData();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ShowCaseWidget.of(context).startShowCase([showCase]),
    );
    super.initState();
  }

  Future<void> refresh() async {
    setState(() {
      future = getData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () {
        return refresh();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(top: 30.h),
            child: FutureBuilder(
                future: future,
                builder: (context, snapshot) {
                  return snapshot.connectionState == ConnectionState.waiting
                      ? const Center(child: CircularProgressIndicator())
                      : snapshot.hasError
                          ? ErrorComponent(
                              onTryAgainTap: () {
                                setState(() {
                                  future = getData();
                                });
                              },
                            )
                          : SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Success partners
                                  Column(
                                    children: [
                                      SizedBox(height: 14.h),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 18.w),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'SuccessPartners'.tr,
                                              style: almaraiBold.copyWith(
                                                  color: textGrayColor1,
                                                  fontSize: 24.sp),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                        builder: (context) =>
                                                            const PartnerListScreen()));
                                              },
                                              child: Text(
                                                'ShowAll'.tr,
                                                style: almaraiBold.copyWith(
                                                    fontSize: 20.sp),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 18.h),
                                      PartnerListWidget(
                                        items: partnerHalls,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 30.h),
                                  // Private Invitation
                                  if (showPrivateInvitations) ...{
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 18.w),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'timePackages'.tr,
                                            style: almaraiBold.copyWith(
                                                color: textGrayColor1,
                                                fontSize: 20.sp,
                                                fontWeight: FontWeight.w700),
                                          ),
                                          SizedBox(height: 20.h),
                                          SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: SizedBox(
                                              height: 190.h,
                                              child: Row(
                                                children: List.generate(
                                                    privateInvitations.length,
                                                    (index) {
                                                  return Row(
                                                    children: [
                                                      if (privateInvitations[
                                                              index]
                                                          .expiration
                                                          .status)
                                                        PrivateInvitationItemWidget(
                                                          item:
                                                              privateInvitations[
                                                                  index],
                                                        ),
                                                      if (index <
                                                          invitationItemModels
                                                                  .length -
                                                              1)
                                                        SizedBox(
                                                          height: 16.h,
                                                        ),
                                                    ],
                                                  );
                                                }),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 8.h),
                                  },
                                  // Invitation Types
                                  SizedBox(height: 20.h),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 18.w),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Invitations'.tr,
                                          style: almaraiBold.copyWith(
                                              color: textGrayColor1,
                                              fontSize: 20.sp,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(height: 20.h),
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: SizedBox(
                                            height: 190.h,
                                            child: Row(
                                              children: List.generate(
                                                  invitationItemModels.length,
                                                  (index) {
                                                InvitationItemModel item =
                                                    invitationItemModels[index];
                                                return Row(
                                                  children: [
                                                    item.id == 1 &&
                                                            isFirstTimeOpenApp
                                                        ? Showcase.withWidget(
                                                            key: showCase,
                                                            height: null,
                                                            width:
                                                                double.infinity,
                                                            targetShapeBorder:
                                                                const RoundedRectangleBorder(),
                                                            tooltipPosition:
                                                                TooltipPosition
                                                                    .top,
                                                            toolTipSlideEndDistance:
                                                                12,
                                                            disableMovingAnimation:
                                                                true,
                                                            targetPadding:
                                                                EdgeInsets.all(
                                                                    5.sp),
                                                            container: Center(
                                                              child: Container(
                                                                margin: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal: 45
                                                                            .w,
                                                                        vertical:
                                                                            6.h),
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal: 18
                                                                            .w,
                                                                        vertical:
                                                                            12.h),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                      .white,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12),
                                                                ),
                                                                child: Row(
                                                                  children: [
                                                                    Container(
                                                                      padding: EdgeInsets
                                                                          .all(8
                                                                              .sp),
                                                                      decoration: const BoxDecoration(
                                                                          shape: BoxShape
                                                                              .circle,
                                                                          color:
                                                                              Color(0xffE0E0E0)),
                                                                      child: SvgPicture
                                                                          .asset(
                                                                        '${assetsPath}gift.svg',
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                      width:
                                                                          10.w,
                                                                    ),
                                                                    Text(
                                                                        'FreeInvitations'
                                                                            .tr,
                                                                        style: almaraiRegular.copyWith(
                                                                            color:
                                                                                Colors.black,
                                                                            fontSize: 20.sp)),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                            child:
                                                                InvitationItemWidget(
                                                              item: item,
                                                              openingInvitation:
                                                                  false,
                                                            ),
                                                          )
                                                        : InvitationItemWidget(
                                                            item: item,
                                                            openingInvitation:
                                                                false,
                                                          ),
                                                    if (index <
                                                        invitationItemModels
                                                                .length -
                                                            1)
                                                      SizedBox(
                                                        width: 12.w,
                                                      ),
                                                  ],
                                                );
                                              }),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 28.h),
                                  // Opening Invitations
                                  // Padding(
                                  //   padding:
                                  //       EdgeInsets.symmetric(horizontal: 18.w),
                                  //   child: Column(
                                  //     crossAxisAlignment:
                                  //         CrossAxisAlignment.start,
                                  //     children: [
                                  //       Text(
                                  //         'OpeningInvitations'.tr,
                                  //         style: almaraiBold.copyWith(
                                  //             color: textGrayColor1,
                                  //             fontSize: 20.sp,
                                  //             fontWeight: FontWeight.w700),
                                  //       ),
                                  //       SizedBox(height: 20.h),
                                  //       SingleChildScrollView(
                                  //         scrollDirection: Axis.horizontal,
                                  //         child: SizedBox(
                                  //           height: 190.h,
                                  //           child: Row(
                                  //             children: List.generate(
                                  //                 openingInvitationItemModels
                                  //                     .length, (index) {
                                  //               InvitationItemModel item =
                                  //                   openingInvitationItemModels[
                                  //                       index];
                                  //               return Row(
                                  //                 children: [
                                  //                   InvitationItemWidget(
                                  //                     item: item,
                                  //                     openingInvitation: true,
                                  //                   ),
                                  //                   if (index <
                                  //                       openingInvitationItemModels
                                  //                               .length -
                                  //                           1)
                                  //                     SizedBox(
                                  //                       width: 12.w,
                                  //                     ),
                                  //                 ],
                                  //               );
                                  //             }),
                                  //           ),
                                  //         ),
                                  //       )
                                  //     ],
                                  //   ),
                                  // ),
                                  // SizedBox(height: 28.h),
                                ],
                              ),
                            );
                }),
          ),
        ),
      ),
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}

class PartnerListWidget extends StatefulWidget {
  final List<PartnerHall> items;

  const PartnerListWidget({super.key, required this.items});

  @override
  State<PartnerListWidget> createState() => _PartnerListWidgetState();
}

class _PartnerListWidgetState extends State<PartnerListWidget> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200.h,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: widget.items.length,
          itemBuilder: (context, index) {
            PartnerHall hall = widget.items[0];
            return Row(
              children: [
                index == 0 ? SizedBox(width: 14.w) : const SizedBox(),
                Container(
                  margin: EdgeInsetsDirectional.only(end: 16.w),
                  width: MediaQuery.of(context).size.width -
                      (widget.items.length > 1 ? 56.w : 28.w),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => EventHallScreen(
                            id: hall.id,
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: hall.image[0].url,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) =>
                            ImagePlaceholderComponent(),
                        errorWidget: (context, url, error) => Image.asset(
                          '${assetsPath}top-image.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
    );
  }
}

class InvitationItemWidget extends StatefulWidget {
  InvitationItemWidget({
    super.key,
    required this.item,
    required this.openingInvitation,
  });

  final InvitationItemModel item;
  bool openingInvitation = false;
  @override
  State<InvitationItemWidget> createState() => _InvitationItemWidgetState();
}

class _InvitationItemWidgetState extends State<InvitationItemWidget> {
  late final GetStorageUtil _getStorageUtil;
  @override
  void initState() {
    super.initState();
    _getStorageUtil = GetStorageUtil();
  }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = Get.locale?.languageCode == 'ar';

    return Container(
      width: 174.w,
      height: 180.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 3),
            color: shadowColor,
            blurRadius: 6,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _handleTap(widget.openingInvitation),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── TOP IMAGE (takes the full width, only top corners rounded) ──
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.item.image,
                  height: 75.h,
                  fit: BoxFit.cover,
                  placeholder: (ctx, url) => ImagePlaceholderComponent(),
                  errorWidget: (ctx, url, err) => Image.asset(
                    '${assetsPath}special-invitation.png',
                    fit: BoxFit.cover,
                    height: 75.h,
                  ),
                ),
              ),

              // ── WHITE DETAILS AREA ──
              Expanded(
                child: Stack(
                  children: [
                    // ♥ icon
                    // Positioned(
                    //   left: 8.w,
                    //   top: 6.h,
                    //   child: Icon(Icons.favorite_border, size: 20.sp),
                    // ),

                    // content
                    Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 8.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // title
                          Text(
                            isArabic
                                ? widget.item.name.nameAr
                                : widget.item.name.nameEn,
                            style: almaraiBold.copyWith(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),

                          // subtitle (minimum invitations OR time package)
                          Text(
                            widget.item.maxDate == null
                                ? (widget.item.numberOfUsers == 0
                                    ? 'MinInvitedCount'.trParams({'count': '1'})
                                    : 'MinInvitedCount'.trParams({
                                        'count': '${widget.item.numberOfUsers}'
                                      }))
                                : 'timePackage'.tr,
                            style: almaraiRegular.copyWith(
                              color: textGrayColor3,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          // price line
                          // This ternary operator now decides between showing the special package message
// or calling our new function to handle all the price/discount logic.
                          widget.item.maxDate == null
                              ? _buildPriceWidget()
                              : Text(
                                  'specialPackageMsg'.trParams(
                                      {'time': widget.item.maxDate!.tr}),
                                  style: almaraiRegular.copyWith(
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceWidget() {
    // Define a base style to avoid repetition
    final baseStyle = almaraiRegular.copyWith(
      fontSize: 17.sp,
      fontWeight: FontWeight.w400,
    );

    // FIX: Safely handle a null discount by defaulting to 0.
    final int discount = widget.item.discount ?? 0;

    // Safely parse the price string into a double.
    final double originalPrice =
        double.tryParse(widget.item.prise ?? '') ?? 0.0;

    // Condition 1: 100% discount
    if (discount == 100) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            originalPrice.toStringAsFixed(2),
            style: baseStyle.copyWith(
              color: Colors.red,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'free'.tr,
            style: baseStyle.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }
    // Condition 2: Discount is between 1 and 99
    else if (discount > 0) {
      final newPrice = originalPrice * (1 - (discount / 100));
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            originalPrice.toStringAsFixed(2),
            style: baseStyle.copyWith(
              color: Colors.grey,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            newPrice.toStringAsFixed(2),
            style: baseStyle.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }
    // Condition 3: No discount
    else {
      return Text(
        'PricePerUnit'.trParams({'price': originalPrice.toStringAsFixed(2)}),
        style: baseStyle.copyWith(
          color: Colors.black,
        ),
      );
    }
  }

  void _handleTap(bool openingInvitation) {
    if (!_getStorageUtil.isLogin()) {
      openDialog(
          context,
          CustomAlertDialog(
            title: 'Login'.tr,
            content: 'LoginRequired'.tr,
            confirmText: 'OK'.tr,
            cancelText: 'Cancel'.tr,
          )).then((val) {
        if (val != null) {
          if (val as bool) {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (context) => LoginScreen()));
          }
        }
      });
    } else {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => CreateInvitationScreen(
                itemModel: widget.item,
                openingInvitation: openingInvitation,
              )));
    }
  }
}

class PrivateInvitationItemWidget extends StatefulWidget {
  const PrivateInvitationItemWidget({
    super.key,
    required this.item,
  });

  final UserPrivateInvitationModel item;
  @override
  State<PrivateInvitationItemWidget> createState() =>
      _PrivateInvitationItemWidgetState();
}

class _PrivateInvitationItemWidgetState
    extends State<PrivateInvitationItemWidget> {
  @override
  void initState() {
    super.initState();
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Container(
  //     height: 110.h,
  //     decoration: BoxDecoration(
  //         color: Colors.white,
  //         boxShadow: [
  //           BoxShadow(
  //             offset: const Offset(0, 3),
  //             color: shadowColor,
  //             blurRadius: 6,
  //           ),
  //         ],
  //         borderRadius: BorderRadius.circular(10)),
  //     child: Material(
  //       color: Colors.transparent,
  //       child: InkWell(
  //         borderRadius: BorderRadius.circular(10),
  //         onTap: () {
  //           Navigator.of(context).push(
  //             MaterialPageRoute(
  //               builder: (context) => CreateInvitationScreen(
  //                 itemModel: widget.item.invitation,
  //                 privateInvitationId: widget.item.id,
  //               ),
  //             ),
  //           );
  //         },
  //         child: Container(
  //           padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.start,
  //             children: [
  //               ClipRRect(
  //                 borderRadius: BorderRadius.circular(10),
  //                 child: CachedNetworkImage(
  //                   imageUrl: widget.item.invitation.image,
  //                   fit: BoxFit.cover,
  //                   width: 80.w,
  //                   height: 90.h,
  //                   placeholder: (context, url) => ImagePlaceholderComponent(),
  //                   errorWidget: (context, url, error) =>
  //                       const Center(child: Icon(Icons.error)),
  //                 ),
  //               ),
  //               SizedBox(
  //                 width: 10.w,
  //               ),
  //               Expanded(
  //                   child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                 children: [
  //                   SizedBox(
  //                     height: 2.h,
  //                   ),
  //                   Text(
  //                     Get.locale?.languageCode == "en"
  //                         ? widget.item.invitation.name.nameEn
  //                         : widget.item.invitation.name.nameAr,
  //                     style: almaraiBold.copyWith(fontSize: 22.sp),
  //                   ),
  //                   Text(
  //                     'timePackage'.tr,
  //                     style: almaraiRegular.copyWith(
  //                         color: textGrayColor3, fontSize: 20.sp),
  //                   ),
  //                   SizedBox(
  //                     height: 2.h,
  //                   ),
  //                   Text(
  //                     'specialPackageMsg'.trParams({
  //                       "time": widget.item.expiration.expireDate
  //                           .difference(DateTime.now())
  //                           .inDays
  //                           .toString()
  //                     }),
  //                     // widget.item.expiration.message,
  //                     style: almaraiRegular.copyWith(
  //                       color: Colors.red,
  //                       fontSize: 20.sp,
  //                       fontWeight: FontWeight.w500,
  //                       height: 1.3,
  //                     ),
  //                   ),
  //                   SizedBox(
  //                     height: 5.h,
  //                   ),
  //                 ],
  //               ))
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = Get.locale?.languageCode == 'ar';

    return Container(
      width: 174.w,
      height: 180.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 3),
            color: shadowColor,
            blurRadius: 6,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CreateInvitationScreen(
                  itemModel: widget.item.invitation,
                  privateInvitationId: widget.item.id,
                ),
              ),
            );
          },

          // ── CARD VISUAL TREE ───────────────────────────────────────────────
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1) Top image (only the upper corners rounded)
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
                child: CachedNetworkImage(
                  imageUrl: widget.item.invitation.image,
                  height: 75.h,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => ImagePlaceholderComponent(),
                  errorWidget: (_, __, ___) => Image.asset(
                    '${assetsPath}private-invitation.png',
                    fit: BoxFit.cover,
                    height: 75.h,
                  ),
                ),
              ),

              // 2) White details area
              Expanded(
                child: Stack(
                  children: [
                    // ♥ icon
                    // Positioned(
                    //   left: 8.w,
                    //   top: 6.h,
                    //   child: Icon(Icons.favorite_border, size: 20.sp),
                    // ),

                    // Text block
                    Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 8.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // title
                          Text(
                            isArabic
                                ? widget.item.invitation.name.nameAr
                                : widget.item.invitation.name.nameEn,
                            style: almaraiBold.copyWith(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),

                          // subtitle – “بَاقة زمنية”
                          Text(
                            'timePackage'.tr,
                            style: almaraiRegular.copyWith(
                              color: textGrayColor3,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          // red expiry message
                          Text(
                            'specialPackageMsg'.trParams({
                              'time': widget.item.expiration.expireDate
                                  .difference(DateTime.now())
                                  .inDays
                                  .toString(),
                            }),
                            style: almaraiRegular.copyWith(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
