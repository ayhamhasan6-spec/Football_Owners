import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:football_owner/features/home/view/home_page.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/services/cache_service.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../features/booking/model/booking_model.dart';
import '../../../features/pitch/model/pitch_model.dart';

class OfflinePage extends StatefulWidget {
  const OfflinePage({super.key});

  @override
  State<OfflinePage> createState() => _OfflinePageState();
}

class _OfflinePageState extends State<OfflinePage>
    with SingleTickerProviderStateMixin {
  final CacheService _cache = Get.find();
  final ConnectivityService _connectivity = Get.find();

  static const _space = Color(0xFF050508);
  static const _card = Color(0xFF0D0D18);
  static const _cyan = Color(0xFF00D9FF);
  static const _green = Color(0xFF00FF88);
  static const _orange = Color(0xFFFF9F43);
  static const _red = Color(0xFFFF6B6B);

  List<PitchModel> _pitches = [];
  Map<String, List<BookingModel>> _bookingsPerPitch = {};
  DateTime? _lastUpdated;
  bool _isRetrying = false;

  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _loadCachedData();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _loadCachedData() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final pitches = _cache.loadPitches() ?? [];
    final map = <String, List<BookingModel>>{};
    for (final p in pitches) {
      map[p.id] = _cache.loadBookings(p.id, today) ?? [];
    }
    setState(() {
      _pitches = pitches;
      _bookingsPerPitch = map;
      _lastUpdated = _cache.lastUpdated;
    });
  }

  Future<void> _retry() async {
    setState(() => _isRetrying = true);
    HapticFeedback.mediumImpact();
    final online = await _connectivity.hasInternet();
    if (online) {
      Get.offAll(() => const HomePage());
    } else {
      setState(() => _isRetrying = false);
      Get.snackbar(
        'no_connection'.tr,
        'connection_failed'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: _red.withOpacity(0.85),
        colorText: Colors.white,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _space,
      body: Stack(
        children: [
          _buildBg(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildTimestampBanner(),
                Expanded(
                  child:
                      _pitches.isEmpty ? _buildEmptyState() : _buildPitchList(),
                ),
                _buildRetryButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBg() => Container(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0, -0.5),
        radius: 1.3,
        colors: [Color(0xFF0a1520), _space, Color(0xFF020203)],
      ),
    ),
  );

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
      child: Row(
        children: [
          // Pulsing wifi-off icon
          AnimatedBuilder(
            animation: _pulse,
            builder:
                (_, __) => Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _orange.withOpacity(0.12 + _pulse.value * 0.08),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _orange.withOpacity(0.45 + _pulse.value * 0.35),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _orange.withOpacity(0.25 * _pulse.value),
                        blurRadius: 22,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    color: _orange,
                    size: 26,
                  ),
                ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'offline_mode'.tr,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'offline_subtitle'.tr,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          // Today's date badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _cyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _cyan.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text(
                  DateFormat('dd').format(DateTime.now()),
                  style: const TextStyle(
                    color: _cyan,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                Text(
                  DateFormat('MMM').format(DateTime.now()),
                  style: TextStyle(
                    color: _cyan.withOpacity(0.65),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimestampBanner() {
    if (_lastUpdated == null) {
      return _banner(
        icon: Icons.warning_amber_rounded,
        color: _red,
        text: 'no_cached_data'.tr,
      );
    }

    final diff = DateTime.now().difference(_lastUpdated!);
    final String ago;
    if (diff.inMinutes < 1) {
      ago = 'moments_ago'.tr;
    } else if (diff.inMinutes == 1) {
      ago = 'minute_ago'.tr;
    } else if (diff.inMinutes < 60) {
      ago = 'minutes_ago'.trParams({'param': diff.inMinutes.toString()});
    } else if (diff.inHours == 1) {
      ago = 'hour_ago'.tr;
    } else if (diff.inHours < 24) {
      ago = 'hours_ago'.trParams({'param': diff.inHours.toString()});
    } else {
      ago = DateFormat('dd/MM  HH:mm').format(_lastUpdated!);
    }

    return _banner(
      icon: Icons.cloud_done_rounded,
      color: _green,
      text: 'last_updated'.trParams({'param': ago}),
      trailing: Text(
        DateFormat('HH:mm').format(_lastUpdated!),
        style: TextStyle(
          color: Colors.white.withOpacity(0.35),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _banner({
    required IconData icon,
    required Color color,
    required String text,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color.withOpacity(0.85), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color.withOpacity(0.9),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  // ── Pitch list ─────────────────────────────────────────────────────────────

  Widget _buildPitchList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      itemCount: _pitches.length,
      itemBuilder: (_, i) => _buildPitchCard(_pitches[i]),
    );
  }

  Widget _buildPitchCard(PitchModel pitch) {
    final bookings = _bookingsPerPitch[pitch.id] ?? [];
    // Sort bookings by start time
    bookings.sort((a, b) => a.startTime.compareTo(b.startTime));

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        children: [
          // ── Pitch header ──────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_cyan.withOpacity(0.11), _green.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [_cyan, _green]),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _cyan.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.sports_soccer,
                    color: _space,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pitch.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        bookings.length == 1
                            ? 'bookings_today'.trParams({'param': '1'})
                            : 'bookings_today_plural'.trParams({
                              'param': bookings.length.toString(),
                            }),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color:
                        pitch.isActive
                            ? _green.withOpacity(0.14)
                            : _red.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    pitch.isActive ? 'نشط' : 'غير نشط',
                    style: TextStyle(
                      color: pitch.isActive ? _green : _red,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Booking rows ──────────────────────────────────────────────────
          if (bookings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_busy_rounded,
                    color: Colors.white.withOpacity(0.18),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'no_bookings_cached'.tr,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: bookings.map(_buildBookingRow).toList()),
            ),
        ],
      ),
    );
  }

  Widget _buildBookingRow(BookingModel b) {
    final status = b.statusDisplay.toLowerCase();
    final Color color;
    if (status.contains('confirm') || status.contains('مؤكد')) {
      color = _red;
    } else if (status.contains('pending') || status.contains('معلق')) {
      color = _orange;
    } else {
      color = _cyan;
    }

    // Is this booking already past?
    final now = DateTime.now();
    final ep = b.endTime.split(':');
    final endDt = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(ep[0]),
      int.parse(ep[1]),
    );
    final isPast = endDt.isBefore(now);
    final opacity = isPast ? 0.45 : 1.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(isPast ? 0.04 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(isPast ? 0.14 : 0.3)),
      ),
      child: Row(
        children: [
          // Time column
          SizedBox(
            width: 62,
            child: Column(
              children: [
                Text(
                  b.startTime.substring(0, 5),
                  style: TextStyle(
                    color: color.withOpacity(opacity),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  height: 1,
                  width: 28,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  color: color.withOpacity(0.3),
                ),
                Text(
                  b.endTime.substring(0, 5),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.35),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: Colors.white.withOpacity(0.07),
          ),
          // Name + phone
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.fullName ?? b.playerName ?? 'booking_fallback'.tr,
                  style: TextStyle(
                    color: Colors.white.withOpacity(opacity),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (b.phone != null && b.phone!.isNotEmpty)
                  Text(
                    b.phone!,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              b.statusDisplay,
              style: TextStyle(
                color: color.withOpacity(opacity),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 80,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(height: 20),
          Text(
            'no_cached_data_title'.tr,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'no_cached_data_desc'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.28),
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Retry button ───────────────────────────────────────────────────────────

  Widget _buildRetryButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: GestureDetector(
        onTap: _isRetrying ? null : _retry,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors:
                  _isRetrying
                      ? [
                        Colors.white.withOpacity(0.05),
                        Colors.white.withOpacity(0.05),
                      ]
                      : [_cyan, _green],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow:
                _isRetrying
                    ? null
                    : [
                      BoxShadow(
                        color: _cyan.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: -4,
                        offset: const Offset(0, 6),
                      ),
                    ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isRetrying)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              else
                const Icon(Icons.wifi_rounded, color: _space, size: 20),
              const SizedBox(width: 10),
              Text(
                _isRetrying ? 'connecting'.tr : 'reconnect'.tr,
                style: TextStyle(
                  color: _isRetrying ? Colors.white.withOpacity(0.4) : _space,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
