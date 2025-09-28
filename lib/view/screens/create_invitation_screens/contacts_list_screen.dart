import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invite_app/view/widgets/componenets.dart';
import 'package:invite_app/view/widgets/custom_btn_widget.dart';
import 'package:invite_app/view/widgets/entry_field_widget.dart';
import 'package:provider/provider.dart';
import '../../../models/contact_model.dart';
import '../../../utils/helpers.dart';
import '../../widgets/custome_appbar_widget.dart';

import '../../../providers/invitation_provider.dart';
import '../../../utils/themes/colors.dart';
import '../../../utils/themes/fonts.dart';

class ContactsListScreen extends StatefulWidget {
  final InvitationProvider provider;
  const ContactsListScreen({super.key, required this.provider});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  List<Contact> contacts = [];
  List<ContactModel> selectedContacts = [];
  bool loadingContacts = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getContactsList();
    searchTextEditingController = TextEditingController();
    selectedContacts = [...widget.provider.contacts];
  }

  Future getContactsList() async {
    print('here');
    loadingContacts = true;
    setState(() {});
    await Future.delayed(const Duration(seconds: 1));
    if (await FlutterContacts.requestPermission()) {
      // Get all contacts (lightly fetched)

      // Get all contacts (fully fetched)
      contacts = (await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: true,
      ))
        ..removeWhere((e) => e.phones.isEmpty);
      contactsToShow = contacts;
      setState(() {});
    }
    loadingContacts = false;
    setState(() {});
  }

  List<Contact> contactsToShow = [];
  late final TextEditingController searchTextEditingController;
  void searchResults() {
    if (contacts.isEmpty) {
      return;
    } else if (searchTextEditingController.text.isEmpty) {
      contactsToShow = contacts;
      //  return;
    } else {
      contactsToShow = [];
      contacts.map((e) {
        var searchListName = (e.displayName).toLowerCase().split("").toSet();
        var searchListPhone = e.phones.first.number.split("").toSet();
        var searchText =
            searchTextEditingController.text.toLowerCase().split("").toSet();

        if (searchListName.containsAll(searchText) ||
            searchListPhone.containsAll(searchText)) {
          contactsToShow.add(e);
        }
      }).toList();
    }
    setState(() {});
  }

  void addPerson({
    String? id,
    String? mobileNumber,
    String? name,
    String? note,
  }) {
    // check first if contact already added

    ContactModel? contact =
        selectedContacts.firstWhereOrNull((item) => item.id == id);
    if (contact == null) {
      selectedContacts.add(
        ContactModel(
          id: id ?? contacts.length.toString(),
          mobileNumber: mobileNumber ?? '',
          name: name ?? '',
          note: note,
        ),
      );
    } else {
      contact.note = note;
    }

    setState(() {
      _isBtnEnabled = true;
    });
  }

  void removePerson(String id) {
    selectedContacts.removeWhere((element) => element.id == id);
    setState(() {
      _isBtnEnabled = true;
    });
  }

  bool _isBtnEnabled = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(
        "SavedNumbers".tr,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0.w) +
                EdgeInsets.only(top: 20.h, bottom: 10.h),
            child: Container(
              //   margin: EdgeInsets.only(bottom: 20.h),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: borderGrayColor2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: borderGrayColor2,
                  ),
                  SizedBox(
                    width: 8.w,
                  ),
                  Expanded(
                      child: TextField(
                    controller: searchTextEditingController,
                    onChanged: (val) {
                      searchResults();
                    },
                    decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'SearchContacts'.tr,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                        isCollapsed: true),
                  ))
                ],
              ),
            ),
          ),
          Expanded(
            child: loadingContacts
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator.adaptive(),
                        SizedBox(height: 8.h),
                        Text(
                          "loading_contacts_message".tr,
                          style: almaraiRegular.copyWith(
                              fontSize: 20.sp), //, color: textBlackColor1
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0.w) +
                        EdgeInsets.only(top: 20.h, bottom: 10.h),
                    child: CustomScrollView(
                      slivers: [
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) {
                              // Build the list of items
                              return ContactItemWidget(
                                isChecked: selectedContacts.any((element) =>
                                    element.id == contactsToShow[index].id),
                                contact: contactsToShow[index],
                                onChange: (id, val, note) {
                                  if (val) {
                                    addPerson(
                                      id: id,
                                      mobileNumber: contactsToShow[index]
                                          .phones
                                          .first
                                          .number,
                                      name: contactsToShow[index].displayName,
                                      note: note,
                                    );
                                  } else {
                                    removePerson(id);
                                  }
                                },
                                note: selectedContacts
                                    .firstWhereOrNull((item) =>
                                        item.id == contactsToShow[index].id)
                                    ?.note,
                              );
                            },
                            childCount: contactsToShow.length,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24), topRight: Radius.circular(24)),
            ),
            child: CustomBtnWidget(
                text: 'AddToInvitedList'.tr,
                isEnabled: _isBtnEnabled,
                onTap: () {
                  widget.provider.updateContactList(selectedContacts);
                  Navigator.of(context).pop();
                }),
          )
        ],
      ),
    );
  }
}

