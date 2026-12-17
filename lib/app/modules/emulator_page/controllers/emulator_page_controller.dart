import 'package:flutter/material.dart';
import 'package:get/get.dart';

// (WIP) Controller for emulator page holding terminal emulation form field controllers
class EmulatorPageController extends GetxController {
  TextEditingController rkiId = TextEditingController();
  TextEditingController rkiPass = TextEditingController();
  TextEditingController merchantLane = TextEditingController(text: '1');
  TextEditingController amount = TextEditingController(text: '1234');
  TextEditingController surcharge = TextEditingController(text: '0');
  TextEditingController transId = TextEditingController();
  TextEditingController stan = TextEditingController();
  TextEditingController softposUID = TextEditingController();
  TextEditingController softposSID = TextEditingController();
  final TextEditingController receiptSearch = TextEditingController();
  final PageController receiptPageController = PageController(
    viewportFraction: 0.92,
  );
  final RxString receiptSearchQuery = ''.obs;
  final RxInt receiptPageIndex = 0.obs;
  RxBool checkboxAudio = false.obs;

  @override
  void onClose() {
    receiptSearch.dispose();
    receiptPageController.dispose();
    super.onClose();
  }
}
