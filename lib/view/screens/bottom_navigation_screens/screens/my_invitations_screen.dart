import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import '../../../../models/api_response.dart';
import '../../../../models/user_invitation_model.dart';
import '../../../../utils/Api_Service.dart';
import '../../../widgets/custom_btn_widget.dart';
import '../../../../utils/themes/colors.dart';
import '../../../../utils/themes/fonts.dart';
import '../../../widgets/error_component.dart';
import '../../qr_code_screen.dart';
import './show_invited_list_screen.dart';
import 'package:intl/intl.dart';

class MyInvitationsScreen extends StatefulWidget {
  const MyInvitationsScreen({super.key});

  @override
  State<MyInvitationsScreen> createState() => _MyInvitationsScreenState();
}

class _MyInvitationsScreenState extends State<MyInvitationsScreen>
    with AutomaticKeepAliveClientMixin<MyInvitationsScreen> {
  late final ApiServices apiServices;
  late ApiResponse response;
  late Future future;
  Future<void> getUserInvitations() async {
    try {
      response = await apiServices.getUserInvitations();
    } on Exception catch (e) {
      debugPrint('Error getInvitations: $e');
      rethrow;
    }
  }

  @override
  void initState() {
    super.initState();
    apiServices = ApiServices();
    future = getUserInvitations();
  }

  Future<void> refresh() async {
    setState(() {
      future = getUserInvitations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () {
        return refresh();
      },
      child: Scaffold(
        appBar: appBar(
          'MyInvitations'.tr,
          hasBackButton: false,
          // height: 60.h,
        ),
        body: Padding(
          padding: EdgeInsets.only(top: 22.h),
          child: FutureBuilder(
              future: future,
              builder: (context, snapshot) {
                return snapshot.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator())
                    : snapshot.hasError
                        ? ErrorComponent(
                            onTryAgainTap: () {
                              setState(() {
                                future = getUserInvitations();
                              });
                            },
                          )
                        : (response.data as List).isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.menu_book,
                                      size: 80.w,
                                    ),
                                    SizedBox(
                                      height: 20.h,
                                    ),
                                    Text(
                                      'InvitationsIsEmpty'.tr,
                                      style:
                                          almaraiBold.copyWith(fontSize: 24.sp),
                                    ),
                                    SizedBox(
                                      height: 14.h,
                                    ),
                                    Text(
                                      'YourInvitationsWillAppearHere'.tr,
                                      style: almaraiBoldGray.copyWith(
                                          fontSize: 20.sp),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.only(bottom: 16.h),
                                separatorBuilder: (context, index) => SizedBox(
                                  height: 10.h,
                                ),
                                itemCount: response.data.length,
                                itemBuilder: (context, index) =>
                                    UserInvitationWidget(
                                  userInvitation: (response.data as List)
                                      .reversed
                                      .toList()[index],
                                ),
                              );
              }),
        ),
      ),
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}

class UserInvitationWidget extends StatelessWidget {
  final UserInvitation userInvitation;
  const UserInvitationWidget({super.key, required this.userInvitation});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 3),
                color: shadowColor,
                blurRadius: 6,
              ),
            ],
            borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Get.locale?.languageCode == "en"
                        ? userInvitation.invitation?.name.nameEn ?? ""
                        : userInvitation.invitation?.name.nameAr ?? "",
                    style: almaraiBold.copyWith(
                        color: textGrayColor1, fontSize: 20.sp),
                  ),
                  if (userInvitation.state == 1)
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: textGrayColor4,
                          size: 15.sp,
                        ),
                        SizedBox(
                          width: 5.w,
                        ),
                        Text(
                          'countCompleted'.tr,
                          style: almaraiRegular.copyWith(
                              color: textGrayColor4, fontSize: 15.sp),
                        ),
                      ],
                    ),
                ],
              ),
              SizedBox(
                height: 10.h,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    userInvitation.name ?? '',
                    textAlign: TextAlign.center,
                    style: almaraiBoldGray.copyWith(fontSize: 20.sp),
                  ),
                ],
              ),
              SizedBox(
                height: 10.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomBtnWidget(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      iconName: 'qr',
                      text: 'CheckIvited'.tr,
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => QrCodeScreen(
                                  invitationId: userInvitation.id,
                                )));
                      },
                      footer: Padding(
                        padding: EdgeInsets.only(top: 5.0.h),
                        child: Text(
                          '( ${userInvitation.attendanceNumber} )',
                          style: almaraiRegular.copyWith(
                              fontSize: 18.sp, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 20.w,
                  ),
                  Expanded(
                    child: CustomBtnWidget(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      text: 'ShowIvited'.tr,
                      iconName: 'visibility',
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => ShowInvitedListScreen(
                                  id: userInvitation.id,
                                )));
                      },
                      color: Colors.white,
                      textColor: Colors.black,
                      footer: Padding(
                        padding: EdgeInsets.only(top: 5.0.h),
                        child: Text(
                          '( ${userInvitation.invitedUsers?.length} )',
                          style: almaraiRegular.copyWith(
                              fontSize: 18.sp, color: Colors.black),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (userInvitation.invitationDate != null &&
                  userInvitation.invitationTime != null) ...{
                SizedBox(
                  height: 12.h,
                ),
                Center(
                  child: Text(
                    'invitationDateTimeMessage'.trParams({
                      "date": getFormattedDateTime(
                          DateTime.parse(userInvitation.invitationDate!),
                          "dd MMM yyyy"),
                      "time":
                          getFormatedTimeOfDay(userInvitation.invitationTime!)
                    }),
                    style: almaraiRegular.copyWith(
                        color: textGrayColor4, fontSize: 16.sp),
                  ),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

String getFormatedTimeOfDay(String value) {
  DateTime now = DateTime.now();

  DateTime date = DateTime(
    now.year,
    now.month,
    now.day,
    int.parse(value.split(":")[0]),
    int.parse(value.split(":")[1]),
  );

  return getFormattedDateTime(date, 'hh:mm a');
}

getFormattedDateTime(DateTime date, String format) {
  // Format the date and day of the week
  // return (showDateOnly
  //         ? DateFormat('dd-MM-yyyy', format)
  //         : showTimeOnly
  //             ? DateFormat('hh:mm a', format)
  //             :'EEEE dd-MM-yyyy'
  return DateFormat(
          format, Get.locale?.languageCode == "ar" ? 'ar_SA' : null) //, 'ar_SA'
      .format(date);
}
