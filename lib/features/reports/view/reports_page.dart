// import 'dart:math' as math;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:intl/intl.dart';
// import '../controller/reports_controller.dart';
// import '../model/reports_model.dart';
// import '../service/report_pdf_service.dart';

// class ReportsPage extends StatefulWidget {
//   const ReportsPage({super.key});

//   @override
//   State<ReportsPage> createState() => _ReportsPageState();
// }

// class _ReportsPageState extends State<ReportsPage>
//     with SingleTickerProviderStateMixin {
//   final ReportsController controller = Get.put(ReportsController());
//   late AnimationController _bgAnim;

//   static const Color neonCyan = Color(0xFF00D9FF);
//   static const Color neonGreen = Color(0xFF00FF88);
//   static const Color neonOrange = Color(0xFFFF9F43);
//   static const Color neonPurple = Color(0xFFB48EFF);
//   static const Color neonRed = Color(0xFFFF6B6B);
//   static const Color deepSpace = Color(0xFF050508);
//   static const Color cardBg = Color(0xFF0D0D18);

//   final _dateFmt = DateFormat('yyyy-MM-dd');
//   final _dispFmt = DateFormat('MMM d, yyyy');

//   @override
//   void initState() {
//     super.initState();
//     _bgAnim = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 4),
//     )..repeat(reverse: true);
//   }

//   @override
//   void dispose() {
//     _bgAnim.dispose();
//     super.dispose();
//   }

//   // ── Date range picker ──────────────────────────────────────────────────
//   Future<void> _pickDateRange() async {
//     final range = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2030),
//       initialDateRange: DateTimeRange(
//         start: controller.dateFrom.value,
//         end: controller.dateTo.value,
//       ),
//       builder:
//           (ctx, child) => Theme(
//             data: Theme.of(ctx).copyWith(
//               colorScheme: const ColorScheme.dark(
//                 primary: neonCyan,
//                 onPrimary: deepSpace,
//                 surface: Color(0xFF0D0D18),
//                 onSurface: Colors.white,
//               ),
//               dialogBackgroundColor: const Color(0xFF0D0D18),
//             ),
//             child: child!,
//           ),
//     );
//     if (range != null) {
//       controller.dateFrom.value = range.start;
//       controller.dateTo.value = range.end;
//       controller.fetchAll();
//     }
//   }

//   // ── PDF Export ─────────────────────────────────────────────────────────
//   final _isExporting = false.obs;

//   Future<void> _exportPdf() async {
//     if (_isExporting.value) return;
//     HapticFeedback.mediumImpact();

//     // Must have at least one data section loaded
//     if (controller.revenue.value == null &&
//         controller.bookings.value == null &&
//         controller.hourly.value == null &&
//         controller.equipment.value == null) {
//       Get.snackbar(
//         'no_data_export'.tr,
//         'wait_for_data_export'.tr,
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.orange.withOpacity(0.9),
//         colorText: Colors.white,
//       );
//       return;
//     }

//     _isExporting.value = true;
//     try {
//       await ReportPdfService.export(
//         revenue: controller.revenue.value,
//         bookings: controller.bookings.value,
//         hourly: controller.hourly.value,
//         equipment: controller.equipment.value,
//         dateFrom: controller.dateFrom.value,
//         dateTo: controller.dateTo.value,
//       );
//     } catch (e) {
//       print(e);
//       Get.snackbar(
//         'export_failed'.tr,
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red.withOpacity(0.9),
//         colorText: Colors.white,
//       );
//     } finally {
//       _isExporting.value = false;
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
//       backgroundColor: deepSpace,
//       body: Stack(
//         children: [
//           _buildBg(),
//           SafeArea(
//             child: Column(
//               children: [
//                 _buildHeader(),
//                 Expanded(
//                   child: Obx(() {
//                     final anyLoading =
//                         controller.isLoadingRevenue.value ||
//                         controller.isLoadingBookings.value ||
//                         controller.isLoadingHourly.value ||
//                         controller.isLoadingEquipment.value;

//                     return RefreshIndicator(
//                       onRefresh: controller.fetchAll,
//                       color: neonCyan,
//                       backgroundColor: cardBg,
//                       child: SingleChildScrollView(
//                         physics: const AlwaysScrollableScrollPhysics(
//                           parent: BouncingScrollPhysics(),
//                         ),
//                         padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
//                         child:
//                             anyLoading && controller.revenue.value == null
//                                 ? _buildSkeletons()
//                                 : _buildBody(),
//                       ),
//                     );
//                   }),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── HEADER ─────────────────────────────────────────────────────────────

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
//       child: Row(
//         children: [
//           // Title
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       width: 3,
//                       height: 18,
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [neonCyan, neonGreen],
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                         ),
//                         borderRadius: BorderRadius.circular(2),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Text(
//                       'reports'.tr.toUpperCase(),
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 20,
//                         fontWeight: FontWeight.w900,
//                         letterSpacing: 3,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Obx(
//                   () => Padding(
//                     padding: const EdgeInsets.only(left: 13),
//                     child: Text(
//                       '${_dispFmt.format(controller.dateFrom.value)}  →  ${_dispFmt.format(controller.dateTo.value)}',
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.35),
//                         fontSize: 11,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Date range button
//           GestureDetector(
//             onTap: _pickDateRange,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//               decoration: BoxDecoration(
//                 color: neonCyan.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: neonCyan.withOpacity(0.35)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(
//                     Icons.date_range_rounded,
//                     color: neonCyan,
//                     size: 16,
//                   ),
//                   const SizedBox(width: 6),
//                   Text(
//                     'filter'.tr,
//                     style: const TextStyle(
//                       color: neonCyan,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           // PDF Export button
//           const SizedBox(width: 8),
//           Obx(
//             () => GestureDetector(
//               onTap: _isExporting.value ? null : _exportPdf,
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   color: neonOrange.withOpacity(
//                     _isExporting.value ? 0.05 : 0.12,
//                   ),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: neonOrange.withOpacity(0.4)),
//                 ),
//                 child:
//                     _isExporting.value
//                         ? const Padding(
//                           padding: EdgeInsets.all(10),
//                           child: CircularProgressIndicator(
//                             color: neonOrange,
//                             strokeWidth: 2,
//                           ),
//                         )
//                         : const Icon(
//                           Icons.picture_as_pdf_rounded,
//                           color: neonOrange,
//                           size: 18,
//                         ),
//               ),
//             ),
//           ),
//           // Refresh
//           const SizedBox(width: 8),
//           Obx(() {
//             final loading =
//                 controller.isLoadingRevenue.value ||
//                 controller.isLoadingBookings.value;
//             return GestureDetector(
//               onTap: loading ? null : controller.fetchAll,
//               child: Container(
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.05),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.white.withOpacity(0.08)),
//                 ),
//                 child:
//                     loading
//                         ? const Padding(
//                           padding: EdgeInsets.all(10),
//                           child: CircularProgressIndicator(
//                             color: neonCyan,
//                             strokeWidth: 2,
//                           ),
//                         )
//                         : const Icon(
//                           Icons.refresh_rounded,
//                           color: Colors.white54,
//                           size: 18,
//                         ),
//               ),
//             );
//           }),
//         ],
//       ),
//     );
//   }

