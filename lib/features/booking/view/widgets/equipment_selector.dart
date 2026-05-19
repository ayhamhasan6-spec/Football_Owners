// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:get/get.dart';
// import '../../../equipment/model/equipment_model.dart';

// class EquipmentSelector extends StatefulWidget {
//   final RxList<Map<String, dynamic>> availableEquipment;
//   final RxList<BookingEquipment> selectedEquipment;
//   final Function(List<BookingEquipment>) onSelectionChanged;
//   final RxBool isLoading;

//   const EquipmentSelector({
//     super.key,
//     required this.availableEquipment,
//     required this.selectedEquipment,
//     required this.onSelectionChanged,
//     required this.isLoading,
//   });

//   @override
//   State<EquipmentSelector> createState() => _EquipmentSelectorState();
// }

// class _EquipmentSelectorState extends State<EquipmentSelector>
//     with SingleTickerProviderStateMixin {
//   // ─── COLOR PALETTE (matches your luxury theme) ─────────────────────────────
//   static const Color neonCyan = Color(0xFF00D9FF);
//   static const Color neonGreen = Color(0xFF00FF88);
//   static const Color deepSpace = Color(0xFF050508);
//   static const Color glassWhite = Colors.white;
//   static const Color glassSurface = Color(0xFF0a0a12);

//   // ─── RTL HELPER ───────────────────────────────────────────────────────────
//   bool get _isArabic => Get.locale?.languageCode == 'ar';

//   // ─── ARABIC-AWARE STYLE HELPER (consistent with your app) ─────────────────
//   TextStyle _arabicAwareStyle({
//     required double fontSize,
//     FontWeight fontWeight = FontWeight.normal,
//     double? height,
//     double letterSpacing = 0.5,
//     Color? color,
//   }) {
//     return TextStyle(
//       fontFamily: _isArabic ? 'Cairo' : null,
//       fontSize: fontSize,
//       fontWeight: fontWeight,
//       height: height ?? (_isArabic ? 1.6 : 1.5),
//       letterSpacing: _isArabic ? 0.0 : letterSpacing,
//       color: color ?? glassWhite,
//     );
//   }

//   // ─── TOGGLE EQUIPMENT WITH ENHANCED FEEDBACK ──────────────────────────────
//   void _toggleEquipment(Map<String, dynamic> eq) {
//     HapticFeedback.mediumImpact();

//     final existingIndex = widget.selectedEquipment.indexWhere(
//       (e) => e.id == eq['id'],
//     );

//     if (existingIndex >= 0) {
//       final newList = List<BookingEquipment>.from(widget.selectedEquipment);
//       newList.removeAt(existingIndex);
//       widget.onSelectionChanged(newList);
//     } else {
//       final maxQty = _parseQty(eq['quantity']);
//       final price = _parsePrice(eq['price']);

//       final newList = List<BookingEquipment>.from(widget.selectedEquipment);
//       newList.add(
//         BookingEquipment(
//           id: eq['id'].toString(),
//           name: eq['name'].toString(),
//           image: eq['image']?.toString(),
//           price: price,
//           maxQuantity: maxQty,
//           quantity: 1,
//         ),
//       );
//       widget.onSelectionChanged(newList);
//     }
//   }

//   // ─── UPDATE QUANTITY WITH SMOOTH ANIMATION ────────────────────────────────
//   void _updateQuantity(BookingEquipment eq, int newQuantity) {
//     if (newQuantity <= 0) {
//       HapticFeedback.lightImpact();
//       final newList = List<BookingEquipment>.from(widget.selectedEquipment);
//       newList.removeWhere((e) => e.id == eq.id);
//       widget.onSelectionChanged(newList);
//       return;
//     }

//     HapticFeedback.selectionClick();
//     final index = widget.selectedEquipment.indexWhere((e) => e.id == eq.id);
//     if (index >= 0) {
//       final newList = List<BookingEquipment>.from(widget.selectedEquipment);
//       newList[index] = BookingEquipment(
//         id: eq.id,
//         name: eq.name,
//         image: eq.image,
//         price: eq.price,
//         maxQuantity: eq.maxQuantity,
//         quantity: newQuantity.clamp(1, eq.maxQuantity),
//       );
//       widget.onSelectionChanged(newList);
//     }
//   }

//   // ─── QUICK ADD MAX QUANTITY ───────────────────────────────────────────────
//   void _quickAddMax(Map<String, dynamic> eq) {
//     HapticFeedback.heavyImpact();
//     final maxQty = _parseQty(eq['quantity']);
//     final price = _parsePrice(eq['price']);

//     final newList = List<BookingEquipment>.from(widget.selectedEquipment);
//     // Remove if exists first
//     newList.removeWhere((e) => e.id == eq['id']);
//     newList.add(
//       BookingEquipment(
//         id: eq['id'].toString(),
//         name: eq['name'].toString(),
//         image: eq['image']?.toString(),
//         price: price,
//         maxQuantity: maxQty,
//         quantity: maxQty,
//       ),
//     );
//     widget.onSelectionChanged(newList);
//   }

//   // ─── PARSING HELPERS ──────────────────────────────────────────────────────
//   int _parseQty(dynamic val) {
//     if (val is int) return val;
//     return int.tryParse(val?.toString() ?? '1') ?? 1;
//   }

