
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../utils/constants.dart';
import '../../utils/themes/colors.dart';

class IconButtonWidget extends StatelessWidget {
  final String iconName;
  final Color? borderColor;
  final Color? iconColor;
  const IconButtonWidget({
    super.key,
  required this.iconName,
  this.borderColor,
  this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: this.borderColor?? borderGrayColor2
        )
      ),
      padding: EdgeInsets.all(12),
      child: SvgPicture.asset('${assetsPath}${this.iconName}.svg',color: iconColor,),

    );
  }
}