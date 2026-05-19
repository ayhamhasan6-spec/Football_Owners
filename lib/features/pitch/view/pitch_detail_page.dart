// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import '../controller/pitch_controller.dart';
// import '../model/pitch_model.dart';
// import 'pitch_form_page.dart';

// class PitchDetailPage extends StatefulWidget {
//   final String id;
//   const PitchDetailPage({super.key, required this.id});

//   @override
//   State<PitchDetailPage> createState() => _PitchDetailPageState();
// }

// class _PitchDetailPageState extends State<PitchDetailPage>
//     with SingleTickerProviderStateMixin {
//   final PitchController controller = Get.find();
//   late AnimationController _breathingController;

//   // Local loading state for toggle actions
//   final _isToggling = false.obs;

//   @override
//   void initState() {
//     super.initState();
//     _breathingController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 3000),
//     )..repeat(reverse: true);

//     Future.microtask(() => controller.fetchPitch(widget.id));
//   }

//   @override
//   void dispose() {
//     _breathingController.dispose();
//     super.dispose();
//   }

//   // FIXED: Handle toggle with immediate UI update + backend sync
//   Future<void> _handleToggle(bool currentStatus) async {
//     if (_isToggling.value) return; // Prevent double taps

//     _isToggling.value = true;

//     try {
//       // Call API
//       await controller.setActive(widget.id, !currentStatus);

//       // IMPORTANT: Refresh data from backend to ensure UI matches
//       // This ensures the UI updates even if the controller doesn't optimistically update
//       await controller.fetchPitch(widget.id);

//       // Optional: Show success feedback
//       Get.snackbar(
//         'Updated',
//         currentStatus ? 'pitch_deactivated'.tr : 'pitch_activated'.tr,
//         backgroundColor: const Color(0xFF00FF88).withOpacity(0.2),
//         colorText: const Color(0xFF00FF88),
//         snackPosition: SnackPosition.BOTTOM,
//         duration: const Duration(seconds: 2),
//         margin: const EdgeInsets.all(24),
//       );
//     } catch (e) {
//       // Revert will happen automatically when fetchPitch completes with error
//       Get.snackbar(
//         'error'.tr, // ✅ already exists!
//         'update_failed'.tr,
//         backgroundColor: Colors.red.withOpacity(0.2),
//         colorText: Colors.redAccent,
//         snackPosition: SnackPosition.BOTTOM,
//         margin: const EdgeInsets.all(24),
//       );
//     } finally {
//       _isToggling.value = false;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.light,
//       ),
//     );

//     return Scaffold(
//       backgroundColor: const Color(0xFF050508),
//       extendBodyBehindAppBar: true,
//       appBar: _buildGlassAppBar(),
//       body: Stack(
//         children: [
//           _buildAtmosphere(),
//           Obx(() {
//             if (controller.isLoading.value && controller.pitch.value == null) {
//               return _buildLoadingState();
//             }

//             final PitchModel? pitch = controller.pitch.value;
//             if (pitch == null) {
//               return _buildErrorState();
//             }

//             return CustomScrollView(
//               physics: const BouncingScrollPhysics(),
//               slivers: [
//                 SliverToBoxAdapter(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 100),
//                       _buildImageSection(pitch),
//                       const SizedBox(height: 24),
//                       _buildStatusBar(pitch),
//                       const SizedBox(height: 24),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 24),
//                         child: Text(
//                           pitch.name,
//                           style: const TextStyle(
//                             fontSize: 32,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w900,
//                             letterSpacing: -0.5,
//                             height: 1.2,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 32),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 24),
//                         child: _buildSpecsGrid(pitch),
//                       ),
//                       const SizedBox(height: 24),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 24),
//                         child: _buildPricingCard(pitch),
//                       ),
//                       const SizedBox(height: 24),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 24),
//                         child: _buildActionButtons(pitch),
//                       ),
//                       const SizedBox(height: 40),
//                     ],
//                   ),
//                 ),
//               ],
//             );
//           }),
//         ],
//       ),
//     );
//   }

