// class RevenueBreakdown {
//   final double owner;
//   final double player;
//   final double total;

//   RevenueBreakdown({
//     required this.owner,
//     required this.player,
//     required this.total,
//   });

//   factory RevenueBreakdown.fromJson(Map<String, dynamic> j) => RevenueBreakdown(
//     owner: _d(j['owner']),
//     player: _d(j['player']),
//     total: _d(j['total']),
//   );
// }

// class RevenueReport {
//   final String dateFrom;
//   final String dateTo;
//   final RevenueBreakdown completed;
//   final RevenueBreakdown pendingPay;
//   final double grandTotal;

//   RevenueReport({
//     required this.dateFrom,
//     required this.dateTo,
//     required this.completed,
//     required this.pendingPay,
//     required this.grandTotal,
//   });

//   factory RevenueReport.fromJson(Map<String, dynamic> j) => RevenueReport(
//     dateFrom: j['date_from'] ?? '',
//     dateTo: j['date_to'] ?? '',
//     completed: RevenueBreakdown.fromJson(j['completed'] ?? {}),
//     pendingPay: RevenueBreakdown.fromJson(j['pending_pay'] ?? {}),
//     grandTotal: _d(j['grand_total']),
//   );
// }

// // ─── 2. Bookings ──────────────────────────────────────────────────────────

// class BookingStatusGroup {
//   final int total;
//   final int owner;
//   final int player;
//   BookingStatusGroup({
//     required this.total,
//     required this.owner,
//     required this.player,
//   });
//   factory BookingStatusGroup.fromJson(Map<String, dynamic> j) =>
//       BookingStatusGroup(
//         total: _i(j['total']),
//         owner: _i(j['owner']),
//         player: _i(j['player']),
//       );
// }

// class CanceledGroup {
//   final int fromCompletedOwner;
//   final int fromCompletedPlayer;
//   final int fromPendingPayOwner;
//   final int fromPendingPayPlayer;
//   final int total;
//   CanceledGroup({
//     required this.fromCompletedOwner,
//     required this.fromCompletedPlayer,
//     required this.fromPendingPayOwner,
//     required this.fromPendingPayPlayer,
//     required this.total,
//   });
//   factory CanceledGroup.fromJson(Map<String, dynamic> j) => CanceledGroup(
//     fromCompletedOwner: _i(j['from_completed_owner']),
//     fromCompletedPlayer: _i(j['from_completed_player']),
//     fromPendingPayOwner: _i(j['from_pending_pay_owner']),
//     fromPendingPayPlayer: _i(j['from_pending_pay_player']),
//     total: _i(j['total']),
//   );
// }

// class OtherGroup {
//   final int pendingPlayer;
//   final int rejected;
//   final int noShow;
//   final int disputed;
//   final int expired;
//   OtherGroup({
//     required this.pendingPlayer,
//     required this.rejected,
//     required this.noShow,
//     required this.disputed,
//     required this.expired,
//   });
//   factory OtherGroup.fromJson(Map<String, dynamic> j) => OtherGroup(
//     pendingPlayer: _i(j['pending_player']),
//     rejected: _i(j['rejected']),
//     noShow: _i(j['no_show']),
//     disputed: _i(j['disputed']),
//     expired: _i(j['expired']),
//   );
// }

// class BookingsReport {
//   final String dateFrom;
//   final String dateTo;
//   final BookingStatusGroup completed;
//   final CanceledGroup canceled;
//   final BookingStatusGroup pendingPay;
//   final OtherGroup other;

//   BookingsReport({
//     required this.dateFrom,
//     required this.dateTo,
//     required this.completed,
//     required this.canceled,
//     required this.pendingPay,
//     required this.other,
//   });

//   factory BookingsReport.fromJson(Map<String, dynamic> j) => BookingsReport(
//     dateFrom: j['date_from'] ?? '',
//     dateTo: j['date_to'] ?? '',
//     completed: BookingStatusGroup.fromJson(j['completed'] ?? {}),
//     canceled: CanceledGroup.fromJson(j['canceled'] ?? {}),
//     pendingPay: BookingStatusGroup.fromJson(j['pending_pay'] ?? {}),
//     other: OtherGroup.fromJson(j['other'] ?? {}),
//   );

//   int get grandTotal =>
//       completed.total +
//       canceled.total +
//       pendingPay.total +
//       other.pendingPlayer +
//       other.rejected +
//       other.noShow +
//       other.disputed +
//       other.expired;
// }

// // ─── 3. Hourly ────────────────────────────────────────────────────────────

