import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/utils/helpers.dart';
import 'package:provider/provider.dart';
import '../../../../utils/constants.dart';
import '../../../utils/themes/colors.dart';
import '../../widgets/custom_btn_widget.dart';
import '../../../providers/invitation_provider.dart';
import '../../../utils/themes/fonts.dart';
import '../../widgets/custom_container_widget.dart';
import '../../widgets/entry_field_widget.dart';
import '../../widgets/image_placeholder_component.dart';

class UploadIvitationScreen extends StatefulWidget {
  const UploadIvitationScreen({super.key});

  @override
  State<UploadIvitationScreen> createState() => _UploadIvitationScreenState();
}

class _UploadIvitationScreenState extends State<UploadIvitationScreen> {
  late InvitationProvider provider;

  @override
  void initState() {
    super.initState();
    provider = Provider.of<InvitationProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Consumer<InvitationProvider>(builder: (_, provider, __) {
          return CustomContainer(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (provider.userInvitation == null)
                  Column(
                    children: [
                      EntryFieldWidget(
                        controller: provider.inviteNameTextController,
                        // title: 'InviteName'.tr,
                        hint: 'InviteName'.tr,
                        borderWidth: 1.2,
                        rowHint: true,
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'InviteName'.tr;
                          }

                          return null;
                        },
                        onSaved: (val) {},
                        onChanged: (val) {
                          provider.inviteName = val;
                          if (val == null || val.isEmpty) {
                            provider.isBtnEnabled = false;
                          }
                          provider.isUploadInvitationCompleted();
                        },
                      ),
                      SizedBox(
                        height: 15.h,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: EntryFieldWidget(
                              controller: provider.invitationDateController,
                              // title: 'InviteName'.tr,
                              hint: 'invitationDate'.tr,
                              readOnly: true,
                              borderWidth: 1.2,
                              rowHint: true,
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return 'invitationDate'.tr;
                                }

                                return null;
                              },
                              suffixIcon: const Icon(
                                Icons.calendar_month,
                              ),
                              onTap: () async {
                                DateTime? date = await showDatePicker(
                                  context: context,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365)),
                                );
                                if (date != null) {
                                  provider.invitationDateController.text =
                                      provider.getFormattedDateTime(
                                          date, 'yyyy-MM-dd');
                                }
                              },

                              onSaved: (val) {},
                              //   onChanged: (val) {
                              //     val = provider.invitationDateController.text;
                              //     provider.inviteDate = val;
                              //     if (val.isEmpty) {
                              //       provider.isBtnEnabled = false;
                              //     } else if (provider
                              //         .isUploadInvitationCompleted()) {
                              //       provider.isBtnEnabled = true;
                              //     }
                              //   },
                            ),
                          ),
                          SizedBox(
                            width: 15.w,
                          ),
                          Expanded(
                            child: EntryFieldWidget(
                              controller: provider.invitationTimeController,
                              // title: 'InviteName'.tr,
                              hint: 'startTime'.tr,
                              readOnly: true,
                              borderWidth: 1.2,
                              rowHint: true,
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return 'startTime'.tr;
                                }

                                return null;
                              },
                              suffixIcon: const Icon(
                                Icons.timer,
                              ),
                              onTap: () async {
                                TimeOfDay? time = await showTimePicker(
                                    context: context,
                                    initialEntryMode:
                                        TimePickerEntryMode.inputOnly,
                                    initialTime: TimeOfDay.now());
                                if (time != null) {
                                  provider.invitationTimeController.text =
                                      time.format(context);
                                  provider.isUploadInvitationCompleted();
                                }
                              },
                              onSaved: (val) {},
                              // onChanged: (val) {
                              //   val = provider.invitationTimeController.text;
                              //   provider.inviteTime = val;
                              //   if (val.isEmpty) {
                              //     provider.isBtnEnabled = false;
                              //   } else if (provider
                              //       .isUploadInvitationCompleted()) {
                              //     provider.isBtnEnabled = true;
                              //   }
                              // },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 28.h,
                      ),
                    ],
                  ),
                Expanded(
                  child: Container(
                    child: provider.file != null
                        ? provider.file?.path.split('.').last == "png" ||
                                provider.file?.path.split('.').last == "jpg"
                            ? Stack(
                                children: [
                                  Center(
                                    child: Image.file(
                                      provider.file!,
                                      fit: BoxFit.contain,
                                      height: double.infinity,
                                    ),
                                  ),
                                  Positioned.directional(
                                    textDirection: Directionality.of(context),
                                    end: 0,
                                    child: IconButton(
                                      icon: const Icon(Icons.cancel_outlined),
                                      onPressed: () {
                                        provider.removeInvitationFile();
                                      },
                                    ),
                                  ),
                                ],
                              )
                            : Stack(
                                children: [
                                  const PDF().fromPath(
                                    provider.file!.path,
                                  ),
                                  Positioned.directional(
                                    textDirection: Directionality.of(context),
                                    end: 0,
                                    top: 0,
                                    child: IconButton(
                                      icon: const Icon(Icons.cancel_outlined),
                                      onPressed: () {
                                        provider.removeInvitationFile();
                                      },
                                    ),
                                  )
                                ],
                              )
                        : provider.userInvitation == null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Expanded(
                                    child: Image.asset(
                                      '${assetsPath}upload_new.png',
                                      fit: BoxFit.fill,
                                      height: double.infinity,
                                      // width: double.infinity,
                                    ),
                                  ),
                                  SizedBox(
                                    height: 15.h,
                                  ),
                                  Text(
                                    '${'AllowedFiles'.tr} PDF, PNG, JPG ',
                                    style: almaraiRegular.copyWith(
                                        fontSize: 14.sp),
                                  ),
                                  SizedBox(
                                    height: 4.h,
                                  ),
                                  Text(
                                    "MaxFileSize".tr,
                                    style: almaraiRegular.copyWith(
                                        fontSize: 14.sp),
                                  ),
                                  SizedBox(
                                    height: 15.h,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CustomBtnWidget(
                                        text: "AddInvitation".tr,
                                        iconName: 'upload_button',
                                        borderRadius: 20,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 30.w, vertical: 10.h),
                                        onTap: () {
                                          provider.pickInvitationFile();
                                        },
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 16.h,
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        "* ${"request_invitation_design".tr}",
                                        style: almaraiRegular.copyWith(
                                            fontSize: 14.sp),
                                      ),
                                      SizedBox(
                                        width: 6.w,
                                      ),
                                      GestureDetector(
                                        behavior: HitTestBehavior.translucent,
                                        onTap: () {
                                          launchURL(
                                              'https://wa.me/966530333218');
                                        },
                                        child: Text(
                                          "click_here".tr,
                                          style: almaraiRegular.copyWith(
                                            fontSize: 14.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'InviteName'.tr,
                                    style: almaraiBold.copyWith(
                                        color: textGrayColor1, fontSize: 20.sp),
                                  ),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  Text(
                                    provider.userInvitation?.name ?? '',
                                    style: almaraiBoldGray.copyWith(
                                        fontSize: 20.sp),
                                  ),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  Expanded(
                                    child: provider.userInvitation!
                                                    .invitationImage
                                                    .split('.')
                                                    .last ==
                                                "png" ||
                                            provider.userInvitation!
                                                    .invitationImage
                                                    .split('.')
                                                    .last ==
                                                "jpg"
                                        ? CachedNetworkImage(
                                            imageUrl: provider.userInvitation!
                                                .invitationImage,
                                            fit: BoxFit.fitHeight,
                                            placeholder: (context, url) =>
                                                ImagePlaceholderComponent(),
                                            errorWidget: (context, url,
                                                    error) =>
                                                const Center(
                                                    child: Icon(Icons.error)),
                                          )
                                        : const PDF().cachedFromUrl(
                                            provider.userInvitation!
                                                .invitationImage,
                                            placeholder: (progress) =>
                                                ImagePlaceholderComponent(),
                                            errorWidget: (error) =>
                                                const Center(
                                                    child: Icon(Icons.error)),
                                          ),
                                  ),
                                ],
                              ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