//   PreferredSizeWidget _buildGlassAppBar() {
//     return AppBar(
//       backgroundColor: Colors.transparent,
//       elevation: 0,
//       flexibleSpace: ClipRRect(
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
//           child: Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [Colors.black.withOpacity(0.5), Colors.transparent],
//               ),
//             ),
//           ),
//         ),
//       ),
//       leading: IconButton(
//         icon: Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.1),
//             shape: BoxShape.circle,
//           ),
//           child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
//         ),
//         onPressed: () => Get.back(),
//       ),
//       title: Text(
//         'pitch_detail'.tr,
//         style: const TextStyle(
//           color: Colors.white,
//           fontSize: 16,
//           fontWeight: FontWeight.w900,
//           letterSpacing: 2,
//         ),
//       ),
//       centerTitle: true,
//       actions: [
//         IconButton(
//           onPressed: () => _showDeleteDialog(),
//           icon: Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.1),
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.red.withOpacity(0.3)),
//             ),
//             child: const Icon(
//               Icons.delete_outline,
//               color: Colors.redAccent,
//               size: 20,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         IconButton(
//           onPressed: () => _navigateToEdit(),
//           icon: Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF00D9FF), Color(0xFF00FF88)],
//               ),
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color(0xFF00FF88).withOpacity(0.3),
//                   blurRadius: 10,
//                 ),
//               ],
//             ),
//             child: const Icon(Icons.edit, color: Color(0xFF050508), size: 20),
//           ),
//         ),
//         const SizedBox(width: 16),
//       ],
//     );
//   }

//   Future<void> _navigateToEdit() async {
//     if (controller.pitch.value != null) {
//       await Get.to(() => PitchFormPage(pitch: controller.pitch.value!));
//       await controller.fetchPitch(widget.id);
//     }
//   }

//   void _showDeleteDialog() async {
//     debugPrint('🗑️ Opening delete confirmation dialog');

//     final confirmed = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: const Color(0xFF0A0A0A),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(24),
//           side: BorderSide(color: Colors.white.withOpacity(0.1)),
//         ),
//         title: Text(
//           'confirm_delete'.tr,
//           style: const TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.w900,
//           ),
//         ),
//         content: Text(
//           'delete_pitch_msg'.tr,
//           style: TextStyle(color: Colors.white.withOpacity(0.7)),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(result: false),
//             child: Text(
//               'cancel'.tr,
//               style: TextStyle(color: Colors.white.withOpacity(0.5)),
//             ),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.redAccent,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//             onPressed: () {
//               debugPrint('✅ Delete button tapped, returning true');
//               Get.back(result: true);
//             },
//             child: Text('delete'.tr),
//           ),
//         ],
//       ),
//     );

//     debugPrint(
//       '📥 Dialog result: confirmed = $confirmed (type: ${confirmed?.runtimeType})',
//     );

//     if (confirmed == true) {
//       debugPrint('🚀 Calling deletePitch for id: ${widget.id}');
//       await controller.deletePitch(widget.id);
//       if (mounted) Get.back(); // ← Safe navigation
//     } else {
//       debugPrint('⚠️ Delete cancelled or dialog dismissed unexpectedly');
//     }
//   }

