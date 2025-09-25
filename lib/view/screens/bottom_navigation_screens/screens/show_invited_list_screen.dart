import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:screenshot/screenshot.dart';
import '../../../../models/api_response.dart';
import '../../../../models/user_invitation_model.dart';
import '../../../../utils/Api_Service.dart';
import '../../../../utils/enums.dart';
import '../../../../utils/helpers.dart';
import '../../../widgets/custome_appbar_widget.dart';

import '../../../../utils/themes/colors.dart';
import '../../../../utils/themes/fonts.dart';
import '../../../widgets/error_component.dart';
import '../../create_invitation_screens/create_invitation_screen.dart';

class ShowInvitedListScreen extends StatefulWidget {
  final int id;
  const ShowInvitedListScreen({super.key, required this.id});

  @override
  State<ShowInvitedListScreen> createState() => _ShowInvitedListScreenState();
}

class _ShowInvitedListScreenState extends State<ShowInvitedListScreen> {
  late final ApiServices apiServices;
  late final ApiResponse response;
  late Future future;
  Future<void> showInvitation() async {
    try {
      response = await apiServices.showInvitation(widget.id.toString());
      invitedUsersToShow = response.data.invitedUsers;
      invitedUsersToShow.forEach((e) => print(e.qr));
      print(widget.id);
    } on Exception catch (e) {
      print('error getInvitations');
      rethrow;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    future = showInvitation();
    searchTextEditingController = TextEditingController();
  }

  List<InvitedUser> invitedUsersToShow = [];
  late final TextEditingController searchTextEditingController;
  void searchResults() {
    if (response.data.invitedUsers.isEmpty) {
      return;
    } else if (searchTextEditingController.text.isEmpty) {
      invitedUsersToShow = response.data.invitedUsers;
      //  return;
    } else {
      invitedUsersToShow = [];
      response.data.invitedUsers.map((e) {
        var searchListName = (e.name as String).toLowerCase().split("").toSet();
        var searchListPhone = e.phone?.split("").toSet();
        var searchText =
            searchTextEditingController.text.toLowerCase().split("").toSet();

        if (searchListName.containsAll(searchText) ||
            searchListPhone!.containsAll(searchText)) {
          invitedUsersToShow.add(e);
        }
      }).toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(
        "ShowIvited".tr,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w) +
            EdgeInsets.only(top: 32.h, bottom: 10.h),
        child: FutureBuilder(
            future: future,
            builder: (context, snapshot) {
              return snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : snapshot.hasError
                      ? ErrorComponent(
                          onTryAgainTap: () {
                            setState(() {
                              future = showInvitation();
                            });
                          },
                        )
                      : Column(
                          children: [
                            Container(
                              margin: EdgeInsets.only(bottom: 20.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: EdgeInsets.only(bottom: 10.h),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 20.w, vertical: 15.h),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border:
                                          Border.all(color: borderGrayColor2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.search,
                                          color: borderGrayColor2,
                                        ),
                                        SizedBox(
                                          width: 12.w,
                                        ),
                                        Expanded(
                                          child: TextField(
                                            controller:
                                                searchTextEditingController,
                                            onChanged: (val) {
                                              searchResults();
                                            },
                                            decoration: InputDecoration(
                                              border: InputBorder.none,
                                              hintText: 'SearchContacts'.tr,
                                              contentPadding: EdgeInsets.zero,
                                              isDense: true,
                                              isCollapsed: true,
                                              hintStyle: almaraiRegular
                                                  .copyWith(fontSize: 18),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 24.h,
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'TheIvitedCount'.trParams({
                                          "count":
                                              '${response.data.invitedUsers?.length}'
                                        }),
                                        style: almaraiRegular.copyWith(
                                            fontSize: 24.sp,
                                            color: textGrayColor4),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Navigator.of(context).push(
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      CreateInvitationScreen(
                                                        itemModel: response
                                                            .data.invitation,
                                                        userInvitation:
                                                            response.data,
                                                        invitationMode:
                                                            InvitationMode
                                                                .inviteMore,
                                                        // openingInvitation: response
                                                        //             .data
                                                        //             .invitationType ==
                                                        //         'opening'
                                                        //     ? true
                                                        //     : false,
                                                      )));
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Icon(
                                                Icons
                                                    .add_circle_outline_outlined,
                                                color: greenColor1,
                                                size: 20.sp,
                                              ),
                                              SizedBox(
                                                width: 5.w,
                                              ),
                                              Text(
                                                'InviteMore'.tr,
                                                style: almaraiRegular.copyWith(
                                                    color: greenColor1,
                                                    fontSize: 20.sp),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: CustomScrollView(
                                slivers: [
                                  SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (BuildContext context, int index) {
                                        // Build the list of items
                                        return ContactItemWidget(
                                          invitedUser:
                                              invitedUsersToShow[index],
                                        );
                                      },
                                      childCount: invitedUsersToShow.length,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
            }),
      ),
    );
  }
}

class ContactItemWidget extends StatefulWidget {
  final InvitedUser invitedUser;
  const ContactItemWidget({super.key, required this.invitedUser});

  @override
  State<ContactItemWidget> createState() => _ContactItemWidgetState();
}

class _ContactItemWidgetState extends State<ContactItemWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 5.w),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                  width: 60.w,
                  height: 60.h,
                  decoration:
                      BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                  child: Center(
                      child: Text(getNameShortcut('${widget.invitedUser.name}'),
                          style: TextStyle(
                              fontSize: 21.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)))),
              SizedBox(
                width: 10.w,
              ),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.invitedUser.name}',
                    style: almaraiBold.copyWith(
                        fontSize: 24.sp, color: textGrayColor1),
                  ),
                  SizedBox(
                    height: 5.h,
                  ),
                  Text(
                    '${widget.invitedUser.phone}',
                    style: almaraiBold.copyWith(
                        fontSize: 18.sp, color: textGrayColor4),
                  ),
                  if (widget.invitedUser.note != null) ...{
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      widget.invitedUser.note!,
                      style: almaraiBold.copyWith(
                          fontSize: 18.sp, color: textGrayColor4),
                    ),
                  }
                ],
              )),
              Tooltip(
                message: Localizations.localeOf(context).languageCode == 'ar'
                    ? widget.invitedUser.statusDescribtionAr
                    : widget.invitedUser.statusDescribtionEn,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                      color: hexToColor(widget.invitedUser.statusColor),
                      borderRadius: BorderRadius.circular(5)),
                  child: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? widget.invitedUser.statusAr
                        : widget.invitedUser.statusEn,
                    // widget.invitedUser.status == 1 ? 'Attended'.tr : 'Waiting'.tr,
                    style: almaraiRegular.copyWith(
                        fontSize: 18.sp, color: Colors.white),
                  ),
                ),
              )
            ],
          ),
          Divider(
            indent: 60.w,
            color: borderGrayColor2,
            height: 10.h,
          ),
        ],
      ),
    );
  }
}