//   // ── BODY ───────────────────────────────────────────────────────────────

//   Widget _buildBody() {
//     return Column(
//       children: [
//         // 1. Revenue
//         Obx(
//           () =>
//               controller.revenue.value != null
//                   ? _buildRevenueSection(controller.revenue.value!)
//                   : _sectionSkeleton('revenue'.tr),
//         ),
//         const SizedBox(height: 16),

//         // 2. Bookings
//         Obx(
//           () =>
//               controller.bookings.value != null
//                   ? _buildBookingsSection(controller.bookings.value!)
//                   : _sectionSkeleton('bookings'.tr),
//         ),
//         const SizedBox(height: 16),

//         // 3. Hourly
//         Obx(
//           () =>
//               controller.hourly.value != null
//                   ? _buildHourlySection(controller.hourly.value!)
//                   : _sectionSkeleton('peak_hours'.tr),
//         ),
//         const SizedBox(height: 16),

//         // 4. Equipment
//         Obx(
//           () =>
//               controller.equipment.value != null
//                   ? _buildEquipmentSection(controller.equipment.value!)
//                   : _sectionSkeleton('equipment'.tr),
//         ),
//       ],
//     );
//   }

//   // ══════════════════════════════════════════════════════════════════════════
//   // SECTION 1 — REVENUE
//   // ══════════════════════════════════════════════════════════════════════════

//   Widget _buildRevenueSection(RevenueReport r) {
//     return _card(
//           accentColor: neonGreen,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 Icons.attach_money_rounded,
//                 neonGreen,
//                 'revenue'.tr,
//               ),
//               const SizedBox(height: 16),

//               // Grand total hero
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       neonGreen.withOpacity(0.15),
//                       neonCyan.withOpacity(0.08),
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(color: neonGreen.withOpacity(0.3)),
//                 ),
//                 child: Column(
//                   children: [
//                     Text(
//                       'grand_total'.tr.toUpperCase(),
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.4),
//                         fontSize: 10,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: 2,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     ShaderMask(
//                       shaderCallback:
//                           (b) => const LinearGradient(
//                             colors: [neonCyan, neonGreen],
//                           ).createShader(b),
//                       child: Text(
//                         '\$${_fmtNum(r.grandTotal)}',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 42,
//                           fontWeight: FontWeight.w900,
//                           height: 1,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Completed vs Pending row
//               Row(
//                 children: [
//                   Expanded(
//                     child: _revenueChip(
//                       'completed'.tr,
//                       r.completed.total,
//                       neonGreen,
//                       sub:
//                           'owner: \$${_fmtNum(r.completed.owner)}  •  player: \$${_fmtNum(r.completed.player)}',
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _revenueChip(
//                       'pending'.tr,
//                       r.pendingPay.total,
//                       neonOrange,
//                       sub: 'owner: \$${_fmtNum(r.pendingPay.owner)}',
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               // Stacked bar — completed vs pending
//               _buildRevenueBar(r),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(duration: 500.ms)
//         .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuart);
//   }

//   Widget _revenueChip(
//     String label,
//     double value,
//     Color color, {
//     String sub = '',
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: color.withOpacity(0.25)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label.toUpperCase(),
//             style: TextStyle(
//               color: color,
//               fontSize: 9,
//               fontWeight: FontWeight.w800,
//               letterSpacing: 1,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             '\$${_fmtNum(value)}',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           if (sub.isNotEmpty) ...[
//             const SizedBox(height: 3),
//             Text(
//               sub,
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.35),
//                 fontSize: 10,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildRevenueBar(RevenueReport r) {
//     final total = r.grandTotal == 0 ? 1.0 : r.grandTotal;
//     final completedPct = r.completed.total / total;
//     final pendingPct = r.pendingPay.total / total;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'distribution'.tr.toUpperCase(),
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.3),
//             fontSize: 9,
//             fontWeight: FontWeight.w800,
//             letterSpacing: 1.5,
//           ),
//         ),
//         const SizedBox(height: 8),
//         ClipRRect(
//           borderRadius: BorderRadius.circular(8),
//           child: Row(
//             children: [
//               if (completedPct > 0)
//                 Expanded(
//                   flex: (completedPct * 1000).round(),
//                   child: Container(height: 10, color: neonGreen),
//                 ),
//               if (pendingPct > 0)
//                 Expanded(
//                   flex: (pendingPct * 1000).round(),
//                   child: Container(height: 10, color: neonOrange),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 8),
//         Row(
//           children: [
//             _legendDot(
//               neonGreen,
//               'completed'.tr,
//               '${(completedPct * 100).toStringAsFixed(1)}%',
//             ),
//             const SizedBox(width: 16),
//             _legendDot(
//               neonOrange,
//               'pending'.tr,
//               '${(pendingPct * 100).toStringAsFixed(1)}%',
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   // ══════════════════════════════════════════════════════════════════════════
//   // SECTION 2 — BOOKINGS
//   // ══════════════════════════════════════════════════════════════════════════

