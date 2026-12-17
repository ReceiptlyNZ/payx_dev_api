import 'package:anywhereservice/classes/background.dart';
import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:posanywhere_models/posanywhere_models.dart';

class SplashLogoView extends StatefulWidget {
  const SplashLogoView({super.key, required this.size, this.message});

  final double size;
  final String? message;

  @override
  // ignore: library_private_types_in_public_api
  _SplashLogoViewState createState() => _SplashLogoViewState();
}

class _SplashLogoViewState extends State<SplashLogoView> {
  // (WIP) Builds the splash screen with animated pulsing logo
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: const PulsingLogo(),
          ),
          if (widget.message != null) Text(widget.message!),
        ],
      ),
    );
  }
}
