// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:football_owner/core/services/weather_service.dart';
// import 'package:get/get.dart';
// import 'package:latlong2/latlong.dart';
// import '../controller/club_controller.dart';
// import '../model/club_model.dart';

// const _cyan = Color(0xFF00D9FF);
// const _green = Color(0xFF00FF88);
// const _orange = Color(0xFFFF9F43);
// const _space = Color(0xFF050508);
// const _card = Color(0xFF0D0D18);

// class ClubPage extends StatefulWidget {
//   const ClubPage({super.key});

//   @override
//   State<ClubPage> createState() => _ClubPageState();
// }

// class _ClubPageState extends State<ClubPage>
//     with SingleTickerProviderStateMixin {
//   final ClubController controller = Get.put(ClubController());
//   late AnimationController _breathingController;
//   Worker? _clubWorker;

//   bool isEditing = false;
//   final TextEditingController addressCtrl = TextEditingController();
//   final TextEditingController openTimeCtrl = TextEditingController();
//   final TextEditingController closeTimeCtrl = TextEditingController();
//   Map<String, bool> workingDays = {};
//   bool flexibleReservation = false;
//   bool isActive = false;

//   @override
//   void initState() {
//     super.initState();
//     _breathingController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 3000),
//     )..repeat(reverse: true);

//     if (controller.club.value != null) _syncValues(controller.club.value!);

//     _clubWorker = ever(controller.club, (club) {
//       if (club != null && mounted) _syncValues(club);
//     });
//   }

//   void _syncValues(ClubModel club) {
//     addressCtrl.text = club.address;
//     openTimeCtrl.text = club.openTime;
//     closeTimeCtrl.text = club.closeTime;
//     workingDays = Map<String, bool>.from(club.workingDays);
//     flexibleReservation = club.flexibleReservation;
//     isActive = club.isActive;
//     if (!isEditing) setState(() {});
//   }

//   @override
//   void dispose() {
//     _breathingController.dispose();
//     _clubWorker?.dispose();
//     addressCtrl.dispose();
//     openTimeCtrl.dispose();
//     closeTimeCtrl.dispose();
//     super.dispose();
//   }

//   // ✅ Arabic-aware text style helper
//   TextStyle _arabicAwareStyle({
//     required double fontSize,
//     FontWeight fontWeight = FontWeight.normal,
//     double? height,
//     double letterSpacing = 0.5,
//     Color? color,
//   }) {
//     final isArabic = Get.locale?.languageCode == 'ar';
//     return TextStyle(
//       fontFamily: isArabic ? 'Cairo' : null,
//       fontSize: fontSize,
//       fontWeight: fontWeight,
//       height: height ?? (isArabic ? 1.6 : 1.5),
//       letterSpacing: isArabic ? 0.0 : letterSpacing,
//       color: color ?? Colors.white,
//     );
//   }

//   Future<void> _saveChanges() async {
//     // Validation
//     if (addressCtrl.text.trim().isEmpty) {
//       Get.snackbar(
//         'error'.tr,
//         'required_field'.tr,
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red.withOpacity(0.1),
//         colorText: Colors.redAccent,
//       );
//       return;
//     }

//     await controller.updateClub(
//       address: addressCtrl.text,
//       openTime: openTimeCtrl.text,
//       closeTime: closeTimeCtrl.text,
//       workingDays: workingDays,
//       flexibleReservation: flexibleReservation,
//       isActive: isActive,
//     );
//     if (controller.error.isEmpty && mounted) {
//       setState(() => isEditing = false);
//     }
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

//     return Scaffold(
//       backgroundColor: _space,
//       extendBodyBehindAppBar: true,
//       appBar: _buildAppBar(),
//       body: Stack(
//         children: [
//           _buildAtmosphere(),
//           SafeArea(
//             child: Obx(() {
//               if (controller.isLoading.value && controller.club.value == null) {
//                 return _buildLoadingState();
//               }
//               final club = controller.club.value;
//               if (club == null) return _buildErrorState();

//               return SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildLogoBanner(club),
//                     const SizedBox(height: 24),
//                     _buildIdentityCard(club),
//                     const SizedBox(height: 20),
//                     if (club.description.isNotEmpty) ...[
//                       // const SizedBox(height: 20),
//                       _buildDescriptionCard(club.description),
//                       const SizedBox(height: 20),
//                     ],
//                     _buildAddressCard(club),
//                     const SizedBox(height: 20),
//                     _buildMapCard(club),
//                     const SizedBox(height: 20),
//                     _buildHoursCard(club),
//                     const SizedBox(height: 20),
//                     _buildWeatherCard(club), // ✨ New Weather Card
//                     const SizedBox(height: 20),
//                     _buildWorkingDaysCard(),
//                     const SizedBox(height: 20),
//                     // _buildFlexibleCard(),
//                     // const SizedBox(height: 20),
//                     _buildActiveStatusCard(),

//                     if (isEditing) ...[
//                       const SizedBox(height: 28),
//                       _buildSaveButton(),
//                     ],
//                     const SizedBox(height: 40),
//                   ],
//                 ),
//               );
//             }),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── App Bar ────────────────────────────────────────────────────────────────
//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       backgroundColor: const Color(0xFF0A0A12),
//       elevation: 0,
//       automaticallyImplyLeading: false,
//       bottom: PreferredSize(
//         preferredSize: const Size.fromHeight(1),
//         child: Container(height: 1, color: Colors.white.withOpacity(0.07)),
//       ),
//       title: Text(
//         'club_management'.tr,
//         style: _arabicAwareStyle(
//           fontSize: 16,
//           fontWeight: FontWeight.w900,
//           letterSpacing: 2,
//           color: Colors.white,
//         ),
//       ),
//       centerTitle: true,
//       actions: [
//         Obx(() {
//           if (controller.club.value == null) return const SizedBox();
//           return TextButton(
//             onPressed:
//                 () => setState(() {
//                   if (isEditing) _syncValues(controller.club.value!);
//                   isEditing = !isEditing;
//                 }),
//             child: Text(
//               isEditing ? 'cancel'.tr : 'edit'.tr,
//               style: _arabicAwareStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w700,
//                 letterSpacing: 1,
//                 color: _cyan,
//               ),
//             ),
//           );
//         }),
//         const SizedBox(width: 8),
//       ],
//     );
//   }