//   double _parsePrice(dynamic val) {
//     if (val is num) return val.toDouble();
//     return double.tryParse(val?.toString() ?? '0') ?? 0.0;
//   }

//   // ─── BUILD ────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       if (widget.isLoading.value) return _buildLoadingSkeleton();
//       if (widget.availableEquipment.isEmpty) return _buildEmptyState();

//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader(),
//           const SizedBox(height: 16),
//           ...widget.availableEquipment.map(
//             (eq) => _buildEquipmentCard(eq).animate().fadeIn(
//               duration: 300.ms,
//               delay: 50.ms * widget.availableEquipment.indexOf(eq),
//             ),
//           ),
//           // Mini summary bar
//           if (widget.selectedEquipment.isNotEmpty) ...[
//             const SizedBox(height: 20),
//             _buildSummaryBar(),
//           ],
//         ],
//       );
//     });
//   }

//   // ─── LOADING SKELETON (premium alternative to spinner) ────────────────────
//   Widget _buildLoadingSkeleton() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: glassWhite.withOpacity(0.03),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(color: glassWhite.withOpacity(0.08)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header skeleton
//           Container(
//             height: 24,
//             width: 120,
//             decoration: BoxDecoration(
//               color: glassWhite.withOpacity(0.08),
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//           const SizedBox(height: 20),
//           // Cards skeleton
//           ...List.generate(
//             3,
//             (i) => Padding(
//               padding: const EdgeInsets.only(bottom: 12),
//               child: Container(
//                 height: 80,
//                 decoration: BoxDecoration(
//                   color: glassWhite.withOpacity(0.05),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ).animate().shimmer(duration: 1200.ms, color: glassWhite.withOpacity(0.1));
//   }

//   // ─── EMPTY STATE ──────────────────────────────────────────────────────────
//   Widget _buildEmptyState() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
//       decoration: BoxDecoration(
//         color: glassWhite.withOpacity(0.03),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(color: glassWhite.withOpacity(0.08)),
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: neonCyan.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.inventory_2_outlined,
//               color: neonCyan.withOpacity(0.8),
//               size: 32,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'no_equipment_available'.tr,
//             style: _arabicAwareStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//               color: glassWhite.withOpacity(0.7),
//             ),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'try_different_time'.trParams({'time': ''}),
//             style: _arabicAwareStyle(
//               fontSize: 13,
//               color: glassWhite.withOpacity(0.4),
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
//   }

//   // ─── SECTION HEADER ───────────────────────────────────────────────────────
//   Widget _buildSectionHeader() {
//     final selectedCount = widget.selectedEquipment.fold<int>(
//       0,
//       (sum, e) => sum + e.quantity,
//     );
//     final totalPrice = widget.selectedEquipment.fold<double>(
//       0.0,
//       (sum, e) => sum + ((e.price ?? 0.0) * e.quantity),
//     );

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [neonCyan.withOpacity(0.2), neonGreen.withOpacity(0.1)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: neonCyan.withOpacity(0.4)),
//             ),
//             child: const Icon(Icons.sports_handball, color: neonCyan, size: 20),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _isArabic ? 'المعدات الإضافية' : 'ADDITIONAL EQUIPMENT',
//                   style: _arabicAwareStyle(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: 1.8,
//                     color: glassWhite.withOpacity(0.5),
//                   ),
//                 ),
//                 if (selectedCount > 0)
//                   Text(
//                     '$selectedCount ${'items_selected'.tr}',
//                     style: _arabicAwareStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w700,
//                       color: neonGreen,
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           if (selectedCount > 0)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     neonGreen.withOpacity(0.2),
//                     neonCyan.withOpacity(0.1),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: neonGreen.withOpacity(0.5)),
//               ),
//               child: Row(
//                 children: [
//                   const Icon(Icons.attach_money, color: neonGreen, size: 14),
//                   const SizedBox(width: 4),
//                   Text(
//                     '\$${totalPrice.toStringAsFixed(2)}',
//                     style: _arabicAwareStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w800,
//                       color: neonGreen,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // ─── EQUIPMENT CARD (PREMIUM DESIGN) ──────────────────────────────────────
//   Widget _buildEquipmentCard(Map<String, dynamic> eq) {
//     final isSelected = widget.selectedEquipment.any((e) => e.id == eq['id']);
//     final selectedItem =
//         isSelected
//             ? widget.selectedEquipment.firstWhere((e) => e.id == eq['id'])
//             : null;

//     final maxQty = _parseQty(eq['quantity']);
//     final price = _parsePrice(eq['price']);
//     final name = eq['name']?.toString() ?? 'Unknown';
//     final description = eq['description']?.toString();
//     final imageUrl = eq['image']?.toString()?.trim();

