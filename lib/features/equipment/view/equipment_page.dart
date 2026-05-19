// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import '../controller/equipment_controller.dart';
// import '../model/equipment_model.dart';

// class EquipmentPage extends StatelessWidget {
//   EquipmentPage({super.key});

//   final EquipmentController controller = Get.put(EquipmentController());

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       behavior: HitTestBehavior.opaque,
//       onTap: () {
//         FocusScope.of(context).unfocus(); // 👈 dismiss keyboard
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFF050508),
//         body: SafeArea(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildHeader(),
//               Expanded(
//                 child: Obx(() {
//                   if (controller.isLoading.value) {
//                     return const Center(
//                       child: CircularProgressIndicator(
//                         color: Color(0xFF00FF88),
//                       ),
//                     );
//                   }
//                   if (controller.clubEquipment.isEmpty) {
//                     return _buildEmptyState();
//                   }
//                   return _buildEquipmentList();
//                 }),
//               ),
//             ],
//           ),
//         ),
//         floatingActionButton: _buildFAB(),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
//       child: Row(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               color: const Color(0xFF00FF88).withOpacity(0.12),
//               borderRadius: BorderRadius.circular(14),
//               border: Border.all(
//                 color: const Color(0xFF00FF88).withOpacity(0.3),
//               ),
//             ),
//             child: const Icon(
//               Icons.sports_handball_rounded,
//               color: Color(0xFF00FF88),
//               size: 22,
//             ),
//           ),
//           const SizedBox(width: 14),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'equipment'.tr,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   letterSpacing: 0.3,
//                 ),
//               ),
//               Obx(
//                 () => Text(
//                   '${controller.clubEquipment.length} ${'items'.tr}',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.4),
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const Spacer(),
//           // Refresh button
//           GestureDetector(
//             onTap: controller.fetchClubEquipment,
//             child: Container(
//               width: 40,
//               height: 40,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.05),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.white.withOpacity(0.1)),
//               ),
//               child: Icon(
//                 Icons.refresh_rounded,
//                 color: Colors.white.withOpacity(0.6),
//                 size: 20,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEquipmentList() {
//     return RefreshIndicator(
//       onRefresh: controller.fetchClubEquipment,
//       color: const Color(0xFF00FF88),
//       backgroundColor: const Color(0xFF0A0A0F),
//       child: ListView.builder(
//         padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
//         itemCount: controller.clubEquipment.length,
//         itemBuilder: (context, index) {
//           final item = controller.clubEquipment[index];
//           return _buildEquipmentCard(item);
//         },
//       ),
//     );
//   }

