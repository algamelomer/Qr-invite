import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/utils/enums.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../models/api_response.dart';
import '../../models/user.dart';
import '../../utils/Api_Service.dart';
import '../../utils/get_storage.dart';
import '../../utils/helpers.dart';
import '../widgets/custom_btn_widget.dart';

import '../../utils/themes/colors.dart';
import '../../utils/themes/fonts.dart';
import '../widgets/entry_field_widget.dart';

class BankAccountDialog extends StatefulWidget {
  const BankAccountDialog({
    super.key,
  });

  @override
  State<BankAccountDialog> createState() => _BankAccountDialogState();
}

class _BankAccountDialogState extends State<BankAccountDialog> {
  late final GlobalKey<FormState> formKey;

  late final GetStorageUtil _getStorageUtil;
  late User user;
  late final ApiServices apiServices;
  bool isLoading = false;
  late BankAccountMode mode;
  late final TextEditingController ibanTextEditingController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    formKey = GlobalKey<FormState>();
    _getStorageUtil = GetStorageUtil();
    user = _getStorageUtil.getUser();
    apiServices = ApiServices();
    ibanTextEditingController = TextEditingController();
    mode = user.iban == null ? BankAccountMode.update : BankAccountMode.show;
  }

  Future<void> update() async {
    if (!formKey.currentState!.validate()) {
      return;
    }
    formKey.currentState!.save();
    try {
      context.loaderOverlay.show();

      ApiResponse response =
          await apiServices.updateBankAccount(name: name, iban: iban);
      if (response.code == 200) {
        _getStorageUtil.setUser(user.copyWith(bankName: name, iban: iban));
        Navigator.of(context).pop(true);
        //  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (BuildContext context) => const LoginScreen()), (route) => false);
      } else {
        final snackBar = SnackBar(
          content: Text(response.message?.toString() ?? ''),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
      context.loaderOverlay.hide();
    } on Exception catch (e) {
      print('error login page');
      context.loaderOverlay.hide();
    }
  }

  String? name;
  String? iban;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 24.0),
      child: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          icon: Icon(Icons.cancel_outlined)),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.0.w, vertical: 10.h),
                        child: Column(
                          children: [
                            Container(
                              child: mode == BankAccountMode.show
                                  ? Column(
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Bank'.tr,
                                              style: textFieldTitleStyle,
                                            ),
                                            Expanded(
                                                child: Text(
                                              user.bankName ?? '',
                                              textAlign: TextAlign.end,
                                              style: almaraiRegular.copyWith(
                                                  fontSize: 18.sp),
                                            )),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 15.h,
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              'Iban'.tr,
                                              style: textFieldTitleStyle,
                                            ),
                                            Expanded(
                                                child: Text(
                                              user.iban ?? '',
                                              textAlign: TextAlign.end,
                                              style: almaraiRegular.copyWith(
                                                  fontSize: 18.sp),
                                            )),
                                          ],
                                        )
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        EntryFieldWidget(
                                          iconName: 'bank',
                                          title: 'Bank'.tr,
                                          hint: 'YourBankName'.tr,
                                          validator: (val) {
                                            if (val == null || val.isEmpty) {
                                              return 'EnterFullName'.tr;
                                            }
                                            return null;
                                          },
                                          onSaved: (val) {
                                            name = val;
                                          },
                                        ),
                                        SizedBox(
                                          height: 10.h,
                                        ),
                                        EntryFieldWidget(
                                          isIBAN: true,
                                          iconName: 'bank',
                                          //  keyboardType: TextInputType.numberWithOptions(signed: true),
                                          title: 'Iban'.tr,
                                          hint: 'SAXX XXXX XXXX XXXX XXXX XXXX',
                                          //  suffixText: 'SA',
                                          // isDigitOnly: true,
                                          allowPaste: true,
                                          maxLength: 29,
                                          validator: (val) {
                                            if (val == null || val.isEmpty) {
                                              return 'Iban'.tr;
                                            }
                                            // if(val.length>24){
                                            //   return 'IbanMaxLength'.tr;
                                            // }
                                            if (!validateIvan(val)) {
                                              return 'EnterValidIban'.tr;
                                            }
                                            return null;
                                          },

                                          onSaved: (val) {
                                            iban = '$val';
                                          },
                                        ),
                                      ],
                                    ),
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: CustomBtnWidget(
                                  isLoading: isLoading,
                                  text: mode == BankAccountMode.show
                                      ? 'ChangeCurrentBank'.tr
                                      : 'AddBankAccount'.tr,
                                  onTap: mode == BankAccountMode.show
                                      ? () {
                                          setState(() {
                                            mode = BankAccountMode.update;
                                          });
                                        }
                                      : update),
                            ),
                            if (mode == BankAccountMode.update)
                              Padding(
                                padding: EdgeInsets.only(bottom: 20.0.h),
                                child: Text(
                                  'TransactionAttention'.tr,
                                  style: almaraiRegular.copyWith(
                                      color: redColor1, fontSize: 18.sp),
                                ),
                              )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