//     return GestureDetector(
//       onTap: () => _toggleEquipment(eq),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 250),
//         curve: Curves.easeOutQuart,
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           gradient:
//               isSelected
//                   ? LinearGradient(
//                     colors: [
//                       neonCyan.withOpacity(0.15),
//                       neonGreen.withOpacity(0.08),
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   )
//                   : null,
//           color: isSelected ? null : glassWhite.withOpacity(0.04),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color:
//                 isSelected
//                     ? neonCyan.withOpacity(0.6)
//                     : glassWhite.withOpacity(0.08),
//             width: isSelected ? 1.5 : 1,
//           ),
//           boxShadow:
//               isSelected
//                   ? [
//                     BoxShadow(
//                       color: neonCyan.withOpacity(0.25),
//                       blurRadius: 20,
//                       spreadRadius: -5,
//                       offset: const Offset(0, 8),
//                     ),
//                   ]
//                   : null,
//         ),
//         child: Row(
//           children: [
//             // IMAGE WITH ELEGANT BORDER
//             Container(
//               width: 64,
//               height: 64,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(14),
//                 border: Border.all(
//                   color:
//                       isSelected
//                           ? neonCyan.withOpacity(0.5)
//                           : glassWhite.withOpacity(0.1),
//                   width: 1.5,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.2),
//                     blurRadius: 8,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(12.5),
//                 child:
//                     imageUrl != null && imageUrl.isNotEmpty
//                         ? Image.network(
//                           imageUrl,
//                           width: 64,
//                           height: 64,
//                           fit: BoxFit.cover,
//                           errorBuilder:
//                               (_, __, ___) => _buildImagePlaceholder(),
//                           loadingBuilder: (_, child, progress) {
//                             if (progress == null) return child;
//                             return _buildImagePlaceholder(isLoading: true);
//                           },
//                         )
//                         : _buildImagePlaceholder(),
//               ),
//             ),
//             const SizedBox(width: 16),

//             // CONTENT
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Name + Badge
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           name,
//                           style: _arabicAwareStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w700,
//                             color:
//                                 isSelected
//                                     ? glassWhite
//                                     : glassWhite.withOpacity(0.9),
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       if (isSelected)
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 3,
//                           ),
//                           decoration: BoxDecoration(
//                             color: neonGreen.withOpacity(0.2),
//                             borderRadius: BorderRadius.circular(8),
//                             border: Border.all(
//                               color: neonGreen.withOpacity(0.4),
//                             ),
//                           ),
//                           child: Text(
//                             'selected'.tr.toUpperCase(),
//                             style: _arabicAwareStyle(
//                               fontSize: 9,
//                               fontWeight: FontWeight.w800,
//                               letterSpacing: 0.8,
//                               color: neonGreen,
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 4),

//                   // Description
//                   if (description != null && description.isNotEmpty)
//                     Text(
//                       description,
//                       style: _arabicAwareStyle(
//                         fontSize: 12,
//                         color: glassWhite.withOpacity(0.5),
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   const SizedBox(height: 8),

//                   // Price + Availability + Quick Add
//                   Row(
//                     children: [
//                       // Price
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 6,
//                         ),
//                         decoration: BoxDecoration(
//                           color: neonGreen.withOpacity(0.15),
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: neonGreen.withOpacity(0.3)),
//                         ),
//                         child: Row(
//                           children: [
//                             Icon(
//                               Icons.attach_money_rounded,
//                               color: neonGreen,
//                               size: 13,
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               '\$${price.toStringAsFixed(2)}',
//                               style: _arabicAwareStyle(
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w800,
//                                 color: neonGreen,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 12),

//                       // Availability
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.inventory_2_outlined,
//                             color: glassWhite.withOpacity(0.4),
//                             size: 13,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             '$maxQty ${'available'.tr}',
//                             style: _arabicAwareStyle(
//                               fontSize: 12,
//                               color: glassWhite.withOpacity(0.5),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const Spacer(),

//                       // Quick Add Button (only if not selected & maxQty > 1)
//                       if (!isSelected && maxQty > 1)
//                         GestureDetector(
//                           onTap: () => _quickAddMax(eq),
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 6,
//                             ),
//                             decoration: BoxDecoration(
//                               color: neonCyan.withOpacity(0.15),
//                               borderRadius: BorderRadius.circular(10),
//                               border: Border.all(
//                                 color: neonCyan.withOpacity(0.4),
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   Icons.add_rounded,
//                                   color: neonCyan,
//                                   size: 14,
//                                 ),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   _isArabic ? 'الكل' : 'ALL',
//                                   style: _arabicAwareStyle(
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w700,
//                                     color: neonCyan,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(width: 12),

//             // SELECTION CONTROL
//             isSelected && selectedItem != null
//                 ? _buildElegantStepper(selectedItem)
//                 : _buildSelectIndicator(isSelected),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── IMAGE PLACEHOLDER ────────────────────────────────────────────────────
//   Widget _buildImagePlaceholder({bool isLoading = false}) {
//     return Container(
//       width: 64,
//       height: 64,
//       decoration: BoxDecoration(
//         color: glassWhite.withOpacity(0.06),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child:
//           isLoading
//               ? Center(
//                 child: SizedBox(
//                   width: 16,
//                   height: 16,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: neonCyan.withOpacity(0.7),
//                   ),
//                 ),
//               )
//               : Icon(
//                 Icons.sports_soccer_rounded,
//                 color: glassWhite.withOpacity(0.3),
//                 size: 26,
//               ),
//     );
//   }

//   // ─── ELEGANT STEPPER CONTROL (PREMIUM UX) ─────────────────────────────────
//   // GestureDetector _buildElegantStepper(BookingEquipment eq) {
//   //   final isAtMax = eq.quantity >= eq.maxQuantity;

