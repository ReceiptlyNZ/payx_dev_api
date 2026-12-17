import 'package:anywhereservice/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:cloud_functions/cloud_functions.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';

var logger = Logger(
  printer: PrettyPrinter(
    methodCount: 2, // number of method calls to be displayed
    errorMethodCount: 8, // number of method calls if stacktrace is provided
    lineLength: 120, // width of the output
    colors: true, // Colorful log messages
    printEmojis: true, // Print an emoji for each log message
    printTime: false, // Should each log print contain a timestamp
  ),
);

// TODO: Temp splitter logger (position) cache
// double splitAmount = 0.0;

// final mode = getKioskMode();
// ServerController serviceController = ServerController.instance;
// AuthController authController = AuthController.instance;
final Future<FirebaseApp> firebaseInitialization = Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// FirebasePerformance performance = FirebasePerformance.instance;

// FirebaseCrashlytics fireCrash = FirebaseCrashlytics.instance;
FirebaseAuth auth = FirebaseAuth.instance;
FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
FirebaseAppCheck firebaseAppCheck = FirebaseAppCheck.instance;
// FirebaseStorage firebaseStorage = FirebaseStorage.instance;
FirebaseFunctions firebaseFunctions = FirebaseFunctions.instanceFor(
  region: 'australia-southeast1',
);

// GenerativeModel mlModel =
//     FirebaseVertexAI.instance.generativeModel(model: 'gemini-1.5-flash-001');

// GetStorage storageBox = GetStorage();

// UserModel curUser = UserModel();
