// import 'package:get/get.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../models/app_locale.dart';
// import '../widgets/custom_btn_widget.dart';
// import '../../utils/themes/colors.dart';
// import '../widgets/custome_appbar_widget.dart';

// class LanguagesScreen extends StatefulWidget {
//   const LanguagesScreen({super.key});

//   @override
//   State<LanguagesScreen> createState() => _LanguagesScreenState();
// }

// class _LanguagesScreenState extends State<LanguagesScreen> {
//   late List<AppLocal> locales;
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     locales = [
//       const AppLocal(name: 'العربية', local: Locale('ar', 'SA')),
//       AppLocal(
//           name: 'English',
//           btnColor: Colors.white,
//           textColor: textGrayColor6,
//           local: Locale('en', 'US')),
//     ];
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomeAppBarWidget(
//         title: "Language".tr,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 60.0, horizontal: 20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             ...locales.map((e) => Container(
//                   margin: EdgeInsets.only(bottom: 20.h),
//                   child: CustomBtnWidget(
//                       text: e.name,
//                       color: e.btnColor,
//                       textColor: e.textColor,
//                       onTap: () async {
//                         await context.setLocale(e.local);
//                       }),
//                 ))
//           ],
//         ),
//       ),
//     );
//   }
// }