//   //   // ✅ Wrap entire stepper in GestureDetector to absorb parent taps
//   //   return GestureDetector(
//   //     behavior:
//   //         HitTestBehavior.opaque, // ← Critical: absorbs taps, prevents bubbling
//   //     onTap: () {}, // ← Empty handler: consumes tap, does nothing
//   //     child: Container(
//   //       decoration: BoxDecoration(
//   //         gradient: LinearGradient(
//   //           colors: [
//   //             glassWhite.withOpacity(0.08),
//   //             glassWhite.withOpacity(0.03),
//   //           ],
//   //         ),
//   //         borderRadius: BorderRadius.circular(14),
//   //         border: Border.all(
//   //           color:
//   //               isAtMax
//   //                   ? glassWhite.withOpacity(0.2)
//   //                   : neonCyan.withOpacity(0.4),
//   //           width: 1.2,
//   //         ),
//   //         boxShadow:
//   //             isAtMax
//   //                 ? []
//   //                 : [
//   //                   BoxShadow(
//   //                     color: neonCyan.withOpacity(0.15),
//   //                     blurRadius: 12,
//   //                     spreadRadius: -3,
//   //                   ),
//   //                 ],
//   //       ),
//   //       child: Row(
//   //         mainAxisSize: MainAxisSize.min,
//   //         children: [
//   //           // Minus Button
//   //           Material(
//   //             color: Colors.transparent,
//   //             child: InkWell(
//   //               onTap: () => _updateQuantity(eq, eq.quantity - 1),
//   //               borderRadius: const BorderRadius.horizontal(
//   //                 left: Radius.circular(13),
//   //               ),
//   //               child: Container(
//   //                 padding: const EdgeInsets.all(10),
//   //                 child: Icon(Icons.remove_rounded, color: neonCyan, size: 18),
//   //               ),
//   //             ),
//   //           ),

//   //           // Quantity Display with Animation
//   //           AnimatedSwitcher(
//   //             duration: const Duration(milliseconds: 200),
//   //             transitionBuilder: (child, animation) {
//   //               return ScaleTransition(scale: animation, child: child);
//   //             },
//   //             child: Container(
//   //               key: ValueKey<int>(eq.quantity),
//   //               width: 36,
//   //               alignment: Alignment.center,
//   //               child: Text(
//   //                 '${eq.quantity}',
//   //                 style: _arabicAwareStyle(
//   //                   fontSize: 16,
//   //                   fontWeight: FontWeight.w800,
//   //                   color: isAtMax ? neonGreen : glassWhite,
//   //                 ),
//   //               ),
//   //             ),
//   //           ),

//   //           // Plus Button (LOCKED at max)
//   //           Material(
//   //             color: Colors.transparent,
//   //             child: InkWell(
//   //               // ✅ Properly locked: null callback + absorbed by parent GestureDetector
//   //               onTap:
//   //                   isAtMax ? null : () => _updateQuantity(eq, eq.quantity + 1),
//   //               borderRadius: const BorderRadius.horizontal(
//   //                 right: Radius.circular(13),
//   //               ),
//   //               splashColor:
//   //                   isAtMax ? Colors.transparent : neonCyan.withOpacity(0.2),
//   //               highlightColor:
//   //                   isAtMax ? Colors.transparent : neonCyan.withOpacity(0.1),
//   //               child: Container(
//   //                 padding: const EdgeInsets.all(10),
//   //                 child: AnimatedSwitcher(
//   //                   duration: const Duration(milliseconds: 150),
//   //                   child:
//   //                       isAtMax
//   //                           ? Icon(
//   //                             Icons.lock_outline_rounded,
//   //                             key: const ValueKey('locked'),
//   //                             color: glassWhite.withOpacity(0.3),
//   //                             size: 18,
//   //                           )
//   //                           : Icon(
//   //                             Icons.add_rounded,
//   //                             key: const ValueKey('plus'),
//   //                             color: neonCyan,
//   //                             size: 18,
//   //                           ),
//   //                 ),
//   //               ),
//   //             ),
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   //   // ✅ Optional hint on long-press (still works because outer GestureDetector only absorbs short taps)
//   // }
//   // ─── RESPONSIVE STEPPER CONTROL (ADAPTS TO ALL SCREENS) ───────────────────
//   Widget _buildElegantStepper(BookingEquipment eq, {double widthFactor = 1.0}) {
//     final isAtMax = eq.quantity >= eq.maxQuantity;

//     // ✅ Responsive sizing based on screen width
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isCompact = screenWidth < 360; // Small phones
//     final buttonSize = isCompact ? 36.0 : 44.0;
//     final quantityWidth = isCompact ? 32.0 : 40.0;
//     final iconSize = isCompact ? 16.0 : 18.0;
//     final fontSize = isCompact ? 14.0 : 16.0;

//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: () {}, // Absorb parent taps
//       child: Container(
//         constraints: BoxConstraints(
//           minWidth: isCompact ? 100 : 120,
//           maxWidth: screenWidth * 0.45, // Never exceed 45% of screen
//         ),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               glassWhite.withOpacity(0.08),
//               glassWhite.withOpacity(0.03),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(
//             color:
//                 isAtMax
//                     ? glassWhite.withOpacity(0.2)
//                     : neonCyan.withOpacity(0.4),
//             width: 1.2,
//           ),
//           boxShadow:
//               isAtMax
//                   ? []
//                   : [
//                     BoxShadow(
//                       color: neonCyan.withOpacity(0.15),
//                       blurRadius: 12,
//                       spreadRadius: -3,
//                     ),
//                   ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // ➖ Minus Button
//             Material(
//               color: Colors.transparent,
//               child: InkWell(
//                 onTap: () => _updateQuantity(eq, eq.quantity - 1),
//                 borderRadius: const BorderRadius.horizontal(
//                   left: Radius.circular(13),
//                 ),
//                 child: SizedBox(
//                   width: buttonSize,
//                   height: buttonSize,
//                   child: Icon(
//                     Icons.remove_rounded,
//                     color: neonCyan,
//                     size: iconSize,
//                   ),
//                 ),
//               ),
//             ),