// class HourlyPitchSlot {
//   final String pitchId;
//   final int bookedMinutes;
//   HourlyPitchSlot({required this.pitchId, required this.bookedMinutes});
//   factory HourlyPitchSlot.fromJson(Map<String, dynamic> j) => HourlyPitchSlot(
//     pitchId: j['pitch_id']?.toString() ?? '',
//     bookedMinutes: _i(j['booked_minutes']),
//   );
// }

// class HourlySlot {
//   final int hour;
//   final String label;
//   final int totalBookedMinutes;
//   final double utilisationPct;
//   final List<HourlyPitchSlot> byPitch;

//   HourlySlot({
//     required this.hour,
//     required this.label,
//     required this.totalBookedMinutes,
//     required this.utilisationPct,
//     required this.byPitch,
//   });

//   factory HourlySlot.fromJson(Map<String, dynamic> j) => HourlySlot(
//     hour: _i(j['hour']),
//     label: j['label']?.toString() ?? '',
//     totalBookedMinutes: _i(j['total_booked_minutes']),
//     utilisationPct: _d(j['utilisation_pct']),
//     byPitch:
//         (j['by_pitch'] as List? ?? [])
//             .map((e) => HourlyPitchSlot.fromJson(e))
//             .toList(),
//   );
// }

// class HourlyReport {
//   final String dateFrom;
//   final String dateTo;
//   final int daysInRange;
//   final int availableMinutesPerHourPerPitch;
//   final List<HourlySlot> byHour;

//   HourlyReport({
//     required this.dateFrom,
//     required this.dateTo,
//     required this.daysInRange,
//     required this.availableMinutesPerHourPerPitch,
//     required this.byHour,
//   });

//   factory HourlyReport.fromJson(Map<String, dynamic> j) => HourlyReport(
//     dateFrom: j['date_from'] ?? '',
//     dateTo: j['date_to'] ?? '',
//     daysInRange: _i(j['days_in_range']),
//     availableMinutesPerHourPerPitch: _i(
//       j['available_minutes_per_hour_per_pitch'],
//     ),
//     byHour:
//         (j['by_hour'] as List? ?? [])
//             .map((e) => HourlySlot.fromJson(e))
//             .toList(),
//   );

//   int get peakHour =>
//       byHour.isEmpty
//           ? 0
//           : byHour
//               .reduce(
//                 (a, b) => a.totalBookedMinutes >= b.totalBookedMinutes ? a : b,
//               )
//               .hour;
// }

// // ─── 4. Equipment ─────────────────────────────────────────────────────────

// class EquipmentTotals {
//   final int quantityByOwner;
//   final double revenueByOwner;
//   final int quantityByPlayer;
//   final double revenueByPlayer;
//   final int quantityTotal;
//   final double revenueTotal;

//   EquipmentTotals({
//     required this.quantityByOwner,
//     required this.revenueByOwner,
//     required this.quantityByPlayer,
//     required this.revenueByPlayer,
//     required this.quantityTotal,
//     required this.revenueTotal,
//   });

//   factory EquipmentTotals.fromJson(Map<String, dynamic> j) => EquipmentTotals(
//     quantityByOwner: _i(j['quantity_by_owner']),
//     revenueByOwner: _d(j['revenue_by_owner']),
//     quantityByPlayer: _i(j['quantity_by_player']),
//     revenueByPlayer: _d(j['revenue_by_player']),
//     quantityTotal: _i(j['quantity_total']),
//     revenueTotal: _d(j['revenue_total']),
//   );
// }

// // class EquipmentItem {
// //   final String clubEquipmentId;
// //   final int quantityByOwner;
// //   final double revenueByOwner;
// //   final int quantityByPlayer;
// //   final double revenueByPlayer;
// //   final int quantityTotal;
// //   final double revenueTotal;

// //   EquipmentItem({
// //     required this.clubEquipmentId,
// //     required this.quantityByOwner,
// //     required this.revenueByOwner,
// //     required this.quantityByPlayer,
// //     required this.revenueByPlayer,
// //     required this.quantityTotal,
// //     required this.revenueTotal,
// //   });

// //   factory EquipmentItem.fromJson(Map<String, dynamic> j) => EquipmentItem(
// //     clubEquipmentId: j['club_equipment_id']?.toString() ?? '',
// //     quantityByOwner: _i(j['quantity_by_owner']),
// //     revenueByOwner: _d(j['revenue_by_owner']),
// //     quantityByPlayer: _i(j['quantity_by_player']),
// //     revenueByPlayer: _d(j['revenue_by_player']),
// //     quantityTotal: _i(j['quantity_total']),
// //     revenueTotal: _d(j['revenue_total']),
// //   );
// // }