//   // ── Atmosphere ─────────────────────────────────────────────────────────────
//   Widget _buildAtmosphere() {
//     return AnimatedBuilder(
//       animation: _breathingController,
//       builder:
//           (_, __) => Stack(
//             children: [
//               Positioned(
//                 top: -100,
//                 right: -50,
//                 child: Container(
//                   width: 300,
//                   height: 300,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     gradient: RadialGradient(
//                       colors: [
//                         _cyan.withOpacity(
//                           0.14 + _breathingController.value * 0.05,
//                         ),
//                         Colors.transparent,
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               Positioned(
//                 bottom: 100,
//                 left: -100,
//                 child: Container(
//                   width: 300,
//                   height: 300,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     gradient: RadialGradient(
//                       colors: [
//                         _green.withOpacity(
//                           0.10 + _breathingController.value * 0.04,
//                         ),
//                         Colors.transparent,
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//     );
//   }

//   // ── Loading / Error ────────────────────────────────────────────────────────
//   Widget _buildLoadingState() => Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           width: 80,
//           height: 80,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             border: Border.all(color: _green.withOpacity(0.3), width: 2),
//           ),
//           child: const Center(
//             child: CircularProgressIndicator(color: _green, strokeWidth: 3),
//           ),
//         ),
//         const SizedBox(height: 24),
//         Text(
//           'loading_club_data'.tr,
//           style: _arabicAwareStyle(
//             fontSize: 12,
//             letterSpacing: 2,
//             color: Colors.white.withOpacity(0.5),
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _buildErrorState() => Center(
//     child: Container(
//       margin: const EdgeInsets.all(24),
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.red.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(color: Colors.red.withOpacity(0.3)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
//           const SizedBox(height: 16),
//           Text(
//             'connection_error'.tr,
//             style: _arabicAwareStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w900,
//               letterSpacing: 2,
//               color: Colors.redAccent,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             controller.error.value,
//             textAlign: TextAlign.center,
//             style: _arabicAwareStyle(
//               fontSize: 13,
//               color: Colors.white.withOpacity(0.6),
//             ),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton(
//             onPressed: controller.fetchClub,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red.withOpacity(0.2),
//               foregroundColor: Colors.redAccent,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 side: BorderSide(color: Colors.red.withOpacity(0.5)),
//               ),
//             ),
//             child: Text(
//               'retry'.tr,
//               style: _arabicAwareStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   // ── Hero Banner Logo ───────────────────────────────────────────────────────
//   Widget _buildLogoBanner(ClubModel club) {
//     return AnimatedBuilder(
//       animation: _breathingController,
//       builder:
//           (_, __) => Container(
//             width: double.infinity,
//             height: 200,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(24),
//               border: Border.all(
//                 color: Colors.white.withOpacity(0.12),
//                 width: 1.5,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: _green.withOpacity(
//                     0.15 + _breathingController.value * 0.12,
//                   ),
//                   blurRadius: 30,
//                   spreadRadius: 2,
//                 ),
//               ],
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(23),
//               child: Image.network(
//                 club.logo,
//                 fit: BoxFit.cover,
//                 errorBuilder:
//                     (_, __, ___) => Container(
//                       color: _card,
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.stadium_outlined,
//                             color: Colors.white.withOpacity(0.15),
//                             size: 48,
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             club.name,
//                             style: _arabicAwareStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w700,
//                               color: Colors.white54,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//               ),
//             ),
//           ),
//     );
//   }

//   // ── Identity Card ──────────────────────────────────────────────────────────
//   Widget _buildIdentityCard(ClubModel club) => _solidCard(
//     child: Row(
//       children: [
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 4,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors:
//                         isActive
//                             ? [_cyan, _green]
//                             : [
//                               const Color(0xFFFF4444),
//                               const Color(0xFFFF8800),
//                             ],
//                   ),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   isActive ? 'active'.tr : 'inactive'.tr,
//                   style: _arabicAwareStyle(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: 1,
//                     color: Colors.black,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 club.name,
//                 style: _arabicAwareStyle(
//                   fontSize: 26,
//                   fontWeight: FontWeight.w900,
//                   letterSpacing: -0.5,
//                   color: Colors.white,
//                 ),
//               ),
//               if (club.id.isNotEmpty) ...[
//                 const SizedBox(height: 4),
//                 Text(
//                   '${'club_id'.tr}: ${club.id.substring(0, club.id.length > 8 ? 8 : club.id.length).toUpperCase()}',
//                   style: _arabicAwareStyle(
//                     fontSize: 11,
//                     color: Colors.white.withOpacity(0.25),
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Address Card ───────────────────────────────────────────────────────────
//   Widget _buildAddressCard(ClubModel club) => _solidCard(
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionHeader(Icons.location_on_outlined, 'address'.tr, _orange),
//         const SizedBox(height: 16),
//         isEditing
//             ? _buildEditField(
//               ctrl: addressCtrl,
//               hint: 'address_hint'.tr,
//               icon: Icons.edit_location_alt_outlined,
//               color: _orange,
//             )
//             : Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Container(
//                 //   padding: const EdgeInsets.all(8),
//                 //   decoration: BoxDecoration(
//                 //     color: _orange.withOpacity(0.12),
//                 //     borderRadius: BorderRadius.circular(10),
//                 //   ),
//                 //   child: const Icon(
//                 //     Icons.location_on_rounded,
//                 //     color: _orange,
//                 //     size: 18,
//                 //   ),
//                 // ),
//                 const SizedBox(width: 42),
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.only(top: 6),
//                     child: Text(
//                       club.address.isNotEmpty ? club.address : 'no_address'.tr,
//                       style: _arabicAwareStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                         height: 1.4,
//                         color:
//                             club.address.isNotEmpty
//                                 ? Colors.white.withOpacity(0.7)
//                                 : Colors.white.withOpacity(0.7),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//       ],
//     ),
//   );

//   // ── Map Card ───────────────────────────────────────────────────────────────
//   Widget _buildMapCard(ClubModel club) {
//     final lat = double.tryParse(club.latitude) ?? 0.0;
//     final lng = double.tryParse(club.longitude) ?? 0.0;
//     final hasValidCoords = lat != 0.0 && lng != 0.0;

//     return _solidCard(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _sectionHeader(Icons.map_outlined, 'location'.tr, _cyan),
//           const SizedBox(height: 16),
//           if (!hasValidCoords)
//             Container(
//               height: 200,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.04),
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: Colors.white.withOpacity(0.07)),
//               ),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.location_off_outlined,
//                       color: Colors.white.withOpacity(0.2),
//                       size: 32,
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'coords_not_set'.tr,
//                       style: _arabicAwareStyle(
//                         fontSize: 13,
//                         color: Colors.white.withOpacity(0.3),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           else
//             ClipRRect(
//               borderRadius: BorderRadius.circular(16),
//               child: SizedBox(
//                 height: 250,
//                 child: FlutterMap(
//                   options: MapOptions(
//                     initialCenter: LatLng(lat, lng),
//                     initialZoom: 15,
//                     minZoom: 14,
//                     maxZoom: 16,
//                     backgroundColor: _card,
//                     interactionOptions: const InteractionOptions(
//                       flags: InteractiveFlag.all,
//                     ),
//                   ),
//                   children: [
//                     TileLayer(
//                       urlTemplate:
//                           'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                       userAgentPackageName: 'com.football_owner.app',
//                       maxZoom: 19,
//                       minZoom: 1,
//                     ),
//                     MarkerLayer(
//                       markers: [
//                         Marker(
//                           point: LatLng(lat, lng),
//                           width: 48,
//                           height: 48,
//                           child: Column(
//                             children: [
//                               Container(
//                                 width: 32,
//                                 height: 32,
//                                 decoration: BoxDecoration(
//                                   color: _cyan,
//                                   shape: BoxShape.circle,
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: _cyan.withOpacity(0.6),
//                                       blurRadius: 12,
//                                       spreadRadius: 2,
//                                     ),
//                                   ],
//                                 ),
//                                 child: const Icon(
//                                   Icons.sports_soccer_rounded,
//                                   color: _space,
//                                   size: 18,
//                                 ),
//                               ),
//                               Container(
//                                 width: 0,
//                                 height: 0,
//                                 decoration: const BoxDecoration(
//                                   border: Border(
//                                     left: BorderSide(
//                                       color: Colors.transparent,
//                                       width: 6,
//                                     ),
//                                     right: BorderSide(
//                                       color: Colors.transparent,
//                                       width: 6,
//                                     ),
//                                     top: BorderSide(color: _cyan, width: 10),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           if (hasValidCoords) ...[
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Icon(
//                   Icons.gps_fixed,
//                   color: Colors.white.withOpacity(0.3),
//                   size: 13,
//                 ),
//                 const SizedBox(width: 6),
//                 Text(
//                   '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
//                   style: _arabicAwareStyle(
//                     fontSize: 11,
//                     color: Colors.white.withOpacity(0.3),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   // ── Hours Card ─────────────────────────────────────────────────────────────
//   Widget _buildHoursCard(ClubModel club) => _solidCard(
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionHeader(Icons.access_time, 'operating_hours'.tr, _cyan),
//         const SizedBox(height: 24),
//         Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     const Icon(Icons.wb_sunny_outlined, color: _cyan, size: 14),
//                     const SizedBox(width: 4),
//                     Text(
//                       club.openTime.substring(0, 5),
//                       style: _arabicAwareStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: _cyan,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Text(
//                   'open'.tr,
//                   style: _arabicAwareStyle(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 1.5,
//                     color: Colors.white.withOpacity(0.35),
//                   ),
//                 ),
//                 Row(
//                   children: [
//                     Text(
//                       club.closeTime.substring(0, 5),
//                       style: _arabicAwareStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: _green,
//                       ),
//                     ),
//                     const SizedBox(width: 4),
//                     const Icon(
//                       Icons.nights_stay_outlined,
//                       color: _green,
//                       size: 14,
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Container(
//               height: 10,
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [_cyan, _green],
//                   begin: Alignment.centerLeft,
//                   end: Alignment.centerRight,
//                 ),
//                 borderRadius: BorderRadius.circular(5),
//                 boxShadow: [
//                   BoxShadow(
//                     color: _cyan.withOpacity(0.3),
//                     blurRadius: 8,
//                     spreadRadius: -2,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 24),
//         isEditing
//             ? Row(
//               children: [
//                 Expanded(
//                   child: _buildTimeField(
//                     label: 'open'.tr,
//                     controller: openTimeCtrl,
//                     icon: Icons.wb_sunny_outlined,
//                     color: _cyan,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _buildTimeField(
//                     label: 'close'.tr,
//                     controller: closeTimeCtrl,
//                     icon: Icons.nights_stay_outlined,
//                     color: _green,
//                   ),
//                 ),
//               ],
//             )
//             : Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildTimeDisplay(
//                   'open'.tr,
//                   club.openTime,
//                   _cyan,
//                   Icons.wb_sunny_outlined,
//                 ),
//                 Container(
//                   width: 1,
//                   height: 36,
//                   color: Colors.white.withOpacity(0.08),
//                 ),
//                 _buildTimeDisplay(
//                   'close'.tr,
//                   club.closeTime,
//                   _green,
//                   Icons.nights_stay_outlined,
//                 ),
//               ],
//             ),
//       ],
//     ),
//   );

//   Widget _buildTimeDisplay(
//     String label,
//     String time,
//     Color color,
//     IconData icon,
//   ) => Column(
//     crossAxisAlignment: CrossAxisAlignment.center,
//     children: [
//       Text(
//         label,
//         style: _arabicAwareStyle(
//           fontSize: 10,
//           letterSpacing: 1.5,
//           fontWeight: FontWeight.w700,
//           color: Colors.white.withOpacity(0.35),
//         ),
//       ),
//       const SizedBox(height: 8),
//       Row(
//         children: [
//           Icon(icon, color: color, size: 16),
//           const SizedBox(width: 8),
//           Text(
//             time.substring(0, 5),
//             style: _arabicAwareStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.w900,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     ],
//   );

//   Widget _buildTimeField({
//     required String label,
//     required TextEditingController controller,
//     required IconData icon,
//     required Color color,
//   }) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//     decoration: BoxDecoration(
//       color: Colors.white.withOpacity(0.04),
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: color.withOpacity(0.3)),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: _arabicAwareStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.w700,
//             letterSpacing: 1,
//             color: color,
//           ),
//         ),
//         const SizedBox(height: 6),
//         Row(
//           children: [
//             Icon(icon, color: color, size: 16),
//             const SizedBox(width: 8),
//             Expanded(
//               child: TextField(
//                 controller: controller,
//                 style: _arabicAwareStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.white,
//                 ),
//                 decoration: const InputDecoration(
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.zero,
//                   isDense: true,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );

//   /////////////////////////////////////////////

//   // ── Weather Card ────────────────────────────────────────────────────────────
//   // Widget _buildWeatherCard(ClubModel club) {
//   //   final lat = double.tryParse(club.latitude) ?? 0.0;
//   //   final lng = double.tryParse(club.longitude) ?? 0.0;
//   //   final hasValidCoords = lat != 0.0 && lng != 0.0;

//   //   return _solidCard(
//   //     child: FutureBuilder<Map<String, dynamic>?>(
//   //       future:
//   //           hasValidCoords
//   //               ? WeatherService.fetchWeather(lat: lat, lon: lng)
//   //               : null,
//   //       builder: (context, snapshot) {
//   //         if (!hasValidCoords) {
//   //           return _weatherPlaceholder('coords_not_set'.tr);
//   //         }
//   //         if (snapshot.connectionState == ConnectionState.waiting) {
//   //           return _weatherLoading();
//   //         }
//   //         if (snapshot.hasError || !snapshot.hasData) {
//   //           return _weatherPlaceholder('weather_unavailable'.tr);
//   //         }

//   //         final weather = snapshot.data!;
//   //         return Column(
//   //           crossAxisAlignment: CrossAxisAlignment.start,
//   //           children: [
//   //             _sectionHeader(Icons.cloud_outlined, 'weather_now'.tr, _cyan),
//   //             const SizedBox(height: 20),
//   //             Row(
//   //               crossAxisAlignment: CrossAxisAlignment.center,
//   //               children: [
//   //                 // Icon + Temp
//   //                 Column(
//   //                   children: [
//   //                     Text(
//   //                       weather['icon'] ?? '🌡️',
//   //                       style: const TextStyle(fontSize: 48),
//   //                     ),
//   //                     const SizedBox(height: 8),
//   //                     Text(
//   //                       '${weather['temperature']?.toStringAsFixed(1) ?? '--'}°',
//   //                       style: _arabicAwareStyle(
//   //                         fontSize: 32,
//   //                         fontWeight: FontWeight.w900,
//   //                         color: _cyan,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //                 const SizedBox(width: 24),
//   //                 // Details
//   //                 Expanded(
//   //                   child: Column(
//   //                     crossAxisAlignment: CrossAxisAlignment.start,
//   //                     children: [
//   //                       Text(
//   //                         _getSafeTr(weather['label'], 'weather_unknown'),
//   //                         style: _arabicAwareStyle(
//   //                           fontSize: 16,
//   //                           fontWeight: FontWeight.w700,
//   //                           color: Colors.white,
//   //                         ),
//   //                       ),
//   //                       const SizedBox(height: 16),
//   //                       _weatherDetailRow(
//   //                         Icons.water_drop_outlined,
//   //                         '${weather['humidity'] ?? '--'}%',
//   //                         'humidity'.tr,
//   //                         _green,
//   //                       ),
//   //                       const SizedBox(height: 10),
//   //                       _weatherDetailRow(
//   //                         Icons.air_outlined,
//   //                         '${weather['windSpeed']?.toStringAsFixed(1) ?? '--'} km/h',
//   //                         'wind'.tr,
//   //                         _orange,
//   //                       ),
//   //                       if ((weather['precipitation'] ?? 0) > 0) ...[
//   //                         const SizedBox(height: 10),
//   //                         _weatherDetailRow(
//   //                           Icons.umbrella_outlined,
//   //                           '${weather['precipitation']} mm',
//   //                           'precipitation'.tr,
//   //                           Colors.blueAccent,
//   //                         ),
//   //                       ],
//   //                     ],
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //             // Footer note
//   //             const SizedBox(height: 16),
//   //             Row(
//   //               children: [
//   //                 Icon(
//   //                   Icons.update,
//   //                   size: 12,
//   //                   color: Colors.white.withOpacity(0.3),
//   //                 ),
//   //                 const SizedBox(width: 4),
//   //                 Text(
//   //                   'updated_now'.tr,
//   //                   style: _arabicAwareStyle(
//   //                     fontSize: 10,
//   //                     color: Colors.white.withOpacity(0.3),
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           ],
//   //         );
//   //       },
//   //     ),
//   //   );
//   // }

//   // String _getSafeTr(String? key, String fallback) {
//   //   try {
//   //     final result = key?.tr;
//   //     return (result == null || result == key) ? fallback.tr : result;
//   //   } catch (_) {
//   //     return fallback.tr;
//   //   }
//   // }

//   // Widget _weatherLoading() => Container(
//   //   height: 140,
//   //   alignment: Alignment.center,
//   //   child: Row(
//   //     mainAxisAlignment: MainAxisAlignment.center,
//   //     children: [
//   //       SizedBox(
//   //         width: 20,
//   //         height: 20,
//   //         child: CircularProgressIndicator(color: _cyan, strokeWidth: 2),
//   //       ),
//   //       const SizedBox(width: 12),
//   //       Text(
//   //         'loading_weather'.tr,
//   //         style: _arabicAwareStyle(
//   //           fontSize: 12,
//   //           color: Colors.white.withOpacity(0.4),
//   //         ),
//   //       ),
//   //     ],
//   //   ),
//   // );

//   // Widget _weatherPlaceholder(String message) => Container(
//   //   height: 140,
//   //   alignment: Alignment.center,
//   //   child: Column(
//   //     mainAxisAlignment: MainAxisAlignment.center,
//   //     children: [
//   //       Icon(
//   //         Icons.cloud_off_outlined,
//   //         color: Colors.white.withOpacity(0.2),
//   //         size: 32,
//   //       ),
//   //       const SizedBox(height: 8),
//   //       Text(
//   //         message,
//   //         style: _arabicAwareStyle(
//   //           fontSize: 13,
//   //           color: Colors.white.withOpacity(0.3),
//   //         ),
//   //       ),
//   //     ],
//   //   ),
//   // );

//   // Widget _weatherDetailRow(
//   //   IconData icon,
//   //   String value,
//   //   String label,
//   //   Color color,
//   // ) => Row(
//   //   children: [
//   //     Container(
//   //       padding: const EdgeInsets.all(6),
//   //       decoration: BoxDecoration(
//   //         color: color.withOpacity(0.12),
//   //         borderRadius: BorderRadius.circular(8),
//   //       ),
//   //       child: Icon(icon, color: color, size: 14),
//   //     ),
//   //     const SizedBox(width: 10),
//   //     Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         Text(
//   //           value,
//   //           style: _arabicAwareStyle(
//   //             fontSize: 14,
//   //             fontWeight: FontWeight.w700,
//   //             color: Colors.white,
//   //           ),
//   //         ),
//   //         Text(
//   //           label,
//   //           style: _arabicAwareStyle(
//   //             fontSize: 10,
//   //             color: Colors.white.withOpacity(0.35),
//   //           ),
//   //         ),
//   //       ],
//   //     ),
//   //   ],
//   // );

//   // ── Weather Card ────────────────────────────────────────────────────────────
//   // ── Weather Card ────────────────────────────────────────────────────────────
//   int _weatherRefreshKey = 0;

//   Widget _buildWeatherCard(ClubModel club) {
//     final lat = double.tryParse(club.latitude) ?? 0.0;
//     final lng = double.tryParse(club.longitude) ?? 0.0;
//     final hasValidCoords = lat != 0.0 && lng != 0.0;

//     if (!hasValidCoords) {
//       return _solidCard(
//         child: _weatherPlaceholder(
//           'coords_not_set'.tr,
//           Icons.cloud_off_outlined,
//         ),
//       );
//     }

//     return FutureBuilder<Map<String, dynamic>?>(
//       key: ValueKey(_weatherRefreshKey),
//       future: WeatherService.fetchWeather(lat: lat, lon: lng),
//       builder: (context, snapshot) {
//         final weather = snapshot.data;
//         final tint = _getWeatherTint(weather?['weatherCode'] as int?);

//         return _gradientCard(
//           tint: tint,
//           child: _buildWeatherContent(snapshot, club),
//         );
//       },
//     );
//   }

//   void _refreshWeather() {
//     setState(() => _weatherRefreshKey++);
//   }

//   // Custom card with gradient background that perfectly matches edges
//   Widget _gradientCard({required Color tint, required Widget child}) {
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         color: _card,
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: Colors.white.withOpacity(0.07)),
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [tint, _card],
//           stops: const [0.0, 0.20], // <-- tint fades out very early
//         ),
//       ),
//       padding: const EdgeInsets.all(22),
//       child: child,
//     );
//   }

//   Color _getWeatherTint(int? code) {
//     switch (code) {
//       case 0:
//         return const Color(0xFFFFB800).withOpacity(0.04);
//       case 1:
//       case 2:
//       case 3:
//         return const Color(0xFF88AAFF).withOpacity(0.04);
//       case 45:
//       case 48:
//         return const Color(0xFFAAAAAA).withOpacity(0.04);
//       case 51:
//       case 53:
//       case 55:
//       case 61:
//       case 63:
//       case 65:
//       case 80:
//       case 81:
//       case 82:
//         return const Color(0xFF4488FF).withOpacity(0.05);
//       case 71:
//       case 73:
//       case 75:
//         return const Color(0xFFDDEEFF).withOpacity(0.05);
//       case 95:
//       case 96:
//       case 99:
//         return const Color(0xFF8866FF).withOpacity(0.04);
//       default:
//         return _cyan.withOpacity(0.03);
//     }
//   }

//   Widget _buildWeatherContent(
//     AsyncSnapshot<Map<String, dynamic>?> snapshot,
//     ClubModel club,
//   ) {
//     if (snapshot.connectionState == ConnectionState.waiting) {
//       return _weatherSkeleton();
//     }
//     if (snapshot.hasError || !snapshot.hasData) {
//       return _weatherErrorWithRetry('weather_unavailable'.tr);
//     }

//     final w = snapshot.data!;
//     final temp = (w['temperature'] as num?)?.toDouble();
//     final humidity = w['humidity'] as int?;
//     final wind = (w['windSpeed'] as num?)?.toDouble();
//     final rain = (w['precipitation'] as num?)?.toDouble() ?? 0.0;
//     final icon = w['icon'] as String? ?? '🌡️';
//     final labelKey = w['label'] as String? ?? 'weather_unknown';

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: _sectionHeader(
//                 Icons.cloud_outlined,
//                 'weather_now'.tr,
//                 _cyan,
//               ),
//             ),
//             _buildRefreshButton(),
//           ],
//         ),
//         const SizedBox(height: 24),

//         GestureDetector(
//           onTap: _refreshWeather,
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final isNarrow = constraints.maxWidth < 320;
//               if (isNarrow) {
//                 return Column(
//                   children: [
//                     _weatherMainCompact(icon, temp, labelKey),
//                     const SizedBox(height: 20),
//                     _weatherDetailsWrap(humidity, wind, rain),
//                   ],
//                 );
//               }
//               return Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   _weatherMain(icon, temp, labelKey),
//                   const SizedBox(width: 20),
//                   Expanded(child: _weatherDetailsColumn(humidity, wind, rain)),
//                 ],
//               );
//             },
//           ),
//         ),

//         // const SizedBox(height: 20),
//         // Row(
//         //   children: [
//         //     Icon(Icons.update, size: 12, color: Colors.white.withOpacity(0.3)),
//         //     const SizedBox(width: 6),
//         //     Text(
//         //       'updated_now'.tr,
//         //       style: _arabicAwareStyle(
//         //         fontSize: 10,
//         //         color: Colors.white.withOpacity(0.3),
//         //       ),
//         //     ),
//         //   ],
//         // ),
//       ],
//     );
//   }

//   Widget _buildRefreshButton() {
//     return Material(
//       color: Colors.transparent,
//       borderRadius: BorderRadius.circular(10),
//       child: InkWell(
//         onTap: _refreshWeather,
//         borderRadius: BorderRadius.circular(10),
//         child: Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: _cyan.withOpacity(0.08),
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: _cyan.withOpacity(0.15)),
//           ),
//           child: Icon(
//             Icons.refresh_rounded,
//             color: _cyan.withOpacity(0.8),
//             size: 18,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _weatherErrorWithRetry(String message) {
//     return SizedBox(
//       height: 180,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.04),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.wifi_off_outlined,
//               color: Colors.white.withOpacity(0.25),
//               size: 32,
//             ),
//           ),
//           const SizedBox(height: 14),
//           Text(
//             message,
//             textAlign: TextAlign.center,
//             style: _arabicAwareStyle(
//               fontSize: 13,
//               color: Colors.white.withOpacity(0.35),
//             ),
//           ),
//           const SizedBox(height: 16),
//           _buildRetryButton(),
//         ],
//       ),
//     );
//   }

//   Widget _buildRetryButton() {
//     return GestureDetector(
//       onTap: _refreshWeather,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//         decoration: BoxDecoration(
//           color: _cyan.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: _cyan.withOpacity(0.25)),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.refresh_rounded, color: _cyan, size: 16),
//             const SizedBox(width: 8),
//             Text(
//               'retry'.tr,
//               style: _arabicAwareStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w700,
//                 color: _cyan,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _weatherMain(String icon, double? temp, String labelKey) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(icon, style: const TextStyle(fontSize: 52)),
//         const SizedBox(width: 14),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               temp != null ? '${temp.toStringAsFixed(1)}°' : '--°',
//               style: _arabicAwareStyle(
//                 fontSize: 40,
//                 fontWeight: FontWeight.w900,
//                 color: Colors.white,
//                 height: 1.0,
//               ),
//             ),
//             const SizedBox(height: 6),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: Colors.white.withOpacity(0.1)),
//               ),
//               child: Text(
//                 _getSafeTr(labelKey, 'weather_unknown'),
//                 style: _arabicAwareStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.white.withOpacity(0.9),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _weatherMainCompact(String icon, double? temp, String labelKey) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(icon, style: const TextStyle(fontSize: 48)),
//         const SizedBox(width: 12),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               temp != null ? '${temp.toStringAsFixed(1)}°' : '--°',
//               style: _arabicAwareStyle(
//                 fontSize: 36,
//                 fontWeight: FontWeight.w900,
//                 color: Colors.white,
//                 height: 1.0,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.08),
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: Colors.white.withOpacity(0.1)),
//               ),
//               child: Text(
//                 _getSafeTr(labelKey, 'weather_unknown'),
//                 style: _arabicAwareStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.white.withOpacity(0.9),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _weatherDetailsColumn(int? humidity, double? wind, double rain) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _weatherDetailItem(
//           Icons.water_drop_outlined,
//           humidity != null ? '$humidity%' : '--%',
//           'humidity'.tr,
//           _green,
//         ),
//         const SizedBox(height: 14),
//         _weatherDetailItem(
//           Icons.air_outlined,
//           wind != null ? '${wind.toStringAsFixed(1)} km/h' : '-- km/h',
//           'wind'.tr,
//           _orange,
//         ),
//         if (rain > 0) ...[
//           const SizedBox(height: 14),
//           _weatherDetailItem(
//             Icons.umbrella_outlined,
//             '${rain.toStringAsFixed(1)} mm',
//             'precipitation'.tr,
//             Colors.blueAccent,
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _weatherDetailsWrap(int? humidity, double? wind, double rain) {
//     final items = <Widget>[
//       _weatherChip(
//         Icons.water_drop_outlined,
//         humidity != null ? '$humidity%' : '--%',
//         'humidity'.tr,
//         _green,
//       ),
//       _weatherChip(
//         Icons.air_outlined,
//         wind != null ? '${wind.toStringAsFixed(1)} km/h' : '-- km/h',
//         'wind'.tr,
//         _orange,
//       ),
//       if (rain > 0)
//         _weatherChip(
//           Icons.umbrella_outlined,
//           '${rain.toStringAsFixed(1)} mm',
//           'precipitation'.tr,
//           Colors.blueAccent,
//         ),
//     ];

//     return Wrap(
//       spacing: 10,
//       runSpacing: 10,
//       alignment: WrapAlignment.center,
//       children: items,
//     );
//   }

//   Widget _weatherChip(IconData icon, String value, String label, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: color.withOpacity(0.18)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, color: color, size: 16),
//           const SizedBox(width: 8),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 value,
//                 style: _arabicAwareStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w800,
//                   color: Colors.white,
//                 ),
//               ),
//               Text(
//                 label,
//                 style: _arabicAwareStyle(
//                   fontSize: 10,
//                   color: Colors.white.withOpacity(0.4),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _weatherDetailItem(
//     IconData icon,
//     String value,
//     String label,
//     Color color,
//   ) {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.12),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(icon, color: color, size: 18),
//         ),
//         const SizedBox(width: 12),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               value,
//               style: _arabicAwareStyle(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w800,
//                 color: Colors.white,
//               ),
//             ),
//             Text(
//               label,
//               style: _arabicAwareStyle(
//                 fontSize: 11,
//                 color: Colors.white.withOpacity(0.4),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _weatherSkeleton() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: _sectionHeader(
//                 Icons.cloud_outlined,
//                 'weather_now'.tr,
//                 _cyan,
//               ),
//             ),
//             _buildRefreshButton(),
//           ],
//         ),
//         const SizedBox(height: 24),
//         Row(
//           children: [
//             _skeletonBox(52, 52, 12),
//             const SizedBox(width: 16),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _skeletonBox(90, 28, 8),
//                 const SizedBox(height: 10),
//                 _skeletonBox(70, 16, 8),
//               ],
//             ),
//           ],
//         ),
//         const SizedBox(height: 24),
//         _skeletonBox(double.infinity, 16, 8),
//         const SizedBox(height: 12),
//         _skeletonBox(double.infinity, 16, 8),
//       ],
//     );
//   }

//   Widget _skeletonBox(double width, double height, double radius) {
//     return Container(
//       width: width,
//       height: height,
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.06),
//         borderRadius: BorderRadius.circular(radius),
//       ),
//     );
//   }