//   Widget _buildEquipmentCard(EquipmentModel item) {
//     final isActive = item.isActive ?? true;
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0D0D14),
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(
//           color:
//               isActive
//                   ? const Color(0xFF00FF88).withOpacity(0.15)
//                   : Colors.white.withOpacity(0.06),
//         ),
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(18),
//           onTap: () => _showEditSheet(item),
//           child: Padding(
//             padding: const EdgeInsets.all(14),
//             child: Row(
//               children: [
//                 // Image
//                 _buildItemImage(item.image, isActive),
//                 const SizedBox(width: 14),
//                 // Info
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               item.name,
//                               style: TextStyle(
//                                 color:
//                                     isActive
//                                         ? Colors.white
//                                         : Colors.white.withOpacity(0.45),
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                           // Active badge
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 3,
//                             ),
//                             decoration: BoxDecoration(
//                               color:
//                                   isActive
//                                       ? const Color(
//                                         0xFF00FF88,
//                                       ).withOpacity(0.12)
//                                       : Colors.red.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(
//                                 color:
//                                     isActive
//                                         ? const Color(
//                                           0xFF00FF88,
//                                         ).withOpacity(0.3)
//                                         : Colors.red.withOpacity(0.25),
//                               ),
//                             ),
//                             child: Text(
//                               isActive ? 'active'.tr : 'inactive'.tr,
//                               style: TextStyle(
//                                 color:
//                                     isActive
//                                         ? const Color(0xFF00FF88)
//                                         : Colors.red,
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Row(
//                         children: [
//                           _buildStatChip(
//                             Icons.inventory_2_outlined,
//                             '${item.quantity ?? 0}',
//                             const Color(0xFF00D9FF),
//                           ),
//                           const SizedBox(width: 8),
//                           _buildStatChip(
//                             Icons.attach_money_rounded,
//                             item.price != null
//                                 ? '${item.price!.toStringAsFixed(0)}'
//                                 : '-',
//                             const Color(0xFFFFD700),
//                           ),
//                         ],
//                       ),
//                       if (item.description != null &&
//                           item.description!.isNotEmpty) ...[
//                         const SizedBox(height: 4),
//                         Text(
//                           item.description!,
//                           style: TextStyle(
//                             color: Colors.white.withOpacity(0.35),
//                             fontSize: 11,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Icon(
//                   Icons.chevron_right_rounded,
//                   color: Colors.white.withOpacity(0.2),
//                   size: 20,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildItemImage(String? imageUrl, bool isActive) {
//     return Stack(
//       children: [
//         Container(
//           width: 62,
//           height: 62,
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.05),
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(color: Colors.white.withOpacity(0.08)),
//           ),
//           clipBehavior: Clip.hardEdge,
//           child:
//               imageUrl != null && imageUrl.trim().isNotEmpty
//                   ? Image.network(
//                     imageUrl.trim(),
//                     fit: BoxFit.cover,
//                     errorBuilder:
//                         (_, __, ___) => Icon(
//                           Icons.sports_handball_rounded,
//                           color: Colors.white.withOpacity(0.25),
//                           size: 28,
//                         ),
//                   )
//                   : Icon(
//                     Icons.sports_handball_rounded,
//                     color: Colors.white.withOpacity(0.25),
//                     size: 28,
//                   ),
//         ),
//         if (!isActive)
//           Container(
//             width: 62,
//             height: 62,
//             decoration: BoxDecoration(
//               color: Colors.black.withOpacity(0.5),
//               borderRadius: BorderRadius.circular(14),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildStatChip(IconData icon, String value, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, color: color, size: 12),
//           const SizedBox(width: 4),
//           Text(
//             value,
//             style: TextStyle(
//               color: color,
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: 80,
//             height: 80,
//             decoration: BoxDecoration(
//               color: const Color(0xFF00FF88).withOpacity(0.08),
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(
//               Icons.sports_handball_rounded,
//               color: Color(0xFF00FF88),
//               size: 36,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'no_equipment'.tr,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 17,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'add_equipment_hint'.tr,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.4),
//               fontSize: 13,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFAB() {
//     return GestureDetector(
//       onTap: _showAddSheet,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 120), // 👈 Add this line
//         height: 54,
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [Color(0xFF00FF88), Color(0xFF00D9A0)],
//           ),
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: const Color(0xFF00FF88).withOpacity(0.35),
//               blurRadius: 20,
//               offset: const Offset(0, 6),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.add_rounded, color: Color(0xFF050508), size: 22),
//             const SizedBox(width: 8),
//             Text(
//               'add_equipment'.tr,
//               style: const TextStyle(
//                 color: Color(0xFF050508),
//                 fontWeight: FontWeight.bold,
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── BOTTOM SHEETS ────────────────────────────────────────────────────────

//   void _showAddSheet() async {
//     await controller.fetchAvailableTemplates();

//     Get.bottomSheet(
//       SafeArea(
//         // 👈 ADD THIS
//         child: _AddEquipmentSheet(controller: controller),
//       ),
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//     );
//   }

//   void _showEditSheet(EquipmentModel item) {
//     Get.bottomSheet(
//       SafeArea(
//         // 👈 ADD THIS
//         child: _EditEquipmentSheet(controller: controller, item: item),
//       ),
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//     );
//   }
// }

// // ─── ADD EQUIPMENT SHEET ──────────────────────────────────────────────────────

// class _AddEquipmentSheet extends StatefulWidget {
//   final EquipmentController controller;
//   const _AddEquipmentSheet({required this.controller});

//   @override
//   State<_AddEquipmentSheet> createState() => _AddEquipmentSheetState();
// }

// class _AddEquipmentSheetState extends State<_AddEquipmentSheet> {
//   EquipmentModel? selectedTemplate;
//   final quantityController = TextEditingController(text: '1');
//   final priceController = TextEditingController();

//   @override
//   void dispose() {
//     quantityController.dispose();
//     priceController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bottomInset = MediaQuery.of(context).viewInsets.bottom;
//     return Container(
//       margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
//       padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0D0D14),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _sheetHandle(),
//           const SizedBox(height: 16),
//           Text(
//             'add_equipment'.tr,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 18),
//           // Template selector
//           Text(
//             'select_equipment'.tr,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.55),
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Obx(() {
//             if (widget.controller.isLoading.value) {
//               return const Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(16),
//                   child: CircularProgressIndicator(
//                     color: Color(0xFF00FF88),
//                     strokeWidth: 2,
//                   ),
//                 ),
//               );
//             }
//             if (widget.controller.availableTemplates.isEmpty) {
//               return Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Text(
//                   'no_templates_available'.tr,
//                   style: TextStyle(color: Colors.white.withOpacity(0.4)),
//                 ),
//               );
//             }
//             return SizedBox(
//               height: 100,
//               child: ListView.builder(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: widget.controller.availableTemplates.length,
//                 itemBuilder: (context, i) {
//                   final t = widget.controller.availableTemplates[i];
//                   final isSelected = selectedTemplate?.id == t.id;
//                   return GestureDetector(
//                     onTap: () {
//                       HapticFeedback.selectionClick();
//                       setState(() => selectedTemplate = t);
//                     },
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       width: 80,
//                       margin: const EdgeInsets.only(right: 10),
//                       decoration: BoxDecoration(
//                         color:
//                             isSelected
//                                 ? const Color(0xFF00FF88).withOpacity(0.12)
//                                 : Colors.white.withOpacity(0.04),
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(
//                           color:
//                               isSelected
//                                   ? const Color(0xFF00FF88).withOpacity(0.6)
//                                   : Colors.white.withOpacity(0.08),
//                           width: isSelected ? 1.5 : 1,
//                         ),
//                       ),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child:
//                                 t.image != null && t.image!.trim().isNotEmpty
//                                     ? Image.network(
//                                       t.image!.trim(),
//                                       width: 40,
//                                       height: 40,
//                                       fit: BoxFit.cover,
//                                       errorBuilder:
//                                           (_, __, ___) => Icon(
//                                             Icons.sports_handball_rounded,
//                                             color: Colors.white.withOpacity(
//                                               0.4,
//                                             ),
//                                             size: 28,
//                                           ),
//                                     )
//                                     : Icon(
//                                       Icons.sports_handball_rounded,
//                                       color: Colors.white.withOpacity(0.4),
//                                       size: 28,
//                                     ),
//                           ),
//                           const SizedBox(height: 6),
//                           Text(
//                             t.name,
//                             style: TextStyle(
//                               color:
//                                   isSelected
//                                       ? const Color(0xFF00FF88)
//                                       : Colors.white.withOpacity(0.7),
//                               fontSize: 11,
//                               fontWeight: FontWeight.w500,
//                             ),
//                             textAlign: TextAlign.center,
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             );
//           }),
//           const SizedBox(height: 16),
//           // Quantity & Price row
//           Row(
//             children: [
//               Expanded(
//                 child: _buildInputField(
//                   label: 'quantity'.tr,
//                   controller: quantityController,
//                   icon: Icons.inventory_2_outlined,
//                   color: const Color(0xFF00D9FF),
//                   keyboardType: TextInputType.number,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: _buildInputField(
//                   label: 'price'.tr,
//                   controller: priceController,
//                   icon: Icons.attach_money_rounded,
//                   color: const Color(0xFFFFD700),
//                   keyboardType: const TextInputType.numberWithOptions(
//                     decimal: true,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           // Submit
//           Obx(
//             () => _buildSubmitButton(
//               label: 'add'.tr,
//               color: const Color(0xFF00FF88),
//               isLoading: widget.controller.isSubmitting.value,
//               onTap: () async {
//                 if (selectedTemplate == null) return;
//                 final qty = int.tryParse(quantityController.text) ?? 1;
//                 final price = double.tryParse(priceController.text) ?? 0;
//                 final ok = await widget.controller.addEquipmentToClub(
//                   equipmentId: selectedTemplate!.id,
//                   quantity: qty,
//                   price: price,
//                 );
//                 if (ok) Get.back();
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─── EDIT EQUIPMENT SHEET ─────────────────────────────────────────────────────

// class _EditEquipmentSheet extends StatefulWidget {
//   final EquipmentController controller;
//   final EquipmentModel item;
//   const _EditEquipmentSheet({required this.controller, required this.item});

//   @override
//   State<_EditEquipmentSheet> createState() => _EditEquipmentSheetState();
// }

// class _EditEquipmentSheetState extends State<_EditEquipmentSheet> {
//   late TextEditingController quantityController;
//   late TextEditingController priceController;
//   late TextEditingController deleteQuantityController;
//   late bool isActive;

//   @override
//   void initState() {
//     super.initState();
//     quantityController = TextEditingController(
//       text: widget.item.quantity?.toString() ?? '',
//     );
//     priceController = TextEditingController(
//       text: widget.item.price?.toStringAsFixed(2) ?? '',
//     );
//     deleteQuantityController = TextEditingController(text: '1');
//     isActive = widget.item.isActive ?? true;
//   }

//   @override
//   void dispose() {
//     quantityController.dispose();
//     priceController.dispose();
//     deleteQuantityController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bottomInset = MediaQuery.of(context).viewInsets.bottom;
//     return Container(
//       margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
//       padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
//       decoration: BoxDecoration(
//         color: const Color(0xFF0D0D14),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _sheetHandle(),
//           const SizedBox(height: 16),
//           // Header with image
//           Row(
//             children: [
//               Container(
//                 width: 52,
//                 height: 52,
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.05),
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(color: Colors.white.withOpacity(0.08)),
//                 ),
//                 clipBehavior: Clip.hardEdge,
//                 child:
//                     widget.item.image != null &&
//                             widget.item.image!.trim().isNotEmpty
//                         ? Image.network(
//                           widget.item.image!.trim(),
//                           fit: BoxFit.cover,
//                           errorBuilder:
//                               (_, __, ___) => Icon(
//                                 Icons.sports_handball_rounded,
//                                 color: Colors.white.withOpacity(0.25),
//                               ),
//                         )
//                         : Icon(
//                           Icons.sports_handball_rounded,
//                           color: Colors.white.withOpacity(0.25),
//                         ),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       widget.item.name,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     if (widget.item.description != null &&
//                         widget.item.description!.isNotEmpty)
//                       Text(
//                         widget.item.description!,
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.4),
//                           fontSize: 12,
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           // Active toggle
//           GestureDetector(
//             onTap: () async {
//               HapticFeedback.selectionClick();

//               final newValue = !isActive;

//               // optimistic UI update
//               setState(() => isActive = newValue);

//               final success = await widget.controller.updateClubEquipment(
//                 clubEquipmentId: widget.item.id,
//                 isActive: newValue,
//               );

//               if (!success) {
//                 // rollback if API fails
//                 setState(() => isActive = !newValue);
//               }
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.04),
//                 borderRadius: BorderRadius.circular(14),
//                 border: Border.all(color: Colors.white.withOpacity(0.08)),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.power_settings_new_rounded,
//                     color:
//                         isActive
//                             ? const Color(0xFF00FF88)
//                             : Colors.white.withOpacity(0.3),
//                     size: 20,
//                   ),
//                   const SizedBox(width: 12),
//                   Text(
//                     'active_status'.tr,
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.7),
//                       fontSize: 14,
//                     ),
//                   ),
//                   const Spacer(),
//                   AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     width: 44,
//                     height: 24,
//                     decoration: BoxDecoration(
//                       color:
//                           isActive
//                               ? const Color(0xFF00FF88).withOpacity(0.2)
//                               : Colors.white.withOpacity(0.08),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color:
//                             isActive
//                                 ? const Color(0xFF00FF88).withOpacity(0.5)
//                                 : Colors.white.withOpacity(0.15),
//                       ),
//                     ),
//                     child: Align(
//                       alignment:
//                           isActive
//                               ? Alignment.centerRight
//                               : Alignment.centerLeft,
//                       child: Container(
//                         width: 18,
//                         height: 18,
//                         margin: const EdgeInsets.symmetric(horizontal: 3),
//                         decoration: BoxDecoration(
//                           color:
//                               isActive
//                                   ? const Color(0xFF00FF88)
//                                   : Colors.white.withOpacity(0.3),
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//           // Quantity & Price
//           Row(
//             children: [
//               Expanded(
//                 child: _buildInputField(
//                   label: 'quantity'.tr,
//                   controller: quantityController,
//                   icon: Icons.inventory_2_outlined,
//                   color: const Color(0xFF00D9FF),
//                   keyboardType: TextInputType.number,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: _buildInputField(
//                   label: 'price'.tr,
//                   controller: priceController,
//                   icon: Icons.attach_money_rounded,
//                   color: const Color(0xFFFFD700),
//                   keyboardType: const TextInputType.numberWithOptions(
//                     decimal: true,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           // Update button
//           Obx(
//             () => _buildSubmitButton(
//               label: 'update'.tr,
//               color: const Color(0xFF00D9FF),
//               isLoading: widget.controller.isSubmitting.value,
//               onTap: () async {
//                 final qty = int.tryParse(quantityController.text);
//                 final price = double.tryParse(priceController.text);
//                 final ok = await widget.controller.updateClubEquipment(
//                   clubEquipmentId: widget.item.id,
//                   quantity: qty,
//                   price: price,
//                   isActive: isActive,
//                 );
//                 if (ok) Get.back();
//               },
//             ),
//           ),
//           const SizedBox(height: 10),
//           // Delete section
//           Container(
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.05),
//               borderRadius: BorderRadius.circular(14),
//               border: Border.all(color: Colors.red.withOpacity(0.15)),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'remove_equipment'.tr,
//                   style: const TextStyle(
//                     color: Colors.red,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Row(
//                   children: [
//                     // Expanded(
//                     //   child: _buildInputField(
//                     //     label: 'qty_to_remove'.tr,
//                     //     controller: deleteQuantityController,
//                     //     icon: Icons.remove_circle_outline,
//                     //     color: Colors.red,
//                     //     keyboardType: TextInputType.number,
//                     //   ),
//                     // ),
//                     // const SizedBox(width: 12),
//                     Expanded(
//                       child: Obx(
//                         () => GestureDetector(
//                           onTap:
//                               widget.controller.isSubmitting.value
//                                   ? null
//                                   : () => _confirmDelete(),
//                           child: Container(
//                             height: 50,
//                             padding: const EdgeInsets.symmetric(horizontal: 16),
//                             decoration: BoxDecoration(
//                               color: Colors.red.withOpacity(0.15),
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                 color: Colors.red.withOpacity(0.3),
//                               ),
//                             ),
//                             child: Center(
//                               child:
//                                   widget.controller.isSubmitting.value
//                                       ? const SizedBox(
//                                         width: 18,
//                                         height: 18,
//                                         child: CircularProgressIndicator(
//                                           color: Colors.red,
//                                           strokeWidth: 2,
//                                         ),
//                                       )
//                                       : const Icon(
//                                         Icons.delete_outline_rounded,
//                                         color: Colors.red,
//                                         size: 22,
//                                       ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // void _confirmDelete() {
//   //   final qty = int.tryParse(deleteQuantityController.text) ?? 1;
//   //   Get.dialog(
//   //     AlertDialog(
//   //       backgroundColor: const Color(0xFF0D0D14),
//   //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//   //       title: Text(
//   //         'confirm_delete'.tr,
//   //         style: const TextStyle(color: Colors.white),
//   //       ),
//   //       content: Text(
//   //         '${'remove_qty'.tr}: $qty',
//   //         style: TextStyle(color: Colors.white.withOpacity(0.6)),
//   //       ),
//   //       actions: [
//   //         TextButton(
//   //           onPressed: () => Get.back(),
//   //           child: Text(
//   //             'cancel'.tr,
//   //             style: TextStyle(color: Colors.white.withOpacity(0.5)),
//   //           ),
//   //         ),
//   //         TextButton(
//   //           onPressed: () async {
//   //             Get.back();
//   //             final ok = await widget.controller.deleteClubEquipment(
//   //               clubEquipmentId: widget.item.id,
//   //               quantity: qty,
//   //             );
//   //             if (ok) Get.back();
//   //           },
//   //           child: Text('delete'.tr, style: const TextStyle(color: Colors.red)),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }

