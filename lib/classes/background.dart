import 'package:flutter/material.dart';

class PulsingLogo extends StatefulWidget {
  const PulsingLogo({super.key});

  @override
  State<PulsingLogo> createState() => _PulsingLogoState();
}

class _PulsingLogoState extends State<PulsingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: Opacity(
            opacity: 0.65 + (_animation.value * 0.35),
            child: child,
          ),
        );
      },
      child: Image.asset(
        'assets/payxicon.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Icon(
          Icons.account_balance_outlined,
          size: 64,
        ),
      ),
    );
  }
}

class Background extends StatefulWidget {
  const Background({super.key});

  // (WIP) Creates state for Background widget
  @override
  State<Background> createState() => _BackgroundState();
}

class _BackgroundState extends State<Background> {
  // (WIP) Builds a white background container (commented code shows blur/image options)
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.white,

          //  Colors.grey[200],
        ),
        // Image.asset('assets/bg.jpg', fit: BoxFit.cover),

        // Theme.of(context).brightness == Brightness.dark
        //     ? Image.asset('assets/playstoreinvBG.png',
        //         fit: BoxFit.cover)
        //     : Image.asset('assets/playstoreBG.png', fit: BoxFit.cover),
        // ClipRRect(
        //   child: BackdropFilter(
        //     filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        //     child: Container(
        //       color: Colors.grey.withOpacity(0.1),
        //       alignment: Alignment.center,
        //     ),
        //   ),
        // )
      ],
    );
  }
}
