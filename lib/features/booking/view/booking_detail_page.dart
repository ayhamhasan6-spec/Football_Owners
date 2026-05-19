// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:intl/intl.dart';
// import '../controller/booking_controller.dart';
// import '../model/booking_model.dart';

// class BookingDetailPage extends StatefulWidget {
//   final String id;
//   const BookingDetailPage({super.key, required this.id});

//   @override
//   State<BookingDetailPage> createState() => _BookingDetailPageState();
// }

// class _BookingDetailPageState extends State<BookingDetailPage>
//     with SingleTickerProviderStateMixin {
//   final BookingController controller = Get.find();
//   late AnimationController _pulseController;

//   static const Color neonCyan = Color(0xFF00D9FF);
//   static const Color neonGreen = Color(0xFF00FF88);
//   static const Color neonOrange = Color(0xFFFF9F43);
//   static const Color deepSpace = Color(0xFF050508);
//   static const Color cardBg = Color(0xFF0D0D18);
//   static const Color glassWhite = Colors.white;

//   bool get isArabic => Get.locale?.languageCode == 'ar';

//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 3),
//     )..repeat(reverse: true);
//     Future.microtask(() async {
//       await controller.fetchBookingDetail(widget.id);
//       await controller.fetchStatusTransitions();
//     });
//   }

//   @override
//   void dispose() {
//     _pulseController.dispose();
//     super.dispose();
//   }

//   TextStyle _arabicAwareStyle({
//     required double fontSize,
//     FontWeight fontWeight = FontWeight.normal,
//     double? height,
//     double letterSpacing = 0.5,
//     Color? color,
//   }) {
//     return TextStyle(
//       fontFamily: isArabic ? 'Cairo' : null,
//       fontSize: fontSize,
//       fontWeight: fontWeight,
//       height: height ?? (isArabic ? 1.6 : 1.5),
//       letterSpacing: isArabic ? 0.0 : letterSpacing,
//       color: color ?? Colors.white,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.light,
//         systemNavigationBarColor: deepSpace,
//         systemNavigationBarIconBrightness: Brightness.light,
//       ),
//     );

//     return Scaffold(
//       backgroundColor: deepSpace,
//       extendBodyBehindAppBar: true,
//       appBar: _buildAppBar(),
//       body: Stack(
//         children: [
//           _buildAmbientBackground(),
//           SafeArea(
//             child: Obx(() {
//               if (controller.isLoading.value &&
//                   controller.booking.value == null) {
//                 return _buildLoadingState();
//               }
//               final b = controller.booking.value;
//               if (b == null) return _buildErrorState();
//               return _buildContent(b);
//             }),
//           ),
//         ],
//       ),
//     );
//   }

//   PreferredSizeWidget _buildAppBar() => AppBar(
//     backgroundColor: Colors.transparent,
//     elevation: 0,
//     leading: IconButton(
//       icon: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: glassWhite.withOpacity(0.1),
//           shape: BoxShape.circle,
//         ),
//         child: Icon(
//           isArabic ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
//           color: glassWhite,
//         ),
//       ),
//       onPressed: () => Get.back(),
//     ),
//     title: Text(
//       'booking_detail'.tr.toUpperCase(),
//       style: _arabicAwareStyle(
//         fontSize: 16,
//         fontWeight: FontWeight.w900,
//         letterSpacing: 2,
//         color: glassWhite,
//       ),
//     ),
//     centerTitle: true,
//   );