//   Widget _buildAtmosphere() {
//     return AnimatedBuilder(
//       animation: _breathingController,
//       builder: (context, child) {
//         return Stack(
//           children: [
//             Positioned(
//               top: -100,
//               right: -50,
//               child: Container(
//                 width: 300,
//                 height: 300,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       const Color(
//                         0xFF00D9FF,
//                       ).withOpacity(0.15 + (_breathingController.value * 0.05)),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: 0,
//               left: -50,
//               child: Container(
//                 width: 250,
//                 height: 250,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       const Color(
//                         0xFF00FF88,
//                       ).withOpacity(0.1 + (_breathingController.value * 0.05)),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildLoadingState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: 80,
//             height: 80,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: const Color(0xFF00FF88).withOpacity(0.3),
//                 width: 3,
//               ),
//             ),
//             child: const Center(
//               child: CircularProgressIndicator(
//                 color: Color(0xFF00FF88),
//                 strokeWidth: 3,
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'loading_pitch'.tr.toUpperCase(),
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.5),
//               letterSpacing: 2,
//               fontSize: 12,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.error_outline, color: Colors.red[300], size: 64),
//           const SizedBox(height: 16),
//           Text(
//             'PITCH NOT FOUND',
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.7),
//               fontSize: 20,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 8),
//           ElevatedButton(
//             onPressed: () => controller.fetchPitch(widget.id),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.white.withOpacity(0.1),
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('RETRY'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageSection(PitchModel pitch) {
//     return Hero(
//       tag: 'pitch_image_${pitch.id}',
//       child: Container(
//         margin: const EdgeInsets.symmetric(horizontal: 24),
//         height: 280,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(32),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.5),
//               blurRadius: 40,
//               offset: const Offset(0, 20),
//             ),
//           ],
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(32),
//           child: Stack(
//             fit: StackFit.expand,
//             children: [
//               Image.network(
//                 pitch.image,
//                 fit: BoxFit.cover,
//                 errorBuilder:
//                     (_, __, ___) => Container(
//                       color: Colors.white.withOpacity(0.05),
//                       child: const Icon(
//                         Icons.sports_soccer,
//                         color: Colors.white24,
//                         size: 80,
//                       ),
//                     ),
//               ),
//               Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
//                     stops: const [0.6, 1.0],
//                   ),
//                 ),
//               ),
//               Positioned(
//                 bottom: 20,
//                 left: 20,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.6),
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(color: Colors.white.withOpacity(0.2)),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.sports,
//                         color: Color(0xFF00FF88),
//                         size: 16,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         pitch.type ?? 'pitch_type_standard'.tr,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBar(PitchModel pitch) {
//     final isActive = pitch.isActive;
//     final color = isActive ? const Color(0xFF00FF88) : const Color(0xFFFF6B6B);

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 24),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: color.withOpacity(0.3)),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(0.2),
//               blurRadius: 20,
//               spreadRadius: -5,
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 12,
//               height: 12,
//               decoration: BoxDecoration(
//                 color: color,
//                 shape: BoxShape.circle,
//                 boxShadow: [
//                   BoxShadow(
//                     color: color.withOpacity(0.6),
//                     blurRadius: 10,
//                     spreadRadius: 2,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     isActive
//                         ? 'active'.tr.toUpperCase()
//                         : 'inactive'.tr.toUpperCase(),
//                     style: TextStyle(
//                       color: color,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w900,
//                       letterSpacing: 1,
//                     ),
//                   ),
//                   Text(
//                     isActive
//                         ? 'available_for_bookings'.tr
//                         : 'currently_not_bookable'.tr,
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.5),
//                       fontSize: 12,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // FIXED: Toggle with loading state
//             Obx(
//               () => GestureDetector(
//                 onTap: _isToggling.value ? null : () => _handleToggle(isActive),
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 300),
//                   width: 56,
//                   height: 32,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(16),
//                     color: isActive ? color : Colors.white.withOpacity(0.1),
//                     boxShadow:
//                         isActive
//                             ? [
//                               BoxShadow(
//                                 color: color.withOpacity(0.4),
//                                 blurRadius: 12,
//                               ),
//                             ]
//                             : [],
//                   ),
//                   child:
//                       _isToggling.value
//                           ? Center(
//                             child: SizedBox(
//                               width: 16,
//                               height: 16,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation<Color>(
//                                   isActive ? Colors.white : color,
//                                 ),
//                               ),
//                             ),
//                           )
//                           : AnimatedAlign(
//                             duration: const Duration(milliseconds: 300),
//                             alignment:
//                                 isActive
//                                     ? Alignment.centerRight
//                                     : Alignment.centerLeft,
//                             child: Padding(
//                               padding: const EdgeInsets.all(4),
//                               child: Container(
//                                 width: 24,
//                                 height: 24,
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   shape: BoxShape.circle,
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.2),
//                                       blurRadius: 4,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSpecsGrid(PitchModel pitch) {
//     return GridView.count(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       crossAxisCount: 2,
//       crossAxisSpacing: 12,
//       mainAxisSpacing: 12,
//       childAspectRatio: 1.5,
//       children: [
//         _buildSpecCard(
//           'dimensions'.tr,
//           '${pitch.sizeHigh}m × ${pitch.sizeWidth}m', // Added 'm' to height
//           Icons.straighten,
//           const Color(0xFF00D9FF),
//         ),
//         _buildSpecCard(
//           'time_slot'.tr,
//           pitch.timeInterval != null && pitch.timeInterval!.contains(':')
//               ? pitch.timeInterval!.split(':').sublist(0, 2).join(':')
//               : (pitch.timeInterval ?? '60 min'),
//           Icons.timer,
//           const Color(0xFFFFD700),
//         ),
//         _buildSpecCard(
//           'surface'.tr,
//           pitch.type ?? 'pitch_type_grass'.tr,
//           Icons.grass,
//           const Color(0xFF00FF88),
//         ),
//         _buildSpecCard(
//           'pitch_id'.tr,
//           '#${pitch.id.substring(0, pitch.id.length > 6 ? 6 : pitch.id.length).toUpperCase()}',
//           Icons.tag,
//           Colors.white,
//         ),
//       ],
//     );
//   }