//   void _confirmDelete() {
//     final qty = int.tryParse(deleteQuantityController.text) ?? 1;

//     Get.dialog(
//       Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 24),
//         child: Container(
//           constraints: const BoxConstraints(maxWidth: 320),
//           padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
//           decoration: BoxDecoration(
//             color: const Color(0xFF0D0D14),
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: Colors.white.withOpacity(0.08)),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.4),
//                 blurRadius: 24,
//                 offset: const Offset(0, 12),
//               ),
//             ],
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // 🗑️ Contextual Icon
//               Container(
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFFF3B30).withOpacity(0.12),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: const Icon(
//                   Icons.inventory_2_outlined,
//                   color: Color(0xFFFF3B30),
//                   size: 30,
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // 📝 Title
//               Text(
//                 'confirm_delete'.tr,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 20,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: 0.3,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 8),

//               // 💬 Quantity Message
//               // RichText(
//               //   textAlign: TextAlign.center,
//               //   text: TextSpan(
//               //     text: '${'remove_qty'.tr}: ',
//               //     style: TextStyle(
//               //       color: Colors.white.withOpacity(0.6),
//               //       fontSize: 14.5,
//               //       height: 1.5,
//               //     ),
//               //     children: [
//               //       TextSpan(
//               //         text: '$qty',
//               //         style: const TextStyle(
//               //           color: Colors.white,
//               //           fontWeight: FontWeight.w600,
//               //           fontSize: 15,
//               //         ),
//               //       ),
//               //     ],
//               //   ),
//               // ),
//               const SizedBox(height: 24),

//               // 🔘 Action Buttons
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Get.back(),
//                       style: OutlinedButton.styleFrom(
//                         foregroundColor: Colors.white.withOpacity(0.8),
//                         side: BorderSide(color: Colors.white.withOpacity(0.15)),
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: Text(
//                         'cancel'.tr,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w600,
//                           fontSize: 15,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () async {
//                         Get.back(); // Close dialog immediately
//                         final ok = await widget.controller.deleteClubEquipment(
//                           clubEquipmentId: widget.item.id,
//                           quantity: qty,
//                         );
//                         if (ok)
//                           Get.back(); // Close parent route/sheet on success
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFFFF3B30),
//                         foregroundColor: Colors.white,
//                         elevation: 0,
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: Text(
//                         'delete'.tr,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w700,
//                           fontSize: 15,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//       barrierColor: Colors.black.withOpacity(0.6),
//       barrierDismissible: false,
//       transitionDuration: const Duration(milliseconds: 300),
//     );
//   }
// }

// // ─── SHARED HELPERS ───────────────────────────────────────────────────────────

// Widget _sheetHandle() {
//   return Center(
//     child: Container(
//       width: 36,
//       height: 4,
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(2),
//       ),
//     ),
//   );
// }

// Widget _buildInputField({
//   required String label,
//   required TextEditingController controller,
//   required IconData icon,
//   required Color color,
//   TextInputType keyboardType = TextInputType.text,
// }) {
//   return Container(
//     decoration: BoxDecoration(
//       color: Colors.white.withOpacity(0.04),
//       borderRadius: BorderRadius.circular(12),
//       border: Border.all(color: Colors.white.withOpacity(0.08)),
//     ),
//     child: TextField(
//       controller: controller,
//       keyboardType: keyboardType,
//       style: const TextStyle(color: Colors.white, fontSize: 14),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: TextStyle(
//           color: Colors.white.withOpacity(0.4),
//           fontSize: 12,
//         ),
//         prefixIcon: Icon(icon, color: color, size: 18),
//         border: InputBorder.none,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//       ),
//     ),
//   );
// }

// Widget _buildSubmitButton({
//   required String label,
//   required Color color,
//   required bool isLoading,
//   required VoidCallback onTap,
// }) {
//   return GestureDetector(
//     onTap: isLoading ? null : onTap,
//     child: AnimatedContainer(
//       duration: const Duration(milliseconds: 200),
//       width: double.infinity,
//       height: 50,
//       decoration: BoxDecoration(
//         color: color.withOpacity(isLoading ? 0.1 : 0.15),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: color.withOpacity(isLoading ? 0.2 : 0.4)),
//       ),
//       child: Center(
//         child:
//             isLoading
//                 ? SizedBox(
//                   width: 20,
//                   height: 20,
//                   child: CircularProgressIndicator(
//                     color: color,
//                     strokeWidth: 2,
//                   ),
//                 )
//                 : Text(
//                   label,
//                   style: TextStyle(
//                     color: color,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 15,
//                   ),
//                 ),
//       ),
//     ),
//   );
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/equipment_controller.dart';
import '../model/equipment_model.dart';

class EquipmentPage extends StatelessWidget {
  EquipmentPage({super.key});

  final EquipmentController controller = Get.put(EquipmentController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00FF88)),
                  );
                }
                if (controller.clubEquipment.isEmpty) {
                  return _buildEmptyState();
                }
                return _buildEquipmentList();
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF00FF88).withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF00FF88).withOpacity(0.3),
              ),
            ),
            child: const Icon(
              Icons.sports_handball_rounded,
              color: Color(0xFF00FF88),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'equipment'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
              Obx(
                () => Text(
                  '${controller.clubEquipment.length} ${'items'.tr}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          // Refresh button
          GestureDetector(
            onTap: controller.fetchClubEquipment,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Icon(
                Icons.refresh_rounded,
                color: Colors.white.withOpacity(0.6),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentList() {
    return RefreshIndicator(
      onRefresh: controller.fetchClubEquipment,
      color: const Color(0xFF00FF88),
      backgroundColor: const Color(0xFF0A0A0F),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: controller.clubEquipment.length,
        itemBuilder: (context, index) {
          final item = controller.clubEquipment[index];
          return _buildEquipmentCard(item);
        },
      ),
    );
  }

  Widget _buildEquipmentCard(EquipmentModel item) {
    final isActive = item.isActive ?? true;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              isActive
                  ? const Color(0xFF00FF88).withOpacity(0.15)
                  : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _showEditSheet(item),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Image
                _buildItemImage(item.image, isActive),
                const SizedBox(width: 14),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: TextStyle(
                                color:
                                    isActive
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.45),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          // Active badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isActive
                                      ? const Color(
                                        0xFF00FF88,
                                      ).withOpacity(0.12)
                                      : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color:
                                    isActive
                                        ? const Color(
                                          0xFF00FF88,
                                        ).withOpacity(0.3)
                                        : Colors.red.withOpacity(0.25),
                              ),
                            ),
                            child: Text(
                              isActive ? 'active'.tr : 'inactive'.tr,
                              style: TextStyle(
                                color:
                                    isActive
                                        ? const Color(0xFF00FF88)
                                        : Colors.red,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _buildStatChip(
                            Icons.inventory_2_outlined,
                            '${item.quantity ?? 0}',
                            const Color(0xFF00D9FF),
                          ),
                          const SizedBox(width: 8),
                          _buildStatChip(
                            Icons.attach_money_rounded,
                            item.price != null
                                ? '${item.price!.toStringAsFixed(0)}'
                                : '-',
                            const Color(0xFFFFD700),
                          ),
                        ],
                      ),
                      if (item.description != null &&
                          item.description!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.description!,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.35),
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withOpacity(0.2),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemImage(String? imageUrl, bool isActive) {
    return Stack(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          clipBehavior: Clip.hardEdge,
          child:
              imageUrl != null && imageUrl.trim().isNotEmpty
                  ? Image.network(
                    imageUrl.trim(),
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Icon(
                          Icons.sports_handball_rounded,
                          color: Colors.white.withOpacity(0.25),
                          size: 28,
                        ),
                  )
                  : Icon(
                    Icons.sports_handball_rounded,
                    color: Colors.white.withOpacity(0.25),
                    size: 28,
                  ),
        ),
        if (!isActive)
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
      ],
    );
  }

  Widget _buildStatChip(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF00FF88).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sports_handball_rounded,
              color: Color(0xFF00FF88),
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'no_equipment'.tr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'add_equipment_hint'.tr,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: _showAddSheet,
      child: Container(
        margin: const EdgeInsets.only(bottom: 120),
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00FF88), Color(0xFF00D9A0)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00FF88).withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_rounded, color: Color(0xFF050508), size: 22),
            const SizedBox(width: 8),
            Text(
              'add_equipment'.tr,
              style: const TextStyle(
                color: Color(0xFF050508),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── BOTTOM SHEETS ────────────────────────────────────────────────────────

  void _showAddSheet() async {
    await controller.fetchAvailableTemplates();

    Get.bottomSheet(
      SafeArea(child: _AddEquipmentSheet(controller: controller)),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showEditSheet(EquipmentModel item) {
    Get.bottomSheet(
      SafeArea(child: _EditEquipmentSheet(controller: controller, item: item)),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

// ─── ADD EQUIPMENT SHEET ──────────────────────────────────────────────────────

class _AddEquipmentSheet extends StatefulWidget {
  final EquipmentController controller;
  const _AddEquipmentSheet({required this.controller});

  @override
  State<_AddEquipmentSheet> createState() => _AddEquipmentSheetState();
}

class _AddEquipmentSheetState extends State<_AddEquipmentSheet> {
  EquipmentModel? selectedTemplate;
  final quantityController = TextEditingController(text: '1');
  final priceController = TextEditingController();

  @override
  void dispose() {
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    // ✅ FIX: GestureDetector wrapping the entire sheet dismisses the keyboard
    // when the user taps outside a TextField, preventing the focus trap.
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D14),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHandle(),
            const SizedBox(height: 16),
            Text(
              'add_equipment'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            // Template selector
            Text(
              'select_equipment'.tr,
              style: TextStyle(
                color: Colors.white.withOpacity(0.55),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (widget.controller.isLoading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(
                      color: Color(0xFF00FF88),
                      strokeWidth: 2,
                    ),
                  ),
                );
              }
              if (widget.controller.availableTemplates.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'no_templates_available'.tr,
                    style: TextStyle(color: Colors.white.withOpacity(0.4)),
                  ),
                );
              }
              return SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.controller.availableTemplates.length,
                  itemBuilder: (context, i) {
                    final t = widget.controller.availableTemplates[i];
                    final isSelected = selectedTemplate?.id == t.id;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => selectedTemplate = t);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 80,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? const Color(0xFF00FF88).withOpacity(0.12)
                                  : Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                isSelected
                                    ? const Color(0xFF00FF88).withOpacity(0.6)
                                    : Colors.white.withOpacity(0.08),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child:
                                  t.image != null && t.image!.trim().isNotEmpty
                                      ? Image.network(
                                        t.image!.trim(),
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (_, __, ___) => Icon(
                                              Icons.sports_handball_rounded,
                                              color: Colors.white.withOpacity(
                                                0.4,
                                              ),
                                              size: 28,
                                            ),
                                      )
                                      : Icon(
                                        Icons.sports_handball_rounded,
                                        color: Colors.white.withOpacity(0.4),
                                        size: 28,
                                      ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t.name,
                              style: TextStyle(
                                color:
                                    isSelected
                                        ? const Color(0xFF00FF88)
                                        : Colors.white.withOpacity(0.7),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 16),
            // Quantity & Price row
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    label: 'quantity'.tr,
                    controller: quantityController,
                    icon: Icons.inventory_2_outlined,
                    color: const Color(0xFF00D9FF),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInputField(
                    label: 'price'.tr,
                    controller: priceController,
                    icon: Icons.attach_money_rounded,
                    color: const Color(0xFFFFD700),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Submit
            Obx(
              () => _buildSubmitButton(
                label: 'add'.tr,
                color: const Color(0xFF00FF88),
                isLoading: widget.controller.isSubmitting.value,
                onTap: () async {
                  if (selectedTemplate == null) return;
                  final qty = int.tryParse(quantityController.text) ?? 1;
                  final price = double.tryParse(priceController.text) ?? 0;
                  final ok = await widget.controller.addEquipmentToClub(
                    equipmentId: selectedTemplate!.id,
                    quantity: qty,
                    price: price,
                  );
                  if (ok) Get.back();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── EDIT EQUIPMENT SHEET ─────────────────────────────────────────────────────

class _EditEquipmentSheet extends StatefulWidget {
  final EquipmentController controller;
  final EquipmentModel item;
  const _EditEquipmentSheet({required this.controller, required this.item});

  @override
  State<_EditEquipmentSheet> createState() => _EditEquipmentSheetState();
}

class _EditEquipmentSheetState extends State<_EditEquipmentSheet> {
  late TextEditingController quantityController;
  late TextEditingController priceController;
  late TextEditingController deleteQuantityController;
  late bool isActive;

  @override
  void initState() {
    super.initState();
    quantityController = TextEditingController(
      text: widget.item.quantity?.toString() ?? '',
    );
    priceController = TextEditingController(
      text: widget.item.price?.toStringAsFixed(2) ?? '',
    );
    deleteQuantityController = TextEditingController(text: '1');
    isActive = widget.item.isActive ?? true;
  }

  @override
  void dispose() {
    quantityController.dispose();
    priceController.dispose();
    deleteQuantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    // ✅ FIX: GestureDetector wrapping the entire sheet dismisses the keyboard
    // when the user taps outside a TextField, preventing the focus trap.
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D14),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHandle(),
            const SizedBox(height: 16),
            // Header with image
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child:
                      widget.item.image != null &&
                              widget.item.image!.trim().isNotEmpty
                          ? Image.network(
                            widget.item.image!.trim(),
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Icon(
                                  Icons.sports_handball_rounded,
                                  color: Colors.white.withOpacity(0.25),
                                ),
                          )
                          : Icon(
                            Icons.sports_handball_rounded,
                            color: Colors.white.withOpacity(0.25),
                          ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.item.description != null &&
                          widget.item.description!.isNotEmpty)
                        Text(
                          widget.item.description!,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Active toggle
            GestureDetector(
              onTap: () async {
                HapticFeedback.selectionClick();

                final newValue = !isActive;

                // optimistic UI update
                setState(() => isActive = newValue);

                final success = await widget.controller.updateClubEquipment(
                  clubEquipmentId: widget.item.id,
                  isActive: newValue,
                );

                if (!success) {
                  // rollback if API fails
                  setState(() => isActive = !newValue);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.power_settings_new_rounded,
                      color:
                          isActive
                              ? const Color(0xFF00FF88)
                              : Colors.white.withOpacity(0.3),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'active_status'.tr,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 24,
                      decoration: BoxDecoration(
                        color:
                            isActive
                                ? const Color(0xFF00FF88).withOpacity(0.2)
                                : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              isActive
                                  ? const Color(0xFF00FF88).withOpacity(0.5)
                                  : Colors.white.withOpacity(0.15),
                        ),
                      ),
                      child: Align(
                        alignment:
                            isActive
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                        child: Container(
                          width: 18,
                          height: 18,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color:
                                isActive
                                    ? const Color(0xFF00FF88)
                                    : Colors.white.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Quantity & Price
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    label: 'quantity'.tr,
                    controller: quantityController,
                    icon: Icons.inventory_2_outlined,
                    color: const Color(0xFF00D9FF),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInputField(
                    label: 'price'.tr,
                    controller: priceController,
                    icon: Icons.attach_money_rounded,
                    color: const Color(0xFFFFD700),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Update button
            Obx(
              () => _buildSubmitButton(
                label: 'update'.tr,
                color: const Color(0xFF00D9FF),
                isLoading: widget.controller.isSubmitting.value,
                onTap: () async {
                  final qty = int.tryParse(quantityController.text);
                  final price = double.tryParse(priceController.text);
                  final ok = await widget.controller.updateClubEquipment(
                    clubEquipmentId: widget.item.id,
                    quantity: qty,
                    price: price,
                    isActive: isActive,
                  );
                  if (ok) Get.back();
                },
              ),
            ),
            const SizedBox(height: 10),
            // Delete section
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.withOpacity(0.15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'remove_equipment'.tr,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Obx(
                          () => GestureDetector(
                            onTap:
                                widget.controller.isSubmitting.value
                                    ? null
                                    : () => _confirmDelete(),
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.red.withOpacity(0.3),
                                ),
                              ),
                              child: Center(
                                child:
                                    widget.controller.isSubmitting.value
                                        ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            color: Colors.red,
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : const Icon(
                                          Icons.delete_outline_rounded,
                                          color: Colors.red,
                                          size: 22,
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
    );
  }

  void _confirmDelete() {
    final qty = int.tryParse(deleteQuantityController.text) ?? 1;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🗑️ Contextual Icon
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B30).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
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
              const SizedBox(height: 24),

              // 🔘 Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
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
                      onPressed: () async {
                        Get.back(); // Close dialog immediately
                        final ok = await widget.controller.deleteClubEquipment(
                          clubEquipmentId: widget.item.id,
                          quantity: qty,
                        );
                        if (ok) Get.back(); // Close sheet on success
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF3B30),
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
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

// ─── SHARED HELPERS ───────────────────────────────────────────────────────────

Widget _sheetHandle() {
  return Center(
    child: Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

Widget _buildInputField({
  required String label,
  required TextEditingController controller,
  required IconData icon,
  required Color color,
  TextInputType keyboardType = TextInputType.text,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withOpacity(0.08)),
    ),
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white.withOpacity(0.4),
          fontSize: 12,
        ),
        prefixIcon: Icon(icon, color: color, size: 18),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    ),
  );
}

Widget _buildSubmitButton({
  required String label,
  required Color color,
  required bool isLoading,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: isLoading ? null : onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        color: color.withOpacity(isLoading ? 0.1 : 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(isLoading ? 0.2 : 0.4)),
      ),
      child: Center(
        child:
            isLoading
                ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: color,
                    strokeWidth: 2,
                  ),
                )
                : Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
      ),
    ),
  );
}
