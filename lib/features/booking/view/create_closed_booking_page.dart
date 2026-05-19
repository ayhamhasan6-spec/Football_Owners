import 'dart:ui' show ImageFilter, FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../pitch/controller/pitch_controller.dart';
import '../controller/booking_controller.dart';

class CreateClosedBookingPage extends StatefulWidget {
  final String? initialPitchId;
  final String? initialDate;
  final String? initialStartTime;
  final String? initialEndTime;

  const CreateClosedBookingPage({
    super.key,
    this.initialPitchId,
    this.initialDate,
    this.initialStartTime,
    this.initialEndTime,
  });

  @override
  State<CreateClosedBookingPage> createState() =>
      _CreateClosedBookingPageState();
}

class _CreateClosedBookingPageState extends State<CreateClosedBookingPage>
    with SingleTickerProviderStateMixin {
  final PitchController pitchController = Get.find();
  final BookingController controller = Get.find();

  late String? selectedPitch;
  late DateTime date;
  final Rxn<TimeOfDay> startTime = Rxn<TimeOfDay>();
  final Rxn<TimeOfDay> endTime = Rxn<TimeOfDay>();

  final noteCtrl = TextEditingController();

  final dateFormat = DateFormat("yyyy-MM-dd");
  final displayDateFormat = DateFormat("EEE, MMM d, yyyy");

  late AnimationController _pulseController;

  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color deepSpace = Color(0xFF050508);
  static const Color glassWhite = Colors.white;
  static const Color steelGrey = Color(0xFF747D8C);

  bool get _isArabic => Get.locale?.languageCode == 'ar';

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
      color: color ?? Colors.white,
    );
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    selectedPitch = widget.initialPitchId;
    date =
        widget.initialDate != null
            ? dateFormat.parse(widget.initialDate!)
            : DateTime.now();

    if (widget.initialStartTime != null) {
      final p = widget.initialStartTime!.split(":");
      startTime.value = TimeOfDay(
        hour: int.parse(p[0]),
        minute: int.parse(p[1]),
      );
    }
    if (widget.initialEndTime != null) {
      final p = widget.initialEndTime!.split(":");
      endTime.value = TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  String toHHmm(TimeOfDay t) =>
      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

  Future<void> submit() async {
    HapticFeedback.mediumImpact();

    if (selectedPitch == null || selectedPitch!.isEmpty) {
      _showError('select_pitch_first'.tr);
      return;
    }
    if (startTime.value == null || endTime.value == null) {
      _showError('select_time_first'.tr);
      return;
    }

    await controller.createClosedBooking(
      pitchId: selectedPitch!,
      date: dateFormat.format(date),
      startTime: toHHmm(startTime.value!),
      endTime: toHHmm(endTime.value!),
      noteOwner: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
    );
  }

  void _showError(String message) {
    HapticFeedback.heavyImpact();
    Get.snackbar(
      'error'.tr,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.9),
      colorText: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
      icon: const Icon(Icons.error_outline, color: Colors.white),
    );
  }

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
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            _buildAmbientBackground(),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildInfoBanner(),
                    const SizedBox(height: 20),
                    _buildTimeSection(),
                    const SizedBox(height: 20),
                    _buildNoteSection(),
                    const SizedBox(height: 28),
                    _buildSubmitButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Semantics(
        label: 'back'.tr,
        button: true,
        child: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: glassWhite.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isArabic
                  ? Icons.arrow_forward_rounded
                  : Icons.arrow_back_rounded,
              color: glassWhite,
            ),
          ),
          onPressed: () => Get.back(),
        ),
      ),
      title: Text(
        _isArabic ? 'إغلاق الملعب' : 'CLOSE PITCH',
        style: _arabicAwareStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildAmbientBackground() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final value = _pulseController.value;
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
              right: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      steelGrey.withOpacity(0.08 + (value * 0.02)),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 200,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      steelGrey.withOpacity(0.06 + (value * 0.02)),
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

  Widget _buildInfoBanner() {
    return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    steelGrey.withOpacity(0.15),
                    steelGrey.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: steelGrey.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: steelGrey.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: steelGrey,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isArabic ? 'فترة مغلقة' : 'CLOSED SLOT',
                          style: _arabicAwareStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: steelGrey,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _isArabic
                              ? 'سيتم حجز هذه الفترة كـ"فترة مغلقة". لا يمكن للاعبين حجزها.'
                              : 'This slot will be marked as "Closed". Players cannot book it.',
                          style: _arabicAwareStyle(
                            fontSize: 11,
                            color: glassWhite.withOpacity(0.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.15, end: 0, curve: Curves.easeOutQuart);
  }

  Widget _buildTimeSection() {
    return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    glassWhite.withOpacity(0.1),
                    glassWhite.withOpacity(0.02),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: steelGrey.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    icon: Icons.access_time_filled,
                    color: steelGrey,
                    title: 'schedule'.tr,
                  ),
                  const SizedBox(height: 20),
                  Obx(() {
                    final pitches = pitchController.pitches;
                    return _buildDropdown<String>(
                      value: selectedPitch,
                      items:
                          pitches
                              .map(
                                (p) => DropdownMenuItem<String>(
                                  value: p.id?.toString(),
                                  child: Text(
                                    p.name ?? 'unknown'.tr,
                                    style: _arabicAwareStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => setState(() => selectedPitch = v),
                      hint: 'select_pitch'.tr,
                      icon: Icons.sports_soccer_rounded,
                      accentColor: steelGrey,
                    );
                  }),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'date'.tr,
                    button: true,
                    child: _buildSelectorTile(
                      icon: Icons.calendar_today_rounded,
                      label: 'date'.tr,
                      value: displayDateFormat.format(date),
                      accentColor: steelGrey,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            label: 'start_time'.tr,
                            button: true,
                            child: _buildTimeSelector(
                              label: 'start'.tr,
                              time: startTime.value,
                              accentColor: steelGrey,
                              onTap: _pickStartTime,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Semantics(
                            label: 'end_time'.tr,
                            button: true,
                            child: _buildTimeSelector(
                              label: 'end'.tr,
                              time: endTime.value,
                              accentColor: steelGrey,
                              onTap: _pickEndTime,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 80.ms, duration: 600.ms)
        .slideY(begin: 0.2, end: 0, delay: 80.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildNoteSection() {
    return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    glassWhite.withOpacity(0.1),
                    glassWhite.withOpacity(0.02),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: steelGrey.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    icon: Icons.edit_note_rounded,
                    color: steelGrey,
                    title: 'notes'.tr,
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'notes'.tr,
                    textField: true,
                    child: _buildTextField(
                      controller: noteCtrl,
                      label:
                          _isArabic
                              ? 'سبب الإغلاق (اختياري)'
                              : 'Closure reason (optional)',
                      icon: Icons.lock_outline_rounded,
                      accentColor: steelGrey,
                      maxLines: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 160.ms, duration: 600.ms)
        .slideY(begin: 0.2, end: 0, delay: 160.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;

      return Semantics(
            label: 'close_pitch'.tr,
            button: true,
            enabled: !isSubmitting,
            child: GestureDetector(
              onTap: isSubmitting ? null : submit,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient:
                      isSubmitting
                          ? LinearGradient(
                            colors: [
                              glassWhite.withOpacity(0.05),
                              glassWhite.withOpacity(0.02),
                            ],
                          )
                          : LinearGradient(
                            colors: [
                              steelGrey.withOpacity(0.8),
                              const Color(0xFF5a6370),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                  boxShadow:
                      isSubmitting
                          ? []
                          : [
                            BoxShadow(
                              color: steelGrey.withOpacity(0.35),
                              blurRadius: 30,
                              spreadRadius: -5,
                              offset: const Offset(0, 10),
                            ),
                          ],
                ),
                child: Center(
                  child:
                      isSubmitting
                          ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: glassWhite,
                              strokeWidth: 2.5,
                            ),
                          )
                          : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.lock_rounded,
                                color: deepSpace,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _isArabic ? 'إغلاق الفترة' : 'CLOSE SLOT',
                                style: _arabicAwareStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                  color: deepSpace,
                                ),
                              ),
                            ],
                          ),
                ),
              ),
            ),
          )
          .animate()
          .fadeIn(delay: 240.ms, duration: 600.ms)
          .slideY(
            begin: 0.2,
            end: 0,
            delay: 240.ms,
            curve: Curves.easeOutQuart,
          );
    });
  }

  // ─── PICKERS ─────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    HapticFeedback.lightImpact();
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: steelGrey,
                onPrimary: deepSpace,
                surface: Color(0xFF0a0a12),
                onSurface: glassWhite,
              ),
              dialogBackgroundColor: const Color(0xFF0a0a12),
            ),
            child: child!,
          ),
    );
    if (d != null) setState(() => date = d);
  }

  Future<void> _pickStartTime() async {
    HapticFeedback.lightImpact();
    final t = await showTimePicker(
      helpText: 'start_time'.tr,
      context: context,
      initialTime: startTime.value ?? TimeOfDay.now(),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: steelGrey,
                onPrimary: deepSpace,
                surface: Color(0xFF0a0a12),
                onSurface: glassWhite,
              ),
            ),
            child: child!,
          ),
    );
    if (t != null) setState(() => startTime.value = t);
  }

  Future<void> _pickEndTime() async {
    HapticFeedback.lightImpact();
    final t = await showTimePicker(
      helpText: 'end_time'.tr,
      context: context,
      initialTime: endTime.value ?? TimeOfDay.now(),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: steelGrey,
                onPrimary: deepSpace,
                surface: Color(0xFF0a0a12),
                onSurface: glassWhite,
              ),
            ),
            child: child!,
          ),
    );
    if (t != null) setState(() => endTime.value = t);
  }

  // ─── REUSABLE HELPERS (same as CreateBookingPage) ──────────────────────

  Widget _buildSectionHeader({
    required IconData icon,
    required Color color,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            _isArabic ? title : title.toUpperCase(),
            style: _arabicAwareStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: glassWhite.withOpacity(0.6),
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    required String hint,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glassWhite.withOpacity(0.1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: glassWhite.withOpacity(0.5),
          ),
          dropdownColor: const Color(0xFF0a0a12),
          decoration: InputDecoration(
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: accentColor, size: 16),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorTile({
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: glassWhite.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: glassWhite.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isArabic ? label : label.toUpperCase(),
                    style: _arabicAwareStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: glassWhite.withOpacity(0.4),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: _arabicAwareStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              _isArabic
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: glassWhite.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector({
    required String label,
    required TimeOfDay? time,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    final hasTime = time != null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color:
              hasTime
                  ? accentColor.withOpacity(0.1)
                  : glassWhite.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                hasTime
                    ? accentColor.withOpacity(0.4)
                    : glassWhite.withOpacity(0.1),
            width: hasTime ? 1.5 : 1,
          ),
          boxShadow:
              hasTime
                  ? [
                    BoxShadow(
                      color: accentColor.withOpacity(0.2),
                      blurRadius: 12,
                      spreadRadius: -4,
                    ),
                  ]
                  : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isArabic ? label : label.toUpperCase(),
              style: _arabicAwareStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: hasTime ? accentColor : glassWhite.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hasTime ? time.format(context) : '--:--',
              style: TextStyle(
                color: hasTime ? glassWhite : glassWhite.withOpacity(0.3),
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color accentColor,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int? maxLines,
    bool enabled = true,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color:
            enabled
                ? glassWhite.withOpacity(0.05)
                : glassWhite.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              enabled
                  ? glassWhite.withOpacity(0.1)
                  : glassWhite.withOpacity(0.05),
        ),
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLines: maxLines ?? 1,
        style: _arabicAwareStyle(fontSize: 15, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(enabled ? 0.15 : 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: enabled ? accentColor : accentColor.withOpacity(0.3),
              size: 16,
            ),
          ),
          suffixIcon: suffixIcon,
          labelText: label,
          labelStyle: _arabicAwareStyle(
            fontSize: 14,
            color:
                enabled
                    ? glassWhite.withOpacity(0.4)
                    : glassWhite.withOpacity(0.2),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsetsDirectional.symmetric(
            horizontal: 8,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
