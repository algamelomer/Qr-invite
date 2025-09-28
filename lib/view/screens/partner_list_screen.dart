import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import '../../models/api_response.dart';
import '../../models/partner_hall.dart';
import '../../utils/Api_Service.dart';
import '../widgets/custome_appbar_widget.dart';
import '../widgets/error_component.dart';
import '../widgets/partner_item_widet.dart';

class PartnerListScreen extends StatefulWidget {
  const PartnerListScreen({super.key});

  @override
  State<PartnerListScreen> createState() => _PartnerListScreenState();
}

class _PartnerListScreenState extends State<PartnerListScreen> {
  late final ApiServices apiServices;
  late List<PartnerHall> partnerHalls;
  late Future future;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    future = getHalls();
  }

  Future<void> refresh() async {
    setState(() {
      future = getHalls();
    });
  }

  Future<void> getHalls() async {
    try {
      ApiResponse response = await apiServices.getHalls();
      partnerHalls = response.data;
    } on Exception catch (e) {
      print('error halls list page');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () {
        return refresh();
      },
      child: Scaffold(
        appBar: appBar(
          "SuccessPartners".tr,
        ),
        body: FutureBuilder(
            future: future,
            builder: (context, snapshot) {
              return snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : snapshot.hasError
                      ? ErrorComponent(
                          onTryAgainTap: () {
                            setState(
                              () {
                                future = getHalls();
                              },
                            );
                          },
                        )
                      : GridView.builder(
                          itemCount: partnerHalls.length,
                          padding: EdgeInsets.only(top: 32.h) +
                              EdgeInsets.symmetric(horizontal: 16.w),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 10.w,
                                  mainAxisSpacing: 20.h,
                                  childAspectRatio: 19 / 18),
                          itemBuilder: (context, index) {
                            return PartnerItemWidget(
                              partnerHall: partnerHalls[index],
                            );
                          });
            }),
      ),
    );
  }
}
