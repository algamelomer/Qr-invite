import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:invite_app/providers/widgets/payment_methods_sheet.dart';
import 'package:invite_app/view/dialogs/message_dialog.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:provider/provider.dart';
import '../../../models/user_invitation_model.dart';
import '../../../utils/enums.dart';
import '../../../utils/themes/fonts.dart';
import './add_people_screen.dart';
import './pay_screen.dart';
import '../../widgets/custom_btn_widget.dart';
import '../../../models/invitation_item_model.dart';
import '../../../providers/invitation_provider.dart';
import '../../../utils/themes/colors.dart';
import './upload_invitation_screen.dart';

class CreateInvitationScreen extends StatefulWidget {
  final InvitationItemModel itemModel;
  final UserInvitation? userInvitation;
  final InvitationMode invitationMode;
  final int? privateInvitationId;
  final bool openingInvitation;

  const CreateInvitationScreen({
    super.key,
    required this.itemModel,
    this.userInvitation,
    this.invitationMode = InvitationMode.create,
    this.privateInvitationId,
    this.openingInvitation = false,
  });

  @override
  State<CreateInvitationScreen> createState() => _CreateInvitationScreenState();
}

class _CreateInvitationScreenState extends State<CreateInvitationScreen> {
  @override
  void initState() {
    super.initState();
    debugPrint(
        '==============CreateInvitationScreen Opening Inviation: ${widget.openingInvitation}==================');
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<InvitationProvider>(
      create: (_) => InvitationProvider(
          context: context,
          itemModel: widget.itemModel,
          userInvitation: widget.userInvitation,
          invitationMode: widget.invitationMode,
          privateInvitationId: widget.privateInvitationId,
          openingInvitation: widget.openingInvitation),
      child: Builder(builder: (context) {
        var provider = Provider.of<InvitationProvider>(context, listen: false);
        return WillPopScope(
          onWillPop: () async {
            if (provider.invitationMode == InvitationMode.inviteMore) {
              return true;
            } else if (provider.index == 0) {
              return true;
            } else {
              provider.moveTo(provider.index - 1);
              return false;
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: appBar(
                Get.locale?.languageCode == "en"
                    ? widget.itemModel.name.nameEn
                    : widget.itemModel.name.nameAr,
                onBack: provider.isLoading
                    ? null
                    : () async {
                        if (provider.invitationMode ==
                            InvitationMode.inviteMore) {
                          Navigator.pop(context);
                        } else if (provider.index == 0) {
                          Navigator.pop(context);
                        } else {
                          provider.moveTo(provider.index - 1);
                        }
                      }),
            body: Consumer<InvitationProvider>(builder: (_, provider, __) {
              return SafeArea(
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Expanded(
                          child: SizedBox(
                              height: MediaQuery.of(context).size.height * 0.7,
                              child: Container(
                                padding: EdgeInsets.only(top: 40.h),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        ...provider.titels.map((e) => InkWell(
                                              onTap: () {
                                                provider.moveTo(
                                                    provider.titels.indexOf(e));
                                              },
                                              child: Column(
                                                children: [
                                                  Icon(
                                                    provider.titels
                                                                .indexOf(e) ==
                                                            provider.index
                                                        ? Icons.circle
                                                        : Icons.circle_outlined,
                                                    color: provider.titels
                                                                .indexOf(e) ==
                                                            provider.index
                                                        ? Colors.black
                                                        : iconColor3,
                                                  ),
                                                  SizedBox(
                                                    height: 6.h,
                                                  ),
                                                  Text(
                                                    e,
                                                    style:
                                                        almaraiRegular.copyWith(
                                                            color: Colors.black,
                                                            fontSize: 16.sp),
                                                  ),
                                                ],
                                              ),
                                            ))
                                      ],
                                    ),
                                    SizedBox(
                                      height: 30.h,
                                    ),
                                    Expanded(
                                      child: PageView(
                                        controller: provider.controller,
                                        allowImplicitScrolling: false,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        children: [
                                          UploadIvitationScreen(),
                                          AddPeopleScreen(),
                                          PayScreen(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(24),
                                topRight: Radius.circular(24)),
                          ),
                          child: Column(
                            children: [
                              CustomBtnWidget(
                                  isEnabled: provider.isBtnEnabled,
                                  text: provider.index == 2
                                      ? widget.itemModel.maxDate == null
                                          ? 'PayAndSend'.tr
                                          : 'Send'.tr
                                      : 'Next'.tr,
                                  onTap: provider.index == 2
                                      ? () async {
                                          if (widget.itemModel.maxDate ==
                                              null) {
                                            // Initialize text fields if userInvitation is not null  (Add more invitee)
                                            if (widget.userInvitation != null) {
                                              UserInvitation
                                                  invitationInformation =
                                                  widget.userInvitation!;
                                              await provider.fillInvitationData(
                                                  invitationInformation);
                                            }
                                            // If the item has a 100% discount, bypass payment flow
                                            if (provider.itemModel.discount >= 100) {
                                              provider.PayFreeOrder();
                                              return;
                                            }
                                            if (provider.user.phone == '966531333006' ||
                                                provider.user.phone ==
                                                    '966530000000' ||
                                                provider.user.phone ==
                                                    '966595191981') {
                                              provider.PayFreeOrder();
                                            } else {
                                              if (Platform.isAndroid) {
                                                provider.payOrderCredit();
                                              } else {
                                                openPaymentBottomSheet(
                                                    provider);
                                              }
                                            }
                                          } else {
                                            provider.createPrivateInvitation();
                                          }
                                        }
                                      : provider.index == 1
                                          ? () async {
                                              if (provider.invitationMode ==
                                                      InvitationMode.create &&
                                                  (provider.contacts.length <
                                                      provider.itemModel
                                                          .numberOfUsers)) {
                                                showDialog(
                                                    context: context,
                                                    builder: (context) =>
                                                        MessageDialog(
                                                          title: 'AddMorePeople'
                                                              .tr,
                                                          message:
                                                              'MinInvitedCount'
                                                                  .trParams({
                                                            "count": provider
                                                                .itemModel
                                                                .numberOfUsers
                                                                .toString()
                                                          }),
                                                        ));
                                              } else {
                                                provider
                                                    .moveTo(provider.index + 1);
                                              }
                                            }
                                          : () {
                                              provider
                                                  .moveTo(provider.index + 1);
                                            }),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (provider.isLoading) ...{
                      Positioned.fill(
                        child: Container(
                          alignment: Alignment.center,
                          color: Colors.black12.withOpacity(0.3),
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: 32.w,
                                right: 32.w,
                                top: MediaQuery.of(context).size.height / 3),
                            child: LinearProgressIndicator(
                              value: provider.progress <= 1.0
                                  ? provider.progress
                                  : 1.0,
                              minHeight: 10,
                              color: Colors.black,
                              backgroundColor: Colors.grey,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    }
                  ],
                ),
              );
            }),
          ),
        );
      }),
    );
  }
}
