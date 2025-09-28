import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../models/partner_hall.dart';
import '../../utils/themes/colors.dart';
import '../../utils/themes/fonts.dart';
import '../screens/event_hall_screen.dart';
import 'image_placeholder_component.dart';

class PartnerItemWidget extends StatelessWidget {
  final PartnerHall partnerHall;
  const PartnerItemWidget({super.key, required this.partnerHall});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(5),
      child: Container(
        width: Get.width,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(offset: Offset(0, 3), color: shadowColor, blurRadius: 6)
          ],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EventHallScreen(
                    id: partnerHall.id,
                  ),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: partnerHall.image[0].url ?? '',
                // height: 130.h,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) => ImagePlaceholderComponent(),
                errorWidget: (context, url, error) =>
                    Center(child: Icon(Icons.error)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
