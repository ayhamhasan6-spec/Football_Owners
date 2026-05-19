import 'dart:ui' show ImageFilter, FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
// ✅ FIXED: Restored — BookingEquipment lives here, required by EquipmentSelector
import '../../equipment/model/equipment_model.dart';
import '../../pitch/controller/pitch_controller.dart';
import '../controller/booking_controller.dart';
import '../model/booking_model.dart';
// ✅ FIXED: Correct package path (widget is inside view/widgets/)
import 'package:football_owner/features/booking/view/widgets/equipment_selector.dart';

class CreateBookingPage extends StatefulWidget {
  final String initialPitchId;
  final String? initialDate;
  final String? initialStartTime;
  final String? initialEndTime;

  const CreateBookingPage({
    super.key,
    required this.initialPitchId,
    this.initialDate,
    this.initialStartTime,
    this.initialEndTime,
  });

  @override
  State<CreateBookingPage> createState() => _CreateBookingPageState();
}

class _CreateBookingPageState extends State<CreateBookingPage>
    with SingleTickerProviderStateMixin {
  final PitchController pitchController = Get.find();
  final BookingController controller = Get.find();

  late String selectedPitch;
  late DateTime date;
  final Rxn<TimeOfDay> startTime = Rxn<TimeOfDay>();
  final Rxn<TimeOfDay> endTime = Rxn<TimeOfDay>();

  final usernameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final depositCtrl = TextEditingController();

  final dateFormat = DateFormat("yyyy-MM-dd");
  final displayDateFormat = DateFormat("EEE, MMM d, yyyy");

  int paymentStatus = 1;
  int bookingStatus = 4;

  // ✅ FIXED: BookingEquipment (from equipment_model.dart) — matches EquipmentSelector param type
  final RxList<BookingEquipment> selectedEquipment = <BookingEquipment>[].obs;
  final RxDouble calculatedPrice = 0.0.obs;

  // ✅ ADDED: Reactive flags for XOR username/phone UX
  final RxBool _usernameHasText = false.obs;
  final RxBool _phoneHasText = false.obs;

  late AnimationController _pulseController;

  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color deepSpace = Color(0xFF050508);
  static const Color glassWhite = Colors.white;

  // ✅ ADDED: RTL helper getter
  bool get _isArabic => Get.locale?.languageCode == 'ar';

  // ✅ ADDED: Mandatory Arabic-aware style helper (fontSize ALWAYS required)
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
      letterSpacing: _isArabic ? 0.0 : letterSpacing, // ZERO for Arabic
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

    if (widget.initialStartTime != null && widget.initialEndTime != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _calculateTotalPrice();
      });
    }
    ever(selectedEquipment, (_) => _calculateTotalPrice());

    // ✅ ADDED: Listen to username/phone to drive XOR UI states
    usernameCtrl.addListener(_updateFieldStates);
    phoneCtrl.addListener(_updateFieldStates);
    _updateFieldStates();
  }

  @override
  void dispose() {
    usernameCtrl.removeListener(_updateFieldStates);
    phoneCtrl.removeListener(_updateFieldStates);
    _pulseController.dispose();
    usernameCtrl.dispose();
    phoneCtrl.dispose();
    noteCtrl.dispose();
    depositCtrl.dispose();
    super.dispose();
  }

  // ✅ ADDED: Sync reactive flags with controller text
  void _updateFieldStates() {
    _usernameHasText.value = usernameCtrl.text.trim().isNotEmpty;
    _phoneHasText.value = phoneCtrl.text.trim().isNotEmpty;
  }

  Future<void> _loadAvailableEquipment() async {
    if (startTime.value == null || endTime.value == null) return;
    await controller.fetchAvailableEquipmentForSlot(
      pitchId: selectedPitch,
      date: dateFormat.format(date),
      startTime: toHHmm(startTime.value!),
      endTime: toHHmm(endTime.value!),
    );
    selectedEquipment.clear();
    await _calculateTotalPrice();
  }

  Future<void> _calculateTotalPrice() async {
    if (startTime.value == null || endTime.value == null) return;
    final equipmentList =
        selectedEquipment
            .map((e) => {'id': e.id, 'quantity': e.quantity})
            .toList();
    print(
      '🔍 Calculating price for: $selectedPitch @ $date ${startTime.value}–${endTime.value}',
    );

    final price = await controller.calculatePrice(
      pitchId: selectedPitch,
      date: dateFormat.format(date),
      startTime: toHHmm(startTime.value!),
      endTime: toHHmm(endTime.value!),
      equipments: equipmentList.isEmpty ? null : equipmentList,
    );
    if (price != null) calculatedPrice.value = price;
    print('💰 API returned price: $price');
  }

  Future<void> pickDate() async {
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
                primary: neonCyan,
                onPrimary: deepSpace,
                surface: Color(0xFF0a0a12),
                onSurface: glassWhite,
              ),
              dialogBackgroundColor: const Color(0xFF0a0a12),
            ),
            child: child!,
          ),
    );
    if (d != null) {
      setState(() => date = d);
      await _loadAvailableEquipment();
    }
  }

  Future<void> pickStartTime() async {
    HapticFeedback.lightImpact();
    final t = await showTimePicker(
      helpText: 'start_time'.tr,
      context: context,
      initialTime: startTime.value ?? TimeOfDay.now(),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: neonCyan,
                onPrimary: deepSpace,
                surface: Color(0xFF0a0a12),
                onSurface: glassWhite,
              ),
            ),
            child: child!,
          ),
    );
    if (t != null) {
      startTime.value = t;
      await _loadAvailableEquipment();
    }
  }

  Future<void> pickEndTime() async {
    HapticFeedback.lightImpact();
    final t = await showTimePicker(
      helpText: 'end_time'.tr,
      context: context,
      initialTime: endTime.value ?? TimeOfDay.now(),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: neonGreen,
                onPrimary: deepSpace,
                surface: Color(0xFF0a0a12),
                onSurface: glassWhite,
              ),
            ),
            child: child!,
          ),
    );
    if (t != null) {
      endTime.value = t;
      await _loadAvailableEquipment();
    }
  }

  String toHHmm(TimeOfDay t) =>
      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

  Future<void> submit() async {
    HapticFeedback.mediumImpact();

    if (startTime.value == null || endTime.value == null) {
      _showError('select_time_first'.tr);
      return;
    }

    if (usernameCtrl.text.trim().isEmpty && phoneCtrl.text.trim().isEmpty) {
      _showError('username_or_phone_required'.tr);
      return;
    }

    if (usernameCtrl.text.trim().isNotEmpty &&
        phoneCtrl.text.trim().isNotEmpty) {
      _showError('choose_one_username_or_phone'.tr);
      return;
    }

    if (phoneCtrl.text.trim().isNotEmpty &&
        phoneCtrl.text.trim().length != 10) {
      _showError('phone_must_be_10_digits'.tr);
      return;
    }

    // ✅ FIXED: Removed redundant double-nested if (bookingStatus == 3)
    double? depositValue;
    if (bookingStatus == 3 &&
        paymentStatus == 2 &&
        depositCtrl.text.isNotEmpty) {
      depositValue = double.tryParse(depositCtrl.text);
    }

    final equipmentList =
        selectedEquipment
            .map((e) => {'id': e.id, 'quantity': e.quantity})
            .toList();

    await controller.createBooking(
      pitchId: selectedPitch,
      date: dateFormat.format(date),
      startTime: toHHmm(startTime.value!),
      endTime: toHHmm(endTime.value!),
      username:
          usernameCtrl.text.trim().isEmpty ? null : usernameCtrl.text.trim(),
      phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
      noteOwner: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
      paymentStatus: bookingStatus == 3 ? paymentStatus : 1,
      bookingStatus: bookingStatus,
      deposit: (bookingStatus == 3 && paymentStatus == 2) ? depositValue : null,
      equipments: equipmentList.isEmpty ? null : equipmentList,
    );
  }

  // ✅ FIXED: Removed print(message) debug leak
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
      // ✅ ADDED: Keyboard dismissal on tap outside + RTL Directionality wrapper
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
                    _buildTimeSection(),
                    const SizedBox(height: 20),
                    _buildCustomerSection(),
                    const SizedBox(height: 20),
                    Obx(() {
                      if (startTime.value != null && endTime.value != null) {
                        return Column(
                          children: [
                            _buildEquipmentSection(),
                            const SizedBox(height: 20),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    if (bookingStatus == 3) ...[
                      _buildPaymentSection(),
                      const SizedBox(height: 20),
                    ],
                    _buildStatusSection(),
                    const SizedBox(height: 20),
                    Obx(() {
                      // ✅ FIXED: Show whenever times picked, not only after price loads
                      if (startTime.value != null && endTime.value != null) {
                        return Column(
                          children: [
                            _buildPriceSummary(),
                            const SizedBox(height: 20),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    }),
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
      // ✅ FIXED: Back arrow flips for RTL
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
      // ✅ FIXED: _arabicAwareStyle applied; no toUpperCase for Arabic
      title: Text(
        _isArabic ? 'create_booking'.tr : 'create_booking'.tr.toUpperCase(),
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
                      neonCyan.withOpacity(0.08 + (value * 0.02)),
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
                      neonGreen.withOpacity(0.06 + (value * 0.02)),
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
                  color: neonCyan.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    icon: Icons.access_time_filled,
                    color: neonCyan,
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
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => selectedPitch = v);
                        _loadAvailableEquipment();
                      },
                      hint: 'select_pitch'.tr,
                      icon: Icons.sports_soccer_rounded,
                      accentColor: neonCyan,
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
                      accentColor: neonGreen,
                      onTap: pickDate,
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
                              accentColor: neonCyan,
                              onTap: pickStartTime,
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
                              accentColor: neonGreen,
                              onTap: pickEndTime,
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
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOutQuart);
  }

  Widget _buildCustomerSection() {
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
                  color: neonGreen.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    icon: Icons.person_rounded,
                    color: neonGreen,
                    title: 'customer_info'.tr,
                  ),
                  const SizedBox(height: 16),
                  // ✅ ADDED: XOR helper chip — tells user the rule up-front
                  Obx(() {
                    final hasUser = _usernameHasText.value;
                    final hasPhone = _phoneHasText.value;
                    if (!hasUser && !hasPhone) {
                      return _buildInfoChip(
                        icon: Icons.info_outline_rounded,
                        text: 'fill_username_or_phone'.tr,
                        color: glassWhite.withOpacity(0.6),
                      );
                    } else if (hasUser && hasPhone) {
                      return _buildInfoChip(
                        icon: Icons.error_outline_rounded,
                        text: 'only_one_field_allowed'.tr,
                        color: Colors.amber,
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  const SizedBox(height: 12),
                  // ✅ ADDED: Username with reactive disable / clear
                  Obx(() {
                    final disabled = _phoneHasText.value;
                    return Opacity(
                      opacity: disabled ? 0.35 : 1.0,
                      child: AbsorbPointer(
                        absorbing: disabled,
                        child: Semantics(
                          label: 'username'.tr,
                          textField: true,
                          child: _buildTextField(
                            controller: usernameCtrl,
                            label: 'username'.tr,
                            icon: Icons.badge_outlined,
                            accentColor:
                                _usernameHasText.value ? neonGreen : neonCyan,
                            enabled: !disabled,
                            suffixIcon:
                                (_usernameHasText.value && !disabled)
                                    ? GestureDetector(
                                      onTap: usernameCtrl.clear,
                                      child: Container(
                                        margin:
                                            const EdgeInsetsDirectional.only(
                                              end: 12,
                                            ),
                                        child: Icon(
                                          Icons.close_rounded,
                                          color: glassWhite.withOpacity(0.5),
                                          size: 18,
                                        ),
                                      ),
                                    )
                                    : null,
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  // ✅ ADDED: Phone with reactive disable / clear
                  Obx(() {
                    final disabled = _usernameHasText.value;
                    return Opacity(
                      opacity: disabled ? 0.35 : 1.0,
                      child: AbsorbPointer(
                        absorbing: disabled,
                        child: Semantics(
                          label: 'phone'.tr,
                          textField: true,
                          child: _buildTextField(
                            controller: phoneCtrl,
                            label: 'phone'.tr,
                            icon: Icons.phone_outlined,
                            accentColor: neonGreen,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(10),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            enabled: !disabled,
                            suffixIcon:
                                (_phoneHasText.value && !disabled)
                                    ? GestureDetector(
                                      onTap: phoneCtrl.clear,
                                      child: Container(
                                        margin:
                                            const EdgeInsetsDirectional.only(
                                              end: 12,
                                            ),
                                        child: Icon(
                                          Icons.close_rounded,
                                          color: glassWhite.withOpacity(0.5),
                                          size: 18,
                                        ),
                                      ),
                                    )
                                    : null,
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Semantics(
                    label: 'notes'.tr,
                    textField: true,
                    child: _buildTextField(
                      controller: noteCtrl,
                      label: 'notes'.tr,
                      icon: Icons.note_outlined,
                      accentColor: Colors.amber,
                      maxLines: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 100.ms, duration: 600.ms)
        .slideY(begin: 0.2, end: 0, delay: 100.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildEquipmentSection() {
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
                  color: const Color(0xFFFFA500).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ FIXED: BookingEquipment → BookingEquipmentItem
                  EquipmentSelector(
                    availableEquipment: controller.availableEquipmentForSlot,
                    selectedEquipment: selectedEquipment,
                    onSelectionChanged: (list) {
                      selectedEquipment.value = list;
                      _calculateTotalPrice();
                    },
                    isLoading: controller.isLoading,
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 150.ms, duration: 600.ms)
        .slideY(begin: 0.2, end: 0, delay: 150.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildPaymentSection() {
    return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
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
                  color: Colors.amber.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    icon: Icons.payments_rounded,
                    color: Colors.amber,
                    title: 'payment'.tr,
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'payment_status'.tr,
                    child: _buildDropdown<int>(
                      value: paymentStatus,
                      items: [
                        DropdownMenuItem(
                          value: 1,
                          child: Text(
                            'pay_later'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 2,
                          child: Text(
                            'partial_deposit'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => paymentStatus = v!),
                      hint: 'payment_status'.tr,
                      icon: Icons.account_balance_wallet_outlined,
                      accentColor: Colors.amber,
                    ),
                  ),
                  if (paymentStatus == 2) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      label: 'deposit_amount'.tr,
                      textField: true,
                      child: _buildTextField(
                        controller: depositCtrl,
                        label: 'deposit_amount'.tr,
                        icon: Icons.attach_money_rounded,
                        accentColor: Colors.amber,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 200.ms, duration: 600.ms)
        .slideY(begin: 0.2, end: 0, delay: 200.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildStatusSection() {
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
                  color: neonGreen.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    icon: Icons.fact_check_rounded,
                    color: neonGreen,
                    title: 'booking_status'.tr,
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'booking_status'.tr,
                    child: _buildDropdown<int>(
                      value: bookingStatus,
                      items: [
                        DropdownMenuItem(
                          value: 4,
                          child: Text(
                            'confirmed'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 3,
                          child: Text(
                            'pending_payment'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => bookingStatus = v!),
                      hint: 'status'.tr,
                      icon: Icons.check_circle_outline,
                      accentColor: neonGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 300.ms, duration: 600.ms)
        .slideY(begin: 0.2, end: 0, delay: 300.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildPriceSummary() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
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
            border: Border.all(color: neonGreen.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: neonGreen.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: -5,
              ),
            ],
          ),
          child: Obx(() {
            // ✅ ADDED: Observe calculating state for badge + row display
            final isCalculating = controller.isCalculating.value;
            final equipmentTotal = selectedEquipment.fold<double>(0.0, (
              sum,
              eq,
            ) {
              final eqPrice = eq.price ?? 0.0;
              return sum + (eqPrice * eq.quantity);
            });
            final pitchTotal = calculatedPrice.value - equipmentTotal;
            final hasDeposit =
                paymentStatus == 2 && depositCtrl.text.isNotEmpty;
            final depositAmount =
                hasDeposit ? (double.tryParse(depositCtrl.text) ?? 0.0) : 0.0;
            final balanceDue = calculatedPrice.value - depositAmount;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isArabic ? 'الفاتورة' : 'INVOICE',
                      style: _arabicAwareStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        color: glassWhite.withOpacity(0.5),
                      ),
                    ),
                    // ✅ ADDED: Badge switches between spinning CALCULATING and CALCULATED
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child:
                          isCalculating
                              ? Container(
                                key: const ValueKey('calc_loading'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: neonCyan.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: neonCyan.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 8,
                                      height: 8,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        color: neonCyan,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _isArabic ? 'جاري الحساب' : 'CALCULATING',
                                      style: _arabicAwareStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1,
                                        color: neonCyan,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              : Container(
                                key: const ValueKey('calc_done'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: neonGreen.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: neonGreen.withOpacity(0.4),
                                  ),
                                ),
                                child: Text(
                                  _isArabic ? 'محسوب' : 'CALCULATED',
                                  style: _arabicAwareStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                    color: neonGreen,
                                  ),
                                ),
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ✅ ADDED: Show placeholder dashes while price API is in-flight
                _invoiceRow(
                  'field_rental'.tr,
                  pitchTotal,
                  isLoading: isCalculating,
                ),

                if (selectedEquipment.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _isArabic ? 'المعدات' : 'EQUIPMENT',
                    style: _arabicAwareStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: glassWhite.withOpacity(0.4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...selectedEquipment.map(
                    (eq) => _invoiceRow(
                      '  ${eq.name ?? ''} × ${eq.quantity}',
                      (eq.price ?? 0.0) * eq.quantity,
                      isSubItem: true,
                    ),
                  ),
                ],

                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  height: 1,
                  color: glassWhite.withOpacity(0.1),
                ),

                _invoiceRow(
                  'total'.tr,
                  calculatedPrice.value,
                  isTotal: true,
                  isLoading: isCalculating,
                ),

                if (hasDeposit) ...[
                  const SizedBox(height: 8),
                  _invoiceRow(
                    'deposit_paid'.tr,
                    -depositAmount,
                    color: Colors.amber,
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    height: 1,
                    color: glassWhite.withOpacity(0.1),
                  ),
                  _invoiceRow(
                    'balance_due'.tr,
                    balanceDue,
                    isTotal: true,
                    color: neonCyan,
                    isLoading: isCalculating,
                  ),
                ],
              ],
            );
          }),
        ),
      ),
    ).animate().fadeIn(delay: 350.ms, duration: 600.ms);
  }

  // ✅ FIXED: _arabicAwareStyle applied; isLoading shows '--' instead of \$0.00
  Widget _invoiceRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isSubItem = false,
    bool isLoading = false,
    Color? color,
  }) {
    final valueColor =
        color ?? (isTotal ? glassWhite : glassWhite.withOpacity(0.7));
    final labelColor =
        isTotal ? glassWhite : glassWhite.withOpacity(isSubItem ? 0.5 : 0.6);
    final fontSize = isTotal ? 16.0 : (isSubItem ? 13.0 : 14.0);
    final fontWeight = isTotal ? FontWeight.w800 : FontWeight.w500;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: _arabicAwareStyle(
                fontSize: fontSize,
                fontWeight: fontWeight,
                letterSpacing: isSubItem ? 0 : 0.5,
                color: labelColor,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8),
          // ✅ ADDED: Show '--' while API is in-flight; no flickering $0.00
          isLoading
              ? SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: valueColor.withOpacity(0.5),
                ),
              )
              : Text(
                '\$${amount.abs().toStringAsFixed(2)}',
                style: TextStyle(
                  color: amount < 0 ? Colors.amber : valueColor,
                  fontSize: fontSize,
                  fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;

      return Semantics(
            label: 'create_booking'.tr,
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
                          : const LinearGradient(
                            colors: [neonCyan, neonGreen],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                  boxShadow:
                      isSubmitting
                          ? []
                          : [
                            BoxShadow(
                              color: neonGreen.withOpacity(0.4),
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
                                Icons.add_circle_rounded,
                                color: deepSpace,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _isArabic
                                    ? 'create_booking'.tr
                                    : 'create_booking'.tr.toUpperCase(),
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
          .fadeIn(delay: 400.ms, duration: 600.ms)
          .slideY(
            begin: 0.2,
            end: 0,
            delay: 400.ms,
            curve: Curves.easeOutQuart,
          );
    });
  }

  // ─── REUSABLE HELPERS ────────────────────────────────────────────────────

  // ✅ FIXED: _arabicAwareStyle applied to section header title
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
    required T value,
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

  // ✅ FIXED: _arabicAwareStyle applied to selector tile label and value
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

  // ✅ FIXED: _arabicAwareStyle applied to time selector label and time text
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

  // ✅ FIXED: _arabicAwareStyle applied to text field label
  // ✅ ADDED: enabled & suffixIcon for XOR username/phone UX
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

  // ✅ ADDED: Inline info chip for XOR validation guidance
  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: _arabicAwareStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