class ContactItemWidget extends StatefulWidget {
  final Contact contact;
  final void Function(String, bool, String?) onChange;
  final bool isChecked;
  String? note;
  ContactItemWidget({
    super.key,
    required this.contact,
    required this.onChange,
    this.isChecked = false,
    this.note,
  });

  @override
  State<ContactItemWidget> createState() => _ContactItemWidgetState();
}

class _ContactItemWidgetState extends State<ContactItemWidget> {
  late bool val;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    val = widget.isChecked;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        setState(() {
          val = !val;
        });
        widget.onChange(widget.contact.id, val, widget.note);
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 5.w),
        decoration: BoxDecoration(
          color: Colors.white,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(200),
                  child: Container(
                    width: 60.w,
                    height: 60.h,
                    decoration: const BoxDecoration(
                        color: Colors.blue, shape: BoxShape.circle),
                    child: widget.contact.photo == null
                        ? Center(
                            child: Text(
                            getNameShortcut(widget.contact.displayName),
                            style: TextStyle(
                                fontSize: 21.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ))
                        : Image.memory(
                            widget.contact.photo!,
                            fit: BoxFit.fitWidth,
                          ),
                  ),
                ),
                SizedBox(
                  width: 10.w,
                ),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.contact.displayName ?? '',
                      style: almaraiBold.copyWith(
                          fontSize: 24.sp, color: textGrayColor1),
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      widget.contact.phones.first.number ?? '',
                      style: almaraiBold.copyWith(
                          fontSize: 18.sp, color: textGrayColor4),
                    ),
                    if (val) ...{
                      SizedBox(height: 4.h),
                      TextFormField(
                        initialValue: widget.note,
                        onChanged: (val) {
                          widget.note = val;
                          widget.onChange(widget.contact.id, true, widget.note);
                        },
                        decoration: InputDecoration(
                          hintText: "${'addNote'.tr} (${'optional'.tr})",
                          hintStyle: almaraiRegular.copyWith(fontSize: 18.sp),
                          border: const UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: Color(0xFFA4A4A4), width: 1),
                          ),
                          focusedBorder: const UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: Color(0xFFA4A4A4), width: 1),
                          ),
                          isDense: true,
                        ),
                      )
                    },
                  ],
                )),
                Checkbox(
                    value: val,
                    onChanged: (value) {
                      setState(() {
                        val = value!;
                      });

                      widget.onChange(widget.contact.id, val, widget.note);
                    })
              ],
            ),
            Divider(
              indent: 60.w,
              color: borderGrayColor2,
              height: 10.h,
            ),
          ],
        ),
      ),
    );
  }
}
