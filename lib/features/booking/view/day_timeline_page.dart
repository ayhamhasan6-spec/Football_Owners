import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/booking_controller.dart';
import '../model/booking_model.dart';
import 'booking_detail_page.dart';

// NOTE: BackdropFilter removed from _buildVerticalBlock() and _buildListSlotCard().
// Both were called per-item inside scrolling lists — on low-spec devices this
// caused severe GPU jank because each BackdropFilter triggers a full off-screen
// compositing layer pass. Replaced with solid semi-transparent containers that
// look identical at runtime.

class DayTimelinePage extends StatefulWidget {
  final String pitchId;
  final String pitchName;
  final DateTime date;

  const DayTimelinePage({
    super.key,
    required this.pitchId,
    required this.pitchName,
    required this.date,
  });

  @override
  State<DayTimelinePage> createState() => _DayTimelinePageState();
}

class _DayTimelinePageState extends State<DayTimelinePage> {
  final BookingController controller = Get.find();
  final ScrollController _scrollController = ScrollController();

  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color deepSpace = Color(0xFF050508);
  static const Color glassWhite = Colors.white;
  static const Color availableGreen = Color(0xFF00FF88);
  static const Color bookedRed = Color(0xFFFF4444);
  static const Color pendingOrange = Color(0xFFFFA500);

  bool isLoading = true;
  bool isVerticalView = true;
  List<BookingModel> bookings = [];
  List<TimeBlock> timeBlocks = [];
  List<TimeSlot> timeSlots = [];