//   Widget _buildAmbientBackground() {
//     final isRtl = Directionality.of(context) == TextDirection.RTL;
//     return AnimatedBuilder(
//       animation: _pulseController,
//       builder: (_, __) {
//         final v = _pulseController.value;
//         return Stack(
//           children: [
//             Container(
//               decoration: const BoxDecoration(
//                 gradient: RadialGradient(
//                   center: Alignment.topCenter,
//                   radius: 1.2,
//                   colors: [Color(0xFF0a1520), deepSpace, Color(0xFF020203)],
//                 ),
//               ),
//             ),
//             Positioned(
//               top: -100,
//               right: isRtl ? null : -50,
//               left: isRtl ? -50 : null,
//               child: _ambientBlob(300, neonCyan, 0.08 + v * 0.02),
//             ),
//             Positioned(
//               bottom: 100,
//               left: isRtl ? null : -50,
//               right: isRtl ? -50 : null,
//               child: _ambientBlob(250, neonGreen, 0.06 + v * 0.02),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _ambientBlob(double size, Color color, double opacity) => Container(
//     width: size,
//     height: size,
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       gradient: RadialGradient(
//         colors: [color.withOpacity(opacity), Colors.transparent],
//       ),
//     ),
//   );

//   Widget _buildLoadingState() => Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           width: 72,
//           height: 72,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             border: Border.all(color: neonGreen.withOpacity(0.3), width: 2),
//           ),
//           child: const Center(
//             child: CircularProgressIndicator(
//               color: neonGreen,
//               strokeWidth: 2.5,
//             ),
//           ),
//         ),
//         const SizedBox(height: 20),
//         Text(
//           'loading_booking'.tr.toUpperCase(),
//           style: _arabicAwareStyle(
//             fontSize: 11,
//             letterSpacing: 2,
//             color: glassWhite.withOpacity(0.4),
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _buildErrorState() => Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           width: 90,
//           height: 90,
//           decoration: BoxDecoration(
//             color: Colors.red.withOpacity(0.08),
//             shape: BoxShape.circle,
//             border: Border.all(color: Colors.red.withOpacity(0.25)),
//           ),
//           child: const Icon(
//             Icons.error_outline,
//             color: Colors.redAccent,
//             size: 44,
//           ),
//         ),
//         const SizedBox(height: 20),
//         Text(
//           'not_found'.tr,
//           style: _arabicAwareStyle(
//             fontSize: 16,
//             color: glassWhite.withOpacity(0.6),
//           ),
//         ),
//         const SizedBox(height: 20),
//         Semantics(
//           button: true,
//           label: 'retry'.tr,
//           child: GestureDetector(
//             onTap: () => controller.fetchBookingDetail(widget.id),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//               decoration: BoxDecoration(
//                 color: neonCyan.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: neonCyan.withOpacity(0.3)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(Icons.refresh_rounded, color: neonCyan, size: 18),
//                   const SizedBox(width: 8),
//                   Text(
//                     'retry'.tr,
//                     style: _arabicAwareStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: neonCyan,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   ).animate().fadeIn(duration: 500.ms);

//   Widget _buildContent(BookingModel b) {
//     return SingleChildScrollView(
//       physics: const BouncingScrollPhysics(),
//       padding: const EdgeInsetsDirectional.only(
//         start: 16,
//         end: 16,
//         top: 8,
//         bottom: 40,
//       ),
//       child: Column(
//         children: [
//           _buildStatusHeader(b),
//           const SizedBox(height: 14),
//           _buildTimeCard(b),
//           const SizedBox(height: 12),
//           _buildCustomerCard(b),
//           const SizedBox(height: 12),
//           _buildPitchCard(b),
//           const SizedBox(height: 12),
//           _buildPaymentCard(b),
//           const SizedBox(height: 12),
//           _buildPriceBreakdown(b),

//           if (b.equipments.isNotEmpty) ...[
//             const SizedBox(height: 12),
//             _buildEquipmentCard(b),
//           ],

//           if (b.noteOwner != null && b.noteOwner!.isNotEmpty) ...[
//             const SizedBox(height: 12),
//             _buildNoteCard(b.noteOwner!),
//           ],

//           // _buildStatusConversionCard(b),
//           const SizedBox(height: 24),
//           _buildActionButtons(b),
//         ],
//       ),
//     );
//   }

//   // ── STATUS CONVERSION UI ──────────────────────────────────────────────────

//   Widget _buildStatusConversionCard(BookingModel b) {
//     final transitions = controller.getTransitionsForStatus(b.statusDisplay);

//     if (transitions.isEmpty) return const SizedBox.shrink();

//     return _card(
//           accentColor: neonOrange,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 icon: Icons.swap_horiz_rounded,
//                 color: neonOrange,
//                 title: 'change_status'.tr,
//               ),
//               const SizedBox(height: 14),
//               ...transitions.map((t) => _buildTransitionTile(b, t)),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 380.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 380.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildTransitionTile(BookingModel b, Map<String, dynamic> transition) {
//     final label = transition['label'] as String;
//     final value = transition['value'] as int;
//     final isPendingPlayer = label == 'PENDING_PLAYER';

//     return Semantics(
//       button: true,
//       label: '${'convert_to'.tr} $label',
//       child: GestureDetector(
//         onTap: () {
//           HapticFeedback.mediumImpact();
//           if (isPendingPlayer) {
//             _showPendingPlayerDialog(b.id);
//           } else {
//             _showConfirmConvertDialog(
//               bookingId: b.id,
//               status: value,
//               label: label,
//             );
//           }
//         },
//         child: Container(
//           margin: const EdgeInsets.only(bottom: 8),
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//           decoration: BoxDecoration(
//             color: glassWhite.withOpacity(0.04),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: neonOrange.withOpacity(0.25)),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   color: neonOrange.withOpacity(0.12),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   isPendingPlayer
//                       ? Icons.person_add_rounded
//                       : Icons.swap_horiz_rounded,
//                   color: neonOrange,
//                   size: 18,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       label,
//                       style: _arabicAwareStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w700,
//                         color: glassWhite,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       isPendingPlayer
//                           ? 'requires_new_time_slot'.tr
//                           : 'tap_to_convert'.tr,
//                       style: _arabicAwareStyle(
//                         fontSize: 11,
//                         color: glassWhite.withOpacity(0.4),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Icon(
//                 isArabic
//                     ? Icons.chevron_left_rounded
//                     : Icons.chevron_right_rounded,
//                 color: neonOrange.withOpacity(0.6),
//                 size: 20,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── PENDING PLAYER DIALOG ─────────────────────────────────────────────────

//   // void _showPendingPlayerDialog(String bookingId) {
//   //   DateTime? selectedDate;
//   //   TimeOfDay? selectedStartTime;
//   //   TimeOfDay? selectedEndTime;

//   //   Get.dialog(
//   //     StatefulBuilder(
//   //       builder: (context, setState) {
//   //         return AlertDialog(
//   //           backgroundColor: cardBg,
//   //           shape: RoundedRectangleBorder(
//   //             borderRadius: BorderRadius.circular(20),
//   //           ),
//   //           title: Row(
//   //             children: [
//   //               Container(
//   //                 padding: const EdgeInsets.all(8),
//   //                 decoration: BoxDecoration(
//   //                   color: neonCyan.withOpacity(0.12),
//   //                   shape: BoxShape.circle,
//   //                 ),
//   //                 child: Icon(
//   //                   Icons.person_add_rounded,
//   //                   color: neonCyan,
//   //                   size: 20,
//   //                 ),
//   //               ),
//   //               const SizedBox(width: 12),
//   //               Expanded(
//   //                 child: Text(
//   //                   'convert_to_pending_player'.tr,
//   //                   style: _arabicAwareStyle(
//   //                     fontSize: 16,
//   //                     fontWeight: FontWeight.w800,
//   //                     color: glassWhite,
//   //                   ),
//   //                 ),
//   //               ),
//   //             ],
//   //           ),
//   //           content: SingleChildScrollView(
//   //             child: Column(
//   //               mainAxisSize: MainAxisSize.min,
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 Text(
//   //                   'select_new_time_slot'.tr,
//   //                   style: _arabicAwareStyle(
//   //                     fontSize: 12,
//   //                     color: glassWhite.withOpacity(0.5),
//   //                   ),
//   //                 ),
//   //                 const SizedBox(height: 16),
//   //                 Semantics(
//   //                   button: true,
//   //                   label: 'select_date'.tr,
//   //                   child: GestureDetector(
//   //                     onTap: () async {
//   //                       final now = DateTime.now();
//   //                       final date = await showDatePicker(
//   //                         context: context,
//   //                         initialDate: selectedDate ?? now,
//   //                         firstDate: now,
//   //                         lastDate: now.add(const Duration(days: 365)),
//   //                         builder:
//   //                             (ctx, child) => Theme(
//   //                               data: Theme.of(ctx).copyWith(
//   //                                 colorScheme: ColorScheme.dark(
//   //                                   primary: neonCyan,
//   //                                   onPrimary: deepSpace,
//   //                                   surface: cardBg,
//   //                                   onSurface: glassWhite,
//   //                                 ),
//   //                               ),
//   //                               child: child!,
//   //                             ),
//   //                       );
//   //                       if (date != null) setState(() => selectedDate = date);
//   //                     },
//   //                     child: Container(
//   //                       padding: const EdgeInsets.symmetric(
//   //                         horizontal: 14,
//   //                         vertical: 12,
//   //                       ),
//   //                       decoration: BoxDecoration(
//   //                         color: glassWhite.withOpacity(0.05),
//   //                         borderRadius: BorderRadius.circular(12),
//   //                         border: Border.all(
//   //                           color:
//   //                               selectedDate != null
//   //                                   ? neonCyan.withOpacity(0.4)
//   //                                   : glassWhite.withOpacity(0.1),
//   //                         ),
//   //                       ),
//   //                       child: Row(
//   //                         children: [
//   //                           Icon(
//   //                             Icons.calendar_today_rounded,
//   //                             color:
//   //                                 selectedDate != null
//   //                                     ? neonCyan
//   //                                     : glassWhite.withOpacity(0.3),
//   //                             size: 18,
//   //                           ),
//   //                           const SizedBox(width: 10),
//   //                           Text(
//   //                             selectedDate != null
//   //                                 ? DateFormat(
//   //                                   'yyyy-MM-dd',
//   //                                 ).format(selectedDate!)
//   //                                 : 'select_date'.tr,
//   //                             style: _arabicAwareStyle(
//   //                               fontSize: 14,
//   //                               color:
//   //                                   selectedDate != null
//   //                                       ? glassWhite
//   //                                       : glassWhite.withOpacity(0.3),
//   //                             ),
//   //                           ),
//   //                         ],
//   //                       ),
//   //                     ),
//   //                   ),
//   //                 ),
//   //                 const SizedBox(height: 12),
//   //                 Semantics(
//   //                   button: true,
//   //                   label: 'start_time'.tr,
//   //                   child: GestureDetector(
//   //                     onTap: () async {
//   //                       final time = await showTimePicker(
//   //                         context: context,
//   //                         initialTime: selectedStartTime ?? TimeOfDay.now(),
//   //                         builder:
//   //                             (ctx, child) => Theme(
//   //                               data: Theme.of(ctx).copyWith(
//   //                                 colorScheme: ColorScheme.dark(
//   //                                   primary: neonCyan,
//   //                                   onPrimary: deepSpace,
//   //                                   surface: cardBg,
//   //                                   onSurface: glassWhite,
//   //                                 ),
//   //                               ),
//   //                               child: child!,
//   //                             ),
//   //                       );
//   //                       if (time != null)
//   //                         setState(() => selectedStartTime = time);
//   //                     },
//   //                     child: Container(
//   //                       padding: const EdgeInsets.symmetric(
//   //                         horizontal: 14,
//   //                         vertical: 12,
//   //                       ),
//   //                       decoration: BoxDecoration(
//   //                         color: glassWhite.withOpacity(0.05),
//   //                         borderRadius: BorderRadius.circular(12),
//   //                         border: Border.all(
//   //                           color:
//   //                               selectedStartTime != null
//   //                                   ? neonCyan.withOpacity(0.4)
//   //                                   : glassWhite.withOpacity(0.1),
//   //                         ),
//   //                       ),
//   //                       child: Row(
//   //                         children: [
//   //                           Icon(
//   //                             Icons.access_time_rounded,
//   //                             color:
//   //                                 selectedStartTime != null
//   //                                     ? neonCyan
//   //                                     : glassWhite.withOpacity(0.3),
//   //                             size: 18,
//   //                           ),
//   //                           const SizedBox(width: 10),
//   //                           Text(
//   //                             selectedStartTime != null
//   //                                 ? _formatTime(selectedStartTime!)
//   //                                 : 'start_time'.tr,
//   //                             style: _arabicAwareStyle(
//   //                               fontSize: 14,
//   //                               color:
//   //                                   selectedStartTime != null
//   //                                       ? glassWhite
//   //                                       : glassWhite.withOpacity(0.3),
//   //                             ),
//   //                           ),
//   //                         ],
//   //                       ),
//   //                     ),
//   //                   ),
//   //                 ),
//   //                 const SizedBox(height: 12),
//   //                 Semantics(
//   //                   button: true,
//   //                   label: 'end_time'.tr,
//   //                   child: GestureDetector(
//   //                     onTap: () async {
//   //                       final time = await showTimePicker(
//   //                         context: context,
//   //                         initialTime: selectedEndTime ?? TimeOfDay.now(),
//   //                         builder:
//   //                             (ctx, child) => Theme(
//   //                               data: Theme.of(ctx).copyWith(
//   //                                 colorScheme: ColorScheme.dark(
//   //                                   primary: neonCyan,
//   //                                   onPrimary: deepSpace,
//   //                                   surface: cardBg,
//   //                                   onSurface: glassWhite,
//   //                                 ),
//   //                               ),
//   //                               child: child!,
//   //                             ),
//   //                       );
//   //                       if (time != null)
//   //                         setState(() => selectedEndTime = time);
//   //                     },
//   //                     child: Container(
//   //                       padding: const EdgeInsets.symmetric(
//   //                         horizontal: 14,
//   //                         vertical: 12,
//   //                       ),
//   //                       decoration: BoxDecoration(
//   //                         color: glassWhite.withOpacity(0.05),
//   //                         borderRadius: BorderRadius.circular(12),
//   //                         border: Border.all(
//   //                           color:
//   //                               selectedEndTime != null
//   //                                   ? neonCyan.withOpacity(0.4)
//   //                                   : glassWhite.withOpacity(0.1),
//   //                         ),
//   //                       ),
//   //                       child: Row(
//   //                         children: [
//   //                           Icon(
//   //                             Icons.access_time_filled_rounded,
//   //                             color:
//   //                                 selectedEndTime != null
//   //                                     ? neonCyan
//   //                                     : glassWhite.withOpacity(0.3),
//   //                             size: 18,
//   //                           ),
//   //                           const SizedBox(width: 10),
//   //                           Text(
//   //                             selectedEndTime != null
//   //                                 ? _formatTime(selectedEndTime!)
//   //                                 : 'end_time'.tr,
//   //                             style: _arabicAwareStyle(
//   //                               fontSize: 14,
//   //                               color:
//   //                                   selectedEndTime != null
//   //                                       ? glassWhite
//   //                                       : glassWhite.withOpacity(0.3),
//   //                             ),
//   //                           ),
//   //                         ],
//   //                       ),
//   //                     ),
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //           actions: [
//   //             TextButton(
//   //               onPressed: () => Get.back(),
//   //               child: Text(
//   //                 'cancel'.tr,
//   //                 style: _arabicAwareStyle(
//   //                   fontSize: 14,
//   //                   color: glassWhite.withOpacity(0.5),
//   //                 ),
//   //               ),
//   //             ),
//   //             Obx(
//   //               () =>
//   //                   controller.isConvertingStatus.value
//   //                       ? Container(
//   //                         width: 24,
//   //                         height: 24,
//   //                         margin: const EdgeInsetsDirectional.only(end: 16),
//   //                         child: const CircularProgressIndicator(
//   //                           color: neonCyan,
//   //                           strokeWidth: 2,
//   //                         ),
//   //                       )
//   //                       : ElevatedButton(
//   //                         onPressed: () {
//   //                           if (selectedDate == null ||
//   //                               selectedStartTime == null ||
//   //                               selectedEndTime == null) {
//   //                             Get.snackbar(
//   //                               'error'.tr,
//   //                               'fill_all_fields'.tr,
//   //                               snackPosition: SnackPosition.BOTTOM,
//   //                               backgroundColor: Colors.red.withOpacity(0.85),
//   //                               colorText: Colors.white,
//   //                             );
//   //                             return;
//   //                           }
//   //                           final dateStr = DateFormat(
//   //                             'yyyy-MM-dd',
//   //                           ).format(selectedDate!);
//   //                           final startStr = _formatTime(selectedStartTime!);
//   //                           final endStr = _formatTime(selectedEndTime!);

//   //                           controller
//   //                               .convertToPendingPlayer(
//   //                                 bookingId: bookingId,
//   //                                 newDate: dateStr,
//   //                                 newStartTime: startStr,
//   //                                 newEndTime: endStr,
//   //                               )
//   //                               .then((success) {
//   //                                 if (success) Get.back();
//   //                               });
//   //                         },
//   //                         style: ElevatedButton.styleFrom(
//   //                           backgroundColor: neonCyan,
//   //                           foregroundColor: deepSpace,
//   //                           shape: RoundedRectangleBorder(
//   //                             borderRadius: BorderRadius.circular(10),
//   //                           ),
//   //                         ),
//   //                         child: Text(
//   //                           'convert'.tr,
//   //                           style: _arabicAwareStyle(
//   //                             fontSize: 14,
//   //                             fontWeight: FontWeight.w700,
//   //                           ),
//   //                         ),
//   //                       ),
//   //             ),
//   //           ],
//   //         );
//   //       },
//   //     ),
//   //   );
//   // }

//   void _showPendingPlayerDialog(String bookingId) {
//     DateTime? selectedDate;
//     TimeOfDay? selectedStartTime;
//     TimeOfDay? selectedEndTime;

//     Get.dialog(
//       Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//         child: StatefulBuilder(
//           builder: (context, setState) {
//             final bool canSubmit =
//                 selectedDate != null &&
//                 selectedStartTime != null &&
//                 selectedEndTime != null;

//             return Container(
//               constraints: const BoxConstraints(maxWidth: 420),
//               decoration: BoxDecoration(
//                 color: cardBg,
//                 borderRadius: BorderRadius.circular(24),
//                 border: Border.all(color: neonCyan.withOpacity(0.25), width: 1),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Header
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
//                     decoration: BoxDecoration(
//                       color: neonCyan.withOpacity(0.06),
//                       borderRadius: const BorderRadius.vertical(
//                         top: Radius.circular(24),
//                       ),
//                       border: Border(
//                         bottom: BorderSide(color: neonCyan.withOpacity(0.12)),
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           width: 44,
//                           height: 44,
//                           decoration: BoxDecoration(
//                             color: neonCyan.withOpacity(0.12),
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Icon(
//                             Icons.person_add_rounded,
//                             color: neonCyan,
//                             size: 22,
//                           ),
//                         ),
//                         const SizedBox(width: 14),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'convert_to_pending_player'.tr,
//                                 style: _arabicAwareStyle(
//                                   fontSize: 17,
//                                   fontWeight: FontWeight.w900,
//                                   color: glassWhite,
//                                 ),
//                               ),
//                               const SizedBox(height: 3),
//                               Text(
//                                 'select_new_time_slot'.tr,
//                                 style: _arabicAwareStyle(
//                                   fontSize: 12,
//                                   color: glassWhite.withOpacity(0.45),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   // Form
//                   Flexible(
//                     child: SingleChildScrollView(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _dialogLabel('date'.tr),
//                           const SizedBox(height: 8),
//                           _dialogPickerTile(
//                             icon: Icons.calendar_today_rounded,
//                             value:
//                                 selectedDate != null
//                                     ? DateFormat(
//                                       'yyyy-MM-dd',
//                                     ).format(selectedDate!)
//                                     : null,
//                             placeholder: 'select_date'.tr,
//                             isSelected: selectedDate != null,
//                             accent: neonCyan,
//                             onTap: () async {
//                               final now = DateTime.now();
//                               final date = await showDatePicker(
//                                 context: context,
//                                 initialDate: selectedDate ?? now,
//                                 firstDate: now,
//                                 lastDate: now.add(const Duration(days: 365)),
//                                 builder:
//                                     (ctx, child) => Theme(
//                                       data: Theme.of(ctx).copyWith(
//                                         colorScheme: ColorScheme.dark(
//                                           primary: neonCyan,
//                                           onPrimary: deepSpace,
//                                           surface: cardBg,
//                                           onSurface: glassWhite,
//                                         ),
//                                       ),
//                                       child: child!,
//                                     ),
//                               );
//                               if (date != null) {
//                                 setState(() => selectedDate = date);
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 18),

//                           _dialogLabel('time'.tr),
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: _dialogPickerTile(
//                                   icon: Icons.access_time_rounded,
//                                   value:
//                                       selectedStartTime != null
//                                           ? _formatTime(selectedStartTime!)
//                                           : null,
//                                   placeholder: 'start_time'.tr,
//                                   isSelected: selectedStartTime != null,
//                                   accent: neonCyan,
//                                   onTap: () async {
//                                     final time = await showTimePicker(
//                                       context: context,
//                                       initialTime:
//                                           selectedStartTime ?? TimeOfDay.now(),
//                                       builder:
//                                           (ctx, child) => Theme(
//                                             data: Theme.of(ctx).copyWith(
//                                               colorScheme: ColorScheme.dark(
//                                                 primary: neonCyan,
//                                                 onPrimary: deepSpace,
//                                                 surface: cardBg,
//                                                 onSurface: glassWhite,
//                                               ),
//                                             ),
//                                             child: child!,
//                                           ),
//                                     );
//                                     if (time != null) {
//                                       setState(() => selectedStartTime = time);
//                                     }
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: _dialogPickerTile(
//                                   icon: Icons.access_time_filled_rounded,
//                                   value:
//                                       selectedEndTime != null
//                                           ? _formatTime(selectedEndTime!)
//                                           : null,
//                                   placeholder: 'end_time'.tr,
//                                   isSelected: selectedEndTime != null,
//                                   accent: neonCyan,
//                                   onTap: () async {
//                                     final time = await showTimePicker(
//                                       context: context,
//                                       initialTime:
//                                           selectedEndTime ?? TimeOfDay.now(),
//                                       builder:
//                                           (ctx, child) => Theme(
//                                             data: Theme.of(ctx).copyWith(
//                                               colorScheme: ColorScheme.dark(
//                                                 primary: neonCyan,
//                                                 onPrimary: deepSpace,
//                                                 surface: cardBg,
//                                                 onSurface: glassWhite,
//                                               ),
//                                             ),
//                                             child: child!,
//                                           ),
//                                     );
//                                     if (time != null) {
//                                       setState(() => selectedEndTime = time);
//                                     }
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   // Footer buttons
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () => Get.back(),
//                             child: Container(
//                               height: 48,
//                               decoration: BoxDecoration(
//                                 color: glassWhite.withOpacity(0.05),
//                                 borderRadius: BorderRadius.circular(12),
//                                 border: Border.all(
//                                   color: glassWhite.withOpacity(0.1),
//                                 ),
//                               ),
//                               child: Center(
//                                 child: Text(
//                                   'cancel'.tr,
//                                   style: _arabicAwareStyle(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w700,
//                                     color: glassWhite.withOpacity(0.6),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Obx(
//                             () =>
//                                 controller.isConvertingStatus.value
//                                     ? Container(
//                                       height: 48,
//                                       decoration: BoxDecoration(
//                                         color: neonCyan.withOpacity(0.12),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: const Center(
//                                         child: SizedBox(
//                                           width: 22,
//                                           height: 22,
//                                           child: CircularProgressIndicator(
//                                             strokeWidth: 2.5,
//                                             valueColor:
//                                                 AlwaysStoppedAnimation<Color>(
//                                                   neonCyan,
//                                                 ),
//                                           ),
//                                         ),
//                                       ),
//                                     )
//                                     : GestureDetector(
//                                       onTap: () {
//                                         if (!canSubmit) {
//                                           Get.snackbar(
//                                             'error'.tr,
//                                             'fill_all_fields'.tr,
//                                             snackPosition: SnackPosition.BOTTOM,
//                                             backgroundColor: Colors.red
//                                                 .withOpacity(0.85),
//                                             colorText: Colors.white,
//                                             borderRadius: 14,
//                                             margin: const EdgeInsets.all(16),
//                                           );
//                                           return;
//                                         }
//                                         final dateStr = DateFormat(
//                                           'yyyy-MM-dd',
//                                         ).format(selectedDate!);
//                                         final startStr = _formatTime(
//                                           selectedStartTime!,
//                                         );
//                                         final endStr = _formatTime(
//                                           selectedEndTime!,
//                                         );

//                                         controller
//                                             .convertToPendingPlayer(
//                                               bookingId: bookingId,
//                                               newDate: dateStr,
//                                               newStartTime: startStr,
//                                               newEndTime: endStr,
//                                             )
//                                             .then((success) {
//                                               if (success) Get.back();
//                                             });
//                                       },
//                                       child: Container(
//                                         height: 48,
//                                         decoration: BoxDecoration(
//                                           color:
//                                               canSubmit
//                                                   ? neonCyan
//                                                   : neonCyan.withOpacity(0.25),
//                                           borderRadius: BorderRadius.circular(
//                                             12,
//                                           ),
//                                           boxShadow:
//                                               canSubmit
//                                                   ? [
//                                                     BoxShadow(
//                                                       color: neonCyan
//                                                           .withOpacity(0.2),
//                                                       blurRadius: 10,
//                                                       spreadRadius: -2,
//                                                       offset: const Offset(
//                                                         0,
//                                                         4,
//                                                       ),
//                                                     ),
//                                                   ]
//                                                   : null,
//                                         ),
//                                         child: Center(
//                                           child: Text(
//                                             'convert'.tr,
//                                             style: _arabicAwareStyle(
//                                               fontSize: 14,
//                                               fontWeight: FontWeight.w900,
//                                               color:
//                                                   canSubmit
//                                                       ? deepSpace
//                                                       : deepSpace.withOpacity(
//                                                         0.4,
//                                                       ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _dialogLabel(String text) {
//     return Text(
//       text.toUpperCase(),
//       style: _arabicAwareStyle(
//         fontSize: 11,
//         fontWeight: FontWeight.w800,
//         letterSpacing: 1.2,
//         color: glassWhite.withOpacity(0.35),
//       ),
//     );
//   }

//   Widget _dialogPickerTile({
//     required IconData icon,
//     required String? value,
//     required String placeholder,
//     required bool isSelected,
//     required Color accent,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       behavior: HitTestBehavior.opaque,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//         decoration: BoxDecoration(
//           color:
//               isSelected
//                   ? accent.withOpacity(0.08)
//                   : glassWhite.withOpacity(0.04),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color:
//                 isSelected
//                     ? accent.withOpacity(0.35)
//                     : glassWhite.withOpacity(0.1),
//             width: 1.5,
//           ),
//         ),
//         child: Row(
//           children: [
//             Icon(
//               icon,
//               size: 18,
//               color: isSelected ? accent : glassWhite.withOpacity(0.35),
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Text(
//                 value ?? placeholder,
//                 style: _arabicAwareStyle(
//                   fontSize: 14,
//                   fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
//                   color: isSelected ? glassWhite : glassWhite.withOpacity(0.35),
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             if (isSelected)
//               Icon(Icons.check_circle_rounded, color: accent, size: 16),
//           ],
//         ),
//       ),
//     );
//   }

//   String _formatTime(TimeOfDay t) {
//     final h = t.hour.toString().padLeft(2, '0');
//     final m = t.minute.toString().padLeft(2, '0');
//     return '$h:$m:00';
//   }

//   // ── SIMPLE STATUS CONVERT DIALOG ──────────────────────────────────────────

//   // void _showConfirmConvertDialog({
//   //   required String bookingId,
//   //   required int status,
//   //   required String label,
//   // }) {
//   //   Get.dialog(
//   //     AlertDialog(
//   //       backgroundColor: cardBg,
//   //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//   //       title: Row(
//   //         children: [
//   //           Container(
//   //             padding: const EdgeInsets.all(8),
//   //             decoration: BoxDecoration(
//   //               color: neonOrange.withOpacity(0.12),
//   //               shape: BoxShape.circle,
//   //             ),
//   //             child: Icon(
//   //               Icons.swap_horiz_rounded,
//   //               color: neonOrange,
//   //               size: 20,
//   //             ),
//   //           ),
//   //           const SizedBox(width: 12),
//   //           Expanded(
//   //             child: Text(
//   //               '${'convert_to'.tr} $label',
//   //               style: _arabicAwareStyle(
//   //                 fontSize: 16,
//   //                 fontWeight: FontWeight.w800,
//   //                 color: glassWhite,
//   //               ),
//   //             ),
//   //           ),
//   //         ],
//   //       ),
//   //       content: Text(
//   //         'confirm_status_change'.tr,
//   //         style: _arabicAwareStyle(
//   //           fontSize: 14,
//   //           color: glassWhite.withOpacity(0.6),
//   //         ),
//   //       ),
//   //       actions: [
//   //         TextButton(
//   //           onPressed: () => Get.back(),
//   //           child: Text(
//   //             'cancel'.tr,
//   //             style: _arabicAwareStyle(
//   //               fontSize: 14,
//   //               color: glassWhite.withOpacity(0.5),
//   //             ),
//   //           ),
//   //         ),
//   //         Obx(
//   //           () =>
//   //               controller.isConvertingStatus.value
//   //                   ? Container(
//   //                     width: 24,
//   //                     height: 24,
//   //                     margin: const EdgeInsetsDirectional.only(end: 16),
//   //                     child: const CircularProgressIndicator(
//   //                       color: neonOrange,
//   //                       strokeWidth: 2,
//   //                     ),
//   //                   )
//   //                   : ElevatedButton(
//   //                     onPressed: () {
//   //                       controller
//   //                           .convertBookingStatus(
//   //                             bookingId: bookingId,
//   //                             status: status,
//   //                           )
//   //                           .then((success) {
//   //                             if (success) Get.back();
//   //                           });
//   //                     },
//   //                     style: ElevatedButton.styleFrom(
//   //                       backgroundColor: neonOrange,
//   //                       foregroundColor: deepSpace,
//   //                       shape: RoundedRectangleBorder(
//   //                         borderRadius: BorderRadius.circular(10),
//   //                       ),
//   //                     ),
//   //                     child: Text(
//   //                       'confirm'.tr,
//   //                       style: _arabicAwareStyle(
//   //                         fontSize: 14,
//   //                         fontWeight: FontWeight.w700,
//   //                       ),
//   //                     ),
//   //                   ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }

//   void _showConfirmConvertDialog({
//     required String bookingId,
//     required int status,
//     required String label,
//   }) {
//     final upper = label.toUpperCase();
//     final Color accentColor;
//     if (upper.contains('CANCEL') || upper.contains('REJECT')) {
//       accentColor = Colors.red.shade400;
//     } else if (upper.contains('COMPLET') || upper.contains('CONFIRM')) {
//       accentColor = neonGreen;
//     } else if (upper.contains('PENDING')) {
//       accentColor = neonOrange;
//     } else {
//       accentColor = neonCyan;
//     }

//     final iconData =
//         (upper.contains('CANCEL') || upper.contains('REJECT'))
//             ? Icons.warning_amber_rounded
//             : Icons.swap_horiz_rounded;

//     Get.dialog(
//       Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
//         child: Container(
//           constraints: const BoxConstraints(maxWidth: 400),
//           decoration: BoxDecoration(
//             color: cardBg,
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(color: accentColor.withOpacity(0.25), width: 1),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Header
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
//                 decoration: BoxDecoration(
//                   color: accentColor.withOpacity(0.07),
//                   borderRadius: const BorderRadius.vertical(
//                     top: Radius.circular(24),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       width: 64,
//                       height: 64,
//                       decoration: BoxDecoration(
//                         color: accentColor.withOpacity(0.12),
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: accentColor.withOpacity(0.35),
//                           width: 2,
//                         ),
//                       ),
//                       child: Icon(iconData, color: accentColor, size: 30),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'change_status'.tr.toUpperCase(),
//                       style: _arabicAwareStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: 1.2,
//                         color: glassWhite.withOpacity(0.45),
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       label,
//                       textAlign: TextAlign.center,
//                       style: _arabicAwareStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w900,
//                         color: glassWhite,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // Body
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 14,
//                       ),
//                       decoration: BoxDecoration(
//                         color: glassWhite.withOpacity(0.03),
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(color: glassWhite.withOpacity(0.08)),
//                       ),
//                       child: Text(
//                         'confirm_status_change'.tr,
//                         textAlign: TextAlign.center,
//                         style: _arabicAwareStyle(
//                           fontSize: 14,
//                           height: 1.5,
//                           color: glassWhite.withOpacity(0.6),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),

//                     // Buttons
//                     Row(
//                       children: [
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () => Get.back(),
//                             child: Container(
//                               height: 48,
//                               decoration: BoxDecoration(
//                                 color: glassWhite.withOpacity(0.05),
//                                 borderRadius: BorderRadius.circular(12),
//                                 border: Border.all(
//                                   color: glassWhite.withOpacity(0.12),
//                                 ),
//                               ),
//                               child: Center(
//                                 child: Text(
//                                   'cancel'.tr,
//                                   style: _arabicAwareStyle(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w700,
//                                     color: glassWhite.withOpacity(0.65),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Obx(
//                             () =>
//                                 controller.isConvertingStatus.value
//                                     ? Container(
//                                       height: 48,
//                                       decoration: BoxDecoration(
//                                         color: accentColor.withOpacity(0.15),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: Center(
//                                         child: SizedBox(
//                                           width: 22,
//                                           height: 22,
//                                           child: CircularProgressIndicator(
//                                             strokeWidth: 2.5,
//                                             valueColor:
//                                                 AlwaysStoppedAnimation<Color>(
//                                                   accentColor,
//                                                 ),
//                                           ),
//                                         ),
//                                       ),
//                                     )
//                                     : GestureDetector(
//                                       onTap: () {
//                                         controller
//                                             .convertBookingStatus(
//                                               bookingId: bookingId,
//                                               status: status,
//                                             )
//                                             .then((success) {
//                                               if (success) Get.back();
//                                             });
//                                       },
//                                       child: Container(
//                                         height: 48,
//                                         decoration: BoxDecoration(
//                                           color: accentColor,
//                                           borderRadius: BorderRadius.circular(
//                                             12,
//                                           ),
//                                           boxShadow: [
//                                             BoxShadow(
//                                               color: accentColor.withOpacity(
//                                                 0.25,
//                                               ),
//                                               blurRadius: 10,
//                                               spreadRadius: -2,
//                                               offset: const Offset(0, 4),
//                                             ),
//                                           ],
//                                         ),
//                                         child: Center(
//                                           child: Text(
//                                             'confirm'.tr,
//                                             style: _arabicAwareStyle(
//                                               fontSize: 14,
//                                               fontWeight: FontWeight.w900,
//                                               color: deepSpace,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── CARDS ─────────────────────────────────────────────────────────────────

//   Widget _buildStatusHeader(BookingModel b) {
//     final statusColor = _statusColor(b.statusDisplay);
//     final shortId =
//         b.id.length > 8
//             ? b.id.substring(0, 8).toUpperCase()
//             : b.id.toUpperCase();

//     return _card(
//           accentColor: statusColor,
//           child: Row(
//             children: [
//               Container(
//                 width: 58,
//                 height: 58,
//                 decoration: BoxDecoration(
//                   color: statusColor.withOpacity(0.12),
//                   shape: BoxShape.circle,
//                   border: Border.all(
//                     color: statusColor.withOpacity(0.45),
//                     width: 1.5,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: statusColor.withOpacity(0.3),
//                       blurRadius: 18,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   _statusIcon(b.statusDisplay),
//                   color: statusColor,
//                   size: 28,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       b.statusDisplay.toUpperCase(),
//                       style: _arabicAwareStyle(
//                         fontSize: 17,
//                         fontWeight: FontWeight.w900,
//                         letterSpacing: 1.5,
//                         color: statusColor,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       'ID: $shortId',
//                       style: _arabicAwareStyle(
//                         fontSize: 11,
//                         color: glassWhite.withOpacity(0.3),
//                       ).copyWith(fontFamily: 'monospace'),
//                     ),
//                     if (b.createdAt != null) ...[
//                       const SizedBox(height: 3),
//                       Text(
//                         _fmtDateTime(b.createdAt!),
//                         style: _arabicAwareStyle(
//                           fontSize: 11,
//                           color: glassWhite.withOpacity(0.28),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, curve: Curves.easeOutQuart);
//   }

//   Widget _buildTimeCard(BookingModel b) {
//     return _card(
//           accentColor: neonCyan,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 icon: Icons.access_time_filled,
//                 color: neonCyan,
//                 title: 'time'.tr,
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _chip(
//                       Icons.calendar_today_rounded,
//                       'date'.tr,
//                       b.date,
//                       neonCyan,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _chip(
//                       Icons.timelapse_rounded,
//                       'duration'.tr,
//                       _duration(b.startTime, b.endTime),
//                       neonGreen,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 14,
//                 ),
//                 decoration: BoxDecoration(
//                   color: glassWhite.withOpacity(0.04),
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(color: glassWhite.withOpacity(0.08)),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceAround,
//                   children: [
//                     _timeCol('start'.tr, b.startTime.substring(0, 5), neonCyan),
//                     Container(
//                       width: 1,
//                       height: 38,
//                       color: glassWhite.withOpacity(0.1),
//                     ),
//                     _timeCol('end'.tr, b.endTime.substring(0, 5), neonGreen),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 60.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 60.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildCustomerCard(BookingModel b) {
//     final name = b.fullName ?? b.playerName;
//     final hasName = name != null && name.isNotEmpty;
//     final hasPhone = b.phone != null && b.phone!.isNotEmpty;

//     return _card(
//           accentColor: neonGreen,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 icon: Icons.person_rounded,
//                 color: neonGreen,
//                 title: 'customer'.tr,
//               ),
//               const SizedBox(height: 14),
//               if (!hasName && !hasPhone)
//                 Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 8),
//                   child: Text(
//                     'no_customer_info'.tr,
//                     style: _arabicAwareStyle(
//                       fontSize: 14,
//                       color: glassWhite.withOpacity(0.35),
//                     ).copyWith(fontStyle: FontStyle.italic),
//                   ),
//                 ),
//               if (hasName)
//                 _infoRow(
//                   icon: Icons.badge_outlined,
//                   label: 'name'.tr,
//                   value: name!,
//                 ),
//               if (hasName && hasPhone) const SizedBox(height: 10),
//               if (hasPhone)
//                 _infoRow(
//                   icon: Icons.phone_outlined,
//                   label: 'phone'.tr,
//                   value: b.phone!,
//                   isAction: true,
//                   onTap: () => HapticFeedback.lightImpact(),
//                 ),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 120.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 120.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildPitchCard(BookingModel b) {
//     return _card(
//           accentColor: neonCyan,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 icon: Icons.sports_soccer_rounded,
//                 color: neonCyan,
//                 title: 'pitch'.tr,
//               ),
//               const SizedBox(height: 14),
//               _infoRow(
//                 icon: Icons.stadium_outlined,
//                 label: 'pitch_name'.tr,
//                 value: b.pitchName ?? '-',
//               ),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 180.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 180.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildPaymentCard(BookingModel b) {
//     final payColor = _paymentColor(b.paymentStatus);
//     final totalPrice =
//         double.tryParse(
//           (b.finalPrice ?? b.price).replaceAll(RegExp(r'[^\d.]'), ''),
//         ) ??
//         0.0;
//     final amountDue = b.finalPriceWithDeposit ?? totalPrice;
//     final amountPaid = totalPrice - amountDue;

//     return _card(
//           accentColor: payColor,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 icon: Icons.payments_rounded,
//                 color: payColor,
//                 title: 'payment'.tr,
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'total_amount'.tr.toUpperCase(),
//                           style: _arabicAwareStyle(
//                             fontSize: 10,
//                             fontWeight: FontWeight.w700,
//                             letterSpacing: 1,
//                             color: glassWhite.withOpacity(0.35),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               '\$',
//                               style: _arabicAwareStyle(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.w700,
//                                 color: neonGreen.withOpacity(0.8),
//                               ),
//                             ),
//                             const SizedBox(width: 3),
//                             Flexible(
//                               child: Text(
//                                 totalPrice.toStringAsFixed(2),
//                                 style: _arabicAwareStyle(
//                                   fontSize: 32,
//                                   fontWeight: FontWeight.w900,
//                                   height: 1.0,
//                                   color: glassWhite,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: payColor.withOpacity(0.12),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: payColor.withOpacity(0.4)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           _paymentIcon(b.paymentStatus),
//                           color: payColor,
//                           size: 14,
//                         ),
//                         const SizedBox(width: 6),
//                         Text(
//                           (b.paymentStatus ?? 'pending').toUpperCase(),
//                           style: _arabicAwareStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w800,
//                             letterSpacing: 0.8,
//                             color: payColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               if (amountPaid > 0) ...[
//                 const SizedBox(height: 12),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 10,
//                   ),
//                   decoration: BoxDecoration(
//                     color: glassWhite.withOpacity(0.03),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: glassWhite.withOpacity(0.08)),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'amount_paid'.tr,
//                         style: _arabicAwareStyle(
//                           fontSize: 12,
//                           color: glassWhite.withOpacity(0.5),
//                         ),
//                       ),
//                       Text(
//                         '\$${amountPaid.toStringAsFixed(2)}',
//                         style: _arabicAwareStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w800,
//                           color: neonGreen,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//               if (amountDue > 0 && amountDue < totalPrice) ...[
//                 const SizedBox(height: 8),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 10,
//                   ),
//                   decoration: BoxDecoration(
//                     color: payColor.withOpacity(0.06),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: payColor.withOpacity(0.25)),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'amount_due'.tr,
//                         style: _arabicAwareStyle(
//                           fontSize: 12,
//                           color: glassWhite.withOpacity(0.6),
//                         ),
//                       ),
//                       Text(
//                         '\$${amountDue.toStringAsFixed(2)}',
//                         style: _arabicAwareStyle(
//                           fontSize: 15,
//                           fontWeight: FontWeight.w900,
//                           color: payColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 240.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 240.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildEquipmentCard(BookingModel b) {
//     return _card(
//           accentColor: neonOrange,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   _sectionHeader(
//                     icon: Icons.sports_handball_rounded,
//                     color: neonOrange,
//                     title: 'equipment'.tr,
//                   ),
//                   const Spacer(),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: neonOrange.withOpacity(0.12),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: neonOrange.withOpacity(0.3)),
//                     ),
//                     child: Text(
//                       '${b.totalEquipmentQuantity} ${'items'.tr}',
//                       style: _arabicAwareStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w700,
//                         color: neonOrange,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               ...b.equipments.map((eq) => _buildEquipmentRow(eq)),
//               if (b.totalEquipmentPrice > 0) ...[
//                 const SizedBox(height: 10),
//                 Divider(color: glassWhite.withOpacity(0.07), height: 1),
//                 const SizedBox(height: 10),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'equipment_total'.tr.toUpperCase(),
//                       style: _arabicAwareStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w700,
//                         letterSpacing: 1,
//                         color: glassWhite.withOpacity(0.38),
//                       ),
//                     ),
//                     Text(
//                       '\$${b.totalEquipmentPrice.toStringAsFixed(2)}',
//                       style: _arabicAwareStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w900,
//                         color: neonOrange,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 300.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 300.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildEquipmentRow(BookingEquipmentItem eq) {
//     final rowTotal = eq.price;

//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         children: [
//           Container(
//             width: 52,
//             height: 52,
//             clipBehavior: Clip.hardEdge,
//             decoration: BoxDecoration(
//               color: glassWhite.withOpacity(0.05),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: glassWhite.withOpacity(0.08)),
//             ),
//             child:
//                 eq.image != null && eq.image!.trim().isNotEmpty
//                     ? Image.network(
//                       eq.image!.trim(),
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, __, ___) => _eqPlaceholder(),
//                     )
//                     : _eqPlaceholder(),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   eq.name ?? '-',
//                   style: _arabicAwareStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w700,
//                     color: glassWhite,
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: neonOrange.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: neonOrange.withOpacity(0.25)),
//                       ),
//                       child: Text(
//                         'x${eq.quantity}',
//                         style: _arabicAwareStyle(
//                           fontSize: 11,
//                           fontWeight: FontWeight.w700,
//                           color: neonOrange,
//                         ),
//                       ),
//                     ),
//                     if (eq.price != null && eq.quantity > 0) ...[
//                       const SizedBox(width: 8),
//                       Text(
//                         '\$${(eq.price! / eq.quantity).toStringAsFixed(2)} / ${'each'.tr}',
//                         style: _arabicAwareStyle(
//                           fontSize: 11,
//                           color: glassWhite.withOpacity(0.4),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           if (rowTotal != null)
//             Text(
//               '\$${rowTotal.toStringAsFixed(2)}',
//               style: _arabicAwareStyle(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w900,
//                 color: neonGreen,
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPriceBreakdown(BookingModel b) {
//     final pitchPrice =
//         double.tryParse(b.price.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
//     final equipmentTotal = b.totalEquipmentPrice;
//     final finalPriceNum =
//         double.tryParse(
//           (b.finalPrice ?? b.price).replaceAll(RegExp(r'[^\d.]'), ''),
//         ) ??
//         (pitchPrice + equipmentTotal);
//     final amountDue = b.finalPriceWithDeposit ?? finalPriceNum;
//     final amountPaid = finalPriceNum - amountDue;

//     return _card(
//           accentColor: neonGreen,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 icon: Icons.receipt_long_rounded,
//                 color: neonGreen,
//                 title: 'invoice'.tr,
//               ),
//               const SizedBox(height: 14),
//               _breakdownRow('field_rental'.tr, pitchPrice, isBold: false),
//               if (b.equipments.isNotEmpty) ...[
//                 const SizedBox(height: 8),
//                 _breakdownRow(
//                   'equipment'.tr,
//                   equipmentTotal,
//                   isBold: false,
//                   isSubItem: true,
//                 ),
//               ],
//               Container(
//                 margin: const EdgeInsets.symmetric(vertical: 12),
//                 height: 1,
//                 color: glassWhite.withOpacity(0.1),
//               ),
//               _breakdownRow(
//                 'total'.tr,
//                 finalPriceNum,
//                 isBold: true,
//                 color: glassWhite,
//               ),
//               if (amountPaid > 0) ...[
//                 const SizedBox(height: 8),
//                 _breakdownRow(
//                   'amount_paid'.tr,
//                   amountPaid,
//                   isBold: false,
//                   color: neonGreen,
//                 ),
//               ],
//               if (amountDue > 0 && amountDue < finalPriceNum) ...[
//                 const SizedBox(height: 8),
//                 _breakdownRow(
//                   'amount_due'.tr,
//                   amountDue,
//                   isBold: true,
//                   color: neonOrange,
//                 ),
//               ],
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 320.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 320.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _breakdownRow(
//     String label,
//     double amount, {
//     bool isBold = false,
//     bool isSubItem = false,
//     Color? color,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             isSubItem ? '  • $label' : label,
//             style: _arabicAwareStyle(
//               fontSize: isBold ? 16 : 14,
//               fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
//               color:
//                   color ?? (isBold ? glassWhite : glassWhite.withOpacity(0.7)),
//             ),
//           ),
//           Text(
//             '\$${amount.toStringAsFixed(2)}',
//             style: TextStyle(
//               color: color ?? (isBold ? neonGreen : glassWhite),
//               fontSize: isBold ? 20 : 15,
//               fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
//               fontFeatures: const [FontFeature.tabularFigures()],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _eqPlaceholder() => Center(
//     child: Icon(
//       Icons.sports_handball_rounded,
//       color: glassWhite.withOpacity(0.2),
//       size: 22,
//     ),
//   );

//   Widget _buildNoteCard(String note) {
//     return _card(
//           accentColor: Colors.amber,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 icon: Icons.sticky_note_2_outlined,
//                 color: Colors.amber,
//                 title: 'note'.tr,
//               ),
//               const SizedBox(height: 12),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: Colors.amber.withOpacity(0.05),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.amber.withOpacity(0.2)),
//                 ),
//                 child: Text(
//                   note,
//                   style: _arabicAwareStyle(
//                     fontSize: 14,
//                     color: glassWhite.withOpacity(0.85),
//                   ).copyWith(fontStyle: FontStyle.italic),
//                 ),
//               ),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 360.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 360.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildActionButtons(BookingModel b) {
//     return Row(
//           children: [
//             Expanded(
//               child: _actionBtn(
//                 label: 'edit'.tr,
//                 icon: Icons.edit_rounded,
//                 gradient: const [neonCyan, Color(0xFF00B8D9)],
//                 onTap: () {
//                   HapticFeedback.mediumImpact();
//                   final transitions = controller.getTransitionsForStatus(
//                     b.statusDisplay,
//                   );
//                   if (transitions.isEmpty) {
//                     Get.snackbar(
//                       'error'.tr,
//                       'no_status_transitions'.tr,
//                       snackPosition: SnackPosition.BOTTOM,
//                       backgroundColor: Colors.red.withOpacity(0.85),
//                       colorText: Colors.white,
//                       borderRadius: 14,
//                       margin: const EdgeInsets.all(16),
//                     );
//                     return;
//                   }
//                   _showStatusPickerBottomSheet(b);
//                 },
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: _actionBtn(
//                 label: 'cancel'.tr,
//                 icon: Icons.cancel_rounded,
//                 gradient: [Colors.red.shade400, Colors.red.shade700],
//                 onTap: () {
//                   HapticFeedback.heavyImpact();
//                   _showCancelDialog();
//                 },
//               ),
//             ),
//           ],
//         )
//         .animate()
//         .fadeIn(delay: 420.ms, duration: 500.ms)
//         .slideY(begin: 0.15, end: 0, delay: 420.ms, curve: Curves.easeOutQuart);
//   }

//   void _showStatusPickerBottomSheet(BookingModel b) {
//     final transitions = controller.getTransitionsForStatus(b.statusDisplay);

//     Get.bottomSheet(
//       Container(
//         decoration: BoxDecoration(
//           color: cardBg,
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//           border: Border(top: BorderSide(color: neonCyan.withOpacity(0.3))),
//           boxShadow: [
//             BoxShadow(
//               color: neonCyan.withOpacity(0.1),
//               blurRadius: 30,
//               spreadRadius: -5,
//             ),
//           ],
//         ),
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsetsDirectional.only(
//               start: 20,
//               end: 20,
//               top: 20,
//               bottom: 30,
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: Container(
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: glassWhite.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: neonCyan.withOpacity(0.12),
//                         shape: BoxShape.circle,
//                       ),
//                       child: const Icon(
//                         Icons.swap_horiz_rounded,
//                         color: neonCyan,
//                         size: 22,
//                       ),
//                     ),
//                     const SizedBox(width: 14),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'change_status'.tr,
//                             style: _arabicAwareStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w900,
//                               color: glassWhite,
//                             ),
//                           ),
//                           const SizedBox(height: 2),
//                           Text(
//                             '${'current'.tr}: ${b.statusDisplay}',
//                             style: _arabicAwareStyle(
//                               fontSize: 12,
//                               color: glassWhite.withOpacity(0.4),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
//                 ...transitions.map(
//                   (t) => _buildBottomSheetTransitionTile(b, t),
//                 ),
//                 const SizedBox(height: 10),
//               ],
//             ),
//           ),
//         ),
//       ),
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//     );
//   }

//   Widget _buildBottomSheetTransitionTile(
//     BookingModel b,
//     Map<String, dynamic> transition,
//   ) {
//     final label = transition['label'] as String;
//     final value = transition['value'] as int;
//     final isPendingPlayer = label == 'PENDING_PLAYER';

//     Color tileColor;
//     if (label.contains('CANCEL') || label.contains('REJECT')) {
//       tileColor = Colors.red.shade400;
//     } else if (label.contains('COMPLET') || label.contains('CONFIRM')) {
//       tileColor = neonGreen;
//     } else if (label.contains('PENDING')) {
//       tileColor = neonOrange;
//     } else {
//       tileColor = neonCyan;
//     }

//     return Semantics(
//       button: true,
//       label: '${'convert_to'.tr} $label',
//       child: GestureDetector(
//         onTap: () {
//           HapticFeedback.mediumImpact();
//           Get.back();
//           if (isPendingPlayer) {
//             _showPendingPlayerDialog(b.id);
//           } else {
//             _showConfirmConvertDialog(
//               bookingId: b.id,
//               status: value,
//               label: label,
//             );
//           }
//         },
//         child: Container(
//           margin: const EdgeInsets.only(bottom: 10),
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//           decoration: BoxDecoration(
//             color: glassWhite.withOpacity(0.04),
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(color: tileColor.withOpacity(0.25)),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   color: tileColor.withOpacity(0.12),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   isPendingPlayer
//                       ? Icons.person_add_rounded
//                       : Icons.swap_horiz_rounded,
//                   color: tileColor,
//                   size: 20,
//                 ),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       label,
//                       style: _arabicAwareStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w700,
//                         color: glassWhite,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       isPendingPlayer
//                           ? 'requires_new_time_slot'.tr
//                           : 'tap_to_convert'.tr,
//                       style: _arabicAwareStyle(
//                         fontSize: 11,
//                         color: glassWhite.withOpacity(0.4),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Icon(
//                 isArabic
//                     ? Icons.chevron_left_rounded
//                     : Icons.chevron_right_rounded,
//                 color: tileColor.withOpacity(0.6),
//                 size: 22,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _card({required Widget child, required Color accentColor}) {
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: cardBg,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: accentColor.withOpacity(0.18), width: 1),
//         boxShadow: [
//           BoxShadow(
//             color: accentColor.withOpacity(0.06),
//             blurRadius: 24,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: child,
//     );
//   }

//   Widget _sectionHeader({
//     required IconData icon,
//     required Color color,
//     required String title,
//   }) {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(7),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.12),
//             borderRadius: BorderRadius.circular(9),
//           ),
//           child: Icon(icon, color: color, size: 16),
//         ),
//         const SizedBox(width: 10),
//         Text(
//           title.toUpperCase(),
//           style: _arabicAwareStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w900,
//             letterSpacing: 1.5,
//             color: glassWhite.withOpacity(0.5),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _chip(IconData icon, String label, String value, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.25)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(icon, color: color, size: 12),
//               const SizedBox(width: 5),
//               Text(
//                 label.toUpperCase(),
//                 style: _arabicAwareStyle(
//                   fontSize: 9,
//                   fontWeight: FontWeight.w700,
//                   color: color,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: _arabicAwareStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w700,
//               color: glassWhite,
//             ),
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _timeCol(String label, String time, Color color) {
//     return Column(
//       children: [
//         Text(
//           label.toUpperCase(),
//           style: _arabicAwareStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.w700,
//             letterSpacing: 1,
//             color: glassWhite.withOpacity(0.35),
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.12),
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: color.withOpacity(0.35)),
//             boxShadow: [
//               BoxShadow(
//                 color: color.withOpacity(0.15),
//                 blurRadius: 10,
//                 spreadRadius: -2,
//               ),
//             ],
//           ),
//           child: Text(
//             time,
//             style: _arabicAwareStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.w900,
//               color: color,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _infoRow({
//     required IconData icon,
//     required String label,
//     required String value,
//     bool isAction = false,
//     VoidCallback? onTap,
//   }) {
//     final row = Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(7),
//           decoration: BoxDecoration(
//             color: glassWhite.withOpacity(0.05),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(icon, color: glassWhite.withOpacity(0.5), size: 16),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label.toUpperCase(),
//                 style: _arabicAwareStyle(
//                   fontSize: 9,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 1,
//                   color: glassWhite.withOpacity(0.35),
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 value,
//                 style: _arabicAwareStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: glassWhite,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (isAction)
//           Icon(
//             isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
//             color: glassWhite.withOpacity(0.25),
//             size: 18,
//           ),
//       ],
//     );

//     if (isAction && onTap != null) {
//       return Semantics(
//         button: true,
//         label: label,
//         child: GestureDetector(
//           onTap: onTap,
//           behavior: HitTestBehavior.opaque,
//           child: row,
//         ),
//       );
//     }
//     return row;
//   }

//   Widget _actionBtn({
//     required String label,
//     required IconData icon,
//     required List<Color> gradient,
//     required VoidCallback onTap,
//   }) {
//     return Semantics(
//       button: true,
//       label: label,
//       child: Container(
//         height: 50,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(14),
//           gradient: LinearGradient(colors: gradient),
//           boxShadow: [
//             BoxShadow(
//               color: gradient[0].withOpacity(0.35),
//               blurRadius: 18,
//               spreadRadius: -4,
//               offset: const Offset(0, 6),
//             ),
//           ],
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             borderRadius: BorderRadius.circular(14),
//             onTap: onTap,
//             splashColor: glassWhite.withOpacity(0.2),
//             child: Center(
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(icon, color: deepSpace, size: 17),
//                   const SizedBox(width: 7),
//                   Text(
//                     label.toUpperCase(),
//                     style: _arabicAwareStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w900,
//                       letterSpacing: 0.8,
//                       color: deepSpace,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _showCancelDialog() {
//     Get.dialog(
//       AlertDialog(
//         backgroundColor: const Color(0xFF0D0D18),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Row(
//           children: [
//             Icon(Icons.warning_rounded, color: Colors.red.shade400, size: 22),
//             const SizedBox(width: 10),
//             Text(
//               'cancel_booking'.tr,
//               style: _arabicAwareStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w800,
//                 color: glassWhite,
//               ),
//             ),
//           ],
//         ),
//         content: Text(
//           'cancel_confirm'.tr,
//           style: _arabicAwareStyle(
//             fontSize: 14,
//             color: glassWhite.withOpacity(0.6),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: Text(
//               'no'.tr,
//               style: _arabicAwareStyle(
//                 fontSize: 14,
//                 color: glassWhite.withOpacity(0.5),
//               ),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () => Get.back(),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red.shade500,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: Text(
//               'yes_cancel'.tr,
//               style: _arabicAwareStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Color _statusColor(String s) {
//     final l = s.toLowerCase();
//     if (l.contains('complet') || l.contains('confirm')) return neonGreen;
//     if (l.contains('pending')) return Colors.orange;
//     if (l.contains('cancel')) return Colors.red;
//     return neonCyan;
//   }

//   IconData _statusIcon(String s) {
//     final l = s.toLowerCase();
//     if (l.contains('complet') || l.contains('confirm'))
//       return Icons.check_circle_rounded;
//     if (l.contains('pending')) return Icons.pending_rounded;
//     if (l.contains('cancel')) return Icons.cancel_rounded;
//     return Icons.schedule_rounded;
//   }

//   Color _paymentColor(String? s) {
//     final l = (s ?? '').toLowerCase();
//     if (l.contains('paid') || l.contains('complet')) return neonGreen;
//     if (l.contains('partial')) return Colors.orange;
//     if (l.contains('unknown')) return Colors.orange.shade300;
//     return Colors.red.shade400;
//   }

//   IconData _paymentIcon(String? s) {
//     final l = (s ?? '').toLowerCase();
//     if (l.contains('paid') || l.contains('complet'))
//       return Icons.check_circle_rounded;
//     if (l.contains('partial')) return Icons.timelapse_rounded;
//     return Icons.pending_rounded;
//   }

//   String _duration(String start, String end) {
//     try {
//       final sp = start.split(':');
//       final ep = end.split(':');
//       var diff =
//           int.parse(ep[0]) * 60 +
//           int.parse(ep[1]) -
//           int.parse(sp[0]) * 60 -
//           int.parse(sp[1]);
//       if (diff < 0) diff += 1440;
//       final h = diff ~/ 60;
//       final m = diff % 60;
//       if (h > 0 && m > 0) {
//         return '$h ${'hours_unit'.tr} $m ${'minutes_unit'.tr}';
//       } else if (h > 0) {
//         return '$h ${'hours_unit'.tr}';
//       } else {
//         return '$m ${'minutes_unit'.tr}';
//       }
//     } catch (_) {
//       return '-';
//     }
//   }

//   String _fmtDateTime(String raw) {
//     try {
//       final dt = DateTime.parse(raw).toLocal();
//       return '${dt.year}-${_p(dt.month)}-${_p(dt.day)}  ${_p(dt.hour)}:${_p(dt.minute)}';
//     } catch (_) {
//       return raw;
//     }
//   }

//   String _p(int n) => n.toString().padLeft(2, '0');
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../controller/booking_controller.dart';
import '../model/booking_model.dart';

class BookingDetailPage extends StatefulWidget {
  final String id;
  const BookingDetailPage({super.key, required this.id});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage>
    with SingleTickerProviderStateMixin {
  final BookingController controller = Get.find();
  late AnimationController _pulseController;

  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonOrange = Color(0xFFFF9F43);
  static const Color deepSpace = Color(0xFF050508);
  static const Color cardBg = Color(0xFF0D0D18);
  static const Color glassWhite = Colors.white;

  bool get isArabic => Get.locale?.languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    Future.microtask(() async {
      await controller.fetchBookingDetail(widget.id);
      await controller.fetchStatusTransitions();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  TextStyle _arabicAwareStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
    double letterSpacing = 0.5,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: isArabic ? 'Cairo' : null,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? (isArabic ? 1.6 : 1.5),
      letterSpacing: isArabic ? 0.0 : letterSpacing,
      color: color ?? Colors.white,
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _displayLabel(String label) => label.replaceAll('_', ' ');

  String _normalizeStatus(String s) =>
      s.toLowerCase().replaceAll('_', '').replaceAll(' ', '');

  Color _statusColor(String s) {
    final n = _normalizeStatus(s);
    if (n.contains('مكتمل') ||
        n.contains('مؤكد') ||
        n.contains('complet') ||
        n.contains('confirm'))
      return neonGreen;
    if (n.contains('بانتظار') || n.contains('معلق') || n.contains('pending'))
      return Colors.orange;
    if (n.contains('ملغى') ||
        n.contains('ملغي') ||
        n.contains('cancel') ||
        n.contains('مرفوض') ||
        n.contains('reject'))
      return Colors.red;
    if (n.contains('مشكلة') ||
        n.contains('متغيب') ||
        n.contains('disput') ||
        n.contains('noshow'))
      return neonOrange;
    return neonCyan;
  }

  IconData _statusIcon(String s) {
    final n = _normalizeStatus(s);
    if (n.contains('مكتمل') ||
        n.contains('مؤكد') ||
        n.contains('complet') ||
        n.contains('confirm'))
      return Icons.check_circle_rounded;
    if (n.contains('بانتظار') || n.contains('معلق') || n.contains('pending'))
      return Icons.pending_rounded;
    if (n.contains('ملغى') || n.contains('ملغي') || n.contains('cancel'))
      return Icons.cancel_rounded;
    if (n.contains('مرفوض') || n.contains('reject')) return Icons.block_rounded;
    return Icons.schedule_rounded;
  }

  Color _paymentColor(String? s) {
    final l = (s ?? '').toLowerCase();
    if (l.contains('paid') || l.contains('complet') || l.contains('مدفوع'))
      return neonGreen;
    if (l.contains('partial') || l.contains('جزئي')) return Colors.orange;
    if (l.contains('unknown') || l.contains('غيرمعروف'))
      return Colors.orange.shade300;
    return Colors.red.shade400;
  }

  IconData _paymentIcon(String? s) {
    final l = (s ?? '').toLowerCase();
    if (l.contains('paid') || l.contains('complet') || l.contains('مدفوع'))
      return Icons.check_circle_rounded;
    if (l.contains('partial') || l.contains('جزئي'))
      return Icons.timelapse_rounded;
    return Icons.pending_rounded;
  }

  Color _getTransitionColor(int value) {
    if (value == 5 || value == 6) return Colors.red.shade400; // ملغى / مرفوض
    if (value == 4) return neonGreen; // مكتمل
    if (value == 8 || value == 7 || value == 11)
      return neonOrange; // مشكلة / متغيب / بانتظار الدفع
    return neonCyan; // default (includes value 2 but that has its own dialog)
  }

  IconData _getTransitionIcon(int value) {
    if (value == 5 || value == 6) return Icons.warning_amber_rounded;
    if (value == 4) return Icons.check_circle_rounded;
    return Icons.swap_horiz_rounded;
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: deepSpace,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: deepSpace,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _buildAmbientBackground(),
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.booking.value == null) {
                return _buildLoadingState();
              }
              final b = controller.booking.value;
              if (b == null) return _buildErrorState();
              return _buildContent(b);
            }),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    leading: IconButton(
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: glassWhite.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isArabic ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
          color: glassWhite,
        ),
      ),
      onPressed: () => Get.back(),
    ),
    title: Text(
      'booking_detail'.tr.toUpperCase(),
      style: _arabicAwareStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
        color: glassWhite,
      ),
    ),
    centerTitle: true,
  );

  Widget _buildAmbientBackground() {
    final isRtl = Directionality.of(context) == TextDirection.RTL;
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (_, __) {
        final v = _pulseController.value;
        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.2,
                  colors: [Color(0xFF0a1520), deepSpace, Color(0xFF020203)],
                ),
              ),
            ),
            Positioned(
              top: -100,
              right: isRtl ? null : -50,
              left: isRtl ? -50 : null,
              child: _ambientBlob(300, neonCyan, 0.08 + v * 0.02),
            ),
            Positioned(
              bottom: 100,
              left: isRtl ? null : -50,
              right: isRtl ? -50 : null,
              child: _ambientBlob(250, neonGreen, 0.06 + v * 0.02),
            ),
          ],
        );
      },
    );
  }

  Widget _ambientBlob(double size, Color color, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [color.withOpacity(opacity), Colors.transparent],
      ),
    ),
  );

  Widget _buildLoadingState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: neonGreen.withOpacity(0.3), width: 2),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              color: neonGreen,
              strokeWidth: 2.5,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'loading_booking'.tr.toUpperCase(),
          style: _arabicAwareStyle(
            fontSize: 11,
            letterSpacing: 2,
            color: glassWhite.withOpacity(0.4),
          ),
        ),
      ],
    ),
  );

  Widget _buildErrorState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.08),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.red.withOpacity(0.25)),
          ),
          child: const Icon(
            Icons.error_outline,
            color: Colors.redAccent,
            size: 44,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'not_found'.tr,
          style: _arabicAwareStyle(
            fontSize: 16,
            color: glassWhite.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          button: true,
          label: 'retry'.tr,
          child: GestureDetector(
            onTap: () => controller.fetchBookingDetail(widget.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: neonCyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: neonCyan.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.refresh_rounded, color: neonCyan, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'retry'.tr,
                    style: _arabicAwareStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: neonCyan,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  ).animate().fadeIn(duration: 500.ms);

  Widget _buildContent(BookingModel b) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        top: 8,
        bottom: 40,
      ),
      child: Column(
        children: [
          _buildStatusHeader(b),
          const SizedBox(height: 14),
          _buildTimeCard(b),
          const SizedBox(height: 12),
          _buildCustomerCard(b),
          const SizedBox(height: 12),
          _buildPitchCard(b),
          const SizedBox(height: 12),
          _buildPaymentCard(b),
          const SizedBox(height: 12),
          _buildPriceBreakdown(b),

          if (b.equipments.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildEquipmentCard(b),
          ],

          if (b.noteOwner != null && b.noteOwner!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildNoteCard(b.noteOwner!),
          ],

          // _buildStatusConversionCard(b),
          const SizedBox(height: 24),
          _buildActionButtons(b),
        ],
      ),
    );
  }

  // ── STATUS CONVERSION UI (inline card – kept for reference) ───────────────

  Widget _buildStatusConversionCard(BookingModel b) {
    final transitions = controller.getTransitionsForStatus(b.statusDisplay);

    if (transitions.isEmpty) return const SizedBox.shrink();

    return _card(
          accentColor: neonOrange,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                icon: Icons.swap_horiz_rounded,
                color: neonOrange,
                title: 'change_status'.tr,
              ),
              const SizedBox(height: 14),
              ...transitions.map((t) => _buildTransitionTile(b, t)),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 380.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 380.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildTransitionTile(BookingModel b, Map<String, dynamic> transition) {
    final label = transition['label'] as String;
    final value = transition['value'] as int;
    final isPendingPlayer = value == 2;
    final displayLabel = _displayLabel(label);

    return Semantics(
      button: true,
      label: '${'convert_to'.tr} $displayLabel',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          if (isPendingPlayer) {
            _showPendingPlayerDialog(b.id);
          } else {
            _showConfirmConvertDialog(
              bookingId: b.id,
              status: value,
              label: label,
            );
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: glassWhite.withOpacity(0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: neonOrange.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: neonOrange.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPendingPlayer
                      ? Icons.person_add_rounded
                      : Icons.swap_horiz_rounded,
                  color: neonOrange,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayLabel,
                      style: _arabicAwareStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: glassWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPendingPlayer
                          ? 'requires_new_time_slot'.tr
                          : 'tap_to_convert'.tr,
                      style: _arabicAwareStyle(
                        fontSize: 11,
                        color: glassWhite.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isArabic
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: neonOrange.withOpacity(0.6),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── PENDING PLAYER DIALOG ─────────────────────────────────────────────────

  void _showPendingPlayerDialog(String bookingId) {
    DateTime? selectedDate;
    TimeOfDay? selectedStartTime;
    TimeOfDay? selectedEndTime;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: StatefulBuilder(
          builder: (context, setState) {
            final bool canSubmit =
                selectedDate != null &&
                selectedStartTime != null &&
                selectedEndTime != null;

            return Container(
              constraints: const BoxConstraints(maxWidth: 420),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: neonCyan.withOpacity(0.25), width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                    decoration: BoxDecoration(
                      color: neonCyan.withOpacity(0.06),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border(
                        bottom: BorderSide(color: neonCyan.withOpacity(0.12)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: neonCyan.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_add_rounded,
                            color: neonCyan,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'convert_to_pending_player'.tr,
                                style: _arabicAwareStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: glassWhite,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'select_new_time_slot'.tr,
                                style: _arabicAwareStyle(
                                  fontSize: 12,
                                  color: glassWhite.withOpacity(0.45),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Form
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _dialogLabel('date'.tr),
                          const SizedBox(height: 8),
                          _dialogPickerTile(
                            icon: Icons.calendar_today_rounded,
                            value:
                                selectedDate != null
                                    ? DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(selectedDate!)
                                    : null,
                            placeholder: 'select_date'.tr,
                            isSelected: selectedDate != null,
                            accent: neonCyan,
                            onTap: () async {
                              final now = DateTime.now();
                              final date = await showDatePicker(
                                context: context,
                                initialDate: selectedDate ?? now,
                                firstDate: now,
                                lastDate: now.add(const Duration(days: 365)),
                                builder:
                                    (ctx, child) => Theme(
                                      data: Theme.of(ctx).copyWith(
                                        colorScheme: ColorScheme.dark(
                                          primary: neonCyan,
                                          onPrimary: deepSpace,
                                          surface: cardBg,
                                          onSurface: glassWhite,
                                        ),
                                      ),
                                      child: child!,
                                    ),
                              );
                              if (date != null) {
                                setState(() => selectedDate = date);
                              }
                            },
                          ),
                          const SizedBox(height: 18),

                          _dialogLabel('time'.tr),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _dialogPickerTile(
                                  icon: Icons.access_time_rounded,
                                  value:
                                      selectedStartTime != null
                                          ? _formatTime(selectedStartTime!)
                                          : null,
                                  placeholder: 'start_time'.tr,
                                  isSelected: selectedStartTime != null,
                                  accent: neonCyan,
                                  onTap: () async {
                                    final time = await showTimePicker(
                                      context: context,
                                      initialTime:
                                          selectedStartTime ?? TimeOfDay.now(),
                                      builder:
                                          (ctx, child) => Theme(
                                            data: Theme.of(ctx).copyWith(
                                              colorScheme: ColorScheme.dark(
                                                primary: neonCyan,
                                                onPrimary: deepSpace,
                                                surface: cardBg,
                                                onSurface: glassWhite,
                                              ),
                                            ),
                                            child: child!,
                                          ),
                                    );
                                    if (time != null) {
                                      setState(() => selectedStartTime = time);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _dialogPickerTile(
                                  icon: Icons.access_time_filled_rounded,
                                  value:
                                      selectedEndTime != null
                                          ? _formatTime(selectedEndTime!)
                                          : null,
                                  placeholder: 'end_time'.tr,
                                  isSelected: selectedEndTime != null,
                                  accent: neonCyan,
                                  onTap: () async {
                                    final time = await showTimePicker(
                                      context: context,
                                      initialTime:
                                          selectedEndTime ?? TimeOfDay.now(),
                                      builder:
                                          (ctx, child) => Theme(
                                            data: Theme.of(ctx).copyWith(
                                              colorScheme: ColorScheme.dark(
                                                primary: neonCyan,
                                                onPrimary: deepSpace,
                                                surface: cardBg,
                                                onSurface: glassWhite,
                                              ),
                                            ),
                                            child: child!,
                                          ),
                                    );
                                    if (time != null) {
                                      setState(() => selectedEndTime = time);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Footer buttons
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: glassWhite.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: glassWhite.withOpacity(0.1),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'cancel'.tr,
                                  style: _arabicAwareStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: glassWhite.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(
                            () =>
                                controller.isConvertingStatus.value
                                    ? Container(
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: neonCyan.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Center(
                                        child: SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  neonCyan,
                                                ),
                                          ),
                                        ),
                                      ),
                                    )
                                    : GestureDetector(
                                      onTap: () {
                                        if (!canSubmit) {
                                          Get.snackbar(
                                            'error'.tr,
                                            'fill_all_fields'.tr,
                                            snackPosition: SnackPosition.BOTTOM,
                                            backgroundColor: Colors.red
                                                .withOpacity(0.85),
                                            colorText: Colors.white,
                                            borderRadius: 14,
                                            margin: const EdgeInsets.all(16),
                                          );
                                          return;
                                        }
                                        final dateStr = DateFormat(
                                          'yyyy-MM-dd',
                                        ).format(selectedDate!);
                                        final startStr = _formatTime(
                                          selectedStartTime!,
                                        );
                                        final endStr = _formatTime(
                                          selectedEndTime!,
                                        );

                                        controller
                                            .convertToPendingPlayer(
                                              bookingId: bookingId,
                                              newDate: dateStr,
                                              newStartTime: startStr,
                                              newEndTime: endStr,
                                            )
                                            .then((success) {
                                              if (success) Get.back();
                                            });
                                      },
                                      child: Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color:
                                              canSubmit
                                                  ? neonCyan
                                                  : neonCyan.withOpacity(0.25),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow:
                                              canSubmit
                                                  ? [
                                                    BoxShadow(
                                                      color: neonCyan
                                                          .withOpacity(0.2),
                                                      blurRadius: 10,
                                                      spreadRadius: -2,
                                                      offset: const Offset(
                                                        0,
                                                        4,
                                                      ),
                                                    ),
                                                  ]
                                                  : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            'convert'.tr,
                                            style: _arabicAwareStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                              color:
                                                  canSubmit
                                                      ? deepSpace
                                                      : deepSpace.withOpacity(
                                                        0.4,
                                                      ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _dialogLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: _arabicAwareStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: glassWhite.withOpacity(0.35),
      ),
    );
  }

  Widget _dialogPickerTile({
    required IconData icon,
    required String? value,
    required String placeholder,
    required bool isSelected,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? accent.withOpacity(0.08)
                  : glassWhite.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected
                    ? accent.withOpacity(0.35)
                    : glassWhite.withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? accent : glassWhite.withOpacity(0.35),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value ?? placeholder,
                style: _arabicAwareStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? glassWhite : glassWhite.withOpacity(0.35),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: accent, size: 16),
          ],
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  // ── SIMPLE STATUS CONVERT DIALOG ──────────────────────────────────────────

  void _showConfirmConvertDialog({
    required String bookingId,
    required int status,
    required String label,
  }) {
    final displayLabel = _displayLabel(label);
    final Color accentColor = _getTransitionColor(status);
    final IconData iconData = _getTransitionIcon(status);

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accentColor.withOpacity(0.25), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.07),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accentColor.withOpacity(0.35),
                          width: 2,
                        ),
                      ),
                      child: Icon(iconData, color: accentColor, size: 30),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'change_status'.tr.toUpperCase(),
                      style: _arabicAwareStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: glassWhite.withOpacity(0.45),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displayLabel,
                      textAlign: TextAlign.center,
                      style: _arabicAwareStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: glassWhite,
                      ),
                    ),
                  ],
                ),
              ),

              // Body
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: glassWhite.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: glassWhite.withOpacity(0.08)),
                      ),
                      child: Text(
                        'confirm_status_change'.tr,
                        textAlign: TextAlign.center,
                        style: _arabicAwareStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: glassWhite.withOpacity(0.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Buttons
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: glassWhite.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: glassWhite.withOpacity(0.12),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'cancel'.tr,
                                  style: _arabicAwareStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: glassWhite.withOpacity(0.65),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(
                            () =>
                                controller.isConvertingStatus.value
                                    ? Container(
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: accentColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  accentColor,
                                                ),
                                          ),
                                        ),
                                      ),
                                    )
                                    : GestureDetector(
                                      onTap: () {
                                        controller
                                            .convertBookingStatus(
                                              bookingId: bookingId,
                                              status: status,
                                            )
                                            .then((success) {
                                              if (success) Get.back();
                                            });
                                      },
                                      child: Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: accentColor,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: accentColor.withOpacity(
                                                0.25,
                                              ),
                                              blurRadius: 10,
                                              spreadRadius: -2,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            'confirm'.tr,
                                            style: _arabicAwareStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                              color: deepSpace,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── CARDS ─────────────────────────────────────────────────────────────────

  Widget _buildStatusHeader(BookingModel b) {
    final statusColor = _statusColor(b.statusDisplay);
    final shortId =
        b.id.length > 8
            ? b.id.substring(0, 8).toUpperCase()
            : b.id.toUpperCase();

    return _card(
          accentColor: statusColor,
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: statusColor.withOpacity(0.45),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withOpacity(0.3),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  _statusIcon(b.statusDisplay),
                  color: statusColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayLabel(b.statusDisplay).toUpperCase(),
                      style: _arabicAwareStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: $shortId',
                      style: _arabicAwareStyle(
                        fontSize: 11,
                        color: glassWhite.withOpacity(0.3),
                      ).copyWith(fontFamily: 'monospace'),
                    ),
                    if (b.createdAt != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        _fmtDateTime(b.createdAt!),
                        style: _arabicAwareStyle(
                          fontSize: 11,
                          color: glassWhite.withOpacity(0.28),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.15, end: 0, curve: Curves.easeOutQuart);
  }

  Widget _buildTimeCard(BookingModel b) {
    return _card(
          accentColor: neonCyan,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                icon: Icons.access_time_filled,
                color: neonCyan,
                title: 'time'.tr,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _chip(
                      Icons.calendar_today_rounded,
                      'date'.tr,
                      b.date,
                      neonCyan,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _chip(
                      Icons.timelapse_rounded,
                      'duration'.tr,
                      _duration(b.startTime, b.endTime),
                      neonGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: glassWhite.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: glassWhite.withOpacity(0.08)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _timeCol('start'.tr, b.startTime.substring(0, 5), neonCyan),
                    Container(
                      width: 1,
                      height: 38,
                      color: glassWhite.withOpacity(0.1),
                    ),
                    _timeCol('end'.tr, b.endTime.substring(0, 5), neonGreen),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 60.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 60.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildCustomerCard(BookingModel b) {
    final name = b.fullName ?? b.playerName;
    final hasName = name != null && name.isNotEmpty;
    final hasPhone = b.phone != null && b.phone!.isNotEmpty;

    return _card(
          accentColor: neonGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                icon: Icons.person_rounded,
                color: neonGreen,
                title: 'customer'.tr,
              ),
              const SizedBox(height: 14),
              if (!hasName && !hasPhone)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'no_customer_info'.tr,
                    style: _arabicAwareStyle(
                      fontSize: 14,
                      color: glassWhite.withOpacity(0.35),
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ),
              if (hasName)
                _infoRow(
                  icon: Icons.badge_outlined,
                  label: 'name'.tr,
                  value: name!,
                ),
              if (hasName && hasPhone) const SizedBox(height: 10),
              if (hasPhone)
                _infoRow(
                  icon: Icons.phone_outlined,
                  label: 'phone'.tr,
                  value: b.phone!,
                  isAction: true,
                  onTap: () => HapticFeedback.lightImpact(),
                ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 120.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 120.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildPitchCard(BookingModel b) {
    return _card(
          accentColor: neonCyan,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                icon: Icons.sports_soccer_rounded,
                color: neonCyan,
                title: 'pitch'.tr,
              ),
              const SizedBox(height: 14),
              _infoRow(
                icon: Icons.stadium_outlined,
                label: 'pitch_name'.tr,
                value: b.pitchName ?? '-',
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 180.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 180.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildPaymentCard(BookingModel b) {
    final payColor = _paymentColor(b.paymentStatus);
    final totalPrice =
        double.tryParse(
          (b.finalPrice ?? b.price).replaceAll(RegExp(r'[^\d.]'), ''),
        ) ??
        0.0;
    final amountDue = b.finalPriceWithDeposit ?? totalPrice;
    final amountPaid = totalPrice - amountDue;

    return _card(
          accentColor: payColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                icon: Icons.payments_rounded,
                color: payColor,
                title: 'payment'.tr,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'total_amount'.tr.toUpperCase(),
                          style: _arabicAwareStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: glassWhite.withOpacity(0.35),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '\$',
                              style: _arabicAwareStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: neonGreen.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                totalPrice.toStringAsFixed(2),
                                style: _arabicAwareStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                  color: glassWhite,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: payColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: payColor.withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _paymentIcon(b.paymentStatus),
                          color: payColor,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          (b.paymentStatus ?? 'pending').toUpperCase(),
                          style: _arabicAwareStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: payColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (amountPaid > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: glassWhite.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: glassWhite.withOpacity(0.08)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'amount_paid'.tr,
                        style: _arabicAwareStyle(
                          fontSize: 12,
                          color: glassWhite.withOpacity(0.5),
                        ),
                      ),
                      Text(
                        '\$${amountPaid.toStringAsFixed(2)}',
                        style: _arabicAwareStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: neonGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (amountDue > 0 && amountDue < totalPrice) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: payColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: payColor.withOpacity(0.25)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'amount_due'.tr,
                        style: _arabicAwareStyle(
                          fontSize: 12,
                          color: glassWhite.withOpacity(0.6),
                        ),
                      ),
                      Text(
                        '\$${amountDue.toStringAsFixed(2)}',
                        style: _arabicAwareStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: payColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 240.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 240.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildEquipmentCard(BookingModel b) {
    return _card(
          accentColor: neonOrange,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _sectionHeader(
                    icon: Icons.sports_handball_rounded,
                    color: neonOrange,
                    title: 'equipment'.tr,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: neonOrange.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: neonOrange.withOpacity(0.3)),
                    ),
                    child: Text(
                      '${b.totalEquipmentQuantity} ${'items'.tr}',
                      style: _arabicAwareStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: neonOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...b.equipments.map((eq) => _buildEquipmentRow(eq)),
              if (b.totalEquipmentPrice > 0) ...[
                const SizedBox(height: 10),
                Divider(color: glassWhite.withOpacity(0.07), height: 1),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'equipment_total'.tr.toUpperCase(),
                      style: _arabicAwareStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: glassWhite.withOpacity(0.38),
                      ),
                    ),
                    Text(
                      '\$${b.totalEquipmentPrice.toStringAsFixed(2)}',
                      style: _arabicAwareStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: neonOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 300.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 300.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildEquipmentRow(BookingEquipmentItem eq) {
    final rowTotal = eq.price;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: glassWhite.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: glassWhite.withOpacity(0.08)),
            ),
            child:
                eq.image != null && eq.image!.trim().isNotEmpty
                    ? Image.network(
                      eq.image!.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _eqPlaceholder(),
                    )
                    : _eqPlaceholder(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eq.name ?? '-',
                  style: _arabicAwareStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: glassWhite,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: neonOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: neonOrange.withOpacity(0.25)),
                      ),
                      child: Text(
                        'x${eq.quantity}',
                        style: _arabicAwareStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: neonOrange,
                        ),
                      ),
                    ),
                    if (eq.price != null && eq.quantity > 0) ...[
                      const SizedBox(width: 8),
                      Text(
                        '\$${(eq.price! / eq.quantity).toStringAsFixed(2)} / ${'each'.tr}',
                        style: _arabicAwareStyle(
                          fontSize: 11,
                          color: glassWhite.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (rowTotal != null)
            Text(
              '\$${rowTotal.toStringAsFixed(2)}',
              style: _arabicAwareStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: neonGreen,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown(BookingModel b) {
    final pitchPrice =
        double.tryParse(b.price.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
    final equipmentTotal = b.totalEquipmentPrice;
    final finalPriceNum =
        double.tryParse(
          (b.finalPrice ?? b.price).replaceAll(RegExp(r'[^\d.]'), ''),
        ) ??
        (pitchPrice + equipmentTotal);
    final amountDue = b.finalPriceWithDeposit ?? finalPriceNum;
    final amountPaid = finalPriceNum - amountDue;

    return _card(
          accentColor: neonGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                icon: Icons.receipt_long_rounded,
                color: neonGreen,
                title: 'invoice'.tr,
              ),
              const SizedBox(height: 14),
              _breakdownRow('field_rental'.tr, pitchPrice, isBold: false),
              if (b.equipments.isNotEmpty) ...[
                const SizedBox(height: 8),
                _breakdownRow(
                  'equipment'.tr,
                  equipmentTotal,
                  isBold: false,
                  isSubItem: true,
                ),
              ],
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                height: 1,
                color: glassWhite.withOpacity(0.1),
              ),
              _breakdownRow(
                'total'.tr,
                finalPriceNum,
                isBold: true,
                color: glassWhite,
              ),
              if (amountPaid > 0) ...[
                const SizedBox(height: 8),
                _breakdownRow(
                  'amount_paid'.tr,
                  amountPaid,
                  isBold: false,
                  color: neonGreen,
                ),
              ],
              if (amountDue > 0 && amountDue < finalPriceNum) ...[
                const SizedBox(height: 8),
                _breakdownRow(
                  'amount_due'.tr,
                  amountDue,
                  isBold: true,
                  color: neonOrange,
                ),
              ],
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 320.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 320.ms, curve: Curves.easeOutQuart);
  }

  Widget _breakdownRow(
    String label,
    double amount, {
    bool isBold = false,
    bool isSubItem = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isSubItem ? '  • $label' : label,
            style: _arabicAwareStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w600,
              color:
                  color ?? (isBold ? glassWhite : glassWhite.withOpacity(0.7)),
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: color ?? (isBold ? neonGreen : glassWhite),
              fontSize: isBold ? 20 : 15,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eqPlaceholder() => Center(
    child: Icon(
      Icons.sports_handball_rounded,
      color: glassWhite.withOpacity(0.2),
      size: 22,
    ),
  );

  Widget _buildNoteCard(String note) {
    return _card(
          accentColor: Colors.amber,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                icon: Icons.sticky_note_2_outlined,
                color: Colors.amber,
                title: 'note'.tr,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.withOpacity(0.2)),
                ),
                child: Text(
                  note,
                  style: _arabicAwareStyle(
                    fontSize: 14,
                    color: glassWhite.withOpacity(0.85),
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 360.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 360.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildActionButtons(BookingModel b) {
    return Row(
          children: [
            Expanded(
              child: _actionBtn(
                label: 'edit'.tr,
                icon: Icons.edit_rounded,
                gradient: const [neonCyan, Color(0xFF00B8D9)],
                onTap: () {
                  HapticFeedback.mediumImpact();
                  final transitions = controller.getTransitionsForStatus(
                    b.statusDisplay,
                  );
                  if (transitions.isEmpty) {
                    Get.snackbar(
                      'error'.tr,
                      'no_status_transitions'.tr,
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red.withOpacity(0.85),
                      colorText: Colors.white,
                      borderRadius: 14,
                      margin: const EdgeInsets.all(16),
                    );
                    return;
                  }
                  _showStatusPickerBottomSheet(b);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _actionBtn(
                label: 'cancel'.tr,
                icon: Icons.cancel_rounded,
                gradient: [Colors.red.shade400, Colors.red.shade700],
                onTap: () {
                  HapticFeedback.heavyImpact();
                  _showCancelDialog(b.id);
                },
              ),
            ),
          ],
        )
        .animate()
        .fadeIn(delay: 420.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 420.ms, curve: Curves.easeOutQuart);
  }

  void _showStatusPickerBottomSheet(BookingModel b) {
    final transitions = controller.getTransitionsForStatus(b.statusDisplay);

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: neonCyan.withOpacity(0.3))),
          boxShadow: [
            BoxShadow(
              color: neonCyan.withOpacity(0.1),
              blurRadius: 30,
              spreadRadius: -5,
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 20,
              end: 20,
              top: 20,
              bottom: 30,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: glassWhite.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: neonCyan.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        color: neonCyan,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'change_status'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: glassWhite,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${'current'.tr}: ${_displayLabel(b.statusDisplay)}',
                            style: _arabicAwareStyle(
                              fontSize: 12,
                              color: glassWhite.withOpacity(0.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ...transitions.map(
                  (t) => _buildBottomSheetTransitionTile(b, t),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildBottomSheetTransitionTile(
    BookingModel b,
    Map<String, dynamic> transition,
  ) {
    final label = transition['label'] as String;
    final value = transition['value'] as int;
    final isPendingPlayer = value == 2;
    final displayLabel = _displayLabel(label);

    final tileColor = _getTransitionColor(value);
    final iconData =
        isPendingPlayer ? Icons.person_add_rounded : _getTransitionIcon(value);

    return Semantics(
      button: true,
      label: '${'convert_to'.tr} $displayLabel',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          Get.back();
          if (isPendingPlayer) {
            _showPendingPlayerDialog(b.id);
          } else {
            _showConfirmConvertDialog(
              bookingId: b.id,
              status: value,
              label: label,
            );
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: glassWhite.withOpacity(0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tileColor.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tileColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, color: tileColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayLabel,
                      style: _arabicAwareStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: glassWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPendingPlayer
                          ? 'requires_new_time_slot'.tr
                          : 'tap_to_convert'.tr,
                      style: _arabicAwareStyle(
                        fontSize: 11,
                        color: glassWhite.withOpacity(0.4),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isArabic
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: tileColor.withOpacity(0.6),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child, required Color accentColor}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withOpacity(0.18), width: 1),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required Color color,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: _arabicAwareStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: glassWhite.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  Widget _chip(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 12),
              const SizedBox(width: 5),
              Text(
                label.toUpperCase(),
                style: _arabicAwareStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: _arabicAwareStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: glassWhite,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _timeCol(String label, String time, Color color) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: _arabicAwareStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: glassWhite.withOpacity(0.35),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.35)),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.15),
                blurRadius: 10,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Text(
            time,
            style: _arabicAwareStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isAction = false,
    VoidCallback? onTap,
  }) {
    final row = Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: glassWhite.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: glassWhite.withOpacity(0.5), size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: _arabicAwareStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: glassWhite.withOpacity(0.35),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: _arabicAwareStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: glassWhite,
                ),
              ),
            ],
          ),
        ),
        if (isAction)
          Icon(
            isArabic ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            color: glassWhite.withOpacity(0.25),
            size: 18,
          ),
      ],
    );

    if (isAction && onTap != null) {
      return Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: row,
        ),
      );
    }
    return row;
  }

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(colors: gradient),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.35),
              blurRadius: 18,
              spreadRadius: -4,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            splashColor: glassWhite.withOpacity(0.2),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: deepSpace, size: 17),
                  const SizedBox(width: 7),
                  Text(
                    label.toUpperCase(),
                    style: _arabicAwareStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: deepSpace,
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

  void _showCancelDialog(String bookingId) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF0D0D18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.red.shade400, size: 22),
            const SizedBox(width: 10),
            Text(
              'cancel_booking'.tr,
              style: _arabicAwareStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: glassWhite,
              ),
            ),
          ],
        ),
        content: Text(
          'cancel_confirm'.tr,
          style: _arabicAwareStyle(
            fontSize: 14,
            color: glassWhite.withOpacity(0.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'no'.tr,
              style: _arabicAwareStyle(
                fontSize: 14,
                color: glassWhite.withOpacity(0.5),
              ),
            ),
          ),
          Obx(
            () =>
                controller.isConvertingStatus.value
                    ? Container(
                      width: 24,
                      height: 24,
                      margin: const EdgeInsetsDirectional.only(end: 16),
                      child: const CircularProgressIndicator(
                        color: Colors.red,
                        strokeWidth: 2,
                      ),
                    )
                    : ElevatedButton(
                      onPressed: () {
                        controller
                            .convertBookingStatus(
                              bookingId: bookingId,
                              status: 5, // CANCELED
                            )
                            .then((success) {
                              if (success) Get.back();
                            });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade500,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'yes_cancel'.tr,
                        style: _arabicAwareStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  String _duration(String start, String end) {
    try {
      final sp = start.split(':');
      final ep = end.split(':');
      var diff =
          int.parse(ep[0]) * 60 +
          int.parse(ep[1]) -
          int.parse(sp[0]) * 60 -
          int.parse(sp[1]);
      if (diff < 0) diff += 1440;
      final h = diff ~/ 60;
      final m = diff % 60;
      if (h > 0 && m > 0) {
        return '$h ${'hours_unit'.tr} $m ${'minutes_unit'.tr}';
      } else if (h > 0) {
        return '$h ${'hours_unit'.tr}';
      } else {
        return '$m ${'minutes_unit'.tr}';
      }
    } catch (_) {
      return '-';
    }
  }

  String _fmtDateTime(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.year}-${_p(dt.month)}-${_p(dt.day)}  ${_p(dt.hour)}:${_p(dt.minute)}';
    } catch (_) {
      return raw;
    }
  }

  String _p(int n) => n.toString().padLeft(2, '0');
}
