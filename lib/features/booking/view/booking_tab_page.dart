// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:football_owner/features/booking/view/create_closed_booking_page.dart';
// import 'package:football_owner/features/booking/view/day_timeline_page.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import '../../pitch/controller/pitch_controller.dart';
// import '../controller/booking_controller.dart';
// import '../model/booking_model.dart';
// import 'booking_detail_page.dart';
// import 'create_booking_page.dart';

// // ─── Palette ───────────────────────────────────────────────────────────────
// const _cyan = Color(0xFF00D9FF);
// const _green = Color(0xFF00FF88);
// const _orange = Color(0xFFFF9F43);
// const _red = Color(0xFFFF6B6B);
// const _space = Color(0xFF050508);
// const _card = Color(0xFF0C0C16);

// class BookingTabPage extends StatefulWidget {
//   const BookingTabPage({super.key});
//   @override
//   State<BookingTabPage> createState() => _BookingTabPageState();
// }

// class _BookingTabPageState extends State<BookingTabPage>
//     with TickerProviderStateMixin {
//   final PitchController _pitchCtrl =
//       Get.isRegistered<PitchController>()
//           ? Get.find<PitchController>()
//           : Get.put(PitchController(), permanent: true);
//   final _bookingCtrl = Get.put(BookingController(), permanent: true);

//   String? _pitchId;
//   DateTime _date = DateTime.now();
//   TimeOfDay? _timeFrom;
//   TimeOfDay? _timeTo;

//   late final List<DateTime> _dates;
//   late final ScrollController _dateScroll;

//   final _iso = DateFormat('yyyy-MM-dd');

//   late AnimationController _bgPulse;

//   Worker? _pitchWorker;

//   bool get isArabic => Get.locale?.languageCode == 'ar';

//   @override
//   void initState() {
//     super.initState();
//     _bgPulse = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 4),
//     )..repeat(reverse: true);

//     final today = DateTime.now();
//     _dates = List.generate(21, (i) => today.add(Duration(days: i - 10)));
//     _dateScroll = ScrollController();

//     WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDate());

//     if (_pitchCtrl.pitches.isEmpty) _pitchCtrl.fetchPitches();
//     if (_pitchCtrl.pitches.isNotEmpty) {
//       _pitchId ??= _pitchCtrl.pitches.first.id?.toString();
//       if (_pitchId != null) {
//         _bookingCtrl.fetchByPitchAndDate(
//           pitchId: _pitchId!,
//           date: _iso.format(_date),
//         );
//       }
//     }

//     if (_pitchCtrl.pitches.isNotEmpty) {
//       _pitchId ??= _pitchCtrl.pitches.first.id?.toString();
//     }

//     _pitchWorker = ever(_pitchCtrl.pitches, (list) {
//       if (list.isNotEmpty && _pitchId == null) {
//         setState(() => _pitchId = list.first.id?.toString());
//         if (_pitchId != null) {
//           _bookingCtrl.fetchByPitchAndDate(
//             pitchId: _pitchId!,
//             date: _iso.format(_date),
//           );
//         }
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _bgPulse.dispose();
//     _dateScroll.dispose();
//     _pitchWorker?.dispose();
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

//   bool _same(DateTime a, DateTime b) =>
//       a.year == b.year && a.month == b.month && a.day == b.day;
//   bool _isToday(DateTime d) => _same(d, DateTime.now());

//   String _dayShortName(DateTime d) =>
//       DateFormat('E', isArabic ? 'ar' : 'en').format(d);
//   String _fmtDay(DateTime d) => DateFormat('d').format(d);
//   String _fmtMonth(DateTime d) =>
//       DateFormat('MMMM', isArabic ? 'ar' : 'en').format(d);
//   String _fmtWeekday(DateTime d) =>
//       DateFormat('EEEE', isArabic ? 'ar' : 'en').format(d);
//   String _fmtHeaderDate(DateTime d) {
//     if (isArabic) {
//       return DateFormat('EEEE، d MMMM', 'ar').format(d);
//     }
//     return DateFormat('EEEE, d MMMM', 'en').format(d);
//   }

//   String _hhmm(TimeOfDay t) =>
//       '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

//   void _scrollToDate() {
//     if (!mounted) return;
//     final idx = _dates.indexWhere((d) => _same(d, _date));
//     if (idx < 0) return;
//     const item = 72.0;
//     final w = MediaQuery.of(context).size.width;
//     final target = (idx * item) - (w / 2) + (item / 2);
//     _dateScroll.animateTo(
//       target.clamp(0, _dateScroll.position.maxScrollExtent),
//       duration: const Duration(milliseconds: 300),
//       curve: Curves.easeOutCubic,
//     );
//   }

//   void _onDateTap(DateTime d) {
//     HapticFeedback.lightImpact();
//     setState(() => _date = d);
//     WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDate());
//     if (_pitchId != null) {
//       _bookingCtrl.fetchByPitchAndDate(
//         pitchId: _pitchId!,
//         date: _iso.format(d),
//       );
//     }
//   }

//   Future<void> _pickTime(bool isFrom) async {
//     HapticFeedback.lightImpact();
//     final init =
//         isFrom ? (_timeFrom ?? TimeOfDay.now()) : (_timeTo ?? TimeOfDay.now());
//     final color = isFrom ? _cyan : _green;
//     final t = await showTimePicker(
//       context: context,
//       initialTime: init,
//       builder:
//           (ctx, child) => Theme(
//             data: Theme.of(ctx).copyWith(
//               colorScheme: ColorScheme.dark(
//                 primary: color,
//                 onPrimary: _space,
//                 surface: const Color(0xFF0a0a12),
//                 onSurface: Colors.white,
//               ),
//             ),
//             child: child!,
//           ),
//     );
//     if (t == null) return;
//     setState(() => isFrom ? _timeFrom = t : _timeTo = t);
//     final from = isFrom ? t : _timeFrom;
//     final to = isFrom ? _timeTo : t;
//     if (from != null && to != null && _pitchId != null) {
//       _bookingCtrl.fetchByPitchDateAndTime(
//         pitchId: _pitchId!,
//         date: _iso.format(_date),
//         timeFrom: _hhmm(from),
//         timeTo: _hhmm(to),
//       );
//     }
//   }

//   void _openTimeline() {
//     if (_pitchId == null) {
//       _err('select_pitch_first'.tr);
//       return;
//     }
//     HapticFeedback.mediumImpact();
//     final p = _pitchCtrl.pitches.firstWhereOrNull(
//       (p) => p.id?.toString() == _pitchId,
//     );
//     Get.to(
//       () => DayTimelinePage(
//         pitchId: _pitchId!,
//         pitchName: p?.name ?? '',
//         date: _date,
//       ),
//     );
//   }

//   void _err(String msg) {
//     Get.snackbar(
//       'error'.tr,
//       msg,
//       snackPosition: SnackPosition.BOTTOM,
//       backgroundColor: _red.withOpacity(0.9),
//       colorText: Colors.white,
//       borderRadius: 14,
//       margin: const EdgeInsets.all(16),
//     );
//   }

//   // Color _statusColor(String s) {
//   //   final l = s.toLowerCase();
//   //   if (l.contains('confirm') || l.contains('complet') || l.contains('مؤكد'))
//   //     return _green;
//   //   if (l.contains('pending') || l.contains('معلق')) return _orange;
//   //   if (l.contains('cancel') || l.contains('ملغي')) return _red;
//   //   return _cyan;
//   // }

//   // ── Status Color ──────────────────────────────────────────────────────────
//   Color _statusColor(String s) {
//     final n = s.toLowerCase().replaceAll('_', '').replaceAll(' ', '');

//     // مكتمل / Completed
//     if (n.contains('مكتمل') ||
//         n.contains('مؤكد') ||
//         n.contains('complet') ||
//         n.contains('confirm')) {
//       return const Color(0xFF00FF88); // Neon Green
//     }

//     // ملغى / Canceled
//     if (n.contains('ملغى') || n.contains('ملغي') || n.contains('cancel')) {
//       return const Color(0xFFFF6B6B); // Soft Red
//     }