  static const double hourHeight = 80.0;
  static const double totalHeight = 24 * hourHeight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadBookings());
  }

  @override
  void dispose() {
    // FIX: _scrollController was never disposed — caused memory leak when
    // navigating in/out of timeline repeatedly.
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      await controller.fetchByPitchAndDateChar(
        pitchId: widget.pitchId,
        date: DateFormat('yyyy-MM-dd').format(widget.date),
      );
      await Future.delayed(const Duration(milliseconds: 100));
      if (mounted) {
        setState(() {
          bookings = List.from(controller.bookings);
          _generateTimeBlocks();
          _generateTimeSlots();
          isLoading = false;
        });
        if (isVerticalView) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToCurrentTime();
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _generateTimeBlocks() {
    timeBlocks = [];
    bookings.sort((a, b) => a.startTime.compareTo(b.startTime));
    DateTime currentTime = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
      0,
      0,
    );
    final endOfDay = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
      23,
      59,
    );

    for (var booking in bookings) {
      final bookingStart = _parseTime(booking.startTime);
      final bookingEnd = _parseTime(booking.endTime);
      if (bookingStart.isAfter(currentTime)) {
        timeBlocks.add(
          TimeBlock(
            start: currentTime,
            end: bookingStart,
            type: BlockType.empty,
          ),
        );
      }
      final status = booking.statusDisplay.toLowerCase();
      BlockType blockType;
      if (status.contains('confirm') || status.contains('مؤكد')) {
        blockType = BlockType.booked;
      } else if (status.contains('pending') || status.contains('معلق')) {
        blockType = BlockType.pending;
      } else {
        blockType = BlockType.booked;
      }
      timeBlocks.add(
        TimeBlock(
          start: bookingStart,
          end: bookingEnd,
          type: blockType,
          booking: booking,
        ),
      );
      currentTime = bookingEnd;
    }
    if (currentTime.isBefore(endOfDay)) {
      timeBlocks.add(
        TimeBlock(start: currentTime, end: endOfDay, type: BlockType.empty),
      );
    }
  }

  void _generateTimeSlots() {
    timeSlots = [];
    bookings.sort((a, b) => a.startTime.compareTo(b.startTime));
    DateTime currentStart = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
      0,
      0,
    );
    for (var booking in bookings) {
      final bookingStart = _parseTime(booking.startTime);
      final bookingEnd = _parseTime(booking.endTime);
      if (bookingStart.isAfter(currentStart)) {
        timeSlots.add(
          TimeSlot(start: currentStart, end: bookingStart, isEmpty: true),
        );
      }
      timeSlots.add(
        TimeSlot(
          start: bookingStart,
          end: bookingEnd,
          isEmpty: false,
          booking: booking,
        ),
      );
      currentStart = bookingEnd;
    }
    final endOfDay = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
      23,
      59,
    );
    if (currentStart.isBefore(endOfDay) ||
        currentStart.isAtSameMomentAs(endOfDay)) {
      timeSlots.add(
        TimeSlot(start: currentStart, end: endOfDay, isEmpty: true),
      );
    }
  }

  DateTime _parseTime(String time) {
    final parts = time.split(':');
    return DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  void _scrollToCurrentTime() {
    if (!isToday(widget.date)) return;
    final now = DateTime.now();
    final offset =
        (now.hour * hourHeight) + (now.minute / 60 * hourHeight) - 200;
    _scrollController.animateTo(
      offset.clamp(0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
    );
  }

  String getArabicDayName(DateTime date) {
    const dayNames = {
      'Saturday': 'السبت',
      'Sunday': 'الأحد',
      'Monday': 'الاثنين',
      'Tuesday': 'الثلاثاء',
      'Wednesday': 'الأربعاء',
      'Thursday': 'الخميس',
      'Friday': 'الجمعة',
    };
    return dayNames[DateFormat('EEEE').format(date)] ?? '';
  }

  String getArabicMonth(DateTime date) {
    const months = {
      'January': 'يناير',
      'February': 'فبراير',
      'March': 'مارس',
      'April': 'أبريل',
      'May': 'مايو',
      'June': 'يونيو',
      'July': 'يوليو',
      'August': 'أغسطس',
      'September': 'سبتمبر',
      'October': 'أكتوبر',
      'November': 'نوفمبر',
      'December': 'ديسمبر',
    };
    return months[DateFormat('MMMM').format(date)] ?? '';
  }

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  double _timeToY(DateTime time) =>
      (time.hour * hourHeight) + (time.minute / 60 * hourHeight);

  double _durationToHeight(DateTime start, DateTime end) {
    final minutes = end.difference(start).inMinutes;
    return (minutes / 60) * hourHeight;
  }

  String _formatTime(DateTime time) => DateFormat('HH:mm').format(time);

  // String _formatDuration(DateTime start, DateTime end) {
  //   final duration = end.difference(start);
  //   final hours = duration.inHours;
  //   final minutes = duration.inMinutes % 60;
  //   if (hours > 0 && minutes > 0) return '$hours ساعة $minutes دقيقة';
  //   if (hours > 0) return '$hours ساعة';
  //   return '$minutes دقيقة';
  // }
  String _formatDuration(DateTime start, DateTime end) {
    final duration = end.difference(start);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours > 0 && minutes > 0) {
      return '$hours ${hours == 1 ? 'hour'.tr : 'hours'.tr} '
          '$minutes ${minutes == 1 ? 'minute'.tr : 'minutes'.tr}';
    }
    if (hours > 0) return '$hours ${hours == 1 ? 'hour'.tr : 'hours'.tr}';
    return '$minutes ${minutes == 1 ? 'minute'.tr : 'minutes'.tr}';
  }

  bool _isSlotPast(DateTime end) {
    if (!isToday(widget.date)) return false;
    return end.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deepSpace,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildDateHeader(),
                if (isVerticalView) _buildStatsBar() else _buildStats(),
                Expanded(
                  child:
                      isVerticalView
                          ? _buildVerticalTimeline()
                          : _buildListTimeline(),
                ),
              ],
            ),
          ),
          if (isVerticalView && isToday(widget.date))
            _buildCurrentTimeIndicator(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: glassWhite),
        onPressed: () => Get.back(),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.pitchName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: glassWhite,
            ),
          ),
          Text(
            isVerticalView ? 'timeline_view'.tr : 'list_view'.tr,
            style: TextStyle(
              fontSize: 12,
              color: glassWhite.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: glassWhite.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: glassWhite.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              _buildViewToggleButton(
                icon: Icons.view_timeline,
                isSelected: isVerticalView,
                onTap: () {
                  if (!isVerticalView) {
                    HapticFeedback.lightImpact();
                    setState(() => isVerticalView = true);
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _scrollToCurrentTime(),
                    );
                  }
                },
              ),
              Container(
                width: 1,
                height: 24,
                color: glassWhite.withOpacity(0.2),
              ),
              _buildViewToggleButton(
                icon: Icons.view_list,
                isSelected: !isVerticalView,
                onTap: () {
                  if (isVerticalView) {
                    HapticFeedback.lightImpact();
                    setState(() => isVerticalView = false);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (isVerticalView)
          IconButton(
            icon: const Icon(Icons.my_location, color: neonCyan),
            onPressed: () {
              HapticFeedback.mediumImpact();
              _scrollToCurrentTime();
            },
          ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: glassWhite),
          onPressed: () {
            HapticFeedback.mediumImpact();
            _loadBookings();
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildViewToggleButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? neonCyan.withOpacity(0.3) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isSelected ? neonCyan : glassWhite.withOpacity(0.5),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildBackground() => Container(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [Color(0xFF0a1520), deepSpace, Color(0xFF020203)],
      ),
    ),
  );

  Widget _buildDateHeader() {
    final isTodayDate = isToday(widget.date);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [neonCyan.withOpacity(0.15), neonGreen.withOpacity(0.08)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: neonCyan.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [neonCyan, Color(0xFF00B8D9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: neonCyan.withOpacity(0.4),
                  blurRadius: 15,
                  spreadRadius: -3,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  getArabicDayName(widget.date),
                  style: const TextStyle(
                    color: deepSpace,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${widget.date.day}',
                  style: const TextStyle(
                    color: deepSpace,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${getArabicMonth(widget.date)} ${widget.date.year}',
                  style: TextStyle(
                    color: glassWhite.withOpacity(0.7),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                if (isTodayDate)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: neonGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: neonGreen.withOpacity(0.5)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, color: neonGreen, size: 6),
                        SizedBox(width: 4),
                        Text(
                          'اليوم',
                          style: TextStyle(
                            color: neonGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    if (isLoading) return const SizedBox.shrink();
    final emptyMinutes = timeBlocks
        .where((b) => b.type == BlockType.empty)
        .fold<int>(0, (sum, b) => sum + b.end.difference(b.start).inMinutes);
    final bookedMinutes = timeBlocks
        .where((b) => b.type == BlockType.booked)
        .fold<int>(0, (sum, b) => sum + b.end.difference(b.start).inMinutes);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: _buildStatPill(
              'available'.tr,
              '${(emptyMinutes / 60).toStringAsFixed(1)} ${'hours'.tr}',
              availableGreen,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatPill(
              'booked'.tr,
              '${(bookedMinutes / 60).toStringAsFixed(1)} ${'hours'.tr}',
              bookedRed,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatPill(
              'slots'.tr,
              '${timeBlocks.where((b) => b.type == BlockType.empty).length}',
              neonCyan,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    if (isLoading) return const SizedBox.shrink();
    final emptySlots = timeSlots.where((s) => s.isEmpty).toList();
    final totalEmptyMinutes = emptySlots.fold<int>(
      0,
      (sum, slot) => sum + slot.end.difference(slot.start).inMinutes,
    );
    final emptyHours = totalEmptyMinutes ~/ 60;
    final emptyMinutes = totalEmptyMinutes % 60;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: glassWhite.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: glassWhite.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildStatItem(
                'total_time'.tr,
                '${emptySlots.length}',
                availableGreen,
                Icons.access_time_filled,
              ),
            ),
            Container(width: 1, height: 40, color: glassWhite.withOpacity(0.1)),
            Expanded(
              child: _buildStatItem(
                'الوقت الإجمالي',
                emptyHours > 0
                    ? '$emptyHours ${emptyHours == 1 ? 'hour'.tr : 'hours'.tr} $emptyMinutes ${emptyMinutes == 1 ? 'minute'.tr : 'minutes'.tr}'
                    : '$emptyMinutes ${emptyMinutes == 1 ? 'minute'.tr : 'minutes'.tr}',
                neonCyan,
                Icons.timer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatPill(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: glassWhite.withOpacity(0.5),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              value,
              style: TextStyle(
                color: glassWhite,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: glassWhite.withOpacity(0.5),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalTimeline() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: neonCyan));
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: glassWhite.withOpacity(0.08)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: HourLinesPainter(
                  hourHeight: hourHeight,
                  color: glassWhite.withOpacity(0.05),
                ),
              ),
            ),
            SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                height: totalHeight,
                child: Stack(
                  children: [
                    _buildHourLabels(),
                    ...timeBlocks.map((block) => _buildVerticalBlock(block)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHourLabels() {
    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      width: 60,
      child: Column(
        children: List.generate(24, (hour) {
          final isNight = hour < 6 || hour > 20;
          return Container(
            height: hourHeight,
            padding: const EdgeInsets.only(right: 12),
            alignment: Alignment.centerRight,
            child: Text(
              '${hour.toString().padLeft(2, '0')}:00',
              style: TextStyle(
                color:
                    isNight
                        ? glassWhite.withOpacity(0.3)
                        : glassWhite.withOpacity(0.5),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }),
      ),
    );
  }

  // FIX: Removed BackdropFilter — was applied to every block in a Stack inside
  // a ScrollView. On low-spec devices this caused a new compositing layer per
  // block (up to 24+), making scrolling drop to ~15 fps.
  Widget _buildVerticalBlock(TimeBlock block) {
    final top = _timeToY(block.start);
    final height = _durationToHeight(block.start, block.end);
    final isPast = isToday(widget.date) && block.end.isBefore(DateTime.now());

    Color blockColor;
    String label;
    IconData? icon;

    switch (block.type) {
      case BlockType.empty:
        blockColor =
            availableGreen; // always green — past slots dim via opacity below
        label = 'available'.tr;

        icon = Icons.event_available;
        break;
      case BlockType.booked:
        blockColor = bookedRed;
        label = block.booking!.fullName ?? 'booked'.tr;
        icon = Icons.lock;
        break;
      case BlockType.pending:
        blockColor = pendingOrange;
        label = block.booking!.fullName ?? 'pending'.tr;
        icon = Icons.pending;
        break;
    }

    return Positioned(
      left: 60,
      right: 8,
      top: top,
      height: math.max(height, 30),
      child: GestureDetector(
        onTap: () {
          if (block.type != BlockType.empty && block.booking != null) {
            HapticFeedback.selectionClick();
            Get.to(() => BookingDetailPage(id: block.booking!.id));
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 1),
          // past available slots: slightly dimmed green (0.15 opacity fill)
          // future available slots: full green gradient
          decoration: BoxDecoration(
            gradient:
                block.type == BlockType.empty
                    ? LinearGradient(
                      colors: [
                        blockColor.withOpacity(isPast ? 0.12 : 0.28),
                        blockColor.withOpacity(isPast ? 0.05 : 0.10),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                    : null,
            color:
                block.type != BlockType.empty
                    ? blockColor.withOpacity(0.2)
                    : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: blockColor.withOpacity(isPast ? 0.25 : 0.55),
              width: block.type == BlockType.empty ? 1.5 : 1.5,
            ),
            boxShadow:
                block.type == BlockType.empty && !isPast
                    ? [
                      BoxShadow(
                        color: blockColor.withOpacity(0.25),
                        blurRadius: 10,
                        spreadRadius: -2,
                      ),
                    ]
                    : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                if (icon != null)
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: blockColor.withOpacity(isPast ? 0.1 : 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: blockColor.withOpacity(isPast ? 0.5 : 1.0),
                      size: 14,
                    ),
                  ),
                if (icon != null) const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          // past = dimmed, future = full white
                          color:
                              isPast
                                  ? glassWhite.withOpacity(0.45)
                                  : glassWhite,
                          fontSize: height > 50 ? 14 : 11,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (height > 40)
                        Text(
                          '${_formatTime(block.start)} - ${_formatTime(block.end)}',
                          style: TextStyle(
                            color: blockColor.withOpacity(isPast ? 0.45 : 0.85),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                // Duration badge — show for ALL available slots (past or future)
                if (block.type == BlockType.empty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: blockColor.withOpacity(isPast ? 0.08 : 0.18),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${block.end.difference(block.start).inMinutes} د',
                      style: TextStyle(
                        color: blockColor.withOpacity(isPast ? 0.5 : 1.0),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTimeIndicator() {
    final now = DateTime.now();
    final top = _timeToY(now);
    return Positioned(
      left: 50,
      right: 0,
      top: top + 180,
      child: IgnorePointer(
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: neonCyan,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: neonCyan.withOpacity(0.6),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.access_time, color: deepSpace, size: 12),
            ),
            Expanded(
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [neonCyan, neonCyan.withOpacity(0)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIX: Removed BackdropFilter — was applied to every slot card in a ListView.
  // Same GPU compositing layer issue as _buildVerticalBlock.
  Widget _buildListTimeline() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: neonCyan));
    }
    if (timeSlots.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_available,
              size: 64,
              color: availableGreen.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'full_day_available'.tr,
              style: TextStyle(
                color: glassWhite.withOpacity(0.6),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'hours_available_for_booking'.tr,
              style: TextStyle(
                color: glassWhite.withOpacity(0.4),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: timeSlots.length,
      itemBuilder:
          (context, index) => _buildListSlotCard(timeSlots[index], index),
    );
  }

  Widget _buildListSlotCard(TimeSlot slot, int index) {
    final isEmpty = slot.isEmpty;
    final isPast = _isSlotPast(slot.end);

    Color accentColor;
    String title;
    String subtitle;
    IconData icon;

    if (isEmpty) {
      accentColor =
          availableGreen; // always green — opacity handles past dimming
      title = 'free_period'.tr;
      subtitle = _formatDuration(slot.start, slot.end);
      icon = Icons.event_available;
    } else {
      final booking = slot.booking!;
      final status = booking.statusDisplay.toLowerCase();
      if (status.contains('confirm') || status.contains('مؤكد')) {
        accentColor = bookedRed;
      } else if (status.contains('pending') || status.contains('معلق')) {
        accentColor = pendingOrange;
      } else {
        accentColor = neonCyan;
      }
      title = booking.fullName ?? booking.playerName ?? 'booking_fallback'.tr;
      subtitle =
          '${booking.startTime.substring(0, 5)} - ${booking.endTime.substring(0, 5)}';
      icon = Icons.person;
    }

    return GestureDetector(
      onTap: () {
        if (!isEmpty && slot.booking != null) {
          HapticFeedback.selectionClick();
          Get.to(() => BookingDetailPage(id: slot.booking!.id));
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isEmpty
                  ? accentColor.withOpacity(isPast ? 0.04 : 0.08)
                  : accentColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isEmpty
                    ? accentColor.withOpacity(isPast ? 0.18 : 0.35)
                    : accentColor.withOpacity(0.4),
            width: isEmpty ? 1.5 : 2,
          ),
          boxShadow:
              isEmpty && !isPast
                  ? [
                    BoxShadow(
                      color: availableGreen.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: -2,
                    ),
                  ]
                  : null,
        ),
        child: Row(
          children: [
            Container(
              width: 70,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat('HH:mm').format(slot.start),
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Container(
                    width: 30,
                    height: 1,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: accentColor.withOpacity(0.3),
                  ),
                  Text(
                    DateFormat('HH:mm').format(slot.end),
                    style: TextStyle(
                      color: glassWhite.withOpacity(0.6),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isEmpty ? 'vacant'.tr : slot.booking!.statusDisplay,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: glassWhite.withOpacity(0.4),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDuration(slot.start, slot.end),
                        style: TextStyle(
                          color: glassWhite.withOpacity(0.5),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: isPast ? glassWhite.withOpacity(0.55) : glassWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!isEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: accentColor.withOpacity(0.3)),
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}

enum BlockType { empty, booked, pending }

class TimeBlock {
  final DateTime start;
  final DateTime end;
  final BlockType type;
  final BookingModel? booking;

  TimeBlock({
    required this.start,
    required this.end,
    required this.type,
    this.booking,
  });
}

class TimeSlot {
  final DateTime start;
  final DateTime end;
  final bool isEmpty;
  final BookingModel? booking;

  TimeSlot({
    required this.start,
    required this.end,
    required this.isEmpty,
    this.booking,
  });
}

class HourLinesPainter extends CustomPainter {
  final double hourHeight;
  final Color color;

  HourLinesPainter({required this.hourHeight, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 1;
    for (int i = 0; i <= 24; i++) {
      final y = i * hourHeight;
      canvas.drawLine(Offset(50, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
