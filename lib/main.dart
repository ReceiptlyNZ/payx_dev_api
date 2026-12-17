import 'package:anywhereservice/app/routes/app_pages.dart';
import 'package:anywhereservice/controller.dart';
import 'package:anywhereservice/firebase_options.dart';
import 'package:anywhereservice/splash_page_view.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:kite/kite_ui.dart';

String version = '0.1.5-PROD';

// (WIP) Application entry point - initializes Flutter bindings, sets URL strategy, and initializes Firebase
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set URL strategy before Firebase initialization
  setUrlStrategy(PathUrlStrategy());

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // (WIP) Builds the root MaterialApp widget with GetX routing and configuration
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PayX Portal',
      theme: KiteTheme.fromBrand(
        brightness: Brightness.light,
        primary: const Color(0xFF1565C0),
        secondary: const Color(0xFF00897B),
        tertiary: const Color(0xFF546E7A),
        neutral: KitePalette.slate,
        radius: KiteRadius.standard,
      ),
      getPages: AppPages.routes,
      initialRoute: '/',
      unknownRoute: GetPage(name: '/notfound', page: () => AppInitializer()),
      home: AppInitializer(),
      routingCallback: (routing) {
        // Debug routing
        print('Routing to: ${routing?.current}');
      },
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  // (WIP) Creates the state for AppInitializer widget
  @override
  _AppInitializerState createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;

  // (WIP) Initializes state and starts app initialization process
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  // (WIP) Initializes GetX ServerController and sets up app state, handles errors with fallback navigation to login
  Future<void> _initializeApp() async {
    if (_isInitialized) return;

    try {
      // Initialize GetX Controller - simple and clean
      if (!Get.isRegistered<ServerController>()) {
        Get.put(ServerController());
      }

      // Short delay to ensure everything is initialized
      await Future.delayed(Duration(milliseconds: 500));

      _isInitialized = true;

      // Auth state listener in controller will handle all navigation
      print('App initialized successfully');
    } catch (e) {
      print('Error during app initialization: $e');
      // Fallback: navigate to login if initialization fails
      Future.delayed(Duration(milliseconds: 500), () {
        if (mounted) {
          Get.offAllNamed('/login-page');
        }
      });
    }
  }

  // (WIP) Builds the splash screen widget while app initializes
  @override
  Widget build(BuildContext context) {
    return const SplashLogoView(size: 200);
  }
}
