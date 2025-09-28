import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/models/api_response.dart';
import 'package:invite_app/utils/Api_Service.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:invite_app/view/widgets/error_component.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  late final ApiServices apiServices;
  late ApiResponse response;
  late Future future;

  Future<void> getPrivacyPolicy() async {
    try {
      response = await apiServices.getPrivacyPolicy();
    } on Exception catch (e) {
      print('error getPrivacyPolicy');
      print(e);
      rethrow;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    future = getPrivacyPolicy();
  }

  Future<void> refresh() async {
    setState(() {
      future = getPrivacyPolicy();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(
        "TermsAndConditions".tr,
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
                            future = getPrivacyPolicy();
                          });
                        },
                      )
                    : Padding(
                        padding: EdgeInsets.symmetric(vertical: 15.0.h),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 5),
                            child: Scrollbar(
                              scrollbarOrientation: ScrollbarOrientation.right,
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),
                                child: SingleChildScrollView(
                                  child: Text(
                                    response.data.content,
                                    style: TextStyle(height: 2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
          }),
    );
  }
}