//   Widget _weatherPlaceholder(String message, IconData icon) {
//     return SizedBox(
//       height: 160,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.04),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, color: Colors.white.withOpacity(0.25), size: 32),
//           ),
//           const SizedBox(height: 14),
//           Text(
//             message,
//             textAlign: TextAlign.center,
//             style: _arabicAwareStyle(
//               fontSize: 13,
//               color: Colors.white.withOpacity(0.35),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _getSafeTr(String? key, String fallback) {
//     try {
//       final result = key?.tr;
//       return (result == null || result == key) ? fallback.tr : result;
//     } catch (_) {
//       return fallback.tr;
//     }
//   }

//   // ── Working Days ───────────────────────────────────────────────────────────
//   Widget _buildWorkingDaysCard() {
//     const dayKeys = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];
//     return _solidCard(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _sectionHeader(Icons.calendar_today, 'working_days'.tr, _green),
//           const SizedBox(height: 20),
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: List.generate(7, (i) {
//               final key = i.toString();
//               final active = workingDays[key] ?? false;
//               return GestureDetector(
//                 onTap:
//                     isEditing
//                         ? () => setState(() => workingDays[key] = !active)
//                         : null,
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 250),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 11,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient:
//                         active
//                             ? const LinearGradient(colors: [_cyan, _green])
//                             : null,
//                     color: active ? null : Colors.white.withOpacity(0.05),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color:
//                           active
//                               ? Colors.transparent
//                               : Colors.white.withOpacity(0.09),
//                     ),
//                     boxShadow:
//                         active
//                             ? [
//                               BoxShadow(
//                                 color: _green.withOpacity(0.3),
//                                 blurRadius: 10,
//                                 spreadRadius: -2,
//                               ),
//                             ]
//                             : [],
//                   ),
//                   child: Text(
//                     dayKeys[i].tr,
//                     style: _arabicAwareStyle(
//                       fontSize: 13,
//                       fontWeight: active ? FontWeight.w900 : FontWeight.w500,
//                       color: active ? _space : Colors.white.withOpacity(0.45),
//                     ),
//                   ),
//                 ),
//               );
//             }),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Toggles ────────────────────────────────────────────────────────────────
//   Widget _buildFlexibleCard() => _solidCard(
//     child: Row(
//       children: [
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'flexible_reservation'.tr,
//                 style: _arabicAwareStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 0.5,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 'allow_custom_slots'.tr,
//                 style: _arabicAwareStyle(
//                   fontSize: 12,
//                   color: Colors.white.withOpacity(0.38),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(width: 16),
//         _buildToggle(
//           flexibleReservation,
//           _green,
//           onTap:
//               isEditing
//                   ? () =>
//                       setState(() => flexibleReservation = !flexibleReservation)
//                   : null,
//         ),
//       ],
//     ),
//   );

//   Widget _buildActiveStatusCard() => _solidCard(
//     child: Row(
//       children: [
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'club_status'.tr,
//                 style: _arabicAwareStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 0.5,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 isActive ? 'club_active_desc'.tr : 'club_inactive_desc'.tr,
//                 style: _arabicAwareStyle(
//                   fontSize: 12,
//                   color:
//                       isActive
//                           ? _green.withOpacity(0.7)
//                           : Colors.redAccent.withOpacity(0.7),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(width: 16),
//         _buildToggle(
//           isActive,
//           _green,
//           inactiveColor: Colors.redAccent.withOpacity(0.25),
//           onTap: isEditing ? () => setState(() => isActive = !isActive) : null,
//         ),
//       ],
//     ),
//   );

//   // ── Description ────────────────────────────────────────────────────────────
//   Widget _buildDescriptionCard(String description) => _solidCard(
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionHeader(Icons.info_outline, 'about'.tr, Colors.white70),
//         const SizedBox(height: 16),
//         Row(
//           children: [
//             const SizedBox(width: 42),

//             Text(
//               description,
//               style: _arabicAwareStyle(
//                 fontSize: 14,
//                 height: 1.6,
//                 color: Colors.white.withOpacity(0.7),
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );

