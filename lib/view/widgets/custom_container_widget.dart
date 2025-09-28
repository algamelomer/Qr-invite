
import 'package:flutter/material.dart';

import '../../utils/themes/colors.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({super.key,required this.child,this.padding,this.color,
  });
  final Widget child;
  final EdgeInsets? padding;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    return  Container(
      width: double.infinity,
      padding:padding?? EdgeInsets.all(25),
      decoration: BoxDecoration(
          color:color?? Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(offset: Offset(0, 3),blurRadius: 6,color: shadowColor)
          ]
      ),
      child: child,
    );
  }
}
