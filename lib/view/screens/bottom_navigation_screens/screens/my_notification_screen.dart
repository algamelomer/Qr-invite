import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../../../models/api_response.dart';
import '../../../../models/notification_model.dart';
import '../../../../utils/Api_Service.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/themes/colors.dart';
import '../../../../utils/themes/fonts.dart';
import '../../../widgets/custome_appbar_widget.dart';
import '../../../widgets/error_component.dart';

class MyNotificationsScreen extends StatefulWidget {
  const MyNotificationsScreen({super.key});

  @override
  State<MyNotificationsScreen> createState() => _MyNotificationsScreenState();
}

class _MyNotificationsScreenState extends State<MyNotificationsScreen>
    with AutomaticKeepAliveClientMixin<MyNotificationsScreen> {
  late final ApiServices apiServices;
  late ApiResponse response;
  late Future future;
  Future<void> getUserNotifications() async {
    try {
      response = await apiServices.getUserNotifications();
    } on Exception catch (e) {
      print('error getUserNotifications');
      print(e);
      rethrow;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    future = getUserNotifications();
  }

  Future<void> refresh() async {
    setState(() {
      future = getUserNotifications();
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
          'MyNotifications'.tr,
          hasBackButton: false,
          // height: 60.h,
        ),
        body: FutureBuilder(
            future: future,
            builder: (context, snapshot) {
              return snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : snapshot.hasError
                      ? ErrorComponent(
                          onTryAgainTap: () {
                            setState(() {
                              future = getUserNotifications();
                            });
                          },
                        )
                      : (response.data as List).isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    '${assetsPath}notification_empty.svg',
                                    height: 80.h,
                                    width: 80.w,
                                    fit: BoxFit.fill,
                                  ),
                                  SizedBox(
                                    height: 20.h,
                                  ),
                                  Text(
                                    'NotificationIsEmpty'.tr,
                                    style:
                                        almaraiBold.copyWith(fontSize: 24.sp),
                                  ),
                                  SizedBox(
                                    height: 14.h,
                                  ),
                                  Text(
                                    'YourNotificationsWillAppearHere'.tr,
                                    style: almaraiBoldGray.copyWith(
                                        fontSize: 20.sp),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              itemBuilder: (context, index) =>
                                  NotificationItemWidget(
                                    userNotificationModel:
                                        (response.data as List)[index],
                                  ),
                              separatorBuilder: (context, index) => SizedBox(),
                              itemCount: (response.data as List).length);
            }),
      ),
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}

class NotificationItemWidget extends StatefulWidget {
  final UserNotificationModel userNotificationModel;

  const NotificationItemWidget(
      {super.key, required this.userNotificationModel});

  @override
  State<NotificationItemWidget> createState() => _NotificationItemWidgetState();
}

class _NotificationItemWidgetState extends State<NotificationItemWidget> {
  late final ApiServices apiServices;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    _isRead = widget.userNotificationModel.readAt != null;
  }

  Future<void> markNotificationAsRead() async {
    print('  markNotificationAsRead');

    if (_isRead) {
      return;
    }
    context.loaderOverlay.show();

    try {
      ApiResponse response = await apiServices.markNotificationAsRead(
        id: widget.userNotificationModel.id,
      );
      setState(() {
        _isRead = true;
      });
      context.loaderOverlay.hide();
    } on Exception catch (e) {
      print('error markNotificationAsRead page');
      print(e);

      context.loaderOverlay.hide();
    } finally {
      context.loaderOverlay.hide();
    }
  }

  late bool _isRead;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: _isRead ? Colors.white : greyBGColor,
          border: Border(bottom: BorderSide(color: borderGrayColor2))),
      child: InkWell(
        onTap: () {
          markNotificationAsRead();
        },
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userNotificationModel.data.message,
                  style: almaraiBold.copyWith(
                      color: _isRead ? textGrayColor4 : textBlackColor1,
                      fontSize: 16.sp),
                ),
                //      SizedBox(height: 10.h,),
                // Text(
                //       '…….مرحباا عميلنا العزيز تم تأكيد الدفع بنجاح',
                //       style: almaraiRegular.copyWith(color: textGrayColor4, fontSize: 16.sp),
                //     ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