//   // ── Save Button ────────────────────────────────────────────────────────────
//   Widget _buildSaveButton() => Obx(
//     () => GestureDetector(
//       onTap: controller.isUpdating.value ? null : _saveChanges,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         width: double.infinity,
//         height: 60,
//         decoration: BoxDecoration(
//           gradient:
//               controller.isUpdating.value
//                   ? null
//                   : const LinearGradient(colors: [_cyan, _green]),
//           color:
//               controller.isUpdating.value
//                   ? Colors.white.withOpacity(0.05)
//                   : null,
//           borderRadius: BorderRadius.circular(20),
//           boxShadow:
//               controller.isUpdating.value
//                   ? []
//                   : [
//                     BoxShadow(
//                       color: _green.withOpacity(0.35),
//                       blurRadius: 20,
//                       spreadRadius: -5,
//                       offset: const Offset(0, 10),
//                     ),
//                   ],
//         ),
//         child: Center(
//           child:
//               controller.isUpdating.value
//                   ? const SizedBox(
//                     width: 24,
//                     height: 24,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2,
//                     ),
//                   )
//                   : Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.save_rounded, color: _space),
//                       const SizedBox(width: 8),
//                       Text(
//                         'save_changes'.tr,
//                         style: _arabicAwareStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w900,
//                           letterSpacing: 2,
//                           color: _space,
//                         ),
//                       ),
//                     ],
//                   ),
//         ),
//       ),
//     ),
//   );