// class EquipmentItem {
//   final String clubEquipmentId;
//   final String equipmentName; // ADD THIS
//   final int quantityByOwner;
//   final double revenueByOwner;
//   final int quantityByPlayer;
//   final double revenueByPlayer;
//   final int quantityTotal;
//   final double revenueTotal;

//   EquipmentItem({
//     required this.clubEquipmentId,
//     required this.equipmentName, // ADD THIS
//     required this.quantityByOwner,
//     required this.revenueByOwner,
//     required this.quantityByPlayer,
//     required this.revenueByPlayer,
//     required this.quantityTotal,
//     required this.revenueTotal,
//   });

//   factory EquipmentItem.fromJson(Map<String, dynamic> j) => EquipmentItem(
//     clubEquipmentId: j['club_equipment_id']?.toString() ?? '',
//     equipmentName: j['equipment_name']?.toString() ?? '', // ADD THIS
//     quantityByOwner: _i(j['quantity_by_owner']),
//     revenueByOwner: _d(j['revenue_by_owner']),
//     quantityByPlayer: _i(j['quantity_by_player']),
//     revenueByPlayer: _d(j['revenue_by_player']),
//     quantityTotal: _i(j['quantity_total']),
//     revenueTotal: _d(j['revenue_total']),
//   );
// }

// class EquipmentReport {
//   final String dateFrom;
//   final String dateTo;
//   final EquipmentTotals totals;
//   final List<EquipmentItem> byEquipment;

//   EquipmentReport({
//     required this.dateFrom,
//     required this.dateTo,
//     required this.totals,
//     required this.byEquipment,
//   });

//   factory EquipmentReport.fromJson(Map<String, dynamic> j) => EquipmentReport(
//     dateFrom: j['date_from'] ?? '',
//     dateTo: j['date_to'] ?? '',
//     totals: EquipmentTotals.fromJson(j['totals'] ?? {}),
//     byEquipment:
//         (j['by_equipment'] as List? ?? [])
//             .map((e) => EquipmentItem.fromJson(e))
//             .toList(),
//   );
// }

// // ─── Helpers ──────────────────────────────────────────────────────────────
// double _d(dynamic v) => v == null ? 0 : double.tryParse(v.toString()) ?? 0;
// int _i(dynamic v) =>
//     v == null ? 0 : (v is int ? v : int.tryParse(v.toString()) ?? 0);

////////////////////////////////////////////////////////////////////////////////////////////////////

class RevenueBreakdown {
  final double owner;
  final double player;
  final double total;

  RevenueBreakdown({
    required this.owner,
    required this.player,
    required this.total,
  });

  factory RevenueBreakdown.fromJson(Map<String, dynamic> j) => RevenueBreakdown(
    owner: _d(j['owner']),
    player: _d(j['player']),
    total: _d(j['total']),
  );
}

class RevenueReport {
  final String dateFrom;
  final String dateTo;
  final RevenueBreakdown completed;
  final RevenueBreakdown pendingPay;
  final double grandTotal;

  RevenueReport({
    required this.dateFrom,
    required this.dateTo,
    required this.completed,
    required this.pendingPay,
    required this.grandTotal,
  });

  factory RevenueReport.fromJson(Map<String, dynamic> j) => RevenueReport(
    dateFrom: j['date_from'] ?? '',
    dateTo: j['date_to'] ?? '',
    completed: RevenueBreakdown.fromJson(j['completed'] ?? {}),
    pendingPay: RevenueBreakdown.fromJson(j['pending_pay'] ?? {}),
    grandTotal: _d(j['grand_total']),
  );
}

// ─── 2. Bookings ──────────────────────────────────────────────────────────

class BookingStatusGroup {
  final int total;
  final int owner;
  final int player;
  BookingStatusGroup({
    required this.total,
    required this.owner,
    required this.player,
  });
  factory BookingStatusGroup.fromJson(Map<String, dynamic> j) =>
      BookingStatusGroup(
        total: _i(j['total']),
        owner: _i(j['owner']),
        player: _i(j['player']),
      );
}

