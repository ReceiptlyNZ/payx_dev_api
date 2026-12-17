import 'dart:async';
import 'package:anywhereservice/firebase_auth_constants.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingPageController extends GetxController {
  late final GlobalKey<FormState> formKey;

  // Rx fields
  RxString tradingName = ''.obs,
      legalName = ''.obs,
      nzbn = ''.obs,
      gstNumber = ''.obs,
      businessDesc = ''.obs,
      email = ''.obs;
  RxString street = ''.obs, suburb = ''.obs, city = ''.obs, postcode = ''.obs;
  RxString contactFirstName = ''.obs,
      contactLastName = ''.obs,
      phoneNumber = ''.obs;
  RxString accountHolder = ''.obs, bankAccount = ''.obs;
  RxString avgTransactionValue = ''.obs, monthlyTransactionValue = ''.obs;
  RxString proofOfAddress = ''.obs,
      proofOfBank = ''.obs,
      proofOfIDFront = ''.obs,
      proofOfIDBack = ''.obs;

  // TextEditingControllers for address fields
  late TextEditingController controller; // For address search
  late TextEditingController streetController;
  late TextEditingController suburbController;
  late TextEditingController cityController;
  late TextEditingController postcodeController;

  // Suggestions list for address autocomplete
  RxList<Map<String, dynamic>> suggestionsList = <Map<String, dynamic>>[].obs;

  // Debounce timer for address search
  Timer? debounce;

  // (WIP) Initializes form key, text controllers, and sets up listeners to sync address fields with Rx values
  @override
  void onInit() {
    super.onInit();
    formKey = GlobalKey<FormState>();
    controller = TextEditingController();
    streetController = TextEditingController();
    suburbController = TextEditingController();
    cityController = TextEditingController();
    postcodeController = TextEditingController();

    // Sync controllers with Rx values
    streetController.addListener(() {
      street.value = streetController.text;
      saveFormProgress();
    });
    suburbController.addListener(() {
      suburb.value = suburbController.text;
      saveFormProgress();
    });
    cityController.addListener(() {
      city.value = cityController.text;
      saveFormProgress();
    });
    postcodeController.addListener(() {
      postcode.value = postcodeController.text;
      saveFormProgress();
    });

    //   @override
    //   void onClose() {
    //     debounce?.cancel();
    //     controller.dispose();
    //     streetController.dispose();
    //     suburbController.dispose();
    //     cityController.dispose();
    //     postcodeController.dispose();
    //     super.onClose();
    //   }

    //   postcodeController.dispose();
    //   super.onClose();
  }

  // (WIP) Handles address selection from Google Places suggestions and updates location (mostly commented code)
  void onSuggestionSelected(Map placeDetails) async {
    // Prediction? prediction = await PlacesAutocomplete.show(
    //   context: context,
    //   apiKey: _googleApiKey,
    //   mode: Mode.overlay,
    //   language: 'en',
    //   components: [Component(Component.country, 'nz')], // Change as needed
    //   proxyBaseUrl: 'https://cors-anywhere.herokuapp.com/',
    // );

    // if (prediction != null) {
    //   GoogleMapsPlaces places = GoogleMapsPlaces(apiKey: _googleApiKey);
    //   PlacesDetailsResponse details =
    //       await places.getDetailsByPlaceId(prediction.placeId!);

    LatLng selectedLatLng = LatLng(placeDetails['lat'], placeDetails['lng']);

    //   selectedLocation = selectedLatLng;
    //   deliveryAddress.value = placeDetails['formatted_address'];

    // mapController?.animateCamera(
    //   CameraUpdate.newLatLng(selectedLatLng),
    // );

    // checkIfWithinRadius(selectedLatLng);
    if (debounce != null && debounce!.isActive) debounce!.cancel();
  }

  // (WIP) Debounces address search input and calls Firebase Cloud Function to get location suggestions
  void onSearchChanged(String query) {
    if (debounce?.isActive ?? false) debounce!.cancel();
    debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query.isNotEmpty) {
        await firebaseFunctions
            .httpsCallable('locationChecker')
            .call({'to': query})
            // await ServiceCall().deliveryChecker(query)
            .then((suggestions) {
              logger.d(suggestions);

              suggestionsList.value = suggestions.data.map((suggestion) {
                return {
                  'streetNumber': suggestion['streetNumber'],
                  'streetName': suggestion['streetName'],
                  'suburb': suggestion['extra']['neighborhood'],
                  "city": suggestion['city'],
                  "zipcode": suggestion['zipcode'],
                  'formatted_address': suggestion['formattedAddress'],
                  'lat': suggestion['latitude'],
                  'lng': suggestion['longitude'],
                };
              }).toList();
            });

        logger.d(suggestionsList);
      } else {
        suggestionsList.value = [];
      }
    });
  }

  // (WIP) Saves all form field values to SharedPreferences for persistence
  Future<void> saveFormProgress() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('tradingName', tradingName.value);
    prefs.setString('legalName', legalName.value);
    prefs.setString('nzbn', nzbn.value);
    prefs.setString('gstNumber', gstNumber.value);
    prefs.setString('businessDesc', businessDesc.value);
    prefs.setString('email', email.value);
    prefs.setString('street', street.value);
    prefs.setString('suburb', suburb.value);
    prefs.setString('city', city.value);
    prefs.setString('postcode', postcode.value);
    prefs.setString('contactFirstName', contactFirstName.value);
    prefs.setString('contactLastName', contactLastName.value);
    prefs.setString('phoneNumber', phoneNumber.value);
    prefs.setString('accountHolder', accountHolder.value);
    prefs.setString('bankAccount', bankAccount.value);
    prefs.setString('avgTransactionValue', avgTransactionValue.value);
    prefs.setString('monthlyTransactionValue', monthlyTransactionValue.value);
    prefs.setString('proofOfAddress', proofOfAddress.value);
    prefs.setString('proofOfBank', proofOfBank.value);
    prefs.setString('proofOfIDFront', proofOfIDFront.value);
    prefs.setString('proofOfIDBack', proofOfIDBack.value);
  }

  // (WIP) Loads all form field values from SharedPreferences
  Future<void> loadFormProgress() async {
    final prefs = await SharedPreferences.getInstance();
    tradingName.value = prefs.getString('tradingName') ?? '';
    legalName.value = prefs.getString('legalName') ?? '';
    nzbn.value = prefs.getString('nzbn') ?? '';
    gstNumber.value = prefs.getString('gstNumber') ?? '';
    businessDesc.value = prefs.getString('businessDesc') ?? '';
    email.value = prefs.getString('email') ?? '';
    street.value = prefs.getString('street') ?? '';
    suburb.value = prefs.getString('suburb') ?? '';
    city.value = prefs.getString('city') ?? '';
    postcode.value = prefs.getString('postcode') ?? '';
    contactFirstName.value = prefs.getString('contactFirstName') ?? '';
    contactLastName.value = prefs.getString('contactLastName') ?? '';
    phoneNumber.value = prefs.getString('phoneNumber') ?? '';
    accountHolder.value = prefs.getString('accountHolder') ?? '';
    bankAccount.value = prefs.getString('bankAccount') ?? '';
    avgTransactionValue.value = prefs.getString('avgTransactionValue') ?? '';
    monthlyTransactionValue.value =
        prefs.getString('monthlyTransactionValue') ?? '';
    proofOfAddress.value = prefs.getString('proofOfAddress') ?? '';
    proofOfBank.value = prefs.getString('proofOfBank') ?? '';
    proofOfIDFront.value = prefs.getString('proofOfIDFront') ?? '';
    proofOfIDBack.value = prefs.getString('proofOfIDBack') ?? '';
  }

  // (WIP) Clears all saved form field values from SharedPreferences
  Future<void> clearFormProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('tradingName');
    await prefs.remove('legalName');
    await prefs.remove('nzbn');
    await prefs.remove('gstNumber');
    await prefs.remove('businessDesc');
    await prefs.remove('email');
    await prefs.remove('street');
    await prefs.remove('suburb');
    await prefs.remove('city');
    await prefs.remove('postcode');
    await prefs.remove('contactFirstName');
    await prefs.remove('contactLastName');
    await prefs.remove('phoneNumber');
    await prefs.remove('accountHolder');
    await prefs.remove('bankAccount');
    await prefs.remove('avgTransactionValue');
    await prefs.remove('monthlyTransactionValue');
    await prefs.remove('proofOfAddress');
    await prefs.remove('proofOfBank');
    await prefs.remove('proofOfIDFront');
    await prefs.remove('proofOfIDBack');
  }
}