//     // مرفوض / Rejected
//     if (n.contains('مرفوض') || n.contains('reject')) {
//       return const Color(0xFFFF6348); // Tomato
//     }

//     // مشكلة / Disputed
//     if (n.contains('مشكلة') || n.contains('disput')) {
//       return const Color(0xFFBD00FF); // Neon Purple
//     }

//     // متغيب / No Show
//     if (n.contains('متغيب') || n.contains('noshow')) {
//       return const Color(0xFFFFD32A); // Amber / Gold
//     }

//     // وقت مقترح جديد / Pending Player (needs new slot)
//     if (n.contains('وقتمقترحجديد') ||
//         n.contains('pendingplayer') ||
//         n.contains('انتظاراللاعب')) {
//       return const Color(0xFF00D2D3); // Turquoise
//     }

//     // فترة مغلقة / Closed
//     if (n.contains('فترةمغلقة') || n.contains('مغلق') || n.contains('closed')) {
//       return const Color(0xFF747D8C); // Steel Grey
//     }

//     // بانتظار الدفع / Pending Payment
//     if (n.contains('بانتظارالدفع') ||
//         n.contains('بانتظارتكملةالدفع') ||
//         n.contains('pendingpay')) {
//       return const Color(0xFF54A0FF); // Soft Blue
//     }

//     // بانتظار تأكيد النادي / Pending Manager
//     if (n.contains('بانتظارتأكيدالنادي') ||
//         n.contains('معلق') ||
//         n.contains('pendingmanager')) {
//       return const Color(0xFFFF9F43); // Orange
//     }

//     return const Color(0xFF00D9FF); // Default Cyan
//   }

//   // IconData _statusIcon(String s) {
//   //   final l = s.toLowerCase();
//   //   if (l.contains('confirm') || l.contains('complet'))
//   //     return Icons.check_circle_rounded;
//   //   if (l.contains('pending')) return Icons.pending_rounded;
//   //   if (l.contains('cancel')) return Icons.cancel_rounded;
//   //   return Icons.schedule_rounded;
//   // }

//   // ── Status Icon ───────────────────────────────────────────────────────────
//   IconData _statusIcon(String s) {
//     final n = s.toLowerCase().replaceAll('_', '').replaceAll(' ', '');

//     if (n.contains('مكتمل') ||
//         n.contains('مؤكد') ||
//         n.contains('complet') ||
//         n.contains('confirm')) {
//       return Icons.check_circle_rounded;
//     }
//     if (n.contains('ملغى') || n.contains('ملغي') || n.contains('cancel')) {
//       return Icons.cancel_rounded;
//     }
//     if (n.contains('مرفوض') || n.contains('reject')) {
//       return Icons.block_rounded;
//     }
//     if (n.contains('مشكلة') || n.contains('disput')) {
//       return Icons.report_problem_rounded;
//     }
//     if (n.contains('متغيب') || n.contains('noshow')) {
//       return Icons.person_off_rounded;
//     }
//     if (n.contains('وقتمقترحجديد') ||
//         n.contains('pendingplayer') ||
//         n.contains('انتظاراللاعب')) {
//       return Icons.person_add_rounded;
//     }
//     if (n.contains('فترةمغلقة') || n.contains('مغلق') || n.contains('closed')) {
//       return Icons.lock_rounded;
//     }
//     if (n.contains('بانتظارالدفع') || n.contains('pendingpay')) {
//       return Icons.payment_rounded;
//     }
//     if (n.contains('بانتظارتأكيدالنادي') ||
//         n.contains('معلق') ||
//         n.contains('pendingmanager')) {
//       return Icons.pending_rounded;
//     }
//     return Icons.schedule_rounded;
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
//       backgroundColor: _space,
//       body: Stack(
//         children: [
//           _buildBg(),
//           Column(
//             children: [
//               SafeArea(
//                 bottom: false,
//                 child: Column(
//                   children: [
//                     _buildHeader(),
//                     const SizedBox(height: 10),
//                     Padding(
//                       padding: const EdgeInsetsDirectional.symmetric(
//                         horizontal: 16,
//                       ),
//                       child: _buildDateStrip(),
//                     ),
//                     const SizedBox(height: 10),
//                     Padding(
//                       padding: const EdgeInsetsDirectional.symmetric(
//                         horizontal: 16,
//                       ),
//                       child: _buildControls(),
//                     ),
//                     const SizedBox(height: 10),
//                   ],
//                 ),
//               ),
//               Expanded(child: _buildList()),
//             ],
//           ),
//           Positioned.directional(
//             textDirection: Directionality.of(context),
//             start: 0,
//             end: 0,
//             bottom: 0,
//             child: _buildBottomBar(),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBg() {
//     return AnimatedBuilder(
//       animation: _bgPulse,
//       builder: (_, __) {
//         final v = _bgPulse.value;
//         final isRtl = Directionality.of(context) == TextDirection.RTL;
//         return Stack(
//           children: [
//             Container(
//               decoration: const BoxDecoration(
//                 gradient: RadialGradient(
//                   center: Alignment(0, -0.5),
//                   radius: 1.5,
//                   colors: [Color(0xFF070F1C), _space],
//                 ),
//               ),
//             ),
//             Positioned(
//               top: -80,
//               right: isRtl ? null : -60,
//               left: isRtl ? -60 : null,
//               child: _blob(300, _cyan, 0.06 + v * 0.03),
//             ),
//             Positioned(
//               bottom: 100,
//               left: isRtl ? null : -60,
//               right: isRtl ? -60 : null,
//               child: _blob(240, _green, 0.04 + v * 0.02),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _blob(double size, Color c, double o) => Container(
//     width: size,
//     height: size,
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       gradient: RadialGradient(colors: [c.withOpacity(o), Colors.transparent]),
//     ),
//   );

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsetsDirectional.only(start: 20, top: 14, end: 16),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       width: 3,
//                       height: 24,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(2),
//                         gradient: const LinearGradient(
//                           colors: [_cyan, _green],
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Text(
//                       'bookings'.tr,
//                       style: _arabicAwareStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.w900,
//                         letterSpacing: -0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 3),
//                 Padding(
//                   padding: const EdgeInsetsDirectional.only(start: 13),
//                   child: Obx(() {
//                     final n = _bookingCtrl.bookings.length;
//                     if (n == 0) {
//                       return Text(
//                         _fmtHeaderDate(_date),
//                         style: _arabicAwareStyle(
//                           fontSize: 11,
//                           color: Colors.white.withOpacity(0.28),
//                         ),
//                       );
//                     }
//                     return Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: _green.withOpacity(0.12),
//                         borderRadius: BorderRadius.circular(6),
//                         border: Border.all(color: _green.withOpacity(0.3)),
//                       ),
//                       child: Text(
//                         '$n ${'scheduled'.tr}',
//                         style: _arabicAwareStyle(
//                           fontSize: 11,
//                           fontWeight: FontWeight.w700,
//                           color: _green,
//                         ),
//                       ),
//                     );
//                   }),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 8),
//           Semantics(
//             button: true,
//             label: 'close_pitch'.tr,
//             child: _iconBtn(Icons.lock_rounded, Colors.grey, () {
//               if (_pitchId == null) {
//                 _err('select_pitch_first'.tr);
//                 return;
//               }
//               HapticFeedback.mediumImpact();
//               Get.to(
//                 () => CreateClosedBookingPage(
//                   initialPitchId: _pitchId!,
//                   initialDate: _iso.format(_date),
//                   initialStartTime:
//                       _timeFrom != null ? _hhmm(_timeFrom!) : null,
//                   initialEndTime: _timeTo != null ? _hhmm(_timeTo!) : null,
//                 ),
//               );
//             }),
//           ),
//           const SizedBox(width: 8),

//           Semantics(
//             button: true,
//             label: 'timeline'.tr,
//             child: _iconBtn(Icons.timeline_rounded, _orange, _openTimeline),
//           ),
//           const SizedBox(width: 8),
//           Obx(
//             () =>
//                 _bookingCtrl.isLoading.value
//                     ? Container(
//                       width: 40,
//                       height: 40,
//                       alignment: Alignment.center,
//                       child: const SizedBox(
//                         width: 18,
//                         height: 18,
//                         child: CircularProgressIndicator(
//                           color: _cyan,
//                           strokeWidth: 2,
//                         ),
//                       ),
//                     )
//                     : Semantics(
//                       button: true,
//                       label: 'refresh'.tr,
//                       child: _iconBtn(
//                         Icons.refresh_rounded,
//                         Colors.white38,
//                         () {
//                           HapticFeedback.lightImpact();
//                           setState(() {
//                             _timeFrom = null;
//                             _timeTo = null;
//                           });
//                           if (_pitchId != null) {
//                             _bookingCtrl.fetchByPitchAndDate(
//                               pitchId: _pitchId!,
//                               date: _iso.format(_date),
//                             );
//                           }
//                         },
//                       ),
//                     ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 40,
//         height: 40,
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.08),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: color.withOpacity(0.18)),
//         ),
//         child: Icon(icon, color: color, size: 18),
//       ),
//     );
//   }

