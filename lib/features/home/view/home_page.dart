// import 'package:animations/animations.dart';
// import 'package:curved_navigation_bar/curved_navigation_bar.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:football_owner/features/booking/view/booking_tab_page.dart';
// import 'package:football_owner/features/equipment/view/equipment_page.dart';
// import 'package:football_owner/features/pitch/view/pitch_list_page.dart';
// import 'package:football_owner/features/reports/view/reports_page.dart';
// import 'package:football_owner/features/settings_page.dart';
// import 'package:get/get.dart';
// import '../../club/view/club_page.dart';
// import '../../club/view/exception_pricing_page.dart';
// import '../../../core/services/token_service.dart';
// import '../controller/home_controller.dart';

// const _space = Color(0xFF050508);
// const _card = Color(0xFF0D0D18);
// const _cyan = Color(0xFF00D9FF);
// const _green = Color(0xFF00FF88);
// const _orange = Color(0xFFFF9F43);
// const _red = Color(0xFFFF6B6B);

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage>
//     with SingleTickerProviderStateMixin {
//   final HomeController controller = Get.put(HomeController());
//   final TokenService tokenService = Get.find<TokenService>();
//   late AnimationController _glowController;

//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

//   final List<Widget> pages = [
//     ClubPage(),
//     PitchListPage(),
//     BookingTabPage(),
//     ReportsPage(),
//     EquipmentPage(),
//     SettingsPage(),
//   ];

//   final List<Map<String, dynamic>> navItems = [
//     {
//       'icon': Icons.home_rounded,
//       'active': Icons.home,
//       'color': _green,
//       'label': 'club',
//     },
//     {
//       'icon': Icons.sports_soccer_outlined,
//       'active': Icons.sports_soccer,
//       'color': _cyan,
//       'label': 'fields',
//     },
//     {
//       'icon': Icons.calendar_today_outlined,
//       'active': Icons.calendar_month,
//       'color': const Color(0xFFFFD700),
//       'label': 'bookings',
//     },
//     {
//       'icon': Icons.analytics_outlined,
//       'active': Icons.analytics,
//       'color': const Color(0xFF9D4EDD),
//       'label': 'reports',
//     },
//     {
//       'icon': Icons.sports_handball_outlined,
//       'active': Icons.sports_handball,
//       'color': _orange,
//       'label': 'equipment',
//     },
//     {
//       'icon': Icons.person_outline,
//       'active': Icons.person,
//       'color': _red,
//       'label': 'profile',
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _glowController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 2000),
//     )..repeat(reverse: true);
//   }

//   @override
//   void dispose() {
//     _glowController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.light,
//         systemNavigationBarColor: _space,
//       ),
//     );

//     return Obx(
//       () => Scaffold(
//         key: _scaffoldKey,
//         backgroundColor: _space,
//         extendBody: true,
//         drawer: _buildDrawer(),
//         body: Stack(
//           children: [
//             PageTransitionSwitcher(
//               duration: const Duration(milliseconds: 500),
//               reverse:
//                   controller.currentIndex.value <
//                   (controller.previousIndex?.value ?? 0),
//               transitionBuilder:
//                   (child, primary, secondary) => SharedAxisTransition(
//                     animation: primary,
//                     secondaryAnimation: secondary,
//                     transitionType: SharedAxisTransitionType.horizontal,
//                     child: child,
//                   ),
//               child: KeyedSubtree(
//                 key: ValueKey<int>(controller.currentIndex.value),
//                 child: pages[controller.currentIndex.value],
//               ),
//             ),

//             // Hamburger — only on Club page (index 0)
//             if (controller.currentIndex.value == 0)
//               Positioned(
//                 top: MediaQuery.of(context).padding.top + 8,
//                 left:
//                     Directionality.of(context) == TextDirection.rtl ? null : 8,
//                 right:
//                     Directionality.of(context) == TextDirection.rtl ? 8 : null,
//                 child: _buildHamburgerButton(),
//               ),
//           ],
//         ),
//         bottomNavigationBar: _buildNavBar(),
//       ),
//     );
//   }

//   // ── Hamburger ──────────────────────────────────────────────────────────────