//             // 🔢 Quantity Display (Flexible + Animated)
//             Flexible(
//               // ✅ Critical: allows shrinking
//               child: AnimatedSwitcher(
//                 duration: const Duration(milliseconds: 200),
//                 transitionBuilder: (child, animation) {
//                   return ScaleTransition(scale: animation, child: child);
//                 },
//                 child: Container(
//                   key: ValueKey<int>(eq.quantity),
//                   width: quantityWidth,
//                   alignment: Alignment.center,
//                   child: FittedBox(
//                     // ✅ Prevents overflow on small screens
//                     fit: BoxFit.scaleDown,
//                     child: Text(
//                       '${eq.quantity}',
//                       style: _arabicAwareStyle(
//                         fontSize: fontSize,
//                         fontWeight: FontWeight.w800,
//                         color: isAtMax ? neonGreen : glassWhite,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.visible,
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             // ➕ Plus Button (LOCKED at max)
//             Material(
//               color: Colors.transparent,
//               child: InkWell(
//                 onTap:
//                     isAtMax ? null : () => _updateQuantity(eq, eq.quantity + 1),
//                 borderRadius: const BorderRadius.horizontal(
//                   right: Radius.circular(13),
//                 ),
//                 splashColor:
//                     isAtMax ? Colors.transparent : neonCyan.withOpacity(0.2),
//                 highlightColor:
//                     isAtMax ? Colors.transparent : neonCyan.withOpacity(0.1),
//                 child: SizedBox(
//                   width: buttonSize,
//                   height: buttonSize,
//                   child: AnimatedSwitcher(
//                     duration: const Duration(milliseconds: 150),
//                     child:
//                         isAtMax
//                             ? Icon(
//                               Icons.lock_outline_rounded,
//                               key: const ValueKey('locked'),
//                               color: glassWhite.withOpacity(0.3),
//                               size: iconSize,
//                             )
//                             : Icon(
//                               Icons.add_rounded,
//                               key: const ValueKey('plus'),
//                               color: neonCyan,
//                               size: iconSize,
//                             ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── SELECT INDICATOR (for unselected items) ──────────────────────────────
//   Widget _buildSelectIndicator(bool isSelected) {
//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 200),
//       width: 44,
//       height: 44,
//       decoration: BoxDecoration(
//         gradient:
//             isSelected ? LinearGradient(colors: [neonCyan, neonGreen]) : null,
//         color: isSelected ? null : glassWhite.withOpacity(0.08),
//         shape: BoxShape.circle,
//         border: Border.all(
//           color: isSelected ? Colors.transparent : glassWhite.withOpacity(0.2),
//           width: 1.5,
//         ),
//         boxShadow:
//             isSelected
//                 ? [
//                   BoxShadow(
//                     color: neonGreen.withOpacity(0.4),
//                     blurRadius: 16,
//                     spreadRadius: -4,
//                   ),
//                 ]
//                 : null,
//       ),
//       child: Icon(
//         isSelected ? Icons.check_rounded : Icons.add_rounded,
//         color: isSelected ? deepSpace : glassWhite.withOpacity(0.7),
//         size: 22,
//       ),
//     );
//   }

//   // ─── SUMMARY BAR (mini cart at bottom) ────────────────────────────────────
//   Widget _buildSummaryBar() {
//     final totalCount = widget.selectedEquipment.fold<int>(
//       0,
//       (sum, e) => sum + e.quantity,
//     );
//     final totalPrice = widget.selectedEquipment.fold<double>(
//       0.0,
//       (sum, e) => sum + ((e.price ?? 0.0) * e.quantity),
//     );

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             glassSurface.withOpacity(0.8),
//             glassSurface.withOpacity(0.4),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: neonGreen.withOpacity(0.3)),
//         boxShadow: [
//           BoxShadow(
//             color: neonGreen.withOpacity(0.1),
//             blurRadius: 20,
//             spreadRadius: -5,
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: neonGreen.withOpacity(0.15),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(Icons.shopping_bag_rounded, color: neonGreen, size: 20),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _isArabic ? 'الملخص' : 'SELECTION SUMMARY',
//                   style: _arabicAwareStyle(
//                     fontSize: 10,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: 1.5,
//                     color: glassWhite.withOpacity(0.5),
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   '$totalCount ${'items'.tr} • \$${totalPrice.toStringAsFixed(2)}',
//                   style: _arabicAwareStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w700,
//                     color: glassWhite,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Clear All Button
//           Material(
//             color: Colors.transparent,
//             child: InkWell(
//               onTap: () {
//                 HapticFeedback.lightImpact();
//                 widget.onSelectionChanged([]);
//               },
//               borderRadius: BorderRadius.circular(10),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 8,
//                 ),
//                 decoration: BoxDecoration(
//                   color: glassWhite.withOpacity(0.08),
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: glassWhite.withOpacity(0.15)),
//                 ),
//                 child: Text(
//                   _isArabic ? 'مسح' : 'CLEAR',
//                   style: _arabicAwareStyle(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w700,
//                     color: glassWhite.withOpacity(0.8),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15, end: 0);
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../equipment/model/equipment_model.dart';

