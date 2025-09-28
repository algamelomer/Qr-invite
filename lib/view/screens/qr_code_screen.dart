import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import '../../models/api_response.dart';
import '../../utils/Api_Service.dart';
import '../../utils/helpers.dart';
import '../../utils/themes/fonts.dart';
import '../widgets/custom_btn_widget.dart';
import '../../utils/themes/colors.dart';
import '../dialogs/check_qr_result_dialog.dart';
import '../widgets/custome_appbar_widget.dart';

class QrCodeScreen extends StatefulWidget {
  final int invitationId;
  const QrCodeScreen({super.key, required this.invitationId});

  @override
  State<QrCodeScreen> createState() => _QrCodeScreenState();
}

class _QrCodeScreenState extends State<QrCodeScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  Barcode? result;
  QRViewController? controller;
  late final ApiServices apiServices;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    apiServices = ApiServices();
  }

  Future<void> scanQr() async {
    context.loaderOverlay.show();

    try {
      ApiResponse response =
          await apiServices.scanQr(id: widget.invitationId, code: result!.code);
      context.loaderOverlay.hide();

      openDialog(
          context,
          CheckQrResultDialog(
            isAllowed: (response.code == 200),
            message: response.code == 403 ? response.message : null,
          ));
      setState(() {
        _isEnabled = false;
      });
    } on Exception catch (e) {
      print('error qr page');
      print(e);
      setState(() {
        _isEnabled = false;
      });
      context.loaderOverlay.hide();
    } finally {
      setState(() {
        _isEnabled = false;
      });
    }
  }

  // In order to get hot reload to work we need to pause the camera if the platform
  // is android, or resume the camera if the platform is iOS.
  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller!.pauseCamera();
    } else if (Platform.isIOS) {
      controller!.resumeCamera();
    }
  }

  bool _isEnabled = false;
  bool _requireClose = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(
        'CheckIvited'.tr,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30.0.w, vertical: 30.h),
        child: Column(
          children: <Widget>[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            offset: Offset(0, 3),
                            blurRadius: 6,
                            color: shadowColor)
                      ]),
                  child: !_requireClose
                      ? Container(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('PermissionRequired'.tr,
                                    style:
                                        almaraiBold.copyWith(fontSize: 24.sp)),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _requireClose = true;
                                    });
                                  },
                                  child: Text(
                                    'Allow'.tr,
                                    style: TextStyle(color: Colors.blue),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : QRView(
                          key: qrKey,
                          onQRViewCreated: _onQRViewCreated,
                          onPermissionSet: (ctrl, p) =>
                              _onPermissionSet(context, ctrl, p),
                        ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 40.0.h, bottom: 60.h),
              child: CustomBtnWidget(
                  isEnabled: _isEnabled,
                  text: 'Check'.tr,
                  onTap: () {
                    scanQr();
                  }),
            )
          ],
        ),
      ),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (result != null) {
        _isEnabled = true;
      }
      setState(() {
        result = scanData;
      });
    });
  }

  void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    print('${DateTime.now().toIso8601String()}_onPermissionSet $p');
    if (!p && _requireClose) {
      _requireClose = false;

      controller?.dispose();
      setState(() {});
      //Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
}
