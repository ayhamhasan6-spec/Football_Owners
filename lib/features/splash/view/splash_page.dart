// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controller/splash_controller.dart';

// class SplashPage extends StatefulWidget {
//   const SplashPage({super.key});

//   @override
//   State<SplashPage> createState() => _SplashPageState();
// }

// class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
//   final SplashController controller = Get.put(SplashController());

//   late AnimationController controllerAnim;

//   late Animation<double> logoScale;
//   late Animation<double> glow;
//   late Animation<double> bottomFade;
//   late Animation<Offset> bottomSlide;

//   @override
//   void initState() {
//     super.initState();

//     controllerAnim = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1600),
//     );

//     logoScale = Tween<double>(begin: 0.6, end: 1).animate(
//       CurvedAnimation(parent: controllerAnim, curve: Curves.easeOutBack),
//     );

//     glow = Tween<double>(begin: 0, end: 25).animate(
//       CurvedAnimation(
//         parent: controllerAnim,
//         curve: const Interval(.2, .8, curve: Curves.easeOut),
//       ),
//     );

//     bottomFade = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(
//         parent: controllerAnim,
//         curve: const Interval(.5, 1, curve: Curves.easeIn),
//       ),
//     );

//     bottomSlide = Tween<Offset>(
//       begin: const Offset(0, .4),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(
//         parent: controllerAnim,
//         curve: const Interval(.5, 1, curve: Curves.easeOut),
//       ),
//     );

//     controllerAnim.forward();

//     controller.goNext();
//   }

//   @override
//   void dispose() {
//     controllerAnim.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xff0A0F1C),
//       body: AnimatedBuilder(
//         animation: controllerAnim,
//         builder: (context, _) {
//           return Stack(
//             children: [
//               /// BACKGROUND
//               Container(
//                 decoration: const BoxDecoration(
//                   gradient: RadialGradient(
//                     radius: 1.2,
//                     center: Alignment(0, -.3),
//                     colors: [Color(0xff152A45), Color(0xff05080F)],
//                   ),
//                 ),
//               ),

//               /// CENTER CONTENT
//               Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     /// TOP LOGO + GLOW
//                     Stack(
//                       alignment: Alignment.center,
//                       children: [
//                         Container(
//                           width: 180,
//                           height: 180,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.greenAccent.withOpacity(.6),
//                                 blurRadius: glow.value,
//                                 spreadRadius: glow.value / 2,
//                               ),
//                             ],
//                           ),
//                         ),

//                         ScaleTransition(
//                           scale: logoScale,
//                           child: Image.asset(
//                             "assets/images/logo.png",
//                             width: 140,
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 40),

//                     /// BOTTOM IMAGE (7.png)
//                     SlideTransition(
//                       position: bottomSlide,
//                       child: FadeTransition(
//                         opacity: bottomFade,
//                         child: Image.asset('assets/images/7.png', width: 120),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/splash_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  final SplashController controller = Get.put(SplashController());

  late AnimationController _animController;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );

    _animController.forward();
    controller.goNext();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: AnimatedBuilder(
        animation: _animController,
        builder: (context, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // Static background - zero animation cost
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0A0F0A),
                      Color(0xFF050505),
                      Color(0xFF000000),
                    ],
                  ),
                ),
              ),

              // Static ambient glow - pre-rendered, no animation
              Positioned(
                left: -80,
                top: MediaQuery.of(context).size.height * 0.25,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF00D863).withOpacity(0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                right: -100,
                bottom: MediaQuery.of(context).size.height * 0.15,
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF00D9FF).withOpacity(0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Main logo with simplified animation
              Center(
                child: Opacity(
                  opacity: _fade.value,
                  child: Transform.scale(
                    scale: _scale.value,
                    child: Container(
                      width: 300,
                      height: 140,
                      decoration: BoxDecoration(
                        boxShadow: [
                          // Single unified glow instead of multiple shadows
                          BoxShadow(
                            color: const Color(0xFF00D863).withOpacity(0.3),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                          BoxShadow(
                            color: const Color(0xFF00D9FF).withOpacity(0.2),
                            blurRadius: 60,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/7.png',
                        width: 280,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),

              // Simple static loader at bottom
              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _fade.value,
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 2,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(1),
                        ),
                        child: const LinearProgressIndicator(
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF00D863),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'MATCH',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