//   Widget _buildDateStrip() {
//     return Container(
//       height: 108,
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.03),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsetsDirectional.only(
//               start: 16,
//               end: 16,
//               top: 8,
//               bottom: 6,
//             ),
//             child: Row(
//               children: [
//                 Icon(
//                   Icons.calendar_today_rounded,
//                   size: 14,
//                   color: _cyan.withOpacity(0.7),
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   '${_fmtDay(_dates.first)} - ${_fmtDay(_dates.last)} ${_fmtMonth(_dates.last)}',
//                   style: _arabicAwareStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white.withOpacity(0.6),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: ListView.builder(
//               controller: _dateScroll,
//               scrollDirection: Axis.horizontal,
//               padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
//               itemCount: _dates.length,
//               itemBuilder: (_, i) {
//                 final d = _dates[i];
//                 final sel = _same(d, _date);
//                 final tod = _isToday(d);
//                 return Semantics(
//                   button: true,
//                   label: '${_dayShortName(d)} ${_fmtDay(d)}',
//                   child: GestureDetector(
//                     onTap: () => _onDateTap(d),
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       margin: const EdgeInsets.symmetric(
//                         horizontal: 4,
//                         vertical: 2,
//                       ),
//                       width: 56,
//                       decoration: BoxDecoration(
//                         gradient:
//                             sel
//                                 ? const LinearGradient(
//                                   colors: [_cyan, Color(0xFF00B8D9)],
//                                   begin: Alignment.topLeft,
//                                   end: Alignment.bottomRight,
//                                 )
//                                 : null,
//                         color: sel ? null : Colors.white.withOpacity(0.05),
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(
//                           color:
//                               sel
//                                   ? _cyan.withOpacity(0.5)
//                                   : tod
//                                   ? _green.withOpacity(0.3)
//                                   : Colors.white.withOpacity(0.1),
//                           width: sel ? 2 : 1,
//                         ),
//                         boxShadow:
//                             sel
//                                 ? [
//                                   BoxShadow(
//                                     color: _cyan.withOpacity(0.3),
//                                     blurRadius: 12,
//                                     spreadRadius: -2,
//                                   ),
//                                 ]
//                                 : null,
//                       ),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             _dayShortName(d),
//                             style: _arabicAwareStyle(
//                               fontSize: 10,
//                               fontWeight:
//                                   sel ? FontWeight.w800 : FontWeight.w600,
//                               color:
//                                   sel ? _space : Colors.white.withOpacity(0.6),
//                             ),
//                           ),
//                           const SizedBox(height: 2),
//                           Text(
//                             _fmtDay(d),
//                             style: _arabicAwareStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w900,
//                               height: 1.0,
//                               color: sel ? _space : Colors.white,
//                             ),
//                           ),
//                           if (tod) ...[
//                             const SizedBox(height: 3),
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 5,
//                                 vertical: 1,
//                               ),
//                               decoration: BoxDecoration(
//                                 color:
//                                     sel
//                                         ? _space.withOpacity(0.2)
//                                         : _green.withOpacity(0.2),
//                                 borderRadius: BorderRadius.circular(4),
//                               ),
//                               child: Text(
//                                 'today'.tr,
//                                 style: _arabicAwareStyle(
//                                   fontSize: 8,
//                                   fontWeight: FontWeight.w800,
//                                   color: sel ? _space : _green,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                   ),
//                 ).animate().fadeIn(delay: (i * 20).ms, duration: 300.ms);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildControls() {
//     return Column(
//           children: [
//             _buildPitchChips(),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 Expanded(child: _buildTimeTile(true)),
//                 const SizedBox(width: 8),
//                 Expanded(child: _buildTimeTile(false)),
//               ],
//             ),
//           ],
//         )
//         .animate()
//         .fadeIn(delay: 80.ms, duration: 350.ms)
//         .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
//   }

//   Widget _buildPitchChips() {
//     return Obx(() {
//       final pitches = _pitchCtrl.pitches;
//       if (pitches.isEmpty) {
//         return Container(
//           height: 38,
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             color: _card,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.white.withOpacity(0.06)),
//           ),
//           child: Text(
//             'no_pitches'.tr,
//             style: _arabicAwareStyle(
//               fontSize: 12,
//               color: Colors.white.withOpacity(0.25),
//             ),
//           ),
//         );
//       }
//       return SizedBox(
//         height: 38,
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           itemCount: pitches.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 8),
//           itemBuilder: (_, i) {
//             final p = pitches[i];
//             final id = p.id?.toString();
//             final active = _pitchId == id;
//             return Semantics(
//               button: true,
//               label: p.name ?? '',
//               child: GestureDetector(
//                 onTap: () {
//                   HapticFeedback.selectionClick();
//                   setState(() => _pitchId = id);
//                   if (_timeFrom != null && _timeTo != null) {
//                     _bookingCtrl.fetchByPitchDateAndTime(
//                       pitchId: id!,
//                       date: _iso.format(_date),
//                       timeFrom: _hhmm(_timeFrom!),
//                       timeTo: _hhmm(_timeTo!),
//                     );
//                   } else {
//                     _bookingCtrl.fetchByPitchAndDate(
//                       pitchId: id!,
//                       date: _iso.format(_date),
//                     );
//                   }
//                 },
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 200),
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   decoration: BoxDecoration(
//                     color: active ? _cyan.withOpacity(0.13) : _card,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color:
//                           active
//                               ? _cyan.withOpacity(0.5)
//                               : Colors.white.withOpacity(0.07),
//                       width: active ? 1.5 : 1,
//                     ),
//                   ),
//                   alignment: Alignment.center,
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       if (active) ...[
//                         Container(
//                           width: 6,
//                           height: 6,
//                           decoration: BoxDecoration(
//                             color: _cyan,
//                             shape: BoxShape.circle,
//                             boxShadow: [
//                               BoxShadow(
//                                 color: _cyan.withOpacity(0.7),
//                                 blurRadius: 6,
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 7),
//                       ],
//                       Text(
//                         p.name ?? '—',
//                         style: _arabicAwareStyle(
//                           fontSize: 13,
//                           fontWeight:
//                               active ? FontWeight.w700 : FontWeight.w500,
//                           color:
//                               active ? _cyan : Colors.white.withOpacity(0.45),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       );
//     });
//   }

//   Widget _buildTimeTile(bool isFrom) {
//     final t = isFrom ? _timeFrom : _timeTo;
//     final color = isFrom ? _cyan : _green;
//     final label = isFrom ? 'from'.tr : 'to'.tr;
//     final showClear = !isFrom && (_timeFrom != null || _timeTo != null);

//     return Row(
//       children: [
//         Expanded(
//           child: Semantics(
//             button: true,
//             label: label,
//             child: GestureDetector(
//               onTap: () => _pickTime(isFrom),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 height: 44,
//                 decoration: BoxDecoration(
//                   color: t != null ? color.withOpacity(0.1) : _card,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color:
//                         t != null
//                             ? color.withOpacity(0.45)
//                             : Colors.white.withOpacity(0.07),
//                     width: t != null ? 1.5 : 1,
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.access_time_rounded,
//                       color: t != null ? color : Colors.white.withOpacity(0.18),
//                       size: 13,
//                     ),
//                     const SizedBox(width: 6),
//                     Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           label.toUpperCase(),
//                           style: _arabicAwareStyle(
//                             fontSize: 8,
//                             fontWeight: FontWeight.w800,
//                             letterSpacing: 0.8,
//                             color:
//                                 t != null
//                                     ? color.withOpacity(0.8)
//                                     : Colors.white.withOpacity(0.18),
//                           ),
//                         ),
//                         Text(
//                           t != null ? t.format(context) : '--:--',
//                           style: _arabicAwareStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w700,
//                             color:
//                                 t != null
//                                     ? Colors.white
//                                     : Colors.white.withOpacity(0.18),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//         if (showClear) ...[
//           const SizedBox(width: 6),
//           Semantics(
//             button: true,
//             label: 'clear'.tr,
//             child: GestureDetector(
//               onTap: () {
//                 HapticFeedback.lightImpact();
//                 setState(() {
//                   _timeFrom = null;
//                   _timeTo = null;
//                 });
//                 if (_pitchId != null) {
//                   _bookingCtrl.fetchByPitchAndDate(
//                     pitchId: _pitchId!,
//                     date: _iso.format(_date),
//                   );
//                 }
//               },
//               child: Container(
//                 width: 32,
//                 height: 44,
//                 decoration: BoxDecoration(
//                   color: _red.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: _red.withOpacity(0.3)),
//                 ),
//                 child: Icon(
//                   Icons.close_rounded,
//                   color: _red.withOpacity(0.8),
//                   size: 15,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildList() {
//     return Obx(() {
//       if (_bookingCtrl.isLoading.value) {
//         return Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               SizedBox(
//                 width: 44,
//                 height: 44,
//                 child: CircularProgressIndicator(
//                   color: _cyan,
//                   strokeWidth: 2,
//                   backgroundColor: _cyan.withOpacity(0.1),
//                 ),
//               ),
//               const SizedBox(height: 14),
//               Text(
//                 'loading_bookings'.tr,
//                 style: _arabicAwareStyle(
//                   fontSize: 13,
//                   color: Colors.white.withOpacity(0.3),
//                 ),
//               ),
//             ],
//           ),
//         );
//       }

//       if (_bookingCtrl.bookings.isEmpty) return _buildEmpty();

//       return RefreshIndicator(
//         onRefresh: () async {
//           if (_pitchId != null) {
//             await _bookingCtrl.fetchByPitchAndDate(
//               pitchId: _pitchId!,
//               date: _iso.format(_date),
//             );
//           }
//         },
//         color: _cyan,
//         backgroundColor: _card,
//         child: ListView.builder(
//           padding: const EdgeInsetsDirectional.only(
//             start: 16,
//             end: 16,
//             top: 4,
//             bottom: 130,
//           ),
//           itemCount: _bookingCtrl.bookings.length,
//           itemBuilder: (_, i) => _buildCard(_bookingCtrl.bookings[i], i),
//         ),
//       );
//     });
//   }

//   Widget _buildEmpty() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: 68,
//             height: 68,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.04),
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white.withOpacity(0.07)),
//             ),
//             child: Icon(
//               Icons.calendar_today_outlined,
//               size: 28,
//               color: Colors.white.withOpacity(0.18),
//             ),
//           ),
//           const SizedBox(height: 18),
//           Text(
//             'no_bookings'.tr,
//             style: _arabicAwareStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: Colors.white.withOpacity(0.4),
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             'select_different_date'.tr,
//             style: _arabicAwareStyle(
//               fontSize: 12,
//               color: Colors.white.withOpacity(0.2),
//             ),
//           ),
//           const SizedBox(height: 20),
//           Semantics(
//             button: true,
//             label: 'back_to_today'.tr,
//             child: GestureDetector(
//               onTap: () => _onDateTap(DateTime.now()),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 9,
//                 ),
//                 decoration: BoxDecoration(
//                   color: _cyan.withOpacity(0.07),
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: _cyan.withOpacity(0.2)),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(Icons.today_rounded, color: _cyan, size: 14),
//                     const SizedBox(width: 6),
//                     Text(
//                       'back_to_today'.tr,
//                       style: _arabicAwareStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                         color: _cyan,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ).animate().fadeIn(duration: 400.ms);
//   }