//   Widget _buildBookingsSection(BookingsReport b) {
//     final total = b.grandTotal == 0 ? 1 : b.grandTotal;

//     // Pie chart data
//     final sections = <PieChartSectionData>[
//       if (b.completed.total > 0)
//         _pieSection(b.completed.total, total, neonGreen, 'completed'.tr),
//       if (b.canceled.total > 0)
//         _pieSection(b.canceled.total, total, neonRed, 'canceled'.tr),
//       if (b.pendingPay.total > 0)
//         _pieSection(b.pendingPay.total, total, neonOrange, 'pending'.tr),
//       if (b.other.noShow > 0)
//         _pieSection(b.other.noShow, total, neonPurple, 'no_show'.tr),
//     ];

//     return _card(
//           accentColor: neonCyan,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 Icons.calendar_month_rounded,
//                 neonCyan,
//                 'bookings'.tr,
//               ),
//               const SizedBox(height: 16),

//               // Total hero
//               _totalHero(b.grandTotal, neonCyan, 'total_bookings'.tr),
//               const SizedBox(height: 16),

//               // Pie chart + legend side by side
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   SizedBox(
//                     width: 130,
//                     height: 130,
//                     child:
//                         sections.isEmpty
//                             ? Center(
//                               child: Text(
//                                 'no_data'.tr,
//                                 style: TextStyle(
//                                   color: Colors.white.withOpacity(0.3),
//                                 ),
//                               ),
//                             )
//                             : PieChart(
//                               PieChartData(
//                                 sections: sections,
//                                 centerSpaceRadius: 36,
//                                 sectionsSpace: 2,
//                                 borderData: FlBorderData(show: false),
//                               ),
//                             ),
//                   ),
//                   const SizedBox(width: 20),
//                   Expanded(
//                     child: Column(
//                       children: [
//                         _bookingLegendRow(
//                           neonGreen,
//                           'completed'.tr,
//                           b.completed.total,
//                           b.grandTotal,
//                         ),
//                         _bookingLegendRow(
//                           neonRed,
//                           'canceled'.tr,
//                           b.canceled.total,
//                           b.grandTotal,
//                         ),
//                         _bookingLegendRow(
//                           neonOrange,
//                           'pending'.tr,
//                           b.pendingPay.total,
//                           b.grandTotal,
//                         ),
//                         if (b.other.noShow > 0)
//                           _bookingLegendRow(
//                             neonPurple,
//                             'no_show'.tr,
//                             b.other.noShow,
//                             b.grandTotal,
//                           ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 16),
//               Divider(color: Colors.white.withOpacity(0.07)),
//               const SizedBox(height: 12),

//               // Owner vs Player breakdown
//               Text(
//                 'owner_vs_player'.tr.toUpperCase(),
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.3),
//                   fontSize: 9,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 1.5,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _miniStatCard(
//                       'owner'.tr,
//                       b.completed.owner,
//                       neonCyan,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: _miniStatCard(
//                       'player'.tr,
//                       b.completed.player,
//                       neonPurple,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: _miniStatCard(
//                       'canceled'.tr,
//                       b.canceled.total,
//                       neonRed,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 80.ms, duration: 500.ms)
//         .slideY(begin: 0.1, end: 0, delay: 80.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _bookingLegendRow(Color color, String label, int value, int total) {
//     final pct = total == 0 ? 0.0 : value / total * 100;
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         children: [
//           Container(
//             width: 8,
//             height: 8,
//             decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               label,
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.6),
//                 fontSize: 12,
//               ),
//             ),
//           ),
//           Text(
//             '$value',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 12,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           const SizedBox(width: 6),
//           Text(
//             '(${pct.toStringAsFixed(0)}%)',
//             style: TextStyle(color: color, fontSize: 11),
//           ),
//         ],
//       ),
//     );
//   }

//   PieChartSectionData _pieSection(
//     int value,
//     int total,
//     Color color,
//     String title,
//   ) {
//     final pct = value / total * 100;
//     return PieChartSectionData(
//       value: value.toDouble(),
//       color: color,
//       radius: 32,
//       showTitle: false,
//       badgeWidget:
//           pct > 10
//               ? Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(6),
//                   border: Border.all(color: color.withOpacity(0.4)),
//                 ),
//                 child: Text(
//                   '${pct.toStringAsFixed(0)}%',
//                   style: TextStyle(
//                     color: color,
//                     fontSize: 9,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//               )
//               : null,
//       badgePositionPercentageOffset: 1.3,
//     );
//   }

//   // ══════════════════════════════════════════════════════════════════════════
//   // SECTION 3 — HOURLY
//   // ══════════════════════════════════════════════════════════════════════════

//   Widget _buildHourlySection(HourlyReport h) {
//     final slots = h.byHour.where((s) => s.totalBookedMinutes > 0).toList();
//     final maxMin =
//         slots.isEmpty
//             ? 1.0
//             : slots
//                 .map((s) => s.totalBookedMinutes)
//                 .reduce(math.max)
//                 .toDouble();

//     // Build bar chart spots — all 24h, show 0 for missing
//     final Map<int, int> minutesByHour = {
//       for (final s in h.byHour) s.hour: s.totalBookedMinutes,
//     };

