import 'package:anywhereservice/app/modules/launchpad_page/controllers/launchpad_page_controller.dart';
import 'package:uuid/uuid.dart';
import 'package:anywhereservice/classes/provider.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProvidersPageController extends GetxController {
  LaunchpadPageController la = Get.find<LaunchpadPageController>();
  late final GlobalKey<FormState> formKey;
  RxBool hasRKI = false.obs;
  RxBool active = false.obs;
  RxList<String> keys = <String>[].obs;
  final TextEditingController keyController = TextEditingController();
  final TextEditingController musterCompany = TextEditingController();
  // final TextEditingController musterPass = TextEditingController();

  // (WIP) Adds key from text controller to keys list and clears input
  void addKey() {
    if (keyController.text.isNotEmpty) {
      keys.add(keyController.text);
      keyController.clear();
    }
  }

  // (WIP) Validates form and creates new provider in Firestore with generated UUID key
  Future<void> createProvider() async {
    final user = auth.currentUser;
    if (user == null || !(formKey.currentState?.validate() ?? false)) {
      return;
    }
    // await auth.createUserWithEmailAndPassword(
    //   email: musterEmail.text,
    //   password: musterPass.text,
    // );

    // String apiKey = EncryptionHelper.encryptCredentials(
    //     musterEmail.text, musterPass.text, '1234');
    String key = generateRandomUUIDv4();

    final newProvider = ProviderModel(
      companyName: musterCompany.text,
      hasRKI: hasRKI.value,
      active: active.value,
      keys: [key],
      createdBy: user.uid,
    );

    final providerRef = firebaseFirestore.collection('Providers').doc();
    final batch = firebaseFirestore.batch();
    batch.set(providerRef, newProvider.toFirestore()..['id'] = providerRef.id);
    batch.update(firebaseFirestore.collection('Users').doc(user.uid), {
      'providers': FieldValue.arrayUnion([providerRef.id]),
    });
    await batch.commit();
    await ServerController.instance.reloadUserData();

    // Clear fields after creation
    musterCompany.clear();
    hasRKI.value = false;
    active.value = false;
    keys.clear();

    la.page.value = 'List';

    ScaffoldMessenger.of(
      Get.context!,
    ).showSnackBar(SnackBar(content: Text('Provider Created')));
  }

  // (WIP) Initializes form key on controller init
  @override
  void onInit() {
    super.onInit();
    formKey = GlobalKey<FormState>();
  }
}

// (WIP) Generates random UUID v4 compliant with RFC4122
String generateRandomUUIDv4() {
  var uuid = Uuid();
  return uuid.v4(); // Generate a random UUIDv4 (compliant with RFC4122)
}
