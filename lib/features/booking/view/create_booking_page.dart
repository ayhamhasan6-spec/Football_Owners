import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../equipment/model/equipment_model.dart';
import '../../pitch/controller/pitch_controller.dart';
import '../controller/booking_controller.dart';
import 'widgets/equipment_selector.dart';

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

  // Equipment selection
  final RxList<BookingEquipment> selectedEquipment = <BookingEquipment>[].obs;
  final RxDouble calculatedPrice = 0.0.obs;

  late AnimationController _pulseController;

  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color deepSpace = Color(0xFF050508);
  static const Color glassWhite = Colors.white;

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

    ever(selectedEquipment, (_) => _calculateTotalPrice());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    usernameCtrl.dispose();
    phoneCtrl.dispose();
    noteCtrl.dispose();
    depositCtrl.dispose();
    super.dispose();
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
  }

  Future<void> _calculateTotalPrice() async {
    if (startTime.value == null || endTime.value == null) return;

    final equipmentList =
        selectedEquipment
            .map((e) => {'id': e.id, 'quantity': e.quantity})
            .toList();

    final price = await controller.calculatePrice(
      pitchId: selectedPitch,
      date: dateFormat.format(date),
      startTime: toHHmm(startTime.value!),
      endTime: toHHmm(endTime.value!),
      equipments: equipmentList.isEmpty ? null : equipmentList,
    );

    if (price != null) {
      calculatedPrice.value = price;
    }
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
      _showError("select_time_first".tr);
      return;
    }

    if (usernameCtrl.text.isEmpty && phoneCtrl.text.isEmpty) {
      _showError("username_or_phone_required".tr);
      return;
    }

    if (usernameCtrl.text.isNotEmpty && phoneCtrl.text.isNotEmpty) {
      _showError("choose_one_username_or_phone".tr);
      return;
    }

    // ✅ Validate phone: exactly 10 digits if provided
    if (phoneCtrl.text.isNotEmpty && phoneCtrl.text.length != 10) {
      _showError("phone_must_be_10_digits".tr);
      return;
    }

    double? depositValue;
    // ✅ Only validate payment if status is Pending Payment (3)
    if (bookingStatus == 3) {
      if (bookingStatus == 3 && paymentStatus == 2) {
        if (depositCtrl.text.isNotEmpty) {
          depositValue = double.tryParse(depositCtrl.text);
        }
      }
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
      username: usernameCtrl.text.isEmpty ? null : usernameCtrl.text,
      phone: phoneCtrl.text.isEmpty ? null : phoneCtrl.text,
      noteOwner: noteCtrl.text.isEmpty ? null : noteCtrl.text, // ✅ ADDED
      paymentStatus: bookingStatus == 3 ? paymentStatus : 1, // ✅ CONDITIONAL
      bookingStatus: bookingStatus,
      deposit:
          (bookingStatus == 3 && paymentStatus == 2)
              ? depositValue
              : null, // ✅ CONDITIONAL
      equipments: equipmentList.isEmpty ? null : equipmentList,
    );
  }

  void _showError(String message) {
    print(message);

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
      body: Stack(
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
                  // Equipment Section - Only show when time is selected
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
                  // ✅ Payment Section only shows for Pending Payment (3)
                  if (bookingStatus == 3) ...[
                    _buildPaymentSection(),
                    const SizedBox(height: 20),
                  ],
                  _buildStatusSection(),
                  const SizedBox(height: 20),
                  // Price Summary
                  Obx(() {
                    if (calculatedPrice.value > 0) {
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
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: glassWhite.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_rounded, color: glassWhite),
        ),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'create_booking'.tr.toUpperCase(),
        style: const TextStyle(
          color: glassWhite,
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
                    return _buildDropdown(
                      value: selectedPitch,
                      items:
                          pitches
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p.id?.toString(),
                                  child: Text(
                                    p.name ?? 'Unknown',
                                    style: const TextStyle(color: glassWhite),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) {
                        setState(() => selectedPitch = v!);
                        _loadAvailableEquipment();
                      },
                      hint: 'select_pitch'.tr,
                      icon: Icons.sports_soccer_rounded,
                      accentColor: neonCyan,
                    );
                  }),
                  const SizedBox(height: 16),
                  _buildSelectorTile(
                    icon: Icons.calendar_today_rounded,
                    label: 'date'.tr,
                    value: displayDateFormat.format(date),
                    accentColor: neonGreen,
                    onTap: pickDate,
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => Row(
                      children: [
                        Expanded(
                          child: _buildTimeSelector(
                            label: 'start'.tr,
                            time: startTime.value,
                            accentColor: neonCyan,
                            onTap: pickStartTime,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTimeSelector(
                            label: 'end'.tr,
                            time: endTime.value,
                            accentColor: neonGreen,
                            onTap: pickEndTime,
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
                  _buildTextField(
                    controller: usernameCtrl,
                    label: 'username'.tr,
                    icon: Icons.badge_outlined,
                    accentColor: neonCyan,
                  ),
                  const SizedBox(height: 12),
                  // ✅ Phone with 10-digit limit
                  _buildTextField(
                    controller: phoneCtrl,
                    label: 'phone'.tr,
                    icon: Icons.phone_outlined,
                    accentColor: neonGreen,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(10),
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  const SizedBox(height: 12),
                  // ✅ Note Owner field
                  _buildTextField(
                    controller: noteCtrl,
                    label: 'notes'.tr,
                    icon: Icons.note_outlined,
                    accentColor: Colors.amber,
                    maxLines: 3,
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
                  // Pass Rx types directly — EquipmentSelector wraps itself in Obx internally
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
                  _buildDropdown<int>(
                    value: paymentStatus,
                    items: [
                      DropdownMenuItem(
                        value: 1,
                        child: Text(
                          'pay_later'.tr,
                          style: const TextStyle(color: glassWhite),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 2,
                        child: Text(
                          'partial_deposit'.tr,
                          style: const TextStyle(color: glassWhite),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => paymentStatus = v!),
                    hint: 'payment_status'.tr,
                    icon: Icons.account_balance_wallet_outlined,
                    accentColor: Colors.amber,
                  ),
                  if (paymentStatus == 2) ...[
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: depositCtrl,
                      label: 'deposit_amount'.tr,
                      icon: Icons.attach_money_rounded,
                      accentColor: Colors.amber,
                      keyboardType: TextInputType.number,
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
                  _buildDropdown<int>(
                    value: bookingStatus,
                    items: [
                      DropdownMenuItem(
                        value: 4,
                        child: Text(
                          'confirmed'.tr,
                          style: const TextStyle(color: glassWhite),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 3,
                        child: Text(
                          'pending_payment'.tr,
                          style: const TextStyle(color: glassWhite),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => bookingStatus = v!),
                    hint: 'status'.tr,
                    icon: Icons.check_circle_outline,
                    accentColor: neonGreen,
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
            // Calculate breakdown
            final equipmentTotal = selectedEquipment.fold<double>(
              0.0,
              (sum, eq) => sum + (eq.price * eq.quantity),
            );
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
                      'INVOICE',
                      style: TextStyle(
                        color: glassWhite.withOpacity(0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: neonGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: neonGreen.withOpacity(0.4)),
                      ),
                      child: Text(
                        'CALCULATED',
                        style: TextStyle(
                          color: neonGreen,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Pitch/Field Line
                _invoiceRow('Field Rental', pitchTotal),

                // Equipment Section
                if (selectedEquipment.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(left: 0),
                    child: Text(
                      'EQUIPMENT',
                      style: TextStyle(
                        color: glassWhite.withOpacity(0.4),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...selectedEquipment.map(
                    (eq) => _invoiceRow(
                      '  ${eq.name} × ${eq.quantity}',
                      eq.price * eq.quantity,
                      isSubItem: true,
                    ),
                  ),
                ],

                // Divider
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  height: 1,
                  color: glassWhite.withOpacity(0.1),
                ),

                // Total
                _invoiceRow('TOTAL', calculatedPrice.value, isTotal: true),

                // Deposit info if applicable
                if (hasDeposit) ...[
                  const SizedBox(height: 8),
                  _invoiceRow(
                    'Deposit Paid',
                    -depositAmount,
                    color: Colors.amber,
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    height: 1,
                    color: glassWhite.withOpacity(0.1),
                  ),
                  _invoiceRow(
                    'BALANCE DUE',
                    balanceDue,
                    isTotal: true,
                    color: neonCyan,
                  ),
                ],
              ],
            );
          }),
        ),
      ),
    ).animate().fadeIn(delay: 350.ms, duration: 600.ms);
  }

  // Helper for invoice rows
  Widget _invoiceRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isSubItem = false,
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
          Text(
            label,
            style: TextStyle(
              color: labelColor,
              fontSize: fontSize,
              fontWeight: fontWeight,
              letterSpacing: isSubItem ? 0 : 0.5,
            ),
          ),
          Text(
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

      return GestureDetector(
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
                              'create_booking'.tr.toUpperCase(),
                              style: const TextStyle(
                                color: deepSpace,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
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

  // ─── Helper widgets ───────────────────────────────────────────────────────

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
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: glassWhite.withOpacity(0.6),
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                    label.toUpperCase(),
                    style: TextStyle(
                      color: glassWhite.withOpacity(0.4),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: glassWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
              label.toUpperCase(),
              style: TextStyle(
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

  // ✅ UPDATED: Added inputFormatters and maxLines parameters
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color accentColor,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int? maxLines,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: glassWhite.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glassWhite.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLines: maxLines ?? 1,
        style: const TextStyle(
          color: glassWhite,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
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
          labelText: label,
          labelStyle: TextStyle(
            color: glassWhite.withOpacity(0.4),
            fontSize: 14,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