class EquipmentSelector extends StatefulWidget {
  final RxList<Map<String, dynamic>> availableEquipment;
  final RxList<BookingEquipment> selectedEquipment;
  final Function(List<BookingEquipment>) onSelectionChanged;
  final RxBool isLoading;

  const EquipmentSelector({
    super.key,
    required this.availableEquipment,
    required this.selectedEquipment,
    required this.onSelectionChanged,
    required this.isLoading,
  });

  @override
  State<EquipmentSelector> createState() => _EquipmentSelectorState();
}

class _EquipmentSelectorState extends State<EquipmentSelector>
    with SingleTickerProviderStateMixin {
  // ─── COLOR PALETTE (matches your luxury theme) ─────────────────────────────
  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color deepSpace = Color(0xFF050508);
  static const Color glassWhite = Colors.white;
  static const Color glassSurface = Color(0xFF0a0a12);

  // ─── RTL HELPER ───────────────────────────────────────────────────────────
  bool get _isArabic => Get.locale?.languageCode == 'ar';

  // ─── ARABIC-AWARE STYLE HELPER (consistent with your app) ─────────────────
  TextStyle _arabicAwareStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
    double letterSpacing = 0.5,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: _isArabic ? 'Cairo' : null,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? (_isArabic ? 1.6 : 1.5),
      letterSpacing: _isArabic ? 0.0 : letterSpacing,
      color: color ?? glassWhite,
    );
  }

  // ─── TOGGLE EQUIPMENT WITH ENHANCED FEEDBACK ──────────────────────────────
  void _toggleEquipment(Map<String, dynamic> eq) {
    HapticFeedback.mediumImpact();

    final existingIndex = widget.selectedEquipment.indexWhere(
      (e) => e.id == eq['id'],
    );

    if (existingIndex >= 0) {
      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList.removeAt(existingIndex);
      widget.onSelectionChanged(newList);
    } else {
      final maxQty = _parseQty(eq['quantity']);
      final price = _parsePrice(eq['price']);

      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList.add(
        BookingEquipment(
          id: eq['id'].toString(),
          name: eq['name'].toString(),
          image: eq['image']?.toString(),
          price: price,
          maxQuantity: maxQty,
          quantity: 1,
        ),
      );
      widget.onSelectionChanged(newList);
    }
  }

  // ─── UPDATE QUANTITY WITH SMOOTH ANIMATION ────────────────────────────────
  void _updateQuantity(BookingEquipment eq, int newQuantity) {
    if (newQuantity <= 0) {
      HapticFeedback.lightImpact();
      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList.removeWhere((e) => e.id == eq.id);
      widget.onSelectionChanged(newList);
      return;
    }

    HapticFeedback.selectionClick();
    final index = widget.selectedEquipment.indexWhere((e) => e.id == eq.id);
    if (index >= 0) {
      final newList = List<BookingEquipment>.from(widget.selectedEquipment);
      newList[index] = BookingEquipment(
        id: eq.id,
        name: eq.name,
        image: eq.image,
        price: eq.price,
        maxQuantity: eq.maxQuantity,
        quantity: newQuantity.clamp(1, eq.maxQuantity),
      );
      widget.onSelectionChanged(newList);
    }
  }

  // ─── QUICK ADD MAX QUANTITY ───────────────────────────────────────────────
  void _quickAddMax(Map<String, dynamic> eq) {
    HapticFeedback.heavyImpact();
    final maxQty = _parseQty(eq['quantity']);
    final price = _parsePrice(eq['price']);

    final newList = List<BookingEquipment>.from(widget.selectedEquipment);
    newList.removeWhere((e) => e.id == eq['id']);
    newList.add(
      BookingEquipment(
        id: eq['id'].toString(),
        name: eq['name'].toString(),
        image: eq['image']?.toString(),
        price: price,
        maxQuantity: maxQty,
        quantity: maxQty,
      ),
    );
    widget.onSelectionChanged(newList);
  }

  // ─── PARSING HELPERS ──────────────────────────────────────────────────────
  int _parseQty(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '1') ?? 1;
  }

  double _parsePrice(dynamic val) {
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString() ?? '0') ?? 0.0;
  }

  // ─── BUILD ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (widget.isLoading.value) return _buildLoadingSkeleton();
      if (widget.availableEquipment.isEmpty) return _buildEmptyState();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(),
          const SizedBox(height: 16),
          ...widget.availableEquipment.map(
            (eq) => _buildEquipmentCard(eq).animate().fadeIn(
              duration: 300.ms,
              delay: 50.ms * widget.availableEquipment.indexOf(eq),
            ),
          ),
          if (widget.selectedEquipment.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildSummaryBar(),
          ],
        ],
      );
    });
  }

  // ─── LOADING SKELETON (premium alternative to spinner) ────────────────────
  Widget _buildLoadingSkeleton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: glassWhite.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 24,
            width: 120,
            decoration: BoxDecoration(
              color: glassWhite.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(
            3,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: glassWhite.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().shimmer(duration: 1200.ms, color: glassWhite.withOpacity(0.1));
  }

  // ─── EMPTY STATE ──────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: glassWhite.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: neonCyan.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: neonCyan.withOpacity(0.8),
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'no_equipment_available'.tr,
            style: _arabicAwareStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: glassWhite.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'try_different_time'.trParams({'time': ''}),
            style: _arabicAwareStyle(
              fontSize: 13,
              color: glassWhite.withOpacity(0.4),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  // ─── SECTION HEADER ───────────────────────────────────────────────────────
  Widget _buildSectionHeader() {
    final selectedCount = widget.selectedEquipment.fold<int>(
      0,
      (sum, e) => sum + e.quantity,
    );
    final totalPrice = widget.selectedEquipment.fold<double>(
      0.0,
      (sum, e) => sum + ((e.price ?? 0.0) * e.quantity),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [neonCyan.withOpacity(0.2), neonGreen.withOpacity(0.1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: neonCyan.withOpacity(0.4)),
            ),
            child: const Icon(Icons.sports_handball, color: neonCyan, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isArabic ? 'المعدات الإضافية' : 'ADDITIONAL EQUIPMENT',
                  style: _arabicAwareStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                    color: glassWhite.withOpacity(0.5),
                  ),
                ),
                if (selectedCount > 0)
                  Text(
                    '$selectedCount ${'items_selected'.tr}',
                    style: _arabicAwareStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: neonGreen,
                    ),
                  ),
              ],
            ),
          ),
          if (selectedCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    neonGreen.withOpacity(0.2),
                    neonCyan.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: neonGreen.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.attach_money, color: neonGreen, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '\$${totalPrice.toStringAsFixed(2)}',
                    style: _arabicAwareStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: neonGreen,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ─── EQUIPMENT CARD (RESPONSIVE DESIGN) ───────────────────────────────────
  Widget _buildEquipmentCard(Map<String, dynamic> eq) {
    final isSelected = widget.selectedEquipment.any((e) => e.id == eq['id']);
    final selectedItem =
        isSelected
            ? widget.selectedEquipment.firstWhere((e) => e.id == eq['id'])
            : null;

    final maxQty = _parseQty(eq['quantity']);
    final price = _parsePrice(eq['price']);
    final name = eq['name']?.toString() ?? 'Unknown';
    final description = eq['description']?.toString();
    final imageUrl = eq['image']?.toString()?.trim();

    return GestureDetector(
      onTap: () => _toggleEquipment(eq),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutQuart,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? LinearGradient(
                    colors: [
                      neonCyan.withOpacity(0.15),
                      neonGreen.withOpacity(0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : null,
          color: isSelected ? null : glassWhite.withOpacity(0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isSelected
                    ? neonCyan.withOpacity(0.6)
                    : glassWhite.withOpacity(0.08),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: neonCyan.withOpacity(0.25),
                      blurRadius: 20,
                      spreadRadius: -5,
                      offset: const Offset(0, 8),
                    ),
                  ]
                  : null,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 340;
            final imgSize = isCompact ? 52.0 : 64.0;

            final image = _buildEqImage(
              imageUrl: imageUrl,
              size: imgSize,
              isSelected: isSelected,
            );

            final content = Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: _arabicAwareStyle(
                            fontSize: isCompact ? 14 : 16,
                            fontWeight: FontWeight.w700,
                            color:
                                isSelected
                                    ? glassWhite
                                    : glassWhite.withOpacity(0.9),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected)
                        Container(
                          margin: const EdgeInsetsDirectional.only(start: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: neonGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: neonGreen.withOpacity(0.4),
                            ),
                          ),
                          child: Text(
                            'selected'.tr.toUpperCase(),
                            style: _arabicAwareStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: neonGreen,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (description != null && description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: _arabicAwareStyle(
                        fontSize: isCompact ? 11 : 12,
                        color: glassWhite.withOpacity(0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _priceChip(price),
                      _availabilityChip(maxQty),
                      if (!isSelected && maxQty > 1) _quickAddChip(eq),
                    ],
                  ),
                ],
              ),
            );

            final control =
                isSelected && selectedItem != null
                    ? _buildElegantStepper(selectedItem, isCompact: isCompact)
                    : _buildSelectIndicator(isSelected);

            if (isCompact) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [image, const SizedBox(width: 12), content],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [control],
                  ),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                image,
                const SizedBox(width: 16),
                content,
                const SizedBox(width: 12),
                control,
              ],
            );
          },
        ),
      ),
    );
  }

  // ─── IMAGE BUILDER ────────────────────────────────────────────────────────
  Widget _buildEqImage({
    required String? imageUrl,
    required double size,
    required bool isSelected,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              isSelected
                  ? neonCyan.withOpacity(0.5)
                  : glassWhite.withOpacity(0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.5),
        child:
            imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(
                  imageUrl,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => _buildImagePlaceholder(size: size),
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return _buildImagePlaceholder(size: size, isLoading: true);
                  },
                )
                : _buildImagePlaceholder(size: size),
      ),
    );
  }

  // ─── IMAGE PLACEHOLDER ────────────────────────────────────────────────────
  Widget _buildImagePlaceholder({double size = 64, bool isLoading = false}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child:
          isLoading
              ? Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: neonCyan.withOpacity(0.7),
                  ),
                ),
              )
              : Icon(
                Icons.sports_soccer_rounded,
                color: glassWhite.withOpacity(0.3),
                size: size * 0.4,
              ),
    );
  }

  // ─── CHIP HELPERS ─────────────────────────────────────────────────────────
  Widget _priceChip(double price) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: neonGreen.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: neonGreen.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.attach_money_rounded, color: neonGreen, size: 13),
          const SizedBox(width: 4),
          Text(
            '\$${price.toStringAsFixed(2)}',
            style: _arabicAwareStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: neonGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _availabilityChip(int maxQty) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.inventory_2_outlined,
          color: glassWhite.withOpacity(0.4),
          size: 13,
        ),
        const SizedBox(width: 4),
        Text(
          '$maxQty ${'available'.tr}',
          style: _arabicAwareStyle(
            fontSize: 12,
            color: glassWhite.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  Widget _quickAddChip(Map<String, dynamic> eq) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _quickAddMax(eq),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: neonCyan.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: neonCyan.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: neonCyan, size: 14),
            const SizedBox(width: 4),
            Text(
              _isArabic ? 'الكل' : 'ALL',
              style: _arabicAwareStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: neonCyan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── RESPONSIVE STEPPER CONTROL ───────────────────────────────────────────
  Widget _buildElegantStepper(BookingEquipment eq, {bool isCompact = false}) {
    final isAtMax = eq.quantity >= eq.maxQuantity;

    final buttonSize = isCompact ? 32.0 : 44.0;
    final quantityWidth = isCompact ? 28.0 : 36.0;
    final iconSize = isCompact ? 14.0 : 18.0;
    final fontSize = isCompact ? 13.0 : 15.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        constraints: BoxConstraints(
          minWidth: isCompact ? 88 : 118,
          maxWidth: isCompact ? 110 : 140,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              glassWhite.withOpacity(0.08),
              glassWhite.withOpacity(0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isAtMax
                    ? glassWhite.withOpacity(0.2)
                    : neonCyan.withOpacity(0.4),
            width: 1.2,
          ),
          boxShadow:
              isAtMax
                  ? []
                  : [
                    BoxShadow(
                      color: neonCyan.withOpacity(0.15),
                      blurRadius: 12,
                      spreadRadius: -3,
                    ),
                  ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _updateQuantity(eq, eq.quantity - 1),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(13),
                ),
                child: SizedBox(
                  width: buttonSize,
                  height: buttonSize,
                  child: Icon(
                    Icons.remove_rounded,
                    color: neonCyan,
                    size: iconSize,
                  ),
                ),
              ),
            ),
            Flexible(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Container(
                  key: ValueKey<int>(eq.quantity),
                  width: quantityWidth,
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${eq.quantity}',
                      style: _arabicAwareStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        color: isAtMax ? neonGreen : glassWhite,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap:
                    isAtMax ? null : () => _updateQuantity(eq, eq.quantity + 1),
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(13),
                ),
                splashColor:
                    isAtMax ? Colors.transparent : neonCyan.withOpacity(0.2),
                highlightColor:
                    isAtMax ? Colors.transparent : neonCyan.withOpacity(0.1),
                child: SizedBox(
                  width: buttonSize,
                  height: buttonSize,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    child:
                        isAtMax
                            ? Icon(
                              Icons.lock_outline_rounded,
                              key: const ValueKey('locked'),
                              color: glassWhite.withOpacity(0.3),
                              size: iconSize,
                            )
                            : Icon(
                              Icons.add_rounded,
                              key: const ValueKey('plus'),
                              color: neonCyan,
                              size: iconSize,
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

  // ─── SELECT INDICATOR ─────────────────────────────────────────────────────
  Widget _buildSelectIndicator(bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient:
            isSelected ? LinearGradient(colors: [neonCyan, neonGreen]) : null,
        color: isSelected ? null : glassWhite.withOpacity(0.08),
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? Colors.transparent : glassWhite.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow:
            isSelected
                ? [
                  BoxShadow(
                    color: neonGreen.withOpacity(0.4),
                    blurRadius: 16,
                    spreadRadius: -4,
                  ),
                ]
                : null,
      ),
      child: Icon(
        isSelected ? Icons.check_rounded : Icons.add_rounded,
        color: isSelected ? deepSpace : glassWhite.withOpacity(0.7),
        size: 22,
      ),
    );
  }

  // ─── SUMMARY BAR ──────────────────────────────────────────────────────────
  Widget _buildSummaryBar() {
    final totalCount = widget.selectedEquipment.fold<int>(
      0,
      (sum, e) => sum + e.quantity,
    );
    final totalPrice = widget.selectedEquipment.fold<double>(
      0.0,
      (sum, e) => sum + ((e.price ?? 0.0) * e.quantity),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            glassSurface.withOpacity(0.8),
            glassSurface.withOpacity(0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: neonGreen.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: neonGreen.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: neonGreen.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_bag_rounded, color: neonGreen, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isArabic ? 'الملخص' : 'SELECTION SUMMARY',
                  style: _arabicAwareStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: glassWhite.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$totalCount ${'items'.tr} • \$${totalPrice.toStringAsFixed(2)}',
                  style: _arabicAwareStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: glassWhite,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                widget.onSelectionChanged([]);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: glassWhite.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: glassWhite.withOpacity(0.15)),
                ),
                child: Text(
                  _isArabic ? 'مسح' : 'CLEAR',
                  style: _arabicAwareStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: glassWhite.withOpacity(0.8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15, end: 0);
  }
}