//   Widget _buildSpecCard(
//     String label,
//     String value,
//     IconData icon,
//     Color color,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.03),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: Colors.white.withOpacity(0.1)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: color, size: 24),
//           const Spacer(),
//           Text(
//             value,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.4),
//               fontSize: 11,
//               letterSpacing: 1,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPricingCard(PitchModel pitch) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(24),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [
//                 Colors.white.withOpacity(0.08),
//                 Colors.white.withOpacity(0.02),
//               ],
//             ),
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(color: Colors.white.withOpacity(0.1)),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF00FF88).withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Icon(
//                       Icons.payments_outlined,
//                       color: Color(0xFF00FF88),
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Text(
//                     'pricing'.tr,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w900,
//                       letterSpacing: 2,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildPriceColumn(
//                       'first_period'.tr,
//                       pitch.priceFirst ?? '-',
//                       const Color(0xFF00D9FF),
//                     ),
//                   ),
//                   Container(
//                     width: 1,
//                     height: 50,
//                     color: Colors.white.withOpacity(0.1),
//                   ),
//                   Expanded(
//                     child: _buildPriceColumn(
//                       'second_period'.tr,
//                       pitch.priceSecond ?? '-',
//                       const Color(0xFF00FF88),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildPriceColumn(String label, String price, Color color) {
//     return Column(
//       children: [
//         Text(
//           label.toUpperCase(),
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.4),
//             fontSize: 11,
//             letterSpacing: 1,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           price,
//           style: TextStyle(
//             color: color,
//             fontSize: 24,
//             fontWeight: FontWeight.w900,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButtons(PitchModel pitch) {
//     return Obx(
//       () => GestureDetector(
//         onTap: _isToggling.value ? null : () => _handleToggle(pitch.isActive),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           width: double.infinity,
//           height: 60,
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors:
//                   pitch.isActive
//                       ? [const Color(0xFFFF6B6B), const Color(0xFFFF8E8E)]
//                       : [const Color(0xFF00D9FF), const Color(0xFF00FF88)],
//             ),
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(
//                 color: (pitch.isActive
//                         ? const Color(0xFFFF6B6B)
//                         : const Color(0xFF00FF88))
//                     .withOpacity(0.4),
//                 blurRadius: 20,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: Center(
//             child:
//                 _isToggling.value
//                     ? const SizedBox(
//                       width: 24,
//                       height: 24,
//                       child: CircularProgressIndicator(
//                         color: Colors.white,
//                         strokeWidth: 2,
//                       ),
//                     )
//                     : Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           pitch.isActive ? Icons.pause : Icons.play_arrow,
//                           color: Colors.black,
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           pitch.isActive ? 'deactivate'.tr : 'activate'.tr,
//                           style: const TextStyle(
//                             color: Colors.black,
//                             fontSize: 16,
//                             fontWeight: FontWeight.w900,
//                             letterSpacing: 1,
//                           ),
//                         ),
//                       ],
//                     ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/pitch_controller.dart';
import '../model/pitch_model.dart';
import 'pitch_form_page.dart';

class PitchDetailPage extends StatefulWidget {
  final String id;
  const PitchDetailPage({super.key, required this.id});

  @override
  State<PitchDetailPage> createState() => _PitchDetailPageState();
}

class _PitchDetailPageState extends State<PitchDetailPage> {
  final PitchController controller = Get.find();
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchPitch(widget.id);
    });
  }

  Future<void> _handleToggle(bool currentStatus) async {
    if (_isToggling) return;

    setState(() => _isToggling = true);

    try {
      await controller.setActive(widget.id, !currentStatus);
      await controller.fetchPitch(widget.id);

      Get.snackbar(
        'Updated',
        currentStatus ? 'pitch_deactivated'.tr : 'pitch_activated'.tr,
        backgroundColor: const Color(0xFF00FF88).withOpacity(0.15),
        colorText: const Color(0xFF00FF88),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(24),
      );
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'update_failed'.tr,
        backgroundColor: Colors.red.withOpacity(0.15),
        colorText: Colors.redAccent,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(24),
      );
    } finally {
      if (mounted) setState(() => _isToggling = false);
    }
  }

  Future<void> _navigateToEdit() async {
    if (controller.pitch.value != null) {
      await Get.to(() => PitchFormPage(pitch: controller.pitch.value!));
      await controller.fetchPitch(widget.id);
    }
  }

  // void _showDeleteDialog() async {
  //   final confirmed = await Get.dialog<bool>(
  //     AlertDialog(
  //       backgroundColor: const Color(0xFF0A0A0A),
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(24),
  //         side: BorderSide(color: Colors.white.withOpacity(0.1)),
  //       ),
  //       title: Text(
  //         'confirm_delete'.tr,
  //         style: const TextStyle(
  //           color: Colors.white,
  //           fontWeight: FontWeight.w900,
  //         ),
  //       ),
  //       content: Text(
  //         'delete_pitch_msg'.tr,
  //         style: TextStyle(color: Colors.white.withOpacity(0.7)),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(result: false),
  //           child: Text(
  //             'cancel'.tr,
  //             style: TextStyle(color: Colors.white.withOpacity(0.5)),
  //           ),
  //         ),
  //         ElevatedButton(
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.redAccent,
  //             shape: RoundedRectangleBorder(
  //               borderRadius: BorderRadius.circular(12),
  //             ),
  //           ),
  //           onPressed: () => Get.back(result: true),
  //           child: Text('delete'.tr),
  //         ),
  //       ],
  //     ),
  //   );

  //   if (confirmed == true) {
  //     await controller.deletePitch(widget.id);
  //     if (mounted) Get.back();
  //   }
  // }

  void _showDeleteDialog() async {
    final confirmed = await Get.dialog<bool>(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🔔 Warning Icon
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B30).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFFF3B30),
                  size: 30,
                ),
              ),
              const SizedBox(height: 20),

              // 📝 Title
              Text(
                'confirm_delete'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // 💬 Message
              Text(
                'delete_pitch_msg'.tr,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontSize: 14.5,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // 🔘 Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white.withOpacity(0.8),
                        side: BorderSide(color: Colors.white.withOpacity(0.15)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'cancel'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFFFF3B30,
                        ), // Modern destructive red
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'delete'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierColor: Colors.black.withOpacity(0.6),
      barrierDismissible:
          false, // Prevents accidental dismiss on destructive action
      transitionDuration: const Duration(milliseconds: 300),
    );

    // Inside the confirmed == true block:
    if (confirmed == true) {
      // 1️⃣ Call the controller
      await controller.deletePitch(widget.id);

      // 2️⃣ Check if it was successful (no error set)
      if (controller.error.isEmpty && mounted) {
        // 3️⃣ Wait for snackbar to appear before navigating
        await Future.delayed(const Duration(milliseconds: 1600));

        // 4️⃣ Now safely go back
        if (mounted) Get.back();
        await Future.delayed(const Duration(milliseconds: 1601));

        Get.back();
      }
      // If there was an error, stay on the page so user sees the error snackbar
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          // Static ambient glow instead of animated
          _buildStaticAtmosphere(),
          Obx(() {
            if (controller.isLoading.value && controller.pitch.value == null) {
              return _buildLoadingState();
            }

            final PitchModel? pitch = controller.pitch.value;
            if (pitch == null) {
              return _buildErrorState();
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 100),
                      _buildImageSection(pitch),
                      const SizedBox(height: 24),
                      _buildStatusBar(pitch),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          pitch.name,
                          style: const TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _buildSpecsGrid(pitch),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _buildPricingCard(pitch),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _buildActionButtons(pitch),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.black.withOpacity(0.4),
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'pitch_detail'.tr,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: _showDeleteDialog,
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _navigateToEdit,
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00D9FF), Color(0xFF00FF88)],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit, color: Color(0xFF050508), size: 20),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildStaticAtmosphere() {
    return Stack(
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
                  const Color(0xFF00D9FF).withOpacity(0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: -50,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF00FF88).withOpacity(0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF00FF88).withOpacity(0.3),
                width: 3,
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF00FF88),
                strokeWidth: 3,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'loading_pitch'.tr.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              letterSpacing: 2,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red[300], size: 64),
          const SizedBox(height: 16),
          Text(
            'PITCH NOT FOUND',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => controller.fetchPitch(widget.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.1),
              foregroundColor: Colors.white,
            ),
            child: const Text('RETRY'),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(PitchModel pitch) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: Colors.white.withOpacity(0.05),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              pitch.image,
              fit: BoxFit.cover,
              errorBuilder:
                  (_, __, ___) => Container(
                    color: Colors.white.withOpacity(0.05),
                    child: const Icon(
                      Icons.sports_soccer,
                      color: Colors.white24,
                      size: 80,
                    ),
                  ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  stops: const [0.6, 1.0],
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.sports,
                      color: Color(0xFF00FF88),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      pitch.type ?? 'pitch_type_standard'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(PitchModel pitch) {
    final isActive = pitch.isActive;
    final color = isActive ? const Color(0xFF00FF88) : const Color(0xFFFF6B6B);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isActive
                        ? 'active'.tr.toUpperCase()
                        : 'inactive'.tr.toUpperCase(),
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    isActive
                        ? 'available_for_bookings'.tr
                        : 'currently_not_bookable'.tr,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: _isToggling ? null : () => _handleToggle(isActive),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 56,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: isActive ? color : Colors.white.withOpacity(0.1),
                ),
                child:
                    _isToggling
                        ? Center(
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isActive ? Colors.white : color,
                              ),
                            ),
                          ),
                        )
                        : AnimatedAlign(
                          duration: const Duration(milliseconds: 250),
                          alignment:
                              isActive
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecsGrid(PitchModel pitch) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildSpecCard(
          'dimensions'.tr,
          '${pitch.sizeHigh}m × ${pitch.sizeWidth}m',
          Icons.straighten,
          const Color(0xFF00D9FF),
        ),
        _buildSpecCard(
          'time_slot'.tr,
          pitch.timeInterval != null && pitch.timeInterval!.contains(':')
              ? pitch.timeInterval!.split(':').sublist(0, 2).join(':')
              : (pitch.timeInterval ?? '60 min'),
          Icons.timer,
          const Color(0xFFFFD700),
        ),
        _buildSpecCard(
          'surface'.tr,
          pitch.type ?? 'pitch_type_grass'.tr,
          Icons.grass,
          const Color(0xFF00FF88),
        ),
        _buildSpecCard(
          'pitch_id'.tr,
          '#${pitch.id.substring(0, pitch.id.length > 6 ? 6 : pitch.id.length).toUpperCase()}',
          Icons.tag,
          Colors.white,
        ),
      ],
    );
  }

  Widget _buildSpecCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 11,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard(PitchModel pitch) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00FF88).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  color: Color(0xFF00FF88),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'pricing'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildPriceColumn(
                  'first_period'.tr,
                  pitch.priceFirst ?? '-',
                  const Color(0xFF00D9FF),
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white.withOpacity(0.1),
              ),
              Expanded(
                child: _buildPriceColumn(
                  'second_period'.tr,
                  pitch.priceSecond ?? '-',
                  const Color(0xFF00FF88),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceColumn(String label, String price, Color color) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 11,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          price,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(PitchModel pitch) {
    return GestureDetector(
      onTap: _isToggling ? null : () => _handleToggle(pitch.isActive),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors:
                pitch.isActive
                    ? [const Color(0xFFFF6B6B), const Color(0xFFFF8E8E)]
                    : [const Color(0xFF00D9FF), const Color(0xFF00FF88)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child:
              _isToggling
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
                      Icon(
                        pitch.isActive ? Icons.pause : Icons.play_arrow,
                        color: Colors.black,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        pitch.isActive ? 'deactivate'.tr : 'activate'.tr,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }
}