//   Widget _buildHamburgerButton() {
//     return GestureDetector(
//       onTap: () {
//         HapticFeedback.lightImpact();
//         _scaffoldKey.currentState?.openDrawer();
//       },
//       child: Container(
//         width: 40,
//         height: 40,
//         decoration: BoxDecoration(
//           color: Colors.black.withOpacity(0.45),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.white.withOpacity(0.12)),
//         ),
//         child: const Icon(Icons.menu_rounded, color: Colors.white, size: 20),
//       ),
//     );
//   }

//   // ── Drawer ─────────────────────────────────────────────────────────────────

//   Widget _buildDrawer() {
//     return Drawer(
//       backgroundColor: _card,
//       width: 280,
//       child: SafeArea(
//         child: Column(
//           children: [
//             _buildDrawerHeader(),
//             const SizedBox(height: 8),
//             Divider(color: Colors.white.withOpacity(0.08), height: 1),
//             const SizedBox(height: 8),

//             // Page shortcuts
//             ...List.generate(navItems.length, (i) {
//               final item = navItems[i];
//               final selected = controller.currentIndex.value == i;
//               return _buildDrawerNavItem(
//                 icon:
//                     selected
//                         ? item['active'] as IconData
//                         : item['icon'] as IconData,
//                 label: item['label'] as String,
//                 color: item['color'] as Color,
//                 selected: selected,
//                 onTap: () {
//                   Navigator.pop(context);
//                   controller.changeTab(i);
//                 },
//               );
//             }),

//             const SizedBox(height: 4),
//             Divider(
//               color: Colors.white.withOpacity(0.06),
//               height: 1,
//               indent: 12,
//               endIndent: 12,
//             ),
//             const SizedBox(height: 4),

//             // ── Exception Pricing — separate page link ──────────────────
//             _buildDrawerNavItem(
//               icon: Icons.local_offer_outlined,
//               label: 'exception_pricing',
//               color: _orange,
//               selected: false,
//               onTap: () {
//                 Navigator.pop(context); // close drawer
//                 Get.to(
//                   () => const ExceptionPricingPage(),
//                   transition: Transition.rightToLeft,
//                   duration: const Duration(milliseconds: 280),
//                 );
//               },
//             ),