class CanceledGroup {
  final int fromCompletedOwner;
  final int fromCompletedPlayer;
  final int fromPendingPayOwner;
  final int fromPendingPayPlayer;
  final int total;
  CanceledGroup({
    required this.fromCompletedOwner,
    required this.fromCompletedPlayer,
    required this.fromPendingPayOwner,
    required this.fromPendingPayPlayer,
    required this.total,
  });
  factory CanceledGroup.fromJson(Map<String, dynamic> j) => CanceledGroup(
    fromCompletedOwner: _i(j['from_completed_owner']),
    fromCompletedPlayer: _i(j['from_completed_player']),
    fromPendingPayOwner: _i(j['from_pending_pay_owner']),
    fromPendingPayPlayer: _i(j['from_pending_pay_player']),
    total: _i(j['total']),
  );
}

class OtherGroup {
  final int pendingPlayer;
  final int rejected;
  final int noShow;
  final int disputed;
  final int expired;
  OtherGroup({
    required this.pendingPlayer,
    required this.rejected,
    required this.noShow,
    required this.disputed,
    required this.expired,
  });
  factory OtherGroup.fromJson(Map<String, dynamic> j) => OtherGroup(
    pendingPlayer: _i(j['pending_player']),
    rejected: _i(j['rejected']),
    noShow: _i(j['no_show']),
    disputed: _i(j['disputed']),
    expired: _i(j['expired']),
  );
}

class BookingsReport {
  final String dateFrom;
  final String dateTo;
  final BookingStatusGroup completed;
  final CanceledGroup canceled;
  final BookingStatusGroup pendingPay;
  final OtherGroup other;

  BookingsReport({
    required this.dateFrom,
    required this.dateTo,
    required this.completed,
    required this.canceled,
    required this.pendingPay,
    required this.other,
  });

  factory BookingsReport.fromJson(Map<String, dynamic> j) => BookingsReport(
    dateFrom: j['date_from'] ?? '',
    dateTo: j['date_to'] ?? '',
    completed: BookingStatusGroup.fromJson(j['completed'] ?? {}),
    canceled: CanceledGroup.fromJson(j['canceled'] ?? {}),
    pendingPay: BookingStatusGroup.fromJson(j['pending_pay'] ?? {}),
    other: OtherGroup.fromJson(j['other'] ?? {}),
  );

  int get grandTotal =>
      completed.total +
      completed.owner +
      canceled.total +
      pendingPay.total +
      pendingPay.owner;
  // +
  // other.pendingPlayer +
  // other.rejected +
  // other.noShow +
  // other.disputed +
  // other.expired;
}

// ─── 3. Hourly ────────────────────────────────────────────────────────────

class HourlyPitchSlot {
  final String pitchId;
  final int bookedMinutes;
  HourlyPitchSlot({required this.pitchId, required this.bookedMinutes});
  factory HourlyPitchSlot.fromJson(Map<String, dynamic> j) => HourlyPitchSlot(
    pitchId: j['pitch_id']?.toString() ?? '',
    bookedMinutes: _i(j['booked_minutes']),
  );
}

class HourlySlot {
  final int hour;
  final String label;
  final int totalBookedMinutes;
  final double utilisationPct;
  final List<HourlyPitchSlot> byPitch;

  HourlySlot({
    required this.hour,
    required this.label,
    required this.totalBookedMinutes,
    required this.utilisationPct,
    required this.byPitch,
  });

  factory HourlySlot.fromJson(Map<String, dynamic> j) => HourlySlot(
    hour: _i(j['hour']),
    label: j['label']?.toString() ?? '',
    totalBookedMinutes: _i(j['total_booked_minutes']),
    utilisationPct: _d(j['utilisation_pct']),
    byPitch:
        (j['by_pitch'] as List? ?? [])
            .map((e) => HourlyPitchSlot.fromJson(e))
            .toList(),
  );
}

class HourlyReport {
  final String dateFrom;
  final String dateTo;
  final int daysInRange;
  final int availableMinutesPerHourPerPitch;
  final List<HourlySlot> byHour;

  HourlyReport({
    required this.dateFrom,
    required this.dateTo,
    required this.daysInRange,
    required this.availableMinutesPerHourPerPitch,
    required this.byHour,
  });

  factory HourlyReport.fromJson(Map<String, dynamic> j) => HourlyReport(
    dateFrom: j['date_from'] ?? '',
    dateTo: j['date_to'] ?? '',
    daysInRange: _i(j['days_in_range']),
    availableMinutesPerHourPerPitch: _i(
      j['available_minutes_per_hour_per_pitch'],
    ),
    byHour:
        (j['by_hour'] as List? ?? [])
            .map((e) => HourlySlot.fromJson(e))
            .toList(),
  );