//     final bars = List.generate(24, (i) {
//       final mins = minutesByHour[i] ?? 0;
//       return BarChartGroupData(
//         x: i,
//         barRods: [
//           BarChartRodData(
//             toY: mins.toDouble(),
//             width: 10,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
//             gradient:
//                 mins == 0
//                     ? null
//                     : LinearGradient(
//                       colors: [neonCyan, neonGreen],
//                       begin: Alignment.bottomCenter,
//                       end: Alignment.topCenter,
//                     ),
//             color: mins == 0 ? Colors.white.withOpacity(0.06) : null,
//           ),
//         ],
//       );
//     });

//     return _card(
//           accentColor: neonCyan,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 Icons.bar_chart_rounded,
//                 neonCyan,
//                 'peak_hours'.tr,
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 '${h.daysInRange} ${'days_in_range'.tr}',
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.3),
//                   fontSize: 11,
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Peak hour badge
//               if (slots.isNotEmpty)
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     color: neonOrange.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: neonOrange.withOpacity(0.3)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Icon(
//                         Icons.local_fire_department_rounded,
//                         color: neonOrange,
//                         size: 16,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         'peak_hour'.tr,
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.5),
//                           fontSize: 12,
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         '${h.peakHour.toString().padLeft(2, '0')}:00',
//                         style: const TextStyle(
//                           color: neonOrange,
//                           fontSize: 16,
//                           fontWeight: FontWeight.w900,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               const SizedBox(height: 16),

//               // Bar chart
//               SizedBox(
//                 height: 180,
//                 child: BarChart(
//                   BarChartData(
//                     maxY: maxMin * 1.2,
//                     gridData: FlGridData(
//                       show: true,
//                       drawVerticalLine: false,
//                       horizontalInterval: maxMin / 4,
//                       getDrawingHorizontalLine:
//                           (_) => FlLine(
//                             color: Colors.white.withOpacity(0.05),
//                             strokeWidth: 1,
//                           ),
//                     ),
//                     borderData: FlBorderData(show: false),
//                     titlesData: FlTitlesData(
//                       leftTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                       rightTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                       topTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false),
//                       ),
//                       bottomTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           interval: 3,
//                           getTitlesWidget: (v, _) {
//                             final h = v.toInt();
//                             if (h % 3 != 0) return const SizedBox.shrink();
//                             return Padding(
//                               padding: const EdgeInsets.only(top: 6),
//                               child: Text(
//                                 // '${h.toString().padLeft(2, '0')}h',
//                                 '${h.toString().padLeft(2, '0')}${'hours_unit'.tr}',

//                                 style: TextStyle(
//                                   color: Colors.white.withOpacity(0.3),
//                                   fontSize: 9,
//                                 ),
//                               ),
//                             );
//                           },
//                           reservedSize: 22,
//                         ),
//                       ),
//                     ),
//                     barGroups: bars,
//                     barTouchData: BarTouchData(
//                       touchTooltipData: BarTouchTooltipData(
//                         getTooltipColor: (_) => const Color(0xFF151520),
//                         getTooltipItem: (group, _, rod, __) {
//                           final mins = rod.toY.toInt();
//                           if (mins == 0) return null;
//                           return BarTooltipItem(
//                             // '${group.x.toString().padLeft(2, '0')}:00\n$mins min',
//                             '${group.x.toString().padLeft(2, '0')}:00\n$mins ${'minutes_unit'.tr}',

//                             const TextStyle(
//                               color: neonCyan,
//                               fontSize: 11,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Center(
//                 child: Text(
//                   'x_axis_hours'.tr,
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.2),
//                     fontSize: 10,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 160.ms, duration: 500.ms)
//         .slideY(begin: 0.1, end: 0, delay: 160.ms, curve: Curves.easeOutQuart);
//   }

//   // ══════════════════════════════════════════════════════════════════════════
//   // SECTION 4 — EQUIPMENT
//   // ══════════════════════════════════════════════════════════════════════════

//   Widget _buildEquipmentSection(EquipmentReport e) {
//     return _card(
//           accentColor: neonOrange,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionHeader(
//                 Icons.sports_handball_rounded,
//                 neonOrange,
//                 'equipment'.tr,
//               ),
//               const SizedBox(height: 16),

//               // Totals row
//               Row(
//                 children: [
//                   Expanded(
//                     child: _miniStatCard(
//                       'total_qty'.tr,
//                       e.totals.quantityTotal,
//                       neonOrange,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: _miniStatCard(
//                       'by_owner'.tr,
//                       e.totals.quantityByOwner,
//                       neonCyan,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: _miniStatCard(
//                       'by_player'.tr,
//                       e.totals.quantityByPlayer,
//                       neonPurple,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),

//               // Revenue chips
//               Row(
//                 children: [
//                   Expanded(
//                     child: _revenueChip(
//                       'total_revenue'.tr,
//                       e.totals.revenueTotal,
//                       neonGreen,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _revenueChip(
//                       'owner_rev'.tr,
//                       e.totals.revenueByOwner,
//                       neonCyan,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),

//               // Per-equipment bar chart (horizontal)
//               if (e.byEquipment.isNotEmpty) ...[
//                 Text(
//                   'by_equipment'.tr.toUpperCase(),
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.3),
//                     fontSize: 9,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: 1.5,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 _buildEquipmentBars(e),
//               ],
//             ],
//           ),
//         )
//         .animate()
//         .fadeIn(delay: 240.ms, duration: 500.ms)
//         .slideY(begin: 0.1, end: 0, delay: 240.ms, curve: Curves.easeOutQuart);
//   }

//   Widget _buildEquipmentBars(EquipmentReport e) {
//     final maxRev =
//         e.byEquipment.isEmpty
//             ? 1.0
//             : e.byEquipment.map((i) => i.revenueTotal).reduce(math.max);
//     final maxRevSafe = maxRev == 0 ? 1.0 : maxRev;