//             const Spacer(),
//             Divider(color: Colors.white.withOpacity(0.08), height: 1),
//             const SizedBox(height: 8),
//             _buildLogoutTile(),
//             const SizedBox(height: 16),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDrawerHeader() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [_cyan.withOpacity(0.15), _green.withOpacity(0.08)],
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 52,
//             height: 52,
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(colors: [_cyan, _green]),
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: _cyan.withOpacity(0.4),
//                   blurRadius: 16,
//                   spreadRadius: -4,
//                 ),
//               ],
//             ),
//             child: const Icon(
//               Icons.sports_soccer_rounded,
//               color: _space,
//               size: 28,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'app_title'.tr,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 20,
//               fontWeight: FontWeight.w900,
//               letterSpacing: -0.5,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             'dashboard_subtitle'.tr,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.45),
//               fontSize: 13,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDrawerNavItem({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required bool selected,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         decoration: BoxDecoration(
//           color: selected ? color.withOpacity(0.14) : Colors.transparent,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: selected ? color.withOpacity(0.28) : Colors.transparent,
//           ),
//         ),
//         child: Row(
//           children: [
//             Icon(
//               icon,
//               color: selected ? color : Colors.white.withOpacity(0.42),
//               size: 20,
//             ),
//             const SizedBox(width: 14),
//             Text(
//               label.tr,
//               style: TextStyle(
//                 color: selected ? Colors.white : Colors.white.withOpacity(0.58),
//                 fontSize: 14,
//                 fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
//               ),
//             ),
//             if (selected) ...[
//               const Spacer(),
//               Container(
//                 width: 6,
//                 height: 6,
//                 decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLogoutTile() {
//     return GestureDetector(
//       onTap: _showLogoutConfirm,
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 12),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         decoration: BoxDecoration(
//           color: _red.withOpacity(0.07),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: _red.withOpacity(0.22)),
//         ),
//         child: Row(
//           children: [
//             Icon(Icons.logout_rounded, color: _red.withOpacity(0.9), size: 20),
//             const SizedBox(width: 14),
//             Text(
//               'logout'.tr,
//               style: TextStyle(
//                 color: _red.withOpacity(0.9),
//                 fontSize: 14,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showLogoutConfirm() {
//     showDialog(
//       context: context,
//       builder:
//           (ctx) => AlertDialog(
//             backgroundColor: const Color(0xFF0F0F1A),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(20),
//               side: BorderSide(color: _red.withOpacity(0.3)),
//             ),
//             title: Row(
//               children: [
//                 Icon(Icons.logout_rounded, color: _red, size: 22),
//                 const SizedBox(width: 10),
//                 Text(
//                   'logout'.tr,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//               ],
//             ),
//             content: Text(
//               'logout_confirm'.tr,
//               style: TextStyle(color: Colors.white.withOpacity(0.6)),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: Text(
//                   'cancel'.tr,
//                   style: TextStyle(color: Colors.white.withOpacity(0.5)),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(ctx);
//                   Navigator.pop(context);
//                   HapticFeedback.mediumImpact();
//                   tokenService.logout();
//                 },
//                 child: Text(
//                   'logout'.tr,
//                   style: TextStyle(color: _red, fontWeight: FontWeight.w800),
//                 ),
//               ),
//             ],
//           ),
//     );
//   }

//   // ── Bottom Nav Bar ─────────────────────────────────────────────────────────

//   Widget _buildNavBar() {
//     return AnimatedBuilder(
//       animation: _glowController,
//       builder:
//           (_, __) => Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [Colors.transparent, _space.withOpacity(0.8)],
//               ),
//             ),
//             child: SafeArea(
//               child: Container(
//                 margin: const EdgeInsets.fromLTRB(20, 0, 20, 4),
//                 decoration: BoxDecoration(
//                   borderRadius: const BorderRadius.only(
//                     bottomLeft: Radius.circular(30),
//                     bottomRight: Radius.circular(30),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: (navItems[controller.currentIndex.value]['color']
//                               as Color)
//                           .withOpacity(0.3 + _glowController.value * 0.2),
//                       blurRadius: 20,
//                       spreadRadius: -5,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: CurvedNavigationBar(
//                   backgroundColor: Colors.transparent,
//                   color: const Color(0xFF0A0A0A),
//                   buttonBackgroundColor:
//                       navItems[controller.currentIndex.value]['color'] as Color,
//                   height: 65,
//                   index: controller.currentIndex.value,
//                   animationDuration: const Duration(milliseconds: 400),
//                   animationCurve: Curves.easeOutBack,
//                   letIndexChange: (index) {
//                     if (index != controller.currentIndex.value) {
//                       HapticFeedback.mediumImpact();
//                     }
//                     return true;
//                   },
//                   onTap: controller.changeTab,
//                   items: List.generate(navItems.length, (index) {
//                     final isSelected = controller.currentIndex.value == index;
//                     final item = navItems[index];
//                     return AnimatedContainer(
//                       duration: const Duration(milliseconds: 300),
//                       child: Icon(
//                         isSelected
//                             ? item['active'] as IconData
//                             : item['icon'] as IconData,
//                         size: isSelected ? 28 : 22,
//                         color:
//                             isSelected ? _space : Colors.white.withOpacity(0.5),
//                       ),
//                     );
//                   }),
//                 ),
//               ),
//             ),
//           ),
//     );
//   }
// }

import 'package:animations/animations.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:football_owner/features/booking/view/booking_tab_page.dart';
import 'package:football_owner/features/equipment/view/equipment_page.dart';
import 'package:football_owner/features/pitch/view/pitch_list_page.dart';
import 'package:football_owner/features/reports/view/reports_page.dart';
import 'package:football_owner/features/settings_page.dart';
import '../../club/view/club_page.dart';
import '../../club/view/exception_pricing_page.dart';
import '../../../core/services/token_service.dart';
import '../controller/home_controller.dart';

// Brand colors
const _space = Color(0xFF050508);
const _card = Color(0xFF0D0D18);
const _cyan = Color(0xFF00D9FF);
const _green = Color(0xFF00FF88);
const _orange = Color(0xFFFF9F43);
const _red = Color(0xFFFF6B6B);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final HomeController controller = Get.put(HomeController());
  final TokenService tokenService = Get.find<TokenService>();
  late AnimationController _glowController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ✅ Removed 'const' - pages don't have const constructors
  final List<Widget> pages = [
    ClubPage(),
    PitchListPage(),
    BookingTabPage(),
    ReportsPage(),
    EquipmentPage(),
    SettingsPage(),
  ];

  final List<Map<String, dynamic>> navItems = [
    {
      'icon': Icons.home_rounded,
      'active': Icons.home,
      'color': _green,
      'label': 'club',
    },
    {
      'icon': Icons.sports_soccer_outlined,
      'active': Icons.sports_soccer,
      'color': _cyan,
      'label': 'fields',
    },
    {
      'icon': Icons.calendar_today_outlined,
      'active': Icons.calendar_month,
      'color': Color(0xFFFFD700),
      'label': 'bookings',
    },
    {
      'icon': Icons.analytics_outlined,
      'active': Icons.analytics,
      'color': Color(0xFF9D4EDD),
      'label': 'reports',
    },
    {
      'icon': Icons.sports_handball_outlined,
      'active': Icons.sports_handball,
      'color': _orange,
      'label': 'equipment',
    },
    // {
    //   'icon': Icons.person_outline,
    //   'active': Icons.person,
    //   'color': _red,
    //   'label': 'profile',
    // },
  ];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  // ✅ Arabic-aware text style helper (critical for font rendering)
  TextStyle _arabicAwareStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
    double letterSpacing = 0.5,
    Color? color,
  }) {
    final isArabic = Get.locale?.languageCode == 'ar';
    return TextStyle(
      fontFamily: isArabic ? 'Cairo' : null,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? (isArabic ? 1.6 : 1.5),
      letterSpacing: isArabic ? 0.0 : letterSpacing,
      color: color ?? Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: _space,
      ),
    );

    return Obx(
      () => Scaffold(
        key: _scaffoldKey,
        backgroundColor: _space,
        extendBody: true,
        drawer: _buildDrawer(),
        body: Stack(
          children: [
            // Main content with smooth transitions
            PageTransitionSwitcher(
              duration: const Duration(milliseconds: 400),
              reverse:
                  controller.currentIndex.value <
                  (controller.previousIndex?.value ?? 0),
              transitionBuilder:
                  (child, primary, secondary) => SharedAxisTransition(
                    animation: primary,
                    secondaryAnimation: secondary,
                    transitionType: SharedAxisTransitionType.horizontal,
                    child: child,
                  ),
              child: KeyedSubtree(
                key: ValueKey<int>(controller.currentIndex.value),
                child: pages[controller.currentIndex.value],
              ),
            ),

            // Hamburger button (RTL-safe)
            if (controller.currentIndex.value == 0)
              Positioned(
                top: MediaQuery.of(context).padding.top + 5,
                left:
                    Directionality.of(context) == TextDirection.rtl ? null : 16,
                right:
                    Directionality.of(context) == TextDirection.rtl ? 16 : null,
                child: _buildHamburgerButton(),
              ),
          ],
        ),
        bottomNavigationBar: _buildNavBar(),
      ),
    );
  }

  // ── Hamburger Button ───────────────────────────────────────────────────────
  // Widget _buildHamburgerButton() {
  //   return GestureDetector(
  //     onTap: () {
  //       HapticFeedback.lightImpact();
  //       _scaffoldKey.currentState?.openDrawer();
  //     },
  //     child: Container(
  //       width: 44,
  //       height: 44,
  //       decoration: BoxDecoration(
  //         color: Colors.black.withOpacity(0.45),
  //         borderRadius: BorderRadius.circular(12),
  //         border: Border.all(color: Colors.white.withOpacity(0.12)),
  //       ),
  //       child: const Icon(Icons.menu_rounded, color: Colors.white, size: 22),
  //     ),
  //   );
  // }

  Widget _buildHamburgerButton() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _scaffoldKey.currentState?.openDrawer();
      },
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center, // ← ADD THIS LINE
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: const Icon(Icons.menu_rounded, color: Colors.white, size: 22),
      ),
    );
  }

  // ── Drawer ─────────────────────────────────────────────────────────────────
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: _card,
      width: 290,
      child: SafeArea(
        child: Column(
          children: [
            _buildDrawerHeader(),
            const SizedBox(height: 8),
            Divider(color: Colors.white.withOpacity(0.08), height: 1),
            const SizedBox(height: 8),

            // Page shortcuts
            ...List.generate(navItems.length, (i) {
              final item = navItems[i];
              final selected = controller.currentIndex.value == i;
              return _buildDrawerNavItem(
                icon:
                    selected
                        ? item['active'] as IconData
                        : item['icon'] as IconData,
                label: item['label'] as String,
                color: item['color'] as Color,
                selected: selected,
                onTap: () {
                  Navigator.pop(context);
                  controller.changeTab(i);
                },
              );
            }),

            const SizedBox(height: 4),
            Divider(
              color: Colors.white.withOpacity(0.06),
              height: 1,
              indent: 12,
              endIndent: 12,
            ),
            const SizedBox(height: 4),

            // Exception Pricing link
            _buildDrawerNavItem(
              icon: Icons.local_offer_outlined,
              label: 'exception_pricing',
              color: _orange,
              selected: false,
              onTap: () {
                Navigator.pop(context);
                Get.to(
                  () => const ExceptionPricingPage(),
                  transition: Transition.rightToLeft,
                  duration: const Duration(milliseconds: 280),
                );
              },
            ),

            const Spacer(),
            Divider(color: Colors.white.withOpacity(0.08), height: 1),
            const SizedBox(height: 8),
            _buildLogoutTile(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_cyan.withOpacity(0.15), _green.withOpacity(0.08)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_cyan, _green]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _cyan.withOpacity(0.4),
                  blurRadius: 16,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: const Icon(
              Icons.sports_soccer_rounded,
              color: _space,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'app_title'.tr,
            style: _arabicAwareStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'dashboard_subtitle'.tr,
            style: _arabicAwareStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.45),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerNavItem({
    required IconData icon,
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color.withOpacity(0.28) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? color : Colors.white.withOpacity(0.42),
              size: 20,
            ),
            const SizedBox(width: 14),
            Text(
              label.tr,
              style: _arabicAwareStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : Colors.white.withOpacity(0.58),
              ),
            ),
            if (selected) ...[
              const Spacer(),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutTile() {
    return GestureDetector(
      onTap: _showLogoutConfirm,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _red.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _red.withOpacity(0.22)),
        ),
        child: Row(
          children: [
            Icon(Icons.logout_rounded, color: _red.withOpacity(0.9), size: 20),
            const SizedBox(width: 14),
            Text(
              'logout'.tr,
              style: _arabicAwareStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _red.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirm() {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF0F0F1A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: _red.withOpacity(0.3)),
            ),
            title: Row(
              children: [
                Icon(Icons.logout_rounded, color: _red, size: 22),
                const SizedBox(width: 10),
                Text(
                  'logout'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            content: Text(
              'logout_confirm'.tr,
              style: _arabicAwareStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.6),
                fontWeight: FontWeight.w400,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'cancel'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                  HapticFeedback.mediumImpact();
                  tokenService.logout();
                  Get.offAllNamed('/login');
                },
                child: Text(
                  'logout'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _red,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  // ── Bottom Navigation Bar ──────────────────────────────────────────────────
  Widget _buildNavBar() {
    return AnimatedBuilder(
      animation: _glowController,
      builder:
          (_, __) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, _space.withOpacity(0.8)],
              ),
            ),
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (navItems[controller.currentIndex.value]['color']
                              as Color)
                          .withOpacity(0.3 + _glowController.value * 0.2),
                      blurRadius: 20,
                      spreadRadius: -5,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: CurvedNavigationBar(
                  backgroundColor: Colors.transparent,
                  color: const Color(0xFF0A0A0A),
                  buttonBackgroundColor:
                      navItems[controller.currentIndex.value]['color'] as Color,
                  height: 65,
                  index: controller.currentIndex.value,
                  animationDuration: const Duration(milliseconds: 400),
                  animationCurve: Curves.easeOutBack,
                  letIndexChange: (index) {
                    if (index != controller.currentIndex.value)
                      HapticFeedback.mediumImpact();
                    return true;
                  },
                  onTap: controller.changeTab,
                  items: List.generate(navItems.length, (index) {
                    final isSelected = controller.currentIndex.value == index;
                    final item = navItems[index];
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        isSelected
                            ? item['active'] as IconData
                            : item['icon'] as IconData,
                        size: isSelected ? 28 : 22,
                        color:
                            isSelected ? _space : Colors.white.withOpacity(0.5),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
    );
  }
}
