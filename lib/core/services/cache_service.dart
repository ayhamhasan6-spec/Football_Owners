import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../features/booking/model/booking_model.dart';
import '../../features/pitch/model/pitch_model.dart';

class CacheService extends GetxService {
  final _box = GetStorage();

  static const _keyPitches = 'pitches_cache';
  static const _keyLastUpdated = 'cache_last_updated';

  String _bookingsKey(String pitchId, String date) =>
      'bookings_${pitchId}_$date';

  // ── Pitches ───────────────────────────────────────────────────────────────

  void savePitches(List<PitchModel> pitches) {
    final json =
        pitches
            .map(
              (p) => {
                'id': p.id,
                'name': p.name,
                'image': p.image,
                'is_active': p.isActive,
                'type': p.type,
                'size_high': p.sizeHigh,
                'size_width': p.sizeWidth,
                'price_first': p.priceFirst,
                'price_second': p.priceSecond,
                'time_interval': p.timeInterval,
              },
            )
            .toList();
    _box.write(_keyPitches, jsonEncode(json));
    _touch();
  }

  List<PitchModel>? loadPitches() {
    final raw = _box.read<String>(_keyPitches);
    if (raw == null) return null;
    try {
      final List data = jsonDecode(raw);
      return data.map((e) => PitchModel.fromJson(e)).toList();
    } catch (_) {
      return null;
    }
  }

  // ── Bookings ──────────────────────────────────────────────────────────────

  void saveBookings(String pitchId, String date, List<BookingModel> bookings) {
    final json =
        bookings
            .map(
              (b) => {
                'id': b.id,
                'date': b.date,
                'start_time': b.startTime,
                'end_time': b.endTime,
                'price': b.price,
                'status_display': b.statusDisplay,
                'player_name': b.playerName,
                'full_name': b.fullName,
                'phone': b.phone,
                'by_owner': b.byOwner,
                'created_at': b.createdAt,
                'updated_at': b.updatedAt,
                'pitch_name': b.pitchName,
                'payment_status': b.paymentStatus,
                'note_owner': b.noteOwner,
                'equipments': b.equipments.map((e) => e.toJson()).toList(),
              },
            )
            .toList();
    _box.write(_bookingsKey(pitchId, date), jsonEncode(json));
    _touch();
  }

  List<BookingModel>? loadBookings(String pitchId, String date) {
    final raw = _box.read<String>(_bookingsKey(pitchId, date));
    if (raw == null) return null;
    try {
      final List data = jsonDecode(raw);
      return data.map((e) => BookingModel.fromJson(e)).toList();
    } catch (_) {
      return null;
    }
  }

  // ── Timestamp ─────────────────────────────────────────────────────────────

  void _touch() =>
      _box.write(_keyLastUpdated, DateTime.now().toIso8601String());

  DateTime? get lastUpdated {
    final raw = _box.read<String>(_keyLastUpdated);
    return raw == null ? null : DateTime.tryParse(raw);
  }
}