//     return Column(
//       children:
//           e.byEquipment.asMap().entries.map((entry) {
//             final idx = entry.key;
//             final item = entry.value;
//             final pct = item.revenueTotal / maxRevSafe;
//             final colors = [
//               [neonCyan, neonGreen],
//               [neonOrange, neonRed],
//               [neonPurple, neonCyan],
//             ];
//             final c = colors[idx % colors.length];
//             final shortId =
//                 item.clubEquipmentId.length > 8
//                     ? item.clubEquipmentId.substring(0, 8)
//                     : item.clubEquipmentId;

//             return Padding(
//               padding: const EdgeInsets.only(bottom: 12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         '#$shortId…',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.45),
//                           fontSize: 11,
//                         ),
//                       ),
//                       Row(
//                         children: [
//                           Text(
//                             // 'qty: ${item.quantityTotal}',
//                             '${'qty_label'.tr}: ${item.quantityTotal}',

//                             style: TextStyle(
//                               color: Colors.white.withOpacity(0.4),
//                               fontSize: 11,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Text(
//                             '\$${_fmtNum(item.revenueTotal)}',
//                             style: TextStyle(
//                               color: c[0],
//                               fontSize: 12,
//                               fontWeight: FontWeight.w800,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 6),
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(6),
//                     child: Stack(
//                       children: [
//                         Container(
//                           height: 8,
//                           color: Colors.white.withOpacity(0.05),
//                         ),
//                         FractionallySizedBox(
//                           widthFactor: pct.clamp(0.0, 1.0),
//                           child: Container(
//                             height: 8,
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(colors: c),
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }).toList(),
//     );
//   }

//   // ── SHARED PRIMITIVES ─────────────────────────────────────────────────

//   Widget _card({required Widget child, required Color accentColor}) {
//     return Container(
//       width: double.infinity,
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

//   Widget _sectionHeader(IconData icon, Color color, String title) {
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
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.5),
//             fontSize: 11,
//             fontWeight: FontWeight.w900,
//             letterSpacing: 1.5,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _totalHero(int value, Color color, String label) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(vertical: 16),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.06),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Column(
//         children: [
//           Text(
//             label.toUpperCase(),
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.35),
//               fontSize: 10,
//               fontWeight: FontWeight.w700,
//               letterSpacing: 1.5,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             '$value',
//             style: TextStyle(
//               color: color,
//               fontSize: 38,
//               fontWeight: FontWeight.w900,
//               height: 1,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _miniStatCard(String label, int value, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.07),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Column(
//         children: [
//           Text(
//             '$value',
//             style: TextStyle(
//               color: color,
//               fontSize: 20,
//               fontWeight: FontWeight.w900,
//             ),
//           ),
//           const SizedBox(height: 3),
//           Text(
//             label,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.35),
//               fontSize: 10,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _legendDot(Color color, String label, String pct) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 8,
//           height: 8,
//           decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//         ),
//         const SizedBox(width: 6),
//         Text(
//           '$label $pct',
//           style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
//         ),
//       ],
//     );
//   }

//   // ── Skeleton loader ───────────────────────────────────────────────────

//   Widget _buildSkeletons() {
//     return Column(
//       children: [
//         _sectionSkeleton('revenue'.tr),
//         const SizedBox(height: 16),
//         _sectionSkeleton('bookings'.tr),
//         const SizedBox(height: 16),
//         _sectionSkeleton('peak_hours'.tr),
//         const SizedBox(height: 16),
//         _sectionSkeleton('equipment'.tr),
//       ],
//     );
//   }

