import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../club/controller/club_controller.dart';
import '../../club/model/pricing_model.dart';

const _cyan = Color(0xFF00D9FF);
const _green = Color(0xFF00FF88);
const _red = Color(0xFFFF6B6B);
const _space = Color(0xFF050508);
const _card = Color(0xFF0D0D18);

class ExceptionPricingPage extends StatefulWidget {
  const ExceptionPricingPage({super.key});

  @override
  State<ExceptionPricingPage> createState() => _ExceptionPricingPageState();
}

class _ExceptionPricingPageState extends State<ExceptionPricingPage>
    with SingleTickerProviderStateMixin {
  final ClubController controller = Get.find();

  int _tab = 0; // 0 = weekday, 1 = date
  late final AnimationController _breathingController;

  static const Map<String, double> _percentMap = {
    '10%': 0.1,
    '20%': 0.2,
    '30%': 0.3,
    '40%': 0.4,
    '50%': 0.5,
    '60%': 0.6,
    '70%': 0.7,
    '80%': 0.8,
    '90%': 0.9,
  };

  // static const List<String> _dayNames = [
  //   'Saturday',
  //   'Sunday',
  //   'Monday',
  //   'Tuesday',
  //   'Wednesday',
  //   'Thursday',
  //   'Friday',
  // ];

  final dayKeys = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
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
      backgroundColor: _space,
      extendBodyBehindAppBar: true,
      appBar: _buildGlassAppBar(),
      body: Stack(
        children: [
          _buildAtmosphere(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  _buildSectionHeader(
                    'pricing_overrides'.tr,
                    Icons.payments_outlined,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoBox(),
                  const SizedBox(height: 24),
                  _buildTabToggle(),
                  const SizedBox(height: 24),
                  Obx(
                    () =>
                        controller.isLoadingPricing.value
                            ? const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: CircularProgressIndicator(
                                  color: _cyan,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                            : const SizedBox.shrink(),
                  ),
                  _tab == 0 ? _buildWeekdayTab() : _buildDateTab(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildGlassAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.72), Colors.transparent],
              ),
            ),
          ),
        ),
      ),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'pricing_overrides'.tr,
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildAtmosphere() {
    return AnimatedBuilder(
      animation: _breathingController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -50,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _cyan.withOpacity(
                        0.1 + (_breathingController.value * 0.05),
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
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _green.withOpacity(
                        0.08 + (_breathingController.value * 0.05),
                      ),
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

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.3), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(height: 1, color: Colors.white.withOpacity(0.1)),
        ),
      ],
    );
  }

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cyan.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cyan.withOpacity(0.16)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: _cyan.withOpacity(0.85), size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'pricing_override_desc'.tr,
              style: TextStyle(
                color: Colors.white.withOpacity(0.62),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Expanded(child: _tabBtn(0, Icons.calendar_view_week, 'weekday'.tr)),
          Expanded(child: _tabBtn(1, Icons.event, 'by_date'.tr)),
        ],
      ),
    );
  }

  Widget _tabBtn(int index, IconData icon, String label) {
    final active = _tab == index;

    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient:
              active ? const LinearGradient(colors: [_cyan, _green]) : null,
          borderRadius: BorderRadius.circular(10),
          color: active ? null : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: active ? _space : Colors.white.withOpacity(0.4),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? _space : Colors.white.withOpacity(0.4),
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekdayTab() => Column(
    children: [
      Obx(
        () =>
            controller.weekdayPricings.isEmpty
                ? _emptyState(
                  'no_weekday_exceptions'.tr,
                  Icons.calendar_view_week_outlined,
                )
                : Column(
                  children:
                      controller.weekdayPricings.map(_weekdayCard).toList(),
                ),
      ),
      const SizedBox(height: 16),
      _addButton('add_weekday_exception'.tr, _showAddWeekdaySheet),
    ],
  );

  Widget _weekdayCard(WeekdayPricing p) => Obx(() {
    final deleting = controller.isDeletingId.value == p.id;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cyan.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_cyan.withOpacity(0.22), _green.withOpacity(0.14)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cyan.withOpacity(0.18)),
            ),
            child: Center(
              child: Text(
                p.dayName.substring(0, 3).toUpperCase(),
                style: const TextStyle(
                  color: _cyan,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.dayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: Colors.white.withOpacity(0.4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      p.timeRange,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _green.withOpacity(0.22)),
            ),
            child: Text(
              p.displayPercent,
              style: const TextStyle(
                color: _green,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          deleting
              ? const SizedBox(
                width: 32,
                height: 32,
                child: Center(
                  child: CircularProgressIndicator(color: _red, strokeWidth: 2),
                ),
              )
              : _deleteBtn(
                () =>
                    _confirmDelete(() => controller.deleteWeekdayPricing(p.id)),
              ),
        ],
      ),
    );
  });

  Widget _buildDateTab() => Column(
    children: [
      Obx(
        () =>
            controller.datePricings.isEmpty
                ? _emptyState('no_date_exceptions'.tr, Icons.event_outlined)
                : Column(
                  children: controller.datePricings.map(_dateCard).toList(),
                ),
      ),
      const SizedBox(height: 16),
      _addButton('add_date_exception'.tr, _showAddDateSheet),
    ],
  );

  Widget _dateCard(DatePricing p) => Obx(() {
    final deleting = controller.isDeletingId.value == p.id;
    final parts = p.date.split('-');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cyan.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_cyan.withOpacity(0.22), _green.withOpacity(0.14)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cyan.withOpacity(0.18)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    parts.length > 2 ? parts[2] : '',
                    style: const TextStyle(
                      color: _cyan,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                  Text(
                    _monthAbbr(
                      int.tryParse(parts.length > 1 ? parts[1] : '1') ?? 1,
                    ),
                    style: TextStyle(
                      color: _cyan.withOpacity(0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.displayDate,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: Colors.white.withOpacity(0.4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      p.timeRange,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _green.withOpacity(0.22)),
            ),
            child: Text(
              p.displayPercent,
              style: const TextStyle(
                color: _green,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          deleting
              ? const SizedBox(
                width: 32,
                height: 32,
                child: Center(
                  child: CircularProgressIndicator(color: _red, strokeWidth: 2),
                ),
              )
              : _deleteBtn(
                () => _confirmDelete(() => controller.deleteDatePricing(p.id)),
              ),
        ],
      ),
    );
  });

  String _monthAbbr(int m) {
    // const months = [
    //   '',
    //   'JAN',
    //   'FEB',
    //   'MAR',
    //   'APR',
    //   'MAY',
    //   'JUN',
    //   'JUL',
    //   'AUG',
    //   'SEP',
    //   'OCT',
    //   'NOV',
    //   'DEC',
    // ];
    final monthKeys = [
      '',
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];
    // return (m >= 1 && m <= 12) ? months[m] : '';
    return monthKeys[m].tr.toUpperCase();
  }

  void _showAddWeekdaySheet() {
    int selectedDay = 0;
    String selectedPercent = '50%';
    final startCtrl = TextEditingController(text: '08:00:00');
    final endCtrl = TextEditingController(text: '18:00:00');
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, setSS) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(ctx).viewInsets.bottom,
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F0F1A),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sheetHandle(),
                          const SizedBox(height: 20),
                          Text(
                            'new_weekday_exception'.tr,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'day_of_week'.tr,
                            style: TextStyle(
                              color: _cyan,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 48,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: 7,
                              separatorBuilder:
                                  (_, __) => const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final isSelected = selectedDay == i;
                                return GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => setSS(() => selectedDay = i),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      gradient:
                                          isSelected
                                              ? const LinearGradient(
                                                colors: [_cyan, _green],
                                              )
                                              : null,
                                      color:
                                          isSelected
                                              ? null
                                              : Colors.white.withOpacity(0.05),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? Colors.transparent
                                                : Colors.white.withOpacity(0.1),
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        // _dayNames[i]
                                        dayKeys[i].tr
                                            .toUpperCase()
                                            .substring(0, 3)
                                            .toUpperCase(),
                                        style: TextStyle(
                                          color:
                                              isSelected
                                                  ? _space
                                                  : Colors.white.withOpacity(
                                                    0.55,
                                                  ),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _sheetField(
                                  'START TIME',
                                  startCtrl,
                                  _cyan,
                                  hint: '08:00:00',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _sheetField(
                                  'END TIME',
                                  endCtrl,
                                  _cyan,
                                  hint: '18:00:00',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _sheetDropdown(
                            label: 'percentage'.tr,
                            color: _cyan,
                            value: selectedPercent,
                            items: _percentMap.keys.toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setSS(() => selectedPercent = value);
                            },
                          ),
                          const SizedBox(height: 24),
                          _sheetSubmitBtn(
                            'ADD EXCEPTION',
                            _cyan,
                            submitting,
                            () async {
                              setSS(() => submitting = true);

                              final ok = await controller.createWeekdayPricing(
                                dayOfWeek: selectedDay,
                                startTime: startCtrl.text.trim(),
                                endTime: endCtrl.text.trim(),
                                percent: _percentMap[selectedPercent] ?? 0.5,
                              );

                              setSS(() => submitting = false);
                              if (ok && ctx.mounted) Navigator.pop(ctx);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
    );
  }

  void _showAddDateSheet() {
    final dateCtrl = TextEditingController();
    final startCtrl = TextEditingController(text: '08:00:00');
    final endCtrl = TextEditingController(text: '18:00:00');
    String selectedPercent = '50%';
    DateTime? pickedDate;
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, setSS) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(ctx).viewInsets.bottom,
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F0F1A),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sheetHandle(),
                          const SizedBox(height: 20),
                          Text(
                            'new_date_exception'.tr,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'DATE',
                            style: TextStyle(
                              color: _cyan,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: DateTime.now().add(
                                  const Duration(days: 1),
                                ),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365 * 2),
                                ),
                                builder:
                                    (context, child) => Theme(
                                      data: ThemeData.dark().copyWith(
                                        colorScheme: const ColorScheme.dark(
                                          primary: _cyan,
                                          surface: Color(0xFF0F0F1A),
                                        ),
                                      ),
                                      child: child!,
                                    ),
                              );

                              if (picked != null) {
                                pickedDate = picked;
                                dateCtrl.text =
                                    '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                setSS(() {});
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _cyan.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    color: _cyan,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    pickedDate == null
                                        ? 'pick_date'.tr
                                        : dateCtrl.text,
                                    style: TextStyle(
                                      color:
                                          pickedDate == null
                                              ? Colors.white.withOpacity(0.3)
                                              : Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _sheetField(
                                  'START TIME',
                                  startCtrl,
                                  _cyan,
                                  hint: '08:00:00',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _sheetField(
                                  'END TIME',
                                  endCtrl,
                                  _cyan,
                                  hint: '18:00:00',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _sheetDropdown(
                            label: 'PERCENTAGE',
                            color: _cyan,
                            value: selectedPercent,
                            items: _percentMap.keys.toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setSS(() => selectedPercent = value);
                            },
                          ),
                          const SizedBox(height: 24),
                          _sheetSubmitBtn(
                            'add_exception'.tr,
                            _cyan,
                            submitting || pickedDate == null,
                            () async {
                              setSS(() => submitting = true);

                              final ok = await controller.createDatePricing(
                                date: dateCtrl.text.trim(),
                                startTime: startCtrl.text.trim(),
                                endTime: endCtrl.text.trim(),
                                percent: _percentMap[selectedPercent] ?? 0.5,
                              );

                              setSS(() => submitting = false);
                              if (ok && ctx.mounted) Navigator.pop(ctx);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
    );
  }

  void _confirmDelete(VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF0F0F1A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: _red.withOpacity(0.3)),
            ),
            title: Text(
              'delete_exception'.tr,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: Text(
              'delete_exception_confirm'.tr,
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'cancel'.tr,
                  style: TextStyle(color: Colors.white.withOpacity(0.5)),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onConfirm();
                },
                child: Text(
                  'delete'.tr,
                  style: TextStyle(color: _red, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
    );
  }

  Widget _emptyState(String msg, IconData icon) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Center(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.15), size: 42),
          const SizedBox(height: 12),
          Text(
            msg,
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _addButton(String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: _cyan.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cyan.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_rounded, color: _cyan, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: _cyan,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _deleteBtn(VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: _red.withOpacity(0.09),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _red.withOpacity(0.28)),
      ),
      child: const Icon(Icons.delete_outline, color: _red, size: 17),
    ),
  );

  Widget _sheetHandle() => Center(
    child: Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );

  Widget _sheetField(
    String label,
    TextEditingController ctrl,
    Color color, {
    String? hint,
    TextInputType? keyboardType,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
          ),
        ),
      ),
    ],
  );

  Widget _sheetDropdown({
    required String label,
    required Color color,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF11111D),
              icon: Icon(Icons.keyboard_arrow_down_rounded, color: color),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              items:
                  items
                      .map(
                        (e) =>
                            DropdownMenuItem<String>(value: e, child: Text(e)),
                      )
                      .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sheetSubmitBtn(
    String label,
    Color color,
    bool disabled,
    VoidCallback onTap,
  ) => GestureDetector(
    onTap: disabled ? null : onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient:
            disabled ? null : const LinearGradient(colors: [_cyan, _green]),
        color: disabled ? Colors.white.withOpacity(0.05) : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: disabled ? Colors.white.withOpacity(0.3) : _space,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
    ),
  );
}
