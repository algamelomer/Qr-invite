import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:invite_app/utils/helpers.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:invite_app/view/widgets/custom_container_widget.dart';
import 'package:readmore/readmore.dart';
import '../../../models/partner_hall.dart';
import '../../models/api_response.dart';
import '../../utils/Api_Service.dart';
import '../../utils/constants.dart';
import '../../utils/themes/colors.dart';
import '../../utils/themes/fonts.dart';
import '../widgets/custom_btn_widget.dart';
import '../widgets/custome_appbar_widget.dart';
import '../widgets/error_component.dart';
import '../widgets/image_placeholder_component.dart';
import 'google_map_screen.dart';

class EventHallScreen extends StatefulWidget {
  final int id;
  const EventHallScreen({super.key, required this.id});

  @override
  State<EventHallScreen> createState() => _EventHallScreenState();
}

class _EventHallScreenState extends State<EventHallScreen> {
  int index = 0;
  late final ApiServices apiServices;
  late final ApiResponse response;
  late Future future;
  Future<void> getHallById() async {
    try {
      response = await apiServices.getHallById(widget.id);
    } on Exception catch (e) {
      print('error halls page');
      rethrow;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
    future = getHallById();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(""),
      body: FutureBuilder(
          future: future,
          builder: (context, snapshot) {
            return snapshot.connectionState == ConnectionState.waiting
                ? const Center(child: CircularProgressIndicator())
                : snapshot.hasError
                    ? ErrorComponent(
                        onTryAgainTap: () {
                          setState(() {
                            future = getHallById();
                          });
                        },
                      )
                    : ListView(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.w, vertical: 20.h),
                        children: [
                          CustomContainer(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.0.w, vertical: 15.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (response.data as PartnerHall).name ?? '',
                                  style: almaraiBold.copyWith(fontSize: 25.sp),
                                ),
                                SizedBox(
                                  height: 12.h,
                                ),
                                ImageWidget(
                                  images: [
                                    ...(response.data as PartnerHall)
                                        .image
                                        .map((e) => e.url)
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 30.h,
                          ),
                          CustomContainer(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AboutUs'.tr,
                                style: almaraiBold.copyWith(
                                    fontSize: 18.sp, color: Colors.black),
                              ),
                              SizedBox(
                                height: 10.h,
                              ),
                              ReadMoreText(
                                (response.data as PartnerHall).desc ?? '',
                                trimMode: TrimMode.Line,
                                trimLines: 2,
                                colorClickableText: Colors.blueAccent,
                                trimCollapsedText: 'ShowMore'.tr,
                                trimExpandedText: 'ShowLess'.tr,
                                moreStyle: TextStyle(
                                  color: Colors.blueAccent,
                                ),
                                style: almaraiRegular.copyWith(
                                    fontSize: 20.sp,
                                    color: textGrayColor4,
                                    wordSpacing: 0.24,
                                    height: 2),
                              )
                            ],
                          )),
                          SizedBox(
                            height: 30.h,
                          ),
                          CustomContainer(
                              padding: EdgeInsets.zero,
                              child: IntrinsicHeight(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10.w, vertical: 10.h),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              height: 4.h,
                                            ),
                                            Text(
                                              'ContactData'.tr,
                                              style: almaraiBold.copyWith(
                                                  fontSize: 18.sp,
                                                  color: Colors.black),
                                            ),
                                            SizedBox(
                                              height: 14.h,
                                            ),
                                            ContactItemWidget(
                                              title:
                                                  (response.data as PartnerHall)
                                                          .phone ??
                                                      '+966 444445555',
                                              iconName: 'mobile-fill',
                                              onTap: () {
                                                launchURL(
                                                    'tel:${(response.data as PartnerHall).phone}');
                                              },
                                            ),
                                            ContactItemWidget(
                                              title:
                                                  (response.data as PartnerHall)
                                                          .email ??
                                                      'example@gmail.com',
                                              iconName: 'email-fill',
                                              onTap: () {
                                                launchURL(
                                                    'mailto:${(response.data as PartnerHall).email}');
                                              },
                                            ),
                                            if ((response.data as PartnerHall)
                                                    .url !=
                                                null)
                                              ContactItemWidget(
                                                title: (response.data
                                                        as PartnerHall)
                                                    .url,
                                                iconName: 'web-fill',
                                                onTap: () {
                                                  launchURL((response.data
                                                          as PartnerHall)
                                                      .url!);
                                                },
                                              )
                                          ],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 150.h,
                                        child: Stack(
                                          alignment: Alignment.bottomCenter,
                                          children: [
                                            Image.asset(
                                              '${assetsPath}map.png',
                                              width: double.infinity,
                                              height: double.infinity,
                                              fit: BoxFit.fill,
                                            ),
                                            Positioned(
                                              bottom: 10.h,
                                              child: CustomBtnWidget(
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 10.h,
                                                    horizontal: 10.w),
                                                text: 'ShowLocation'.tr,
                                                iconName: 'map',
                                                onTap: () {
                                                  Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              GoogleMapScreen(
                                                                address: LatLng(
                                                                    double.parse((response.data
                                                                            as PartnerHall)
                                                                        .latitude),
                                                                    double.parse((response.data
                                                                            as PartnerHall)
                                                                        .longitude)),
                                                              )));
                                                },
                                                color: Colors.white,
                                                textColor: Colors.black,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      );
          }),
    );
  }
}

class ImageWidget extends StatefulWidget {
  final List<String> images;
  const ImageWidget({super.key, required this.images});

  @override
  State<ImageWidget> createState() => _ImageWidgetState();
}

class _ImageWidgetState extends State<ImageWidget> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 200.h,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: widget.images[selectedIndex],
              //  '${assetsPath}${widget.images[selectedIndex]}.png',
              fit: BoxFit.cover,
              placeholder: (context, url) => ImagePlaceholderComponent(),
              errorWidget: (context, url, error) =>
                  Center(child: Icon(Icons.error)),
            ),
          ),
        ),
        SizedBox(
          height: 12.h,
        ),
        Container(
          height: 80.h,
          padding: EdgeInsetsDirectional.only(start: 10.w),
          child: ListView.separated(
              separatorBuilder: (context, index) => SizedBox(
                    width: 18.w,
                  ),
              scrollDirection: Axis.horizontal,
              itemCount: widget.images.length,
              itemBuilder: (context, index) => InkWell(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 75.w,
                        child: CachedNetworkImage(
                          imageUrl: widget.images[index],
                          height: 130.h,
                          fit: BoxFit.fill,
                          width: double.infinity,
                          placeholder: (context, url) =>
                              ImagePlaceholderComponent(),
                          errorWidget: (context, url, error) =>
                              Center(child: Icon(Icons.error)),
                        ),
                      ),
                    ),
                  )),
        ),
      ],
    );
  }
}

class ContactItemWidget extends StatelessWidget {
  final String? title;
  final String iconName;
  final Function()? onTap;
  const ContactItemWidget({
    super.key,
    this.title,
    required this.iconName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 5.h),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  margin: const EdgeInsetsDirectional.only(end: 5),
                  height: 22.h,
                  width: 18.w,
                  child: SvgPicture.asset(
                    '$assetsPath$iconName.svg',
                  ),
                ),
                SizedBox(
                  width: 3.w,
                ),
                Expanded(
                  child: Text(
                    this.title ?? '',
                    style: almaraiBoldGray.copyWith(fontSize: 22.sp),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