  int get peakHour =>
      byHour.isEmpty
          ? 0
          : byHour
              .reduce(
                (a, b) => a.totalBookedMinutes >= b.totalBookedMinutes ? a : b,
              )
              .hour;
}

// ─── 4. Equipment ─────────────────────────────────────────────────────────

class EquipmentTotals {
  final int quantityByOwner;
  final double revenueByOwner;
  final int quantityByPlayer;
  final double revenueByPlayer;
  final int quantityTotal;
  final double revenueTotal;

  EquipmentTotals({
    required this.quantityByOwner,
    required this.revenueByOwner,
    required this.quantityByPlayer,
    required this.revenueByPlayer,
    required this.quantityTotal,
    required this.revenueTotal,
  });

  factory EquipmentTotals.fromJson(Map<String, dynamic> j) => EquipmentTotals(
    quantityByOwner: _i(j['quantity_by_owner']),
    revenueByOwner: _d(j['revenue_by_owner']),
    quantityByPlayer: _i(j['quantity_by_player']),
    revenueByPlayer: _d(j['revenue_by_player']),
    quantityTotal: _i(j['quantity_total']),
    revenueTotal: _d(j['revenue_total']),
  );
}

// class EquipmentItem {
//   final String clubEquipmentId;
//   final int quantityByOwner;
//   final double revenueByOwner;
//   final int quantityByPlayer;
//   final double revenueByPlayer;
//   final int quantityTotal;
//   final double revenueTotal;

//   EquipmentItem({
//     required this.clubEquipmentId,
//     required this.quantityByOwner,
//     required this.revenueByOwner,
//     required this.quantityByPlayer,
//     required this.revenueByPlayer,
//     required this.quantityTotal,
//     required this.revenueTotal,
//   });

//   factory EquipmentItem.fromJson(Map<String, dynamic> j) => EquipmentItem(
//     clubEquipmentId: j['club_equipment_id']?.toString() ?? '',
//     quantityByOwner: _i(j['quantity_by_owner']),
//     revenueByOwner: _d(j['revenue_by_owner']),
//     quantityByPlayer: _i(j['quantity_by_player']),
//     revenueByPlayer: _d(j['revenue_by_player']),
//     quantityTotal: _i(j['quantity_total']),
//     revenueTotal: _d(j['revenue_total']),
//   );
// }

class EquipmentItem {
  final String clubEquipmentId;
  final String equipmentName; // ADD THIS
  final int quantityByOwner;
  final double revenueByOwner;
  final int quantityByPlayer;
  final double revenueByPlayer;
  final int quantityTotal;
  final double revenueTotal;

  EquipmentItem({
    required this.clubEquipmentId,
    required this.equipmentName, // ADD THIS
    required this.quantityByOwner,
    required this.revenueByOwner,
    required this.quantityByPlayer,
    required this.revenueByPlayer,
    required this.quantityTotal,
    required this.revenueTotal,
  });

  factory EquipmentItem.fromJson(Map<String, dynamic> j) => EquipmentItem(
    clubEquipmentId: j['club_equipment_id']?.toString() ?? '',
    equipmentName: j['equipment_name']?.toString() ?? '', // ADD THIS
    quantityByOwner: _i(j['quantity_by_owner']),
    revenueByOwner: _d(j['revenue_by_owner']),
    quantityByPlayer: _i(j['quantity_by_player']),
    revenueByPlayer: _d(j['revenue_by_player']),
    quantityTotal: _i(j['quantity_total']),
    revenueTotal: _d(j['revenue_total']),
  );
}

class EquipmentReport {
  final String dateFrom;
  final String dateTo;
  final EquipmentTotals totals;
  final List<EquipmentItem> byEquipment;

  EquipmentReport({
    required this.dateFrom,
    required this.dateTo,
    required this.totals,
    required this.byEquipment,
  });

  factory EquipmentReport.fromJson(Map<String, dynamic> j) => EquipmentReport(
    dateFrom: j['date_from'] ?? '',
    dateTo: j['date_to'] ?? '',
    totals: EquipmentTotals.fromJson(j['totals'] ?? {}),
    byEquipment:
        (j['by_equipment'] as List? ?? [])
            .map((e) => EquipmentItem.fromJson(e))
            .toList(),
  );
}

// ─── Helpers ──────────────────────────────────────────────────────────────
double _d(dynamic v) => v == null ? 0 : double.tryParse(v.toString()) ?? 0;
int _i(dynamic v) =>
    v == null ? 0 : (v is int ? v : int.tryParse(v.toString()) ?? 0);