//   Widget _sectionSkeleton(String title) {
//     return _card(
//       accentColor: Colors.white,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 30,
//                 height: 30,
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.06),
//                   borderRadius: BorderRadius.circular(9),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Container(
//                 width: 100,
//                 height: 12,
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.06),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Container(
//             width: double.infinity,
//             height: 80,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.04),
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: Container(
//                   height: 60,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.04),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Container(
//                   height: 60,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.04),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     ).animate().shimmer(
//       duration: 1500.ms,
//       color: Colors.white.withOpacity(0.04),
//     );
//   }

//   // ── Background ────────────────────────────────────────────────────────

//   Widget _buildBg() {
//     return AnimatedBuilder(
//       animation: _bgAnim,
//       builder: (_, __) {
//         final v = _bgAnim.value;
//         return Stack(
//           children: [
//             Container(
//               decoration: const BoxDecoration(
//                 gradient: RadialGradient(
//                   center: Alignment.topRight,
//                   radius: 1.4,
//                   colors: [Color(0xFF0A1020), deepSpace],
//                 ),
//               ),
//             ),
//             Positioned(
//               top: -80,
//               right: -60,
//               child: Container(
//                 width: 280,
//                 height: 280,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       neonCyan.withOpacity(0.07 + v * 0.03),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: 200,
//               left: -60,
//               child: Container(
//                 width: 240,
//                 height: 240,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: RadialGradient(
//                     colors: [
//                       neonGreen.withOpacity(0.05 + v * 0.02),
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

//   // ── Formatters ────────────────────────────────────────────────────────

//   String _fmtNum(double v) {
//     if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
//     if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
//     return v.toStringAsFixed(0);
//   }
// }

////////////////////////////////
///

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../controller/reports_controller.dart';
import '../model/reports_model.dart';
import '../service/report_pdf_service.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage>
    with SingleTickerProviderStateMixin {
  final ReportsController controller = Get.put(ReportsController());
  late AnimationController _bgAnim;

  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonOrange = Color(0xFFFF9F43);
  static const Color neonPurple = Color(0xFFB48EFF);
  static const Color neonRed = Color(0xFFFF6B6B);
  static const Color deepSpace = Color(0xFF050508);
  static const Color cardBg = Color(0xFF0D0D18);

  final _dateFmt = DateFormat('yyyy-MM-dd');
  final _dispFmt = DateFormat('MMM d, yyyy');

  @override
  void initState() {
    super.initState();
    _bgAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgAnim.dispose();
    super.dispose();
  }

  // ── Date range picker ──────────────────────────────────────────────────
  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(
        start: controller.dateFrom.value,
        end: controller.dateTo.value,
      ),
      builder:
          (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: neonCyan,
                onPrimary: deepSpace,
                surface: Color(0xFF0D0D18),
                onSurface: Colors.white,
              ),
              dialogBackgroundColor: const Color(0xFF0D0D18),
            ),
            child: child!,
          ),
    );
    if (range != null) {
      controller.dateFrom.value = range.start;
      controller.dateTo.value = range.end;
      controller.fetchAll();
    }
  }

  // ── PDF Export ─────────────────────────────────────────────────────────
  final _isExporting = false.obs;

  Future<void> _exportPdf() async {
    if (_isExporting.value) return;
    HapticFeedback.mediumImpact();

    // Must have at least one data section loaded
    if (controller.revenue.value == null &&
        controller.bookings.value == null &&
        controller.hourly.value == null &&
        controller.equipment.value == null) {
      Get.snackbar(
        'no_data_export'.tr,
        'wait_for_data_export'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.9),
        colorText: Colors.white,
      );
      return;
    }

    _isExporting.value = true;
    try {
      await ReportPdfService.export(
        revenue: controller.revenue.value,
        bookings: controller.bookings.value,
        hourly: controller.hourly.value,
        equipment: controller.equipment.value,
        dateFrom: controller.dateFrom.value,
        dateTo: controller.dateTo.value,
      );
    } catch (e) {
      print(e);
      Get.snackbar(
        'export_failed'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
      );
    } finally {
      _isExporting.value = false;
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
      backgroundColor: deepSpace,
      body: Stack(
        children: [
          _buildBg(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Obx(() {
                    final anyLoading =
                        controller.isLoadingRevenue.value ||
                        controller.isLoadingBookings.value ||
                        controller.isLoadingHourly.value ||
                        controller.isLoadingEquipment.value;

                    return RefreshIndicator(
                      onRefresh: controller.fetchAll,
                      color: neonCyan,
                      backgroundColor: cardBg,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                        child:
                            anyLoading && controller.revenue.value == null
                                ? _buildSkeletons()
                                : _buildBody(),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── HEADER ─────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Row(
        children: [
          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 3,
                      height: 18,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [neonCyan, neonGreen],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'reports'.tr.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Obx(
                  () => Padding(
                    padding: const EdgeInsets.only(left: 13),
                    child: Text(
                      '${_dispFmt.format(controller.dateFrom.value)}  →  ${_dispFmt.format(controller.dateTo.value)}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.35),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Date range button
          GestureDetector(
            onTap: _pickDateRange,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: neonCyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: neonCyan.withOpacity(0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.date_range_rounded,
                    color: neonCyan,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'filter'.tr,
                    style: const TextStyle(
                      color: neonCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // PDF Export button
          const SizedBox(width: 8),
          Obx(
            () => GestureDetector(
              onTap: _isExporting.value ? null : _exportPdf,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: neonOrange.withOpacity(
                    _isExporting.value ? 0.05 : 0.12,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: neonOrange.withOpacity(0.4)),
                ),
                child:
                    _isExporting.value
                        ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            color: neonOrange,
                            strokeWidth: 2,
                          ),
                        )
                        : const Icon(
                          Icons.picture_as_pdf_rounded,
                          color: neonOrange,
                          size: 18,
                        ),
              ),
            ),
          ),
          // Refresh
          const SizedBox(width: 8),
          Obx(() {
            final loading =
                controller.isLoadingRevenue.value ||
                controller.isLoadingBookings.value;
            return GestureDetector(
              onTap: loading ? null : controller.fetchAll,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child:
                    loading
                        ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            color: neonCyan,
                            strokeWidth: 2,
                          ),
                        )
                        : const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white54,
                          size: 18,
                        ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── BODY ───────────────────────────────────────────────────────────────

  Widget _buildBody() {
    return Column(
      children: [
        // 1. Revenue
        Obx(
          () =>
              controller.revenue.value != null
                  ? _buildRevenueSection(controller.revenue.value!)
                  : _sectionSkeleton('revenue'.tr),
        ),
        const SizedBox(height: 16),

        // 2. Bookings
        Obx(
          () =>
              controller.bookings.value != null
                  ? _buildBookingsSection(controller.bookings.value!)
                  : _sectionSkeleton('bookings'.tr),
        ),
        const SizedBox(height: 16),

        // 3. Hourly
        Obx(
          () =>
              controller.hourly.value != null
                  ? _buildHourlySection(controller.hourly.value!)
                  : _sectionSkeleton('peak_hours'.tr),
        ),
        const SizedBox(height: 16),

        // 4. Equipment
        Obx(
          () =>
              controller.equipment.value != null
                  ? _buildEquipmentSection(controller.equipment.value!)
                  : _sectionSkeleton('equipment'.tr),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SECTION 1 — REVENUE
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildRevenueSection(RevenueReport r) {
    return _card(
          accentColor: neonGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                Icons.attach_money_rounded,
                neonGreen,
                'revenue'.tr,
              ),
              const SizedBox(height: 16),

              // Grand total hero
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      neonGreen.withOpacity(0.15),
                      neonCyan.withOpacity(0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: neonGreen.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'grand_total'.tr.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ShaderMask(
                      shaderCallback:
                          (b) => const LinearGradient(
                            colors: [neonCyan, neonGreen],
                          ).createShader(b),
                      child: Text(
                        '\$${_fmtNum(r.grandTotal)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Completed vs Pending row
              Row(
                children: [
                  Expanded(
                    child: _revenueChip(
                      'completed'.tr,
                      r.completed.total,
                      neonGreen,
                      sub:
                          'owner: \$${_fmtNum(r.completed.owner)}  •  player: \$${_fmtNum(r.completed.player)}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _revenueChip(
                      'pending'.tr,
                      r.pendingPay.total,
                      neonOrange,
                      sub: 'owner: \$${_fmtNum(r.pendingPay.owner)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Stacked bar — completed vs pending
              _buildRevenueBar(r),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuart);
  }

  Widget _revenueChip(
    String label,
    double value,
    Color color, {
    String sub = '',
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '\$${_fmtNum(value)}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              sub,
              style: TextStyle(
                color: Colors.white.withOpacity(0.35),
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRevenueBar(RevenueReport r) {
    final total = r.grandTotal == 0 ? 1.0 : r.grandTotal;
    final completedPct = r.completed.total / total;
    final pendingPct = r.pendingPay.total / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'distribution'.tr.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withOpacity(0.3),
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              if (completedPct > 0)
                Expanded(
                  flex: (completedPct * 1000).round(),
                  child: Container(height: 10, color: neonGreen),
                ),
              if (pendingPct > 0)
                Expanded(
                  flex: (pendingPct * 1000).round(),
                  child: Container(height: 10, color: neonOrange),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _legendDot(
              neonGreen,
              'completed'.tr,
              '${(completedPct * 100).toStringAsFixed(1)}%',
            ),
            const SizedBox(width: 16),
            _legendDot(
              neonOrange,
              'pending'.tr,
              '${(pendingPct * 100).toStringAsFixed(1)}%',
            ),
          ],
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SECTION 2 — BOOKINGS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildBookingsSection(BookingsReport b) {
    final total = b.grandTotal == 0 ? 1 : b.grandTotal;

    // Pie chart data
    final sections = <PieChartSectionData>[
      if (b.completed.total > 0)
        _pieSection(b.completed.total, total, neonGreen, 'completed'.tr),
      if (b.canceled.total > 0)
        _pieSection(b.canceled.total, total, neonRed, 'canceled'.tr),
      if (b.pendingPay.total > 0)
        _pieSection(b.pendingPay.total, total, neonOrange, 'pending'.tr),
      if (b.other.noShow > 0)
        _pieSection(b.other.noShow, total, neonPurple, 'no_show'.tr),
    ];

    return _card(
          accentColor: neonCyan,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                Icons.calendar_month_rounded,
                neonCyan,
                'bookings'.tr,
              ),
              const SizedBox(height: 16),

              // Total hero
              _totalHero(b.grandTotal, neonCyan, 'total_bookings'.tr),
              const SizedBox(height: 16),

              // Pie chart + legend side by side
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 130,
                    height: 130,
                    child:
                        sections.isEmpty
                            ? Center(
                              child: Text(
                                'no_data'.tr,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                            )
                            : PieChart(
                              PieChartData(
                                sections: sections,
                                centerSpaceRadius: 36,
                                sectionsSpace: 2,
                                borderData: FlBorderData(show: false),
                              ),
                            ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      children: [
                        _bookingLegendRow(
                          neonGreen,
                          'completed'.tr,
                          b.completed.total,
                          b.grandTotal,
                        ),
                        _bookingLegendRow(
                          neonRed,
                          'canceled'.tr,
                          b.canceled.total,
                          b.grandTotal,
                        ),
                        _bookingLegendRow(
                          neonOrange,
                          'pending'.tr,
                          b.pendingPay.total,
                          b.grandTotal,
                        ),
                        if (b.other.noShow > 0)
                          _bookingLegendRow(
                            neonPurple,
                            'no_show'.tr,
                            b.other.noShow,
                            b.grandTotal,
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Divider(color: Colors.white.withOpacity(0.07)),
              const SizedBox(height: 12),

              // Owner vs Player breakdown
              Text(
                'owner_vs_player'.tr.toUpperCase(),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _miniStatCard(
                      'owner'.tr,
                      b.completed.owner,
                      neonCyan,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _miniStatCard(
                      'player'.tr,
                      b.completed.total,
                      neonPurple,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _miniStatCard(
                      'canceled'.tr,
                      b.canceled.total,
                      neonRed,
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 80.ms, duration: 500.ms)
        .slideY(begin: 0.1, end: 0, delay: 80.ms, curve: Curves.easeOutQuart);
  }

  Widget _bookingLegendRow(Color color, String label, int value, int total) {
    final pct = total == 0 ? 0.0 : value / total * 100;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ),
          Text(
            '$value',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '(${pct.toStringAsFixed(0)}%)',
            style: TextStyle(color: color, fontSize: 11),
          ),
        ],
      ),
    );
  }

  PieChartSectionData _pieSection(
    int value,
    int total,
    Color color,
    String title,
  ) {
    final pct = value / total * 100;
    return PieChartSectionData(
      value: value.toDouble(),
      color: color,
      radius: 32,
      showTitle: false,
      badgeWidget:
          pct > 10
              ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Text(
                  '${pct.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
              : null,
      badgePositionPercentageOffset: 1.3,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SECTION 3 — HOURLY
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildHourlySection(HourlyReport h) {
    final slots = h.byHour.where((s) => s.totalBookedMinutes > 0).toList();
    final maxMin =
        slots.isEmpty
            ? 1.0
            : slots
                .map((s) => s.totalBookedMinutes)
                .reduce(math.max)
                .toDouble();

    // Build bar chart spots — all 24h, show 0 for missing
    final Map<int, int> minutesByHour = {
      for (final s in h.byHour) s.hour: s.totalBookedMinutes,
    };

    final bars = List.generate(24, (i) {
      final mins = minutesByHour[i] ?? 0;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: mins.toDouble(),
            width: 10,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            gradient:
                mins == 0
                    ? null
                    : LinearGradient(
                      colors: [neonCyan, neonGreen],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
            color: mins == 0 ? Colors.white.withOpacity(0.06) : null,
          ),
        ],
      );
    });

    return _card(
          accentColor: neonCyan,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                Icons.bar_chart_rounded,
                neonCyan,
                'peak_hours'.tr,
              ),
              const SizedBox(height: 6),
              Text(
                '${h.daysInRange} ${'days_in_range'.tr}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 16),

              // Peak hour badge
              if (slots.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: neonOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: neonOrange.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: neonOrange,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'peak_hour'.tr,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${h.peakHour.toString().padLeft(2, '0')}:00',
                        style: const TextStyle(
                          color: neonOrange,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // Bar chart
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    maxY: maxMin * 1.2,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxMin / 4,
                      getDrawingHorizontalLine:
                          (_) => FlLine(
                            color: Colors.white.withOpacity(0.05),
                            strokeWidth: 1,
                          ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 3,
                          getTitlesWidget: (v, _) {
                            final h = v.toInt();
                            if (h % 3 != 0) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                // '${h.toString().padLeft(2, '0')}h',
                                '${h.toString().padLeft(2, '0')}${'hours_unit'.tr}',

                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.3),
                                  fontSize: 9,
                                ),
                              ),
                            );
                          },
                          reservedSize: 22,
                        ),
                      ),
                    ),
                    barGroups: bars,
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => const Color(0xFF151520),
                        getTooltipItem: (group, _, rod, __) {
                          final mins = rod.toY.toInt();
                          if (mins == 0) return null;
                          return BarTooltipItem(
                            // '${group.x.toString().padLeft(2, '0')}:00\n$mins min',
                            '${group.x.toString().padLeft(2, '0')}:00\n$mins ${'minutes_unit'.tr}',

                            const TextStyle(
                              color: neonCyan,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'x_axis_hours'.tr,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.2),
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 160.ms, duration: 500.ms)
        .slideY(begin: 0.1, end: 0, delay: 160.ms, curve: Curves.easeOutQuart);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SECTION 4 — EQUIPMENT
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildEquipmentSection(EquipmentReport e) {
    return _card(
          accentColor: neonOrange,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(
                Icons.sports_handball_rounded,
                neonOrange,
                'equipment'.tr,
              ),
              const SizedBox(height: 16),

              // Totals row
              Row(
                children: [
                  Expanded(
                    child: _miniStatCard(
                      'total_qty'.tr,
                      e.totals.quantityTotal,
                      neonOrange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _miniStatCard(
                      'by_owner'.tr,
                      e.totals.quantityByOwner,
                      neonCyan,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _miniStatCard(
                      'by_player'.tr,
                      e.totals.quantityByPlayer,
                      neonPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Revenue chips
              Row(
                children: [
                  Expanded(
                    child: _revenueChip(
                      'total_revenue'.tr,
                      e.totals.revenueTotal,
                      neonGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _revenueChip(
                      'owner_rev'.tr,
                      e.totals.revenueByOwner,
                      neonCyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Per-equipment bar chart (horizontal)
              if (e.byEquipment.isNotEmpty) ...[
                Text(
                  'by_equipment'.tr.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                _buildEquipmentBars(e),
              ],
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 240.ms, duration: 500.ms)
        .slideY(begin: 0.1, end: 0, delay: 240.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildEquipmentBars(EquipmentReport e) {
    final maxRev =
        e.byEquipment.isEmpty
            ? 1.0
            : e.byEquipment.map((i) => i.revenueTotal).reduce(math.max);
    final maxRevSafe = maxRev == 0 ? 1.0 : maxRev;

    return Column(
      children:
          e.byEquipment.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final pct = item.revenueTotal / maxRevSafe;
            final colors = [
              [neonCyan, neonGreen],
              [neonOrange, neonRed],
              [neonPurple, neonCyan],
            ];
            final c = colors[idx % colors.length];
            final shortId =
                item.clubEquipmentId.length > 8
                    ? item.clubEquipmentId.substring(0, 8)
                    : item.clubEquipmentId;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#$shortId…',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 11,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            // 'qty: ${item.quantityTotal}',
                            '${'qty_label'.tr}: ${item.quantityTotal}',

                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '\$${_fmtNum(item.revenueTotal)}',
                            style: TextStyle(
                              color: c[0],
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Stack(
                      children: [
                        Container(
                          height: 8,
                          color: Colors.white.withOpacity(0.05),
                        ),
                        FractionallySizedBox(
                          widthFactor: pct.clamp(0.0, 1.0),
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: c),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  // ── SHARED PRIMITIVES ─────────────────────────────────────────────────

  Widget _card({required Widget child, required Color accentColor}) {
    return Container(
      width: double.infinity,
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

  Widget _sectionHeader(IconData icon, Color color, String title) {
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
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _totalHero(int value, Color color, String label) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.35),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 38,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStatCard(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.35),
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label, String pct) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label $pct',
          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
        ),
      ],
    );
  }

  // ── Skeleton loader ───────────────────────────────────────────────────

  Widget _buildSkeletons() {
    return Column(
      children: [
        _sectionSkeleton('revenue'.tr),
        const SizedBox(height: 16),
        _sectionSkeleton('bookings'.tr),
        const SizedBox(height: 16),
        _sectionSkeleton('peak_hours'.tr),
        const SizedBox(height: 16),
        _sectionSkeleton('equipment'.tr),
      ],
    );
  }

  Widget _sectionSkeleton(String title) {
    return _card(
      accentColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 100,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().shimmer(
      duration: 1500.ms,
      color: Colors.white.withOpacity(0.04),
    );
  }

  // ── Background ────────────────────────────────────────────────────────

  Widget _buildBg() {
    return AnimatedBuilder(
      animation: _bgAnim,
      builder: (_, __) {
        final v = _bgAnim.value;
        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topRight,
                  radius: 1.4,
                  colors: [Color(0xFF0A1020), deepSpace],
                ),
              ),
            ),
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      neonCyan.withOpacity(0.07 + v * 0.03),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 200,
              left: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      neonGreen.withOpacity(0.05 + v * 0.02),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Formatters ────────────────────────────────────────────────────────

  String _fmtNum(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}