//   // ── Shared Helpers ─────────────────────────────────────────────────────────
//   Widget _solidCard({required Widget child}) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.all(22),
//     decoration: BoxDecoration(
//       color: _card,
//       borderRadius: BorderRadius.circular(22),
//       border: Border.all(color: Colors.white.withOpacity(0.07)),
//     ),
//     child: child,
//   );

//   Widget _sectionHeader(IconData icon, String label, Color color) => Row(
//     children: [
//       Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.13),
//           borderRadius: BorderRadius.circular(11),
//         ),
//         child: Icon(icon, color: color, size: 18),
//       ),
//       const SizedBox(width: 12),
//       Text(
//         label,
//         style: _arabicAwareStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w700,
//           letterSpacing: 1,
//           color: Colors.white,
//         ),
//       ),
//     ],
//   );

//   Widget _buildEditField({
//     required TextEditingController ctrl,
//     required String hint,
//     required IconData icon,
//     required Color color,
//   }) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//     decoration: BoxDecoration(
//       color: Colors.white.withOpacity(0.04),
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: color.withOpacity(0.35)),
//     ),
//     child: Row(
//       children: [
//         Icon(icon, color: color, size: 18),
//         const SizedBox(width: 12),
//         Expanded(
//           child: TextField(
//             controller: ctrl,
//             style: _arabicAwareStyle(fontSize: 14, color: Colors.white),
//             decoration: InputDecoration(
//               border: InputBorder.none,
//               isDense: true,
//               contentPadding: EdgeInsets.zero,
//               hintText: hint,
//               hintStyle: _arabicAwareStyle(
//                 fontSize: 14,
//                 color: Colors.white.withOpacity(0.25),
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _buildToggle(
//     bool value,
//     Color activeColor, {
//     Color? inactiveColor,
//     VoidCallback? onTap,
//   }) => GestureDetector(
//     onTap: onTap,
//     child: AnimatedContainer(
//       duration: const Duration(milliseconds: 280),
//       width: 54,
//       height: 30,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         color:
//             value
//                 ? activeColor
//                 : (inactiveColor ?? Colors.white.withOpacity(0.10)),
//         boxShadow:
//             value
//                 ? [
//                   BoxShadow(
//                     color: activeColor.withOpacity(0.4),
//                     blurRadius: 10,
//                   ),
//                 ]
//                 : [],
//       ),
//       child: AnimatedAlign(
//         duration: const Duration(milliseconds: 280),
//         alignment: value ? Alignment.centerRight : Alignment.centerLeft,
//         child: Padding(
//           padding: const EdgeInsets.all(3),
//           child: Container(
//             width: 24,
//             height: 24,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ),
//   );
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:football_owner/core/services/weather_service.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../controller/club_controller.dart';
import '../model/club_model.dart';

const _cyan = Color(0xFF00D9FF);
const _green = Color(0xFF00FF88);
const _orange = Color(0xFFFF9F43);
const _space = Color(0xFF050508);
const _card = Color(0xFF0D0D18);

class ClubPage extends StatefulWidget {
  const ClubPage({super.key});

  @override
  State<ClubPage> createState() => _ClubPageState();
}

class _ClubPageState extends State<ClubPage>
    with SingleTickerProviderStateMixin {
  final ClubController controller = Get.put(ClubController());
  late AnimationController _breathingController;
  Worker? _clubWorker;

  bool isEditing = false;
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController descriptionCtrl =
      TextEditingController(); // ← NEW
  final TextEditingController openTimeCtrl = TextEditingController();
  final TextEditingController closeTimeCtrl = TextEditingController();
  Map<String, bool> workingDays = {};
  bool flexibleReservation = false;
  bool isActive = false;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    if (controller.club.value != null) _syncValues(controller.club.value!);

    _clubWorker = ever(controller.club, (club) {
      if (club != null && mounted) _syncValues(club);
    });
  }

  void _syncValues(ClubModel club) {
    addressCtrl.text = club.address;
    descriptionCtrl.text = club.description; // ← NEW
    openTimeCtrl.text = club.openTime;
    closeTimeCtrl.text = club.closeTime;
    workingDays = Map<String, bool>.from(club.workingDays);
    flexibleReservation = club.flexibleReservation;
    isActive = club.isActive;
    if (!isEditing) setState(() {});
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _clubWorker?.dispose();
    addressCtrl.dispose();
    descriptionCtrl.dispose(); // ← NEW
    openTimeCtrl.dispose();
    closeTimeCtrl.dispose();
    super.dispose();
  }

  // ✅ Arabic-aware text style helper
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

  Future<void> _saveChanges() async {
    // Validation
    if (addressCtrl.text.trim().isEmpty) {
      Get.snackbar(
        'error'.tr,
        'required_field'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.redAccent,
      );
      return;
    }

    await controller.updateClub(
      address: addressCtrl.text,
      description: descriptionCtrl.text, // ← NEW
      openTime: openTimeCtrl.text,
      closeTime: closeTimeCtrl.text,
      workingDays: workingDays,
      flexibleReservation: flexibleReservation,
      isActive: isActive,
    );
    if (controller.error.isEmpty && mounted) {
      setState(() => isEditing = false);
    }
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

    return Scaffold(
      backgroundColor: _space,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _buildAtmosphere(),
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value && controller.club.value == null) {
                return _buildLoadingState();
              }
              final club = controller.club.value;
              if (club == null) return _buildErrorState();

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLogoBanner(club),
                    const SizedBox(height: 24),
                    _buildIdentityCard(club),
                    const SizedBox(height: 20),
                    if (club.description.isNotEmpty || isEditing) ...[
                      _buildDescriptionCard(club.description),
                      const SizedBox(height: 20),
                    ],
                    _buildAddressCard(club),
                    const SizedBox(height: 20),
                    _buildMapCard(club),
                    const SizedBox(height: 20),
                    _buildHoursCard(club),
                    const SizedBox(height: 20),
                    _buildWeatherCard(club),
                    const SizedBox(height: 20),
                    _buildWorkingDaysCard(),
                    const SizedBox(height: 20),
                    _buildActiveStatusCard(),

                    if (isEditing) ...[
                      const SizedBox(height: 28),
                      _buildSaveButton(),
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF0A0A12),
      elevation: 0,
      automaticallyImplyLeading: false,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: Colors.white.withOpacity(0.07)),
      ),
      title: Text(
        'club_management'.tr,
        style: _arabicAwareStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      actions: [
        Obx(() {
          if (controller.club.value == null) return const SizedBox();
          return TextButton(
            onPressed:
                () => setState(() {
                  if (isEditing) _syncValues(controller.club.value!);
                  isEditing = !isEditing;
                }),
            child: Text(
              isEditing ? 'cancel'.tr : 'edit'.tr,
              style: _arabicAwareStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: _cyan,
              ),
            ),
          );
        }),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Atmosphere ─────────────────────────────────────────────────────────────
  Widget _buildAtmosphere() {
    return AnimatedBuilder(
      animation: _breathingController,
      builder:
          (_, __) => Stack(
            children: [
              Positioned(
                top: -100,
                right: -50,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _cyan.withOpacity(
                          0.14 + _breathingController.value * 0.05,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 100,
                left: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _green.withOpacity(
                          0.10 + _breathingController.value * 0.04,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  // ── Loading / Error ────────────────────────────────────────────────────────
  Widget _buildLoadingState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _green.withOpacity(0.3), width: 2),
          ),
          child: const Center(
            child: CircularProgressIndicator(color: _green, strokeWidth: 3),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'loading_club_data'.tr,
          style: _arabicAwareStyle(
            fontSize: 12,
            letterSpacing: 2,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
      ],
    ),
  );

  Widget _buildErrorState() => Center(
    child: Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
          const SizedBox(height: 16),
          Text(
            'connection_error'.tr,
            style: _arabicAwareStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            controller.error.value,
            textAlign: TextAlign.center,
            style: _arabicAwareStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: controller.fetchClub,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.withOpacity(0.2),
              foregroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.red.withOpacity(0.5)),
              ),
            ),
            child: Text(
              'retry'.tr,
              style: _arabicAwareStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // ── Hero Banner Logo ───────────────────────────────────────────────────────
  Widget _buildLogoBanner(ClubModel club) {
    return AnimatedBuilder(
      animation: _breathingController,
      builder:
          (_, __) => Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _green.withOpacity(
                    0.15 + _breathingController.value * 0.12,
                  ),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Image.network(
                club.logo,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Container(
                      color: _card,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.stadium_outlined,
                            color: Colors.white.withOpacity(0.15),
                            size: 48,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            club.name,
                            style: _arabicAwareStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ),
    );
  }

  // ── Identity Card ──────────────────────────────────────────────────────────
  Widget _buildIdentityCard(ClubModel club) => _solidCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors:
                        isActive
                            ? [_cyan, _green]
                            : [
                              const Color(0xFFFF4444),
                              const Color(0xFFFF8800),
                            ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'active'.tr : 'inactive'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                club.name,
                style: _arabicAwareStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: Colors.white,
                ),
              ),
              if (club.id.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${'club_id'.tr}: ${club.id.substring(0, club.id.length > 8 ? 8 : club.id.length).toUpperCase()}',
                  style: _arabicAwareStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.25),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  // ── Description Card ───────────────────────────────────────────────────────
  Widget _buildDescriptionCard(String description) => _solidCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.info_outline, 'about'.tr, Colors.white70),
        const SizedBox(height: 16),
        isEditing
            ? _buildEditField(
              ctrl: descriptionCtrl,
              hint: 'about_hint'.tr,
              icon: Icons.edit_note_outlined,
              color: Colors.white70,
            )
            : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 42),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      description.isNotEmpty
                          ? description
                          : 'no_description'.tr,
                      style: _arabicAwareStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ),
                ),
              ],
            ),
      ],
    ),
  );

  // ── Address Card ───────────────────────────────────────────────────────────
  Widget _buildAddressCard(ClubModel club) => _solidCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.location_on_outlined, 'address'.tr, _orange),
        const SizedBox(height: 16),
        isEditing
            ? _buildEditField(
              ctrl: addressCtrl,
              hint: 'address_hint'.tr,
              icon: Icons.edit_location_alt_outlined,
              color: _orange,
            )
            : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 42),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      club.address.isNotEmpty ? club.address : 'no_address'.tr,
                      style: _arabicAwareStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        color:
                            club.address.isNotEmpty
                                ? Colors.white.withOpacity(0.7)
                                : Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ),
                ),
              ],
            ),
      ],
    ),
  );

  // ── Map Card ───────────────────────────────────────────────────────────────
  Widget _buildMapCard(ClubModel club) {
    final lat = double.tryParse(club.latitude) ?? 0.0;
    final lng = double.tryParse(club.longitude) ?? 0.0;
    final hasValidCoords = lat != 0.0 && lng != 0.0;

    return _solidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.map_outlined, 'location'.tr, _cyan),
          const SizedBox(height: 16),
          if (!hasValidCoords)
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.07)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      color: Colors.white.withOpacity(0.2),
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'coords_not_set'.tr,
                      style: _arabicAwareStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 250,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(lat, lng),
                    initialZoom: 15,
                    minZoom: 14,
                    maxZoom: 16,
                    backgroundColor: _card,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.football_owner.app',
                      maxZoom: 19,
                      minZoom: 1,
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(lat, lng),
                          width: 48,
                          height: 48,
                          child: Column(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _cyan,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: _cyan.withOpacity(0.6),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.sports_soccer_rounded,
                                  color: _space,
                                  size: 18,
                                ),
                              ),
                              Container(
                                width: 0,
                                height: 0,
                                decoration: const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: Colors.transparent,
                                      width: 6,
                                    ),
                                    right: BorderSide(
                                      color: Colors.transparent,
                                      width: 6,
                                    ),
                                    top: BorderSide(color: _cyan, width: 10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (hasValidCoords) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.gps_fixed,
                  color: Colors.white.withOpacity(0.3),
                  size: 13,
                ),
                const SizedBox(width: 6),
                Text(
                  '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
                  style: _arabicAwareStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── Hours Card ─────────────────────────────────────────────────────────────
  Widget _buildHoursCard(ClubModel club) => _solidCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.access_time, 'operating_hours'.tr, _cyan),
        const SizedBox(height: 24),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wb_sunny_outlined, color: _cyan, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      club.openTime.substring(0, 5),
                      style: _arabicAwareStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _cyan,
                      ),
                    ),
                  ],
                ),
                Text(
                  'open'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: Colors.white.withOpacity(0.35),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      club.closeTime.substring(0, 5),
                      style: _arabicAwareStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _green,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.nights_stay_outlined,
                      color: _green,
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: 10,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_cyan, _green],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: _cyan.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: -2,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        isEditing
            ? Row(
              children: [
                Expanded(
                  child: _buildTimeField(
                    label: 'open'.tr,
                    controller: openTimeCtrl,
                    icon: Icons.wb_sunny_outlined,
                    color: _cyan,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTimeField(
                    label: 'close'.tr,
                    controller: closeTimeCtrl,
                    icon: Icons.nights_stay_outlined,
                    color: _green,
                  ),
                ),
              ],
            )
            : Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTimeDisplay(
                  'open'.tr,
                  club.openTime,
                  _cyan,
                  Icons.wb_sunny_outlined,
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: Colors.white.withOpacity(0.08),
                ),
                _buildTimeDisplay(
                  'close'.tr,
                  club.closeTime,
                  _green,
                  Icons.nights_stay_outlined,
                ),
              ],
            ),
      ],
    ),
  );

  Widget _buildTimeDisplay(
    String label,
    String time,
    Color color,
    IconData icon,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        label,
        style: _arabicAwareStyle(
          fontSize: 10,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w700,
          color: Colors.white.withOpacity(0.35),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            time.substring(0, 5),
            style: _arabicAwareStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildTimeField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required Color color,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: _arabicAwareStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: color,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                style: _arabicAwareStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Weather Card ────────────────────────────────────────────────────────────
  int _weatherRefreshKey = 0;

  Widget _buildWeatherCard(ClubModel club) {
    final lat = double.tryParse(club.latitude) ?? 0.0;
    final lng = double.tryParse(club.longitude) ?? 0.0;
    final hasValidCoords = lat != 0.0 && lng != 0.0;

    if (!hasValidCoords) {
      return _solidCard(
        child: _weatherPlaceholder(
          'coords_not_set'.tr,
          Icons.cloud_off_outlined,
        ),
      );
    }

    return FutureBuilder<Map<String, dynamic>?>(
      key: ValueKey(_weatherRefreshKey),
      future: WeatherService.fetchWeather(lat: lat, lon: lng),
      builder: (context, snapshot) {
        final weather = snapshot.data;
        final tint = _getWeatherTint(weather?['weatherCode'] as int?);

        return _gradientCard(
          tint: tint,
          child: _buildWeatherContent(snapshot, club),
        );
      },
    );
  }

  void _refreshWeather() {
    setState(() => _weatherRefreshKey++);
  }

  Widget _gradientCard({required Color tint, required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint, _card],
          stops: const [0.0, 0.20],
        ),
      ),
      padding: const EdgeInsets.all(22),
      child: child,
    );
  }

  Color _getWeatherTint(int? code) {
    switch (code) {
      case 0:
        return const Color(0xFFFFB800).withOpacity(0.04);
      case 1:
      case 2:
      case 3:
        return const Color(0xFF88AAFF).withOpacity(0.04);
      case 45:
      case 48:
        return const Color(0xFFAAAAAA).withOpacity(0.04);
      case 51:
      case 53:
      case 55:
      case 61:
      case 63:
      case 65:
      case 80:
      case 81:
      case 82:
        return const Color(0xFF4488FF).withOpacity(0.05);
      case 71:
      case 73:
      case 75:
        return const Color(0xFFDDEEFF).withOpacity(0.05);
      case 95:
      case 96:
      case 99:
        return const Color(0xFF8866FF).withOpacity(0.04);
      default:
        return _cyan.withOpacity(0.03);
    }
  }

  Widget _buildWeatherContent(
    AsyncSnapshot<Map<String, dynamic>?> snapshot,
    ClubModel club,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _weatherSkeleton();
    }
    if (snapshot.hasError || !snapshot.hasData) {
      return _weatherErrorWithRetry('weather_unavailable'.tr);
    }

    final w = snapshot.data!;
    final temp = (w['temperature'] as num?)?.toDouble();
    final humidity = w['humidity'] as int?;
    final wind = (w['windSpeed'] as num?)?.toDouble();
    final rain = (w['precipitation'] as num?)?.toDouble() ?? 0.0;
    final icon = w['icon'] as String? ?? '🌡️';
    final labelKey = w['label'] as String? ?? 'weather_unknown';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _sectionHeader(
                Icons.cloud_outlined,
                'weather_now'.tr,
                _cyan,
              ),
            ),
            _buildRefreshButton(),
          ],
        ),
        const SizedBox(height: 24),

        GestureDetector(
          onTap: _refreshWeather,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 320;
              if (isNarrow) {
                return Column(
                  children: [
                    _weatherMainCompact(icon, temp, labelKey),
                    const SizedBox(height: 20),
                    _weatherDetailsWrap(humidity, wind, rain),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _weatherMain(icon, temp, labelKey),
                  const SizedBox(width: 20),
                  Expanded(child: _weatherDetailsColumn(humidity, wind, rain)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRefreshButton() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: _refreshWeather,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _cyan.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _cyan.withOpacity(0.15)),
          ),
          child: Icon(
            Icons.refresh_rounded,
            color: _cyan.withOpacity(0.8),
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _weatherErrorWithRetry(String message) {
    return SizedBox(
      height: 180,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.wifi_off_outlined,
              color: Colors.white.withOpacity(0.25),
              size: 32,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: _arabicAwareStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.35),
            ),
          ),
          const SizedBox(height: 16),
          _buildRetryButton(),
        ],
      ),
    );
  }

  Widget _buildRetryButton() {
    return GestureDetector(
      onTap: _refreshWeather,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: _cyan.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _cyan.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh_rounded, color: _cyan, size: 16),
            const SizedBox(width: 8),
            Text(
              'retry'.tr,
              style: _arabicAwareStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _cyan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weatherMain(String icon, double? temp, String labelKey) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 52)),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              temp != null ? '${temp.toStringAsFixed(1)}°' : '--°',
              style: _arabicAwareStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Text(
                _getSafeTr(labelKey, 'weather_unknown'),
                style: _arabicAwareStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _weatherMainCompact(String icon, double? temp, String labelKey) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(icon, style: const TextStyle(fontSize: 48)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              temp != null ? '${temp.toStringAsFixed(1)}°' : '--°',
              style: _arabicAwareStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Text(
                _getSafeTr(labelKey, 'weather_unknown'),
                style: _arabicAwareStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _weatherDetailsColumn(int? humidity, double? wind, double rain) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _weatherDetailItem(
          Icons.water_drop_outlined,
          humidity != null ? '$humidity%' : '--%',
          'humidity'.tr,
          _green,
        ),
        const SizedBox(height: 14),
        _weatherDetailItem(
          Icons.air_outlined,
          wind != null ? '${wind.toStringAsFixed(1)} km/h' : '-- km/h',
          'wind'.tr,
          _orange,
        ),
        if (rain > 0) ...[
          const SizedBox(height: 14),
          _weatherDetailItem(
            Icons.umbrella_outlined,
            '${rain.toStringAsFixed(1)} mm',
            'precipitation'.tr,
            Colors.blueAccent,
          ),
        ],
      ],
    );
  }

  Widget _weatherDetailsWrap(int? humidity, double? wind, double rain) {
    final items = <Widget>[
      _weatherChip(
        Icons.water_drop_outlined,
        humidity != null ? '$humidity%' : '--%',
        'humidity'.tr,
        _green,
      ),
      _weatherChip(
        Icons.air_outlined,
        wind != null ? '${wind.toStringAsFixed(1)} km/h' : '-- km/h',
        'wind'.tr,
        _orange,
      ),
      if (rain > 0)
        _weatherChip(
          Icons.umbrella_outlined,
          '${rain.toStringAsFixed(1)} mm',
          'precipitation'.tr,
          Colors.blueAccent,
        ),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: items,
    );
  }

  Widget _weatherChip(IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: _arabicAwareStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                label,
                style: _arabicAwareStyle(
                  fontSize: 10,
                  color: Colors.white.withOpacity(0.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weatherDetailItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: _arabicAwareStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: _arabicAwareStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _weatherSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _sectionHeader(
                Icons.cloud_outlined,
                'weather_now'.tr,
                _cyan,
              ),
            ),
            _buildRefreshButton(),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            _skeletonBox(52, 52, 12),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _skeletonBox(90, 28, 8),
                const SizedBox(height: 10),
                _skeletonBox(70, 16, 8),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        _skeletonBox(double.infinity, 16, 8),
        const SizedBox(height: 12),
        _skeletonBox(double.infinity, 16, 8),
      ],
    );
  }

  Widget _skeletonBox(double width, double height, double radius) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _weatherPlaceholder(String message, IconData icon) {
    return SizedBox(
      height: 160,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white.withOpacity(0.25), size: 32),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: _arabicAwareStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.35),
            ),
          ),
        ],
      ),
    );
  }

  String _getSafeTr(String? key, String fallback) {
    try {
      final result = key?.tr;
      return (result == null || result == key) ? fallback.tr : result;
    } catch (_) {
      return fallback.tr;
    }
  }

  // ── Working Days ───────────────────────────────────────────────────────────
  Widget _buildWorkingDaysCard() {
    const dayKeys = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];
    return _solidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.calendar_today, 'working_days'.tr, _green),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(7, (i) {
              final key = i.toString();
              final active = workingDays[key] ?? false;
              return GestureDetector(
                onTap:
                    isEditing
                        ? () => setState(() => workingDays[key] = !active)
                        : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    gradient:
                        active
                            ? const LinearGradient(colors: [_cyan, _green])
                            : null,
                    color: active ? null : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          active
                              ? Colors.transparent
                              : Colors.white.withOpacity(0.09),
                    ),
                    boxShadow:
                        active
                            ? [
                              BoxShadow(
                                color: _green.withOpacity(0.3),
                                blurRadius: 10,
                                spreadRadius: -2,
                              ),
                            ]
                            : [],
                  ),
                  child: Text(
                    dayKeys[i].tr,
                    style: _arabicAwareStyle(
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w900 : FontWeight.w500,
                      color: active ? _space : Colors.white.withOpacity(0.45),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Toggles ────────────────────────────────────────────────────────────────
  Widget _buildActiveStatusCard() => _solidCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'club_status'.tr,
                style: _arabicAwareStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isActive ? 'club_active_desc'.tr : 'club_inactive_desc'.tr,
                style: _arabicAwareStyle(
                  fontSize: 12,
                  color:
                      isActive
                          ? _green.withOpacity(0.7)
                          : Colors.redAccent.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _buildToggle(
          isActive,
          _green,
          inactiveColor: Colors.redAccent.withOpacity(0.25),
          onTap: isEditing ? () => setState(() => isActive = !isActive) : null,
        ),
      ],
    ),
  );

  // ── Save Button ────────────────────────────────────────────────────────────
  Widget _buildSaveButton() => Obx(
    () => GestureDetector(
      onTap: controller.isUpdating.value ? null : _saveChanges,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient:
              controller.isUpdating.value
                  ? null
                  : const LinearGradient(colors: [_cyan, _green]),
          color:
              controller.isUpdating.value
                  ? Colors.white.withOpacity(0.05)
                  : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow:
              controller.isUpdating.value
                  ? []
                  : [
                    BoxShadow(
                      color: _green.withOpacity(0.35),
                      blurRadius: 20,
                      spreadRadius: -5,
                      offset: const Offset(0, 10),
                    ),
                  ],
        ),
        child: Center(
          child:
              controller.isUpdating.value
                  ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_rounded, color: _space),
                      const SizedBox(width: 8),
                      Text(
                        'save_changes'.tr,
                        style: _arabicAwareStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          color: _space,
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    ),
  );

  // ── Shared Helpers ─────────────────────────────────────────────────────────
  Widget _solidCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white.withOpacity(0.07)),
    ),
    child: child,
  );

  Widget _sectionHeader(IconData icon, String label, Color color) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.13),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      const SizedBox(width: 12),
      Text(
        label,
        style: _arabicAwareStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: Colors.white,
        ),
      ),
    ],
  );

  Widget _buildEditField({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    required Color color,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.35)),
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: ctrl,
            style: _arabicAwareStyle(fontSize: 14, color: Colors.white),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: hint,
              hintStyle: _arabicAwareStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.25),
              ),
            ),
            maxLines: null, // Allow multi-line for description
            keyboardType: TextInputType.multiline,
          ),
        ),
      ],
    ),
  );

  Widget _buildToggle(
    bool value,
    Color activeColor, {
    Color? inactiveColor,
    VoidCallback? onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: 54,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color:
            value
                ? activeColor
                : (inactiveColor ?? Colors.white.withOpacity(0.10)),
        boxShadow:
            value
                ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.4),
                    blurRadius: 10,
                  ),
                ]
                : [],
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 280),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