//   Widget _buildCard(BookingModel b, int index) {
//     final color = _statusColor(b.statusDisplay);
//     final icon = _statusIcon(b.statusDisplay);
//     final name = b.fullName ?? b.playerName;
//     final hasName = name != null && name.isNotEmpty;
//     final priceText = b.price.isNotEmpty ? '\$${b.price}' : '-';

//     return Semantics(
//           button: true,
//           label: '${'booking'.tr} ${b.startTime}',
//           child: GestureDetector(
//             onTap: () {
//               HapticFeedback.selectionClick();
//               Get.to(() => BookingDetailPage(id: b.id));
//             },
//             child: Container(
//               margin: const EdgeInsets.only(bottom: 9),
//               decoration: BoxDecoration(
//                 color: _card,
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: color.withOpacity(0.12)),
//                 boxShadow: [
//                   BoxShadow(
//                     color: color.withOpacity(0.04),
//                     blurRadius: 20,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: IntrinsicHeight(
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     Container(
//                       width: 72,
//                       decoration: BoxDecoration(
//                         color: color.withOpacity(0.07),
//                         borderRadius: const BorderRadiusDirectional.only(
//                           topStart: Radius.circular(16),
//                           bottomStart: Radius.circular(16),
//                           topEnd: Radius.circular(12),
//                           bottomEnd: Radius.circular(12),
//                         ),
//                         border: BorderDirectional(
//                           end: BorderSide(color: color.withOpacity(0.11)),
//                         ),
//                       ),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             width: 7,
//                             height: 7,
//                             decoration: BoxDecoration(
//                               color: color,
//                               shape: BoxShape.circle,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: color.withOpacity(0.7),
//                                   blurRadius: 8,
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//                           Text(
//                             b.startTime.length >= 5
//                                 ? b.startTime.substring(0, 5)
//                                 : b.startTime,
//                             style: _arabicAwareStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w900,
//                               height: 1.0,
//                               letterSpacing: -0.5,
//                               color: color,
//                             ),
//                           ),
//                           const SizedBox(height: 5),
//                           Container(
//                             width: 18,
//                             height: 1.5,
//                             color: color.withOpacity(0.25),
//                           ),
//                           const SizedBox(height: 5),
//                           Text(
//                             b.endTime.length >= 5
//                                 ? b.endTime.substring(0, 5)
//                                 : b.endTime,
//                             style: _arabicAwareStyle(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white.withOpacity(0.32),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Expanded(
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 14,
//                           vertical: 12,
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(
//                               hasName ? name : 'guest'.tr,
//                               style: _arabicAwareStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w700,
//                                 color:
//                                     hasName
//                                         ? Colors.white
//                                         : Colors.white.withOpacity(0.22),
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             const SizedBox(height: 7),
//                             Wrap(
//                               spacing: 6,
//                               runSpacing: 4,
//                               children: [
//                                 _chip(
//                                   icon,
//                                   b.statusDisplay,
//                                   color,
//                                   color.withOpacity(0.1),
//                                 ),
//                                 _chip(
//                                   Icons.payments_outlined,
//                                   priceText,
//                                   _green.withOpacity(0.8),
//                                   _green.withOpacity(0.07),
//                                 ),
//                                 if (b.equipments.isNotEmpty)
//                                   _chip(
//                                     Icons.sports_handball_rounded,
//                                     '${b.equipments.length}',
//                                     _orange,
//                                     _orange.withOpacity(0.09),
//                                   ),
//                               ],
//                             ),
//                             if (b.phone != null && b.phone!.isNotEmpty) ...[
//                               const SizedBox(height: 6),
//                               Row(
//                                 children: [
//                                   Icon(
//                                     Icons.phone_outlined,
//                                     size: 11,
//                                     color: Colors.white.withOpacity(0.22),
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Text(
//                                     b.phone!,
//                                     style: _arabicAwareStyle(
//                                       fontSize: 11,
//                                       color: Colors.white.withOpacity(0.25),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ],
//                         ),
//                       ),
//                     ),
//                     Center(
//                       child: Padding(
//                         padding: const EdgeInsetsDirectional.only(end: 12),
//                         child: Icon(
//                           isArabic
//                               ? Icons.chevron_left_rounded
//                               : Icons.chevron_right_rounded,
//                           color: Colors.white.withOpacity(0.1),
//                           size: 20,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         )
//         .animate(delay: (index * 35).ms)
//         .fadeIn(duration: 300.ms)
//         .slideX(
//           begin: 0.05,
//           end: 0,
//           duration: 300.ms,
//           curve: Curves.easeOutCubic,
//         );
//   }

//   Widget _chip(IconData icon, String label, Color fg, Color bg) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(7),
//         border: Border.all(color: fg.withOpacity(0.28)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 11, color: fg),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: _arabicAwareStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w700,
//               color: fg,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBottomBar() {
//     return Container(
//       padding: EdgeInsetsDirectional.only(
//         start: 16,
//         top: 12,
//         end: 16,
//         bottom: MediaQuery.of(context).padding.bottom + 12,
//       ),
//       decoration: BoxDecoration(
//         color: _space,
//         border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
//       ),
//       child: Semantics(
//         button: true,
//         label: 'new_booking'.tr,
//         child: GestureDetector(
//           onTap: () {
//             if (_pitchId == null) {
//               _err('select_pitch_first'.tr);
//               return;
//             }
//             HapticFeedback.mediumImpact();
//             Get.to(
//               () => CreateBookingPage(
//                 initialPitchId: _pitchId!,
//                 initialDate: _iso.format(_date),
//                 initialStartTime: _timeFrom != null ? _hhmm(_timeFrom!) : null,
//                 initialEndTime: _timeTo != null ? _hhmm(_timeTo!) : null,
//               ),
//             );
//           },
//           child: Container(
//             height: 52,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(15),
//               gradient: const LinearGradient(
//                 colors: [_cyan, _green],
//                 begin: AlignmentDirectional.centerStart,
//                 end: AlignmentDirectional.centerEnd,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: _green.withOpacity(0.28),
//                   blurRadius: 22,
//                   spreadRadius: -4,
//                   offset: const Offset(0, 7),
//                 ),
//               ],
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.add_rounded, color: _space, size: 22),
//                 const SizedBox(width: 8),
//                 Text(
//                   'new_booking'.tr,
//                   style: _arabicAwareStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: 0.3,
//                     color: _space,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ).animate().slideY(
//       begin: 1,
//       end: 0,
//       delay: 150.ms,
//       duration: 400.ms,
//       curve: Curves.easeOutCubic,
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:football_owner/features/booking/view/create_closed_booking_page.dart';
import 'package:football_owner/features/booking/view/day_timeline_page.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../pitch/controller/pitch_controller.dart';
import '../controller/booking_controller.dart';
import '../model/booking_model.dart';
import 'booking_detail_page.dart';
import 'create_booking_page.dart';

// ─── Palette ───────────────────────────────────────────────────────────────
const _cyan = Color(0xFF00D9FF);
const _green = Color(0xFF00FF88);
const _orange = Color(0xFFFF9F43);
const _red = Color(0xFFFF6B6B);
const _space = Color(0xFF050508);
const _card = Color(0xFF0C0C16);
const _conflict = Color(0xFFFF9F43); // Amber warning

class BookingTabPage extends StatefulWidget {
  const BookingTabPage({super.key});
  @override
  State<BookingTabPage> createState() => _BookingTabPageState();
}

class _BookingTabPageState extends State<BookingTabPage>
    with TickerProviderStateMixin {
  final PitchController _pitchCtrl =
      Get.isRegistered<PitchController>()
          ? Get.find<PitchController>()
          : Get.put(PitchController(), permanent: true);
  final _bookingCtrl = Get.put(BookingController(), permanent: true);

  String? _pitchId;
  DateTime _date = DateTime.now();
  TimeOfDay? _timeFrom;
  TimeOfDay? _timeTo;

  late final List<DateTime> _dates;
  late final ScrollController _dateScroll;

  final _iso = DateFormat('yyyy-MM-dd');

  late AnimationController _bgPulse;

  Worker? _pitchWorker;

  bool get isArabic => Get.locale?.languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _bgPulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    final today = DateTime.now();
    _dates = List.generate(21, (i) => today.add(Duration(days: i - 10)));
    _dateScroll = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDate());

    if (_pitchCtrl.pitches.isEmpty) _pitchCtrl.fetchPitches();
    if (_pitchCtrl.pitches.isNotEmpty) {
      _pitchId ??= _pitchCtrl.pitches.first.id?.toString();
      if (_pitchId != null) {
        _bookingCtrl.fetchByPitchAndDate(
          pitchId: _pitchId!,
          date: _iso.format(_date),
        );
      }
    }

    if (_pitchCtrl.pitches.isNotEmpty) {
      _pitchId ??= _pitchCtrl.pitches.first.id?.toString();
    }

    _pitchWorker = ever(_pitchCtrl.pitches, (list) {
      if (list.isNotEmpty && _pitchId == null) {
        setState(() => _pitchId = list.first.id?.toString());
        if (_pitchId != null) {
          _bookingCtrl.fetchByPitchAndDate(
            pitchId: _pitchId!,
            date: _iso.format(_date),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _bgPulse.dispose();
    _dateScroll.dispose();
    _pitchWorker?.dispose();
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

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  bool _isToday(DateTime d) => _same(d, DateTime.now());

  String _dayShortName(DateTime d) =>
      DateFormat('E', isArabic ? 'ar' : 'en').format(d);
  String _fmtDay(DateTime d) => DateFormat('d').format(d);
  String _fmtMonth(DateTime d) =>
      DateFormat('MMMM', isArabic ? 'ar' : 'en').format(d);
  String _fmtWeekday(DateTime d) =>
      DateFormat('EEEE', isArabic ? 'ar' : 'en').format(d);
  String _fmtHeaderDate(DateTime d) {
    if (isArabic) {
      return DateFormat('EEEE، d MMMM', 'ar').format(d);
    }
    return DateFormat('EEEE, d MMMM', 'en').format(d);
  }

  String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _scrollToDate() {
    if (!mounted) return;
    final idx = _dates.indexWhere((d) => _same(d, _date));
    if (idx < 0) return;
    const item = 72.0;
    final w = MediaQuery.of(context).size.width;
    final target = (idx * item) - (w / 2) + (item / 2);
    _dateScroll.animateTo(
      target.clamp(0, _dateScroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _onDateTap(DateTime d) {
    HapticFeedback.lightImpact();
    setState(() => _date = d);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDate());
    if (_pitchId != null) {
      _bookingCtrl.fetchByPitchAndDate(
        pitchId: _pitchId!,
        date: _iso.format(d),
      );
    }
  }

  Future<void> _pickTime(bool isFrom) async {
    HapticFeedback.lightImpact();
    final init =
        isFrom ? (_timeFrom ?? TimeOfDay.now()) : (_timeTo ?? TimeOfDay.now());
    final color = isFrom ? _cyan : _green;
    final t = await showTimePicker(
      context: context,
      initialTime: init,
      builder:
          (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: ColorScheme.dark(
                primary: color,
                onPrimary: _space,
                surface: const Color(0xFF0a0a12),
                onSurface: Colors.white,
              ),
            ),
            child: child!,
          ),
    );
    if (t == null) return;
    setState(() => isFrom ? _timeFrom = t : _timeTo = t);
    final from = isFrom ? t : _timeFrom;
    final to = isFrom ? _timeTo : t;
    if (from != null && to != null && _pitchId != null) {
      _bookingCtrl.fetchByPitchDateAndTime(
        pitchId: _pitchId!,
        date: _iso.format(_date),
        timeFrom: _hhmm(from),
        timeTo: _hhmm(to),
      );
    }
  }

  void _openTimeline() {
    if (_pitchId == null) {
      _err('select_pitch_first'.tr);
      return;
    }
    HapticFeedback.mediumImpact();
    final p = _pitchCtrl.pitches.firstWhereOrNull(
      (p) => p.id?.toString() == _pitchId,
    );
    Get.to(
      () => DayTimelinePage(
        pitchId: _pitchId!,
        pitchName: p?.name ?? '',
        date: _date,
      ),
    );
  }

  void _err(String msg) {
    Get.snackbar(
      'error'.tr,
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: _red.withOpacity(0.9),
      colorText: Colors.white,
      borderRadius: 14,
      margin: const EdgeInsets.all(16),
    );
  }

  // ── Status Color ──────────────────────────────────────────────────────────
  Color _statusColor(String s) {
    final n = s.toLowerCase().replaceAll('_', '').replaceAll(' ', '');

    if (n.contains('مكتمل') ||
        n.contains('مؤكد') ||
        n.contains('complet') ||
        n.contains('confirm')) {
      return const Color(0xFF00FF88);
    }
    if (n.contains('ملغى') || n.contains('ملغي') || n.contains('cancel')) {
      return const Color(0xFFFF6B6B);
    }
    if (n.contains('مرفوض') || n.contains('reject')) {
      return const Color(0xFFFF6348);
    }
    if (n.contains('مشكلة') || n.contains('disput')) {
      return const Color(0xFFBD00FF);
    }
    if (n.contains('متغيب') || n.contains('noshow')) {
      return const Color(0xFFFFD32A);
    }
    if (n.contains('وقتمقترحجديد') ||
        n.contains('pendingplayer') ||
        n.contains('انتظاراللاعب')) {
      return const Color(0xFF00D2D3);
    }
    if (n.contains('فترةمغلقة') || n.contains('مغلق') || n.contains('closed')) {
      return const Color(0xFF747D8C);
    }
    if (n.contains('بانتظارالدفع') ||
        n.contains('بانتظارتكملةالدفع') ||
        n.contains('pendingpay')) {
      return const Color(0xFF54A0FF);
    }
    if (n.contains('بانتظارتأكيدالنادي') ||
        n.contains('معلق') ||
        n.contains('pendingmanager')) {
      return const Color(0xFFFF9F43);
    }
    return const Color(0xFF00D9FF);
  }

  // ── Status Icon ───────────────────────────────────────────────────────────
  IconData _statusIcon(String s) {
    final n = s.toLowerCase().replaceAll('_', '').replaceAll(' ', '');

    if (n.contains('مكتمل') ||
        n.contains('مؤكد') ||
        n.contains('complet') ||
        n.contains('confirm')) {
      return Icons.check_circle_rounded;
    }
    if (n.contains('ملغى') || n.contains('ملغي') || n.contains('cancel')) {
      return Icons.cancel_rounded;
    }
    if (n.contains('مرفوض') || n.contains('reject')) {
      return Icons.block_rounded;
    }
    if (n.contains('مشكلة') || n.contains('disput')) {
      return Icons.report_problem_rounded;
    }
    if (n.contains('متغيب') || n.contains('noshow')) {
      return Icons.person_off_rounded;
    }
    if (n.contains('وقتمقترحجديد') ||
        n.contains('pendingplayer') ||
        n.contains('انتظاراللاعب')) {
      return Icons.person_add_rounded;
    }
    if (n.contains('فترةمغلقة') || n.contains('مغلق') || n.contains('closed')) {
      return Icons.lock_rounded;
    }
    if (n.contains('بانتظارالدفع') || n.contains('pendingpay')) {
      return Icons.payment_rounded;
    }
    if (n.contains('بانتظارتأكيدالنادي') ||
        n.contains('معلق') ||
        n.contains('pendingmanager')) {
      return Icons.pending_rounded;
    }
    return Icons.schedule_rounded;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // CONFLICT DETECTION HELPERS
  // ═══════════════════════════════════════════════════════════════════════════

  int? _timeToMinutes(String? t) {
    if (t == null || t.isEmpty) return null;
    final p = t.split(':');
    if (p.length < 2) return null;
    final h = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  bool _timesOverlap(BookingModel a, BookingModel b) {
    final aStart = _timeToMinutes(a.startTime);
    final aEnd = _timeToMinutes(a.endTime);
    final bStart = _timeToMinutes(b.startTime);
    final bEnd = _timeToMinutes(b.endTime);
    if (aStart == null || aEnd == null || bStart == null || bEnd == null) {
      return false;
    }
    return aStart < bEnd && aEnd > bStart;
  }

  // Map<BookingModel, List<BookingModel>> _findConflicts(
  //   List<BookingModel> list,
  // ) {
  //   final map = <BookingModel, List<BookingModel>>{};
  //   for (int i = 0; i < list.length; i++) {
  //     for (int j = i + 1; j < list.length; j++) {
  //       if (_timesOverlap(list[i], list[j])) {
  //         map.putIfAbsent(list[i], () => []).add(list[j]);
  //         map.putIfAbsent(list[j], () => []).add(list[i]);
  //       }
  //     }
  //   }
  //   return map;
  // }
  Map<BookingModel, List<BookingModel>> _findConflicts(
    List<BookingModel> list,
  ) {
    final pendingOnly =
        list.where((b) => b.statusDisplay == 'بانتظار_تأكيد_النادي').toList();
    final map = <BookingModel, List<BookingModel>>{};
    for (int i = 0; i < pendingOnly.length; i++) {
      for (int j = i + 1; j < pendingOnly.length; j++) {
        if (_timesOverlap(pendingOnly[i], pendingOnly[j])) {
          map.putIfAbsent(pendingOnly[i], () => []).add(pendingOnly[j]);
          map.putIfAbsent(pendingOnly[j], () => []).add(pendingOnly[i]);
        }
      }
    }
    return map;
  }

  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: _space,
      body: Stack(
        children: [
          _buildBg(),
          Column(
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 16,
                      ),
                      child: _buildDateStrip(),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 16,
                      ),
                      child: _buildControls(),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Expanded(child: _buildList()),
            ],
          ),
          Positioned.directional(
            textDirection: Directionality.of(context),
            start: 0,
            end: 0,
            bottom: 0,
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildBg() {
    return AnimatedBuilder(
      animation: _bgPulse,
      builder: (_, __) {
        final v = _bgPulse.value;
        final isRtl = Directionality.of(context) == TextDirection.RTL;
        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.5),
                  radius: 1.5,
                  colors: [Color(0xFF070F1C), _space],
                ),
              ),
            ),
            Positioned(
              top: -80,
              right: isRtl ? null : -60,
              left: isRtl ? -60 : null,
              child: _blob(300, _cyan, 0.06 + v * 0.03),
            ),
            Positioned(
              bottom: 100,
              left: isRtl ? null : -60,
              right: isRtl ? -60 : null,
              child: _blob(240, _green, 0.04 + v * 0.02),
            ),
          ],
        );
      },
    );
  }

  Widget _blob(double size, Color c, double o) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [c.withOpacity(o), Colors.transparent]),
    ),
  );

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 20, top: 14, end: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 3,
                      height: 24,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: const LinearGradient(
                          colors: [_cyan, _green],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'bookings'.tr,
                      style: _arabicAwareStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 13),
                  child: Obx(() {
                    final n = _bookingCtrl.bookings.length;
                    if (n == 0) {
                      return Text(
                        _fmtHeaderDate(_date),
                        style: _arabicAwareStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.28),
                        ),
                      );
                    }
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _green.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _green.withOpacity(0.3)),
                      ),
                      child: Text(
                        '$n ${'scheduled'.tr}',
                        style: _arabicAwareStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _green,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'close_pitch'.tr,
            child: _iconBtn(Icons.lock_rounded, Colors.grey, () {
              if (_pitchId == null) {
                _err('select_pitch_first'.tr);
                return;
              }
              HapticFeedback.mediumImpact();
              Get.to(
                () => CreateClosedBookingPage(
                  initialPitchId: _pitchId!,
                  initialDate: _iso.format(_date),
                  initialStartTime:
                      _timeFrom != null ? _hhmm(_timeFrom!) : null,
                  initialEndTime: _timeTo != null ? _hhmm(_timeTo!) : null,
                ),
              );
            }),
          ),
          const SizedBox(width: 8),

          Semantics(
            button: true,
            label: 'timeline'.tr,
            child: _iconBtn(Icons.timeline_rounded, _orange, _openTimeline),
          ),
          const SizedBox(width: 8),
          Obx(
            () =>
                _bookingCtrl.isLoading.value
                    ? Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: _cyan,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                    : Semantics(
                      button: true,
                      label: 'refresh'.tr,
                      child: _iconBtn(
                        Icons.refresh_rounded,
                        Colors.white38,
                        () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _timeFrom = null;
                            _timeTo = null;
                          });
                          if (_pitchId != null) {
                            _bookingCtrl.fetchByPitchAndDate(
                              pitchId: _pitchId!,
                              date: _iso.format(_date),
                            );
                          }
                        },
                      ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.18)),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  Widget _buildDateStrip() {
    return Container(
      height: 108,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              top: 8,
              bottom: 6,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: _cyan.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_fmtDay(_dates.first)} - ${_fmtDay(_dates.last)} ${_fmtMonth(_dates.last)}',
                  style: _arabicAwareStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _dateScroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
              itemCount: _dates.length,
              itemBuilder: (_, i) {
                final d = _dates[i];
                final sel = _same(d, _date);
                final tod = _isToday(d);
                return Semantics(
                  button: true,
                  label: '${_dayShortName(d)} ${_fmtDay(d)}',
                  child: GestureDetector(
                    onTap: () => _onDateTap(d),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      width: 56,
                      decoration: BoxDecoration(
                        gradient:
                            sel
                                ? const LinearGradient(
                                  colors: [_cyan, Color(0xFF00B8D9)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                                : null,
                        color: sel ? null : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              sel
                                  ? _cyan.withOpacity(0.5)
                                  : tod
                                  ? _green.withOpacity(0.3)
                                  : Colors.white.withOpacity(0.1),
                          width: sel ? 2 : 1,
                        ),
                        boxShadow:
                            sel
                                ? [
                                  BoxShadow(
                                    color: _cyan.withOpacity(0.3),
                                    blurRadius: 12,
                                    spreadRadius: -2,
                                  ),
                                ]
                                : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _dayShortName(d),
                            style: _arabicAwareStyle(
                              fontSize: 10,
                              fontWeight:
                                  sel ? FontWeight.w800 : FontWeight.w600,
                              color:
                                  sel ? _space : Colors.white.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _fmtDay(d),
                            style: _arabicAwareStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                              color: sel ? _space : Colors.white,
                            ),
                          ),
                          if (tod) ...[
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    sel
                                        ? _space.withOpacity(0.2)
                                        : _green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'today'.tr,
                                style: _arabicAwareStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  color: sel ? _space : _green,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: (i * 20).ms, duration: 300.ms);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Column(
          children: [
            _buildPitchChips(),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildTimeTile(true)),
                const SizedBox(width: 8),
                Expanded(child: _buildTimeTile(false)),
              ],
            ),
          ],
        )
        .animate()
        .fadeIn(delay: 80.ms, duration: 350.ms)
        .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildPitchChips() {
    return Obx(() {
      final pitches = _pitchCtrl.pitches;
      if (pitches.isEmpty) {
        return Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Text(
            'no_pitches'.tr,
            style: _arabicAwareStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.25),
            ),
          ),
        );
      }
      return SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: pitches.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final p = pitches[i];
            final id = p.id?.toString();
            final active = _pitchId == id;
            return Semantics(
              button: true,
              label: p.name ?? '',
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _pitchId = id);
                  if (_timeFrom != null && _timeTo != null) {
                    _bookingCtrl.fetchByPitchDateAndTime(
                      pitchId: id!,
                      date: _iso.format(_date),
                      timeFrom: _hhmm(_timeFrom!),
                      timeTo: _hhmm(_timeTo!),
                    );
                  } else {
                    _bookingCtrl.fetchByPitchAndDate(
                      pitchId: id!,
                      date: _iso.format(_date),
                    );
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: active ? _cyan.withOpacity(0.13) : _card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          active
                              ? _cyan.withOpacity(0.5)
                              : Colors.white.withOpacity(0.07),
                      width: active ? 1.5 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (active) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _cyan,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _cyan.withOpacity(0.7),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 7),
                      ],
                      Text(
                        p.name ?? '—',
                        style: _arabicAwareStyle(
                          fontSize: 13,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color:
                              active ? _cyan : Colors.white.withOpacity(0.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildTimeTile(bool isFrom) {
    final t = isFrom ? _timeFrom : _timeTo;
    final color = isFrom ? _cyan : _green;
    final label = isFrom ? 'from'.tr : 'to'.tr;
    final showClear = !isFrom && (_timeFrom != null || _timeTo != null);

    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: label,
            child: GestureDetector(
              onTap: () => _pickTime(isFrom),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 44,
                decoration: BoxDecoration(
                  color: t != null ? color.withOpacity(0.1) : _card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        t != null
                            ? color.withOpacity(0.45)
                            : Colors.white.withOpacity(0.07),
                    width: t != null ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      color: t != null ? color : Colors.white.withOpacity(0.18),
                      size: 13,
                    ),
                    const SizedBox(width: 6),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label.toUpperCase(),
                          style: _arabicAwareStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color:
                                t != null
                                    ? color.withOpacity(0.8)
                                    : Colors.white.withOpacity(0.18),
                          ),
                        ),
                        Text(
                          t != null ? t.format(context) : '--:--',
                          style: _arabicAwareStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color:
                                t != null
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.18),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (showClear) ...[
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: 'clear'.tr,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _timeFrom = null;
                  _timeTo = null;
                });
                if (_pitchId != null) {
                  _bookingCtrl.fetchByPitchAndDate(
                    pitchId: _pitchId!,
                    date: _iso.format(_date),
                  );
                }
              },
              child: Container(
                width: 32,
                height: 44,
                decoration: BoxDecoration(
                  color: _red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _red.withOpacity(0.3)),
                ),
                child: Icon(
                  Icons.close_rounded,
                  color: _red.withOpacity(0.8),
                  size: 15,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // Widget _buildList() {
  //   return Obx(() {
  //     if (_bookingCtrl.isLoading.value) {
  //       return Center(
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             SizedBox(
  //               width: 44,
  //               height: 44,
  //               child: CircularProgressIndicator(
  //                 color: _cyan,
  //                 strokeWidth: 2,
  //                 backgroundColor: _cyan.withOpacity(0.1),
  //               ),
  //             ),
  //             const SizedBox(height: 14),
  //             Text(
  //               'loading_bookings'.tr,
  //               style: _arabicAwareStyle(
  //                 fontSize: 13,
  //                 color: Colors.white.withOpacity(0.3),
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     }

  //     if (_bookingCtrl.bookings.isEmpty) return _buildEmpty();

  //     final bookings = _bookingCtrl.bookings;
  //     final conflictMap = _findConflicts(bookings);
  //     final hasAnyConflict = conflictMap.isNotEmpty;

  //     return RefreshIndicator(
  //       onRefresh: () async {
  //         if (_pitchId != null) {
  //           await _bookingCtrl.fetchByPitchAndDate(
  //             pitchId: _pitchId!,
  //             date: _iso.format(_date),
  //           );
  //         }
  //       },
  //       color: _cyan,
  //       backgroundColor: _card,
  //       child: ListView.builder(
  //         padding: const EdgeInsetsDirectional.only(
  //           start: 16,
  //           end: 16,
  //           top: 4,
  //           bottom: 130,
  //         ),
  //         itemCount: bookings.length + (hasAnyConflict ? 1 : 0),
  //         itemBuilder: (_, i) {
  //           if (hasAnyConflict && i == 0) {
  //             return _buildConflictBanner(conflictMap.length);
  //           }
  //           final idx = hasAnyConflict ? i - 1 : i;
  //           final b = bookings[idx];
  //           return _buildCard(b, idx, conflictMap[b] ?? <BookingModel>[]);
  //         },
  //       ),
  //     );
  //   });
  // }
  Widget _buildList() {
    return Obx(() {
      if (_bookingCtrl.isLoading.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  color: _cyan,
                  strokeWidth: 2,
                  backgroundColor: _cyan.withOpacity(0.1),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'loading_bookings'.tr,
                style: _arabicAwareStyle(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
            ],
          ),
        );
      }

      if (_bookingCtrl.bookings.isEmpty) return _buildEmpty();

      final bookings = _bookingCtrl.bookings;
      final conflictMap = _findConflicts(bookings);
      final hasAnyConflict = conflictMap.isNotEmpty;

      return RefreshIndicator(
        onRefresh: () async {
          if (_pitchId != null) {
            await _bookingCtrl.fetchByPitchAndDate(
              pitchId: _pitchId!,
              date: _iso.format(_date),
            );
          }
        },
        color: _cyan,
        backgroundColor: _card,
        child: ListView.builder(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            top: 4,
            bottom: 130,
          ),
          itemCount: bookings.length + (hasAnyConflict ? 1 : 0),
          itemBuilder: (_, i) {
            if (hasAnyConflict && i == 0) {
              return _buildConflictBanner(conflictMap.length);
            }
            final idx = hasAnyConflict ? i - 1 : i;
            final b = bookings[idx];
            return _buildCard(b, idx, conflictMap[b] ?? <BookingModel>[]);
          },
        ),
      );
    });
  }

  Widget _buildConflictBanner(int conflictedBookingCount) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _conflict.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _conflict.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: _conflict.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _conflict.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: _conflict,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$conflictedBookingCount ${'time_conflicts_detected'.tr}',
                  style: _arabicAwareStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _conflict,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'review_overlapping_bookings'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.4),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: _conflict.withOpacity(0.5),
            size: 18,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.07)),
            ),
            child: Icon(
              Icons.calendar_today_outlined,
              size: 28,
              color: Colors.white.withOpacity(0.18),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'no_bookings'.tr,
            style: _arabicAwareStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'select_different_date'.tr,
            style: _arabicAwareStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.2),
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            button: true,
            label: 'back_to_today'.tr,
            child: GestureDetector(
              onTap: () => _onDateTap(DateTime.now()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: _cyan.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _cyan.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.today_rounded, color: _cyan, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'back_to_today'.tr,
                      style: _arabicAwareStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _cyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildCard(BookingModel b, int index, List<BookingModel> conflicts) {
    final color = _statusColor(b.statusDisplay);
    final icon = _statusIcon(b.statusDisplay);
    final name = b.fullName ?? b.playerName;
    final hasName = name != null && name.isNotEmpty;
    final priceText = b.price.isNotEmpty ? '\$${b.price}' : '-';
    final hasConflict = conflicts.isNotEmpty;

    String conflictText = '';
    if (hasConflict) {
      if (conflicts.length == 1) {
        final c = conflicts.first;
        final cStart =
            c.startTime.length >= 5 ? c.startTime.substring(0, 5) : c.startTime;
        final cEnd =
            c.endTime.length >= 5 ? c.endTime.substring(0, 5) : c.endTime;
        conflictText = '${'overlaps_with'.tr} $cStart - $cEnd';
      } else {
        conflictText =
            '${'overlaps_with'.tr} ${conflicts.length} ${'bookings'.tr}';
      }
    }

    return Semantics(
          button: true,
          label: '${'booking'.tr} ${b.startTime}',
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              Get.to(() => BookingDetailPage(id: b.id));
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      hasConflict
                          ? _conflict.withOpacity(0.35)
                          : color.withOpacity(0.12),
                  width: hasConflict ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        hasConflict
                            ? _conflict.withOpacity(0.08)
                            : color.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 72,
                      decoration: BoxDecoration(
                        gradient:
                            hasConflict
                                ? LinearGradient(
                                  colors: [
                                    _conflict.withOpacity(0.14),
                                    const Color(0xFFFF6B6B).withOpacity(0.08),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                )
                                : null,
                        color: hasConflict ? null : color.withOpacity(0.07),
                        borderRadius: const BorderRadiusDirectional.only(
                          topStart: Radius.circular(16),
                          bottomStart: Radius.circular(16),
                          topEnd: Radius.circular(12),
                          bottomEnd: Radius.circular(12),
                        ),
                        border: BorderDirectional(
                          end: BorderSide(
                            color:
                                hasConflict
                                    ? _conflict.withOpacity(0.25)
                                    : color.withOpacity(0.11),
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (hasConflict) ...[
                            Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _conflict,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _conflict.withOpacity(0.6),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                )
                                .animate(
                                  onPlay:
                                      (controller) =>
                                          controller.repeat(reverse: true),
                                )
                                .scale(
                                  begin: const Offset(0.7, 0.7),
                                  end: const Offset(1.3, 1.3),
                                  duration: 900.ms,
                                )
                                .fade(begin: 0.6, end: 1.0, duration: 900.ms),
                            const SizedBox(height: 8),
                          ] else ...[
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withOpacity(0.7),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Text(
                            b.startTime.length >= 5
                                ? b.startTime.substring(0, 5)
                                : b.startTime,
                            style: _arabicAwareStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                              letterSpacing: -0.5,
                              color: hasConflict ? _conflict : color,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            width: 18,
                            height: 1.5,
                            color:
                                hasConflict
                                    ? _conflict.withOpacity(0.3)
                                    : color.withOpacity(0.25),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            b.endTime.length >= 5
                                ? b.endTime.substring(0, 5)
                                : b.endTime,
                            style: _arabicAwareStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.32),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              hasName ? name : 'guest'.tr,
                              style: _arabicAwareStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color:
                                    hasName
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.22),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (hasConflict)
                                  _chip(
                                    Icons.warning_amber_rounded,
                                    'time_conflict'.tr,
                                    _conflict,
                                    _conflict.withOpacity(0.1),
                                  ),
                                _chip(
                                  icon,
                                  b.statusDisplay,
                                  color,
                                  color.withOpacity(0.1),
                                ),
                                _chip(
                                  Icons.payments_outlined,
                                  priceText,
                                  _green.withOpacity(0.8),
                                  _green.withOpacity(0.07),
                                ),
                                if (b.equipments.isNotEmpty)
                                  _chip(
                                    Icons.sports_handball_rounded,
                                    '${b.equipments.length}',
                                    _orange,
                                    _orange.withOpacity(0.09),
                                  ),
                              ],
                            ),
                            if (hasConflict) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 10,
                                    color: _conflict.withOpacity(0.7),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      conflictText,
                                      style: _arabicAwareStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: _conflict.withOpacity(0.85),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (b.phone != null && b.phone!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 11,
                                    color: Colors.white.withOpacity(0.22),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    b.phone!,
                                    style: _arabicAwareStyle(
                                      fontSize: 11,
                                      color: Colors.white.withOpacity(0.25),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12),
                        child: Icon(
                          isArabic
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          color: Colors.white.withOpacity(0.1),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .animate(delay: (index * 35).ms)
        .fadeIn(duration: 300.ms)
        .slideX(
          begin: 0.05,
          end: 0,
          duration: 300.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _chip(IconData icon, String label, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: fg.withOpacity(0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: _arabicAwareStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsetsDirectional.only(
        start: 16,
        top: 12,
        end: 16,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: _space,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Semantics(
        button: true,
        label: 'new_booking'.tr,
        child: GestureDetector(
          onTap: () {
            if (_pitchId == null) {
              _err('select_pitch_first'.tr);
              return;
            }
            HapticFeedback.mediumImpact();
            Get.to(
              () => CreateBookingPage(
                initialPitchId: _pitchId!,
                initialDate: _iso.format(_date),
                initialStartTime: _timeFrom != null ? _hhmm(_timeFrom!) : null,
                initialEndTime: _timeTo != null ? _hhmm(_timeTo!) : null,
              ),
            );
          },
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                colors: [_cyan, _green],
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
              ),
              boxShadow: [
                BoxShadow(
                  color: _green.withOpacity(0.28),
                  blurRadius: 22,
                  spreadRadius: -4,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_rounded, color: _space, size: 22),
                const SizedBox(width: 8),
                Text(
                  'new_booking'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: _space,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(
      begin: 1,
      end: 0,
      delay: 150.ms,
      duration: 400.ms,
      curve: Curves.easeOutCubic,
    );
  }
}
