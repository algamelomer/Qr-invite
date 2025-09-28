import 'dart:io';
import 'dart:ui' as ui;

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:url_launcher/url_launcher.dart';

import 'constants.dart';

Future<T?> openDialog<T>(BuildContext context, Widget dialog) async {
  return showDialog(context: context, builder: (context) => dialog)
      .then((value) => value);
}

Future<File?> pickFile() async {
  FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowedExtensions: ['jpg', 'pdf', 'png'], type: FileType.custom);
  File? file;
  if (result != null) {
    file = File(result.files.single.path!);
  } else {}
  return file;
}

String getNameShortcut(String fullName) {
  String shortcut = '';

  List<String> words = fullName.split(' ').toList();
  // if(words.length>1){
  //   shortcut+=words.last[0];
  // }
  shortcut += words[0][0];

  return shortcut;
}

Future<Uint8List?> widgetToQrImageData1(
    String text, BuildContext context) async {
  ScreenshotController screenshotController = ScreenshotController();
  try {
    var a = await screenshotController.captureFromWidget(
      Container(
        padding: const EdgeInsets.all(16.0),
        color: Colors.black,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 10,
            ),
            Container(
              height: 50,
              width: 100,
              child: SvgPicture.asset(
                '${assetsPath}qr-icon.svg',
                color: Colors.white,
                fit: BoxFit.fitWidth,
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Container(
              color: Colors.white,
              child: QrImageView(
                data: text,
                size: 120,
              ),
            ),
            SizedBox(
              height: 20,
            ),
            FittedBox(child: Text('بطاقة دخول صالحة لمرة واحدة')),
          ],
        ),
      ),
      targetSize: Size(500, 300),
      pixelRatio: MediaQuery.of(context).devicePixelRatio,
    );
    return a;
  } catch (e) {
    rethrow;
  }

  // try {
  //   final image = await QrPainter(
  //     data: text,
  //     version: QrVersions.auto,
  //     gapless: false,
  //   ).toImage(200);
  //   final a = await image.toByteData(format: ui.ImageByteFormat.png);
  //   return a?.buffer.asUint8List();
  // } catch (e) {
  //   throw e;
  // }
}

Color hexToColor(String hex) {
  // Add full opacity if not provided
  return Color(int.parse('ff$hex', radix: 16));
}

String colorToHex(Color c) =>
    '#${c.value.toRadixString(16).padLeft(8, '0').substring(2)}';

Future<Uint8List?> toQrImageData(String text) async {
  try {
    final image = await QrPainter(
      data: text,
      version: QrVersions.auto,
      gapless: false,
    ).toImage(200);
    final a = await image.toByteData(format: ui.ImageByteFormat.png);
    return a?.buffer.asUint8List();
  } catch (e) {
    throw e;
  }
}

Future<void> launchURL(String url) async {
  if (!await launchUrl(Uri.parse(url))) {
    print('Could not launch $url');
  }
}

extension SuiizColors on Color {
  /// Returns a [MaterialColor] from a [Color] object
  MaterialColor getMaterialColorFromColor() {
    final colorShades = <int, Color>{
      50: getShade(this, value: 0.5),
      100: getShade(this, value: 0.4),
      200: getShade(this, value: 0.3),
      300: getShade(this, value: 0.2),
      400: getShade(this, value: 0.1),
      500: this, //Primary value
      600: getShade(this, value: 0.1, darker: true),
      700: getShade(this, value: 0.15, darker: true),
      800: getShade(this, value: 0.2, darker: true),
      900: getShade(this, value: 0.25, darker: true),
    };
    return MaterialColor(value, colorShades);
  }
}

Color getShade(Color color, {bool darker = false, double value = .1}) {
  assert(value >= 0 && value <= 1, 'shade values must be between 0 and 1');

  final hsl = HSLColor.fromColor(color);
  final hslDark = hsl.withLightness(
    (darker ? (hsl.lightness - value) : (hsl.lightness + value))
        .clamp(0.0, 1.0),
  );

  return hslDark.toColor();
}

bool validateEmail(String value) {
  const pattern = r"(?:[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'"
      r'*+/=?^_`{|}~-]+)*|"(?:[\x01-\x08\x0b\x0c\x0e-\x1f\x21\x23-\x5b\x5d-'
      r'\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*")@(?:(?:[a-z0-9](?:[a-z0-9-]*'
      r'[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?|\[(?:(?:(2(5[0-5]|[0-4]'
      r'[0-9])|1[0-9][0-9]|[1-9]?[0-9]))\.){3}(?:(2(5[0-5]|[0-4][0-9])|1[0-9]'
      r'[0-9]|[1-9]?[0-9])|[a-z0-9-]*[a-z0-9]:(?:[\x01-\x08\x0b\x0c\x0e-\x1f\'
      r'x21-\x5a\x53-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])+)\])';
  final regex = RegExp(pattern);

  return regex.hasMatch(value);
}

bool validateIvan(String value) {
  const pattern = r'^[Ss][Aa]\d{2}\d{2}\d{18}$';
  // r"^SA\d{22}";
  final regex = RegExp(pattern);

  return regex.hasMatch(value.replaceAll(" ", ""));
}

void showSnackBar(String data, BuildContext context) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data)));
}

String formatDate(DateTime dateTime) {
  return DateFormat('d/MM/yyyy', 'en').format(dateTime);
}

String removeNonDigits(String str) {
  return str.replaceAll(RegExp(r'[^0-9]'), '');
}
