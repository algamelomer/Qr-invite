import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:invite_app/utils/constants.dart';
import 'package:provider/provider.dart';
import '../../../models/contact_model.dart';
import '../../../utils/helpers.dart';
import '../../widgets/entry_field_widget.dart';
import '../../../providers/invitation_provider.dart';
import '../../../utils/themes/colors.dart';
import '../../../utils/themes/fonts.dart';
import '../../widgets/custom_btn_widget.dart';
import './contacts_list_screen.dart';

class AddPeopleScreen extends StatefulWidget {
  const AddPeopleScreen({super.key});

  @override
  State<AddPeopleScreen> createState() => _AddPeopleScreenState();
}

class _AddPeopleScreenState extends State<AddPeopleScreen> {
  late GlobalKey<FormState> _formkey;
  String? name;
  String? mobile;
  String? note;
  late InvitationProvider provider;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _formkey = GlobalKey<FormState>();
    provider = Provider.of<InvitationProvider>(context, listen: false);
  }

  void addPerson() {
    if (_formkey.currentState!.validate()) {
      _formkey.currentState!.save();
      provider.addPerson(
        mobileNumber: mobile ?? '',
        name: name ?? '',
        note: note ?? '',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 25.h),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                          offset: Offset(0, 3),
                          blurRadius: 6,
                          color: shadowColor)
                    ]),
                child: Form(
                  key: _formkey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      EntryFieldWidget(
                        suffixIcon: Visibility(
                          visible: false,
                          child: CountryCodePicker(
                            initialSelection: 'SA',
                            padding: EdgeInsets.zero,
                            enabled: false,
                            favorite: ['SA', 'AE'],
                            showCountryOnly: false,
                            showOnlyCountryWhenClosed: false,
                            alignLeft: false,
                            showFlag: true,
                            onChanged: (code) {
                              print('code changed $code');
                            },
                          ),
                        ),
                        controller: provider.contactNameTextController,
                        title: 'InvitedName'.tr,
                        hint: 'FullName3'.tr,
                        rowHint: true,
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
                        height: 15.h,
                      ),
                      EntryFieldWidget(
                        textDirection: TextDirection.ltr,
                        controller: provider.contactPhoneTextController,
                        prefixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(width: 16.h),
                            SvgPicture.asset(
                              '${assetsPath}sa.svg',
                              width: 30,
                            ),
                            SizedBox(width: 10.h),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                "+966",
                                style: almaraiRegular.copyWith(
                                  color: Colors.black,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            SizedBox(width: 10.h),
                            Container(
                              height: 32.h,
                              width: 1,
                              color: Colors.grey,
                            ),
                            SizedBox(width: 16.h),
                          ],
                        ),
                        isMobile: true,
                        iconName: "mobile",
                        title: "MobileNumber".tr,
                        hint: "5X XXX XXXX",
                        keyboardType: TextInputType.phone,
                        maxLength: 11,
                        borderWidth: 0.7,
                        hideCounter: true,
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'EnterMobileNumber'.tr;
                          } else if (val.replaceAll(" ", "").length != 9) {
                            return 'EnterValidMobileNumber'.tr;
                          }

                          return null;
                        },
                        onSaved: (val) {
                          mobile = '966${val?.replaceAll(" ", "")}';
                        },
                      ),
                      SizedBox(
                        height: 15.h,
                      ),
                      EntryFieldWidget(
                        controller: provider.contactNoteTextController,
                        title: "${'notes'.tr} (${'optional'.tr})",
                        hint: 'addNote'.tr,
                        rowHint: true,
                        onSaved: (val) {
                          note = val;
                        },
                      ),
                      SizedBox(
                        height: 32.h,
                      ),
                      Row(
                        children: [
                          Expanded(
                              flex: 1,
                              child: CustomBtnWidget(
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  text: "Add".tr,
                                  onTap: () {
                                    addPerson();
                                  })),
                          SizedBox(
                            width: 10.w,
                          ),
                          Expanded(
                              flex: 2,
                              child: CustomBtnWidget(
                                  padding: EdgeInsets.symmetric(vertical: 10.h),
                                  text: "AddSavedNumber".tr,
                                  color: Colors.white,
                                  textColor: Colors.black,
                                  iconName: 'contacts',
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ContactsListScreen(
                                          provider: provider,
                                        ),
                                      ),
                                    );
                                  })),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Consumer<InvitationProvider>(builder: (_, provider, __) {
              return provider.contacts.isEmpty
                  ? Container()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 25.0.w) +
                              EdgeInsets.only(top: 20.h, bottom: 5.h),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Divider(
                                  height: 2,
                                ),
                              ),
                              SizedBox(
                                width: 12.w,
                              ),
                              Text(
                                'AddedToTheList'.tr,
                                style:
                                    almaraiBoldGray.copyWith(fontSize: 20.sp),
                              ),
                              SizedBox(
                                width: 12.w,
                              ),
                              const Expanded(
                                child: Divider(
                                  height: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'IvitedCount'.trParams(
                              {"count": '${provider.contacts.length}'}),
                          style: almaraiRegular.copyWith(
                              fontSize: 20.sp, color: textGrayColor4),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.0.w) +
                              EdgeInsets.only(top: 10.0.h),
                          child: Column(
                            children: [
                              ...provider.contacts.map(
                                (e) => InvitedListItem(
                                  item: e,
                                  onDelete: (id) {
                                    provider.removePerson(id);
                                  },
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    );
            }),
          ],
        ),
      ),
    );
  }
}

class InvitedListItem extends StatelessWidget {
  final ContactModel item;
  final void Function(String) onDelete;
  const InvitedListItem({
    super.key,
    required this.onDelete,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 5.w),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60.w,
                height: 60.h,
                decoration:
                    BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                child: Center(
                    child: Text(
                  getNameShortcut(item.name ?? ''),
                  style: TextStyle(
                      fontSize: 21.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                )),
              ),
              SizedBox(
                width: 10.w,
              ),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? '',
                    style: almaraiBold.copyWith(
                        fontSize: 24.sp, color: textGrayColor1),
                  ),
                  SizedBox(
                    height: 5.h,
                  ),
                  Text(
                    item.mobileNumber,
                    style: almaraiBold.copyWith(
                        fontSize: 18.sp, color: textGrayColor4),
                  ),
                  if (item.note?.isNotEmpty ?? false) ...{
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      item.note ?? '',
                      style: almaraiBold.copyWith(
                          fontSize: 18.sp, color: textGrayColor4),
                    ),
                  }
                ],
              )),
              IconButton(
                  onPressed: () => onDelete(item.id),
                  icon: Icon(
                    Icons.cancel_sharp,
                    color: redColor1,
                  ))
            ],
          ),
          Divider(
            indent: 60.w,
            color: borderGrayColor2,
            height: 10.h,
          ),
        ],
      ),
    );
  }
}
