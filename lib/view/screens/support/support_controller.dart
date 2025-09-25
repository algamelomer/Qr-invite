import 'dart:developer';
import 'package:get/get.dart';
import 'package:invite_app/models/contact_us_model.dart';

class SupportController extends GetxController {
  List<ContactUsModel> items = [];

  @override
  void onInit() async {
    log("SupportController: OnInit()");
    initSupportItems();
    super.onInit();
  }

  initSupportItems() {
    items = const [
      ContactUsModel(
          name: 'Whatsapp',
          icon: 'whatsapp',
          url: 'https://wa.me/966530333218'),
      ContactUsModel(
          name: 'Instagram',
          icon: 'instagram',
          url: 'https://www.instagram.com/Daewaqr'),
      ContactUsModel(
          name: 'Email', icon: 'email-white', url: 'mailto:Info@hatf.sa'),
    ];
  }
}
