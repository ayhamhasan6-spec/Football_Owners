import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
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

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    Future.microtask(() => controller.fetchBookingDetail(widget.id));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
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
              if (controller.isLoading.value) return _buildLoadingState();
              final b = controller.booking.value;
              if (b == null) return _buildErrorState();
              return _buildContent(b);
            }),
          ),
        ],
      ),
    );
  }

  // ── SCAFFOLD CHROME ───────────────────────────────────────────────────────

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
        child: const Icon(Icons.arrow_back_rounded, color: glassWhite),
      ),
      onPressed: () => Get.back(),
    ),
    title: Text(
      'booking_detail'.tr.toUpperCase(),
      style: const TextStyle(
        color: glassWhite,
        fontSize: 16,
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
      ),
    ),
    centerTitle: true,
  );

  Widget _buildAmbientBackground() => AnimatedBuilder(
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
            right: -50,
            child: _ambientBlob(300, neonCyan, 0.08 + v * 0.02),
          ),
          Positioned(
            bottom: 100,
            left: -50,
            child: _ambientBlob(250, neonGreen, 0.06 + v * 0.02),
          ),
        ],
      );
    },
  );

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

  // ── STATES ────────────────────────────────────────────────────────────────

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
          style: TextStyle(
            color: glassWhite.withOpacity(0.4),
            fontSize: 11,
            letterSpacing: 2,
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
          style: TextStyle(color: glassWhite.withOpacity(0.6), fontSize: 16),
        ),
        const SizedBox(height: 20),
        GestureDetector(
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
                  style: const TextStyle(
                    color: neonCyan,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  ).animate().fadeIn(duration: 500.ms);

  // ── MAIN CONTENT ──────────────────────────────────────────────────────────

  Widget _buildContent(BookingModel b) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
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

          // ✅ Equipment — only shown when list is non-empty
          if (b.equipments.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildEquipmentCard(b),
          ],

          // Note
          if (b.noteOwner != null && b.noteOwner!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildNoteCard(b.noteOwner!),
          ],

          const SizedBox(height: 24),
          _buildActionButtons(b),
        ],
      ),
    );
  }

  // ── SECTION CARDS ─────────────────────────────────────────────────────────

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
              // Glowing icon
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
                      b.statusDisplay.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: $shortId…',
                      style: TextStyle(
                        color: glassWhite.withOpacity(0.3),
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                    if (b.createdAt != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        _fmtDateTime(b.createdAt!),
                        style: TextStyle(
                          color: glassWhite.withOpacity(0.28),
                          fontSize: 11,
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
                    style: TextStyle(
                      color: glassWhite.withOpacity(0.35),
                      fontStyle: FontStyle.italic,
                    ),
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
                  // Big price
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'amount'.tr.toUpperCase(),
                          style: TextStyle(
                            color: glassWhite.withOpacity(0.35),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '\$',
                              style: TextStyle(
                                color: neonGreen.withOpacity(0.8),
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                b.price.replaceAll(RegExp(r'[^\d.]'), ''),
                                style: const TextStyle(
                                  color: glassWhite,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  height: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Payment status badge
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
                          style: TextStyle(
                            color: payColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 240.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 240.ms, curve: Curves.easeOutQuart);
  }

  // ✅ NEW: full equipment card
  Widget _buildEquipmentCard(BookingModel b) {
    return _card(
          accentColor: neonOrange,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with item count badge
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
                      style: const TextStyle(
                        color: neonOrange,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // One row per equipment item
              ...b.equipments.map((eq) => _buildEquipmentRow(eq)),

              // Total cost footer
              if (b.totalEquipmentPrice > 0) ...[
                const SizedBox(height: 10),
                Divider(color: glassWhite.withOpacity(0.07), height: 1),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'equipment_total'.tr.toUpperCase(),
                      style: TextStyle(
                        color: glassWhite.withOpacity(0.38),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '\$${b.totalEquipmentPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: neonOrange,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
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
    final rowTotal = eq.price != null ? eq.price! * eq.quantity : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Image thumbnail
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
          // Name + quantity
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eq.name ?? '-',
                  style: const TextStyle(
                    color: glassWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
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
                        style: const TextStyle(
                          color: neonOrange,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (eq.price != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '\$${eq.price!.toStringAsFixed(2)} / ${'each'.tr}',
                        style: TextStyle(
                          color: glassWhite.withOpacity(0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Row total
          if (rowTotal != null)
            Text(
              '\$${rowTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                color: neonGreen,
                fontSize: 15,
                fontWeight: FontWeight.w900,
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
                  style: TextStyle(
                    color: glassWhite.withOpacity(0.85),
                    fontSize: 14,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                  ),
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
                onTap: () => HapticFeedback.mediumImpact(),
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
                  _showCancelDialog();
                },
              ),
            ),
          ],
        )
        .animate()
        .fadeIn(delay: 420.ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: 420.ms, curve: Curves.easeOutQuart);
  }

  // ── PRIMITIVE HELPERS ─────────────────────────────────────────────────────

  /// ✅ Solid card — no BackdropFilter, no GlassmorphicContainer, safe on all devices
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
          style: TextStyle(
            color: glassWhite.withOpacity(0.5),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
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
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: glassWhite,
              fontSize: 13,
              fontWeight: FontWeight.w700,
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
          style: TextStyle(
            color: glassWhite.withOpacity(0.35),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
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
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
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
                style: TextStyle(
                  color: glassWhite.withOpacity(0.35),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: glassWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (isAction)
          Icon(
            Icons.chevron_right_rounded,
            color: glassWhite.withOpacity(0.25),
            size: 18,
          ),
      ],
    );

    if (isAction && onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: row,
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
    return Container(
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
                  style: const TextStyle(
                    color: deepSpace,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCancelDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF0D0D18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.red.withOpacity(0.25)),
        ),
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.red.shade400, size: 22),
            const SizedBox(width: 10),
            Text(
              'cancel_booking'.tr,
              style: const TextStyle(
                color: glassWhite,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
        content: Text(
          'cancel_confirm'.tr,
          style: TextStyle(color: glassWhite.withOpacity(0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'no'.tr,
              style: TextStyle(color: glassWhite.withOpacity(0.5)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade500,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('yes_cancel'.tr),
          ),
        ],
      ),
    );
  }

  // ── LOGIC HELPERS ─────────────────────────────────────────────────────────

  Color _statusColor(String s) {
    final l = s.toLowerCase();
    if (l.contains('complet') || l.contains('confirm')) return neonGreen;
    if (l.contains('pending')) return Colors.orange;
    if (l.contains('cancel')) return Colors.red;
    return neonCyan;
  }

  IconData _statusIcon(String s) {
    final l = s.toLowerCase();
    if (l.contains('complet') || l.contains('confirm'))
      return Icons.check_circle_rounded;
    if (l.contains('pending')) return Icons.pending_rounded;
    if (l.contains('cancel')) return Icons.cancel_rounded;
    return Icons.schedule_rounded;
  }

  Color _paymentColor(String? s) {
    final l = (s ?? '').toLowerCase();
    if (l.contains('paid') || l.contains('complet')) return neonGreen;
    if (l.contains('partial')) return Colors.orange;
    if (l.contains('unknown')) return Colors.orange.shade300;
    return Colors.red.shade400;
  }

  IconData _paymentIcon(String? s) {
    final l = (s ?? '').toLowerCase();
    if (l.contains('paid') || l.contains('complet'))
      return Icons.check_circle_rounded;
    if (l.contains('partial')) return Icons.timelapse_rounded;
    return Icons.pending_rounded;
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
      return h > 0 ? '${h}h ${m}m' : '${m}m';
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
