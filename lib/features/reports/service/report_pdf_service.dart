import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../model/reports_model.dart';

// ─── Brand colours ────────────────────────────────────────────────────────────
const _kBg = PdfColor.fromInt(0xFF050508);
const _kCard = PdfColor.fromInt(0xFF0D0D18);
const _kCard2 = PdfColor.fromInt(0xFF111125);
const _kCyan = PdfColor.fromInt(0xFF00D9FF);
const _kGreen = PdfColor.fromInt(0xFF00FF88);
const _kOrange = PdfColor.fromInt(0xFFFF9F43);
const _kRed = PdfColor.fromInt(0xFFFF6B6B);
const _kPurple = PdfColor.fromInt(0xFFB48EFF);
const _kWhite = PdfColors.white;
const _kDim = PdfColor.fromInt(0xFF6B7280);
const _kBorder = PdfColor.fromInt(0xFF1F2035);

// ─── Font bundle (loaded once, passed everywhere) ─────────────────────────────
class _Fonts {
  final pw.Font regular;
  final pw.Font bold;
  final pw.Font arabic; // NotoNaskhArabic for Arabic glyphs
  final pw.Font emoji; // NotoSansSymbols as fallback

  const _Fonts({
    required this.regular,
    required this.bold,
    required this.arabic,
    required this.emoji,
  });

  /// Base TextStyle that works for both Latin and Arabic text.
  pw.TextStyle base({
    double fontSize = 11,
    PdfColor? color,
    pw.FontWeight fontWeight = pw.FontWeight.normal,
  }) => pw.TextStyle(
    font: fontWeight == pw.FontWeight.bold ? bold : regular,
    fontFallback: [arabic, emoji, regular],
    fontSize: fontSize,
    color: color ?? _kWhite,
    fontWeight: fontWeight,
  );

  pw.TextStyle dim({double fontSize = 10}) =>
      base(fontSize: fontSize, color: _kDim);

  pw.TextStyle accent(
    PdfColor color, {
    double fontSize = 10,
    pw.FontWeight fontWeight = pw.FontWeight.bold,
  }) => base(fontSize: fontSize, color: color, fontWeight: fontWeight);
}

class ReportPdfService {
  // ── Public entry point ────────────────────────────────────────────────────
  static Future<void> export({
    required RevenueReport? revenue,
    required BookingsReport? bookings,
    required HourlyReport? hourly,
    required EquipmentReport? equipment,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    // Load all fonts in parallel — requires internet on first call,
    // cached afterwards. Works on web (Chrome) and mobile.
    final results = await Future.wait([
      PdfGoogleFonts.nunitoSansRegular(),
      PdfGoogleFonts.nunitoSansBold(),
      PdfGoogleFonts.notoNaskhArabicRegular(),
      PdfGoogleFonts.notoSansSymbolsRegular(),
    ]);

    final fonts = _Fonts(
      regular: results[0],
      bold: results[1],
      arabic: results[2],
      emoji: results[3],
    );

    final dispFmt = DateFormat('MMM d, yyyy');
    final rangeLabel =
        '${dispFmt.format(dateFrom)} to ${dispFmt.format(dateTo)}';

    final pdf = pw.Document(title: 'Football Club Report', author: 'Owner App');

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          buildBackground:
              (_) => pw.FullPage(
                ignoreMargins: true,
                child: pw.Container(color: _kBg),
              ),
        ),
        build:
            (ctx) => [
              _buildCover(rangeLabel, fonts),
              pw.SizedBox(height: 24),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 32),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (revenue != null) ...[
                      _buildRevenueSection(revenue, fonts),
                      pw.SizedBox(height: 20),
                    ],
                    if (bookings != null) ...[
                      _buildBookingsSection(bookings, fonts),
                      pw.SizedBox(height: 20),
                    ],
                    if (hourly != null) ...[
                      _buildHourlySection(hourly, fonts),
                      pw.SizedBox(height: 20),
                    ],
                    if (equipment != null)
                      _buildEquipmentSection(equipment, fonts),
                    pw.SizedBox(height: 32),
                    _buildFooter(fonts),
                  ],
                ),
              ),
            ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          'football_report_${DateFormat('yyyy_MM_dd').format(DateTime.now())}.pdf',
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // COVER
  // ═══════════════════════════════════════════════════════════════════════════

  static pw.Widget _buildCover(String rangeLabel, _Fonts f) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.fromLTRB(32, 36, 32, 28),
      decoration: const pw.BoxDecoration(
        color: _kCard,
        border: pw.Border(bottom: pw.BorderSide(color: _kBorder, width: 1)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          // Icon badge — plain text, no emoji
          pw.Container(
            width: 56,
            height: 56,
            decoration: pw.BoxDecoration(
              gradient: const pw.LinearGradient(
                colors: [_kCyan, _kGreen],
                begin: pw.Alignment.topLeft,
                end: pw.Alignment.bottomRight,
              ),
              borderRadius: pw.BorderRadius.circular(16),
            ),
            child: pw.Center(
              child: pw.Text(
                'FC',
                style: f.base(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: _kBg,
                ),
              ),
            ),
          ),
          pw.SizedBox(width: 20),

          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'ANALYTICS REPORT',
                  style: f.base(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    color: _kWhite,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(rangeLabel, style: f.accent(_kCyan, fontSize: 11)),
              ],
            ),
          ),

          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              _badge('GENERATED', _kGreen, f),
              pw.SizedBox(height: 4),
              pw.Text(
                DateFormat('dd MMM yyyy').format(DateTime.now()),
                style: f.dim(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SECTION 1 — REVENUE
  // ═══════════════════════════════════════════════════════════════════════════

  static pw.Widget _buildRevenueSection(RevenueReport r, _Fonts f) {
    final total = r.grandTotal == 0 ? 1.0 : r.grandTotal;
    final compPct = r.completed.total / total;
    final pendPct = r.pendingPay.total / total;

    return _section(
      letter: '\$',
      title: 'REVENUE',
      accentColor: _kGreen,
      f: f,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _heroBox('\$${_fmt(r.grandTotal)}', 'GRAND TOTAL', _kGreen, f),
          pw.SizedBox(height: 14),
          pw.Row(
            children: [
              pw.Expanded(
                child: _statBox(
                  label: 'COMPLETED',
                  value: '\$${_fmt(r.completed.total)}',
                  sub:
                      'Owner: \$${_fmt(r.completed.owner)}  Player: \$${_fmt(r.completed.player)}',
                  color: _kGreen,
                  f: f,
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: _statBox(
                  label: 'PENDING PAYMENT',
                  value: '\$${_fmt(r.pendingPay.total)}',
                  sub: 'Owner: \$${_fmt(r.pendingPay.owner)}',
                  color: _kOrange,
                  f: f,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          _labelText('REVENUE DISTRIBUTION', f),
          pw.SizedBox(height: 6),
          _barRow(compPct, pendPct),
          pw.SizedBox(height: 6),
          pw.Row(
            children: [
              _dot(_kGreen),
              pw.SizedBox(width: 4),
              pw.Text(
                'Completed ${(compPct * 100).toStringAsFixed(1)}%',
                style: f.dim(),
              ),
              pw.SizedBox(width: 16),
              _dot(_kOrange),
              pw.SizedBox(width: 4),
              pw.Text(
                'Pending ${(pendPct * 100).toStringAsFixed(1)}%',
                style: f.dim(),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          _labelText('BREAKDOWN', f),
          pw.SizedBox(height: 8),
          _table(
            headers: ['Category', 'Owner', 'Player', 'Total'],
            rows: [
              [
                'Completed',
                '\$${_fmt(r.completed.owner)}',
                '\$${_fmt(r.completed.player)}',
                '\$${_fmt(r.completed.total)}',
              ],
              [
                'Pending Pay',
                '\$${_fmt(r.pendingPay.owner)}',
                '\$${_fmt(r.pendingPay.player)}',
                '\$${_fmt(r.pendingPay.total)}',
              ],
              ['Grand Total', '-', '-', '\$${_fmt(r.grandTotal)}'],
            ],
            accentColor: _kGreen,
            isLastBold: true,
            f: f,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SECTION 2 — BOOKINGS
  // ═══════════════════════════════════════════════════════════════════════════

  static pw.Widget _buildBookingsSection(BookingsReport b, _Fonts f) {
    final total = b.grandTotal == 0 ? 1 : b.grandTotal;

    return _section(
      letter: '#',
      title: 'BOOKINGS',
      accentColor: _kCyan,
      f: f,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _heroBox('${b.grandTotal}', 'TOTAL BOOKINGS', _kCyan, f),
          pw.SizedBox(height: 14),
          pw.Row(
            children: [
              pw.Expanded(
                child: _statBox(
                  label: 'COMPLETED',
                  value: '${b.completed.total}',
                  color: _kGreen,
                  sub:
                      '${(b.completed.total / total * 100).toStringAsFixed(0)}%',
                  f: f,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _statBox(
                  label: 'CANCELED',
                  value: '${b.canceled.total}',
                  color: _kRed,
                  sub:
                      '${(b.canceled.total / total * 100).toStringAsFixed(0)}%',
                  f: f,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _statBox(
                  label: 'PENDING',
                  value: '${b.pendingPay.total}',
                  color: _kOrange,
                  sub:
                      '${(b.pendingPay.total / total * 100).toStringAsFixed(0)}%',
                  f: f,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _statBox(
                  label: 'NO SHOW',
                  value: '${b.other.noShow}',
                  color: _kPurple,
                  sub: '${(b.other.noShow / total * 100).toStringAsFixed(0)}%',
                  f: f,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          _labelText('STATUS DISTRIBUTION', f),
          pw.SizedBox(height: 8),
          _statusBar('Completed', b.completed.total / total, _kGreen, f),
          pw.SizedBox(height: 6),
          _statusBar('Canceled', b.canceled.total / total, _kRed, f),
          pw.SizedBox(height: 6),
          _statusBar('Pending Pay', b.pendingPay.total / total, _kOrange, f),
          if (b.other.noShow > 0) ...[
            pw.SizedBox(height: 6),
            _statusBar('No Show', b.other.noShow / total, _kPurple, f),
          ],
          pw.SizedBox(height: 16),
          _labelText('OWNER vs PLAYER BREAKDOWN', f),
          pw.SizedBox(height: 8),
          _table(
            headers: ['Status', 'Owner', 'Player', 'Total'],
            rows: [
              [
                'Completed',
                '${b.completed.owner}',
                '${b.completed.player}',
                '${b.completed.total}',
              ],
              [
                'Canceled',
                '${b.canceled.fromCompletedOwner + b.canceled.fromPendingPayOwner}',
                '${b.canceled.fromCompletedPlayer + b.canceled.fromPendingPayPlayer}',
                '${b.canceled.total}',
              ],
              [
                'Pending Pay',
                '${b.pendingPay.owner}',
                '${b.pendingPay.player}',
                '${b.pendingPay.total}',
              ],
              ['No Show', '-', '${b.other.noShow}', '${b.other.noShow}'],
              [
                'TOTAL',
                '${b.completed.owner + b.pendingPay.owner}',
                '${b.completed.player + b.pendingPay.player}',
                '${b.grandTotal}',
              ],
            ],
            accentColor: _kCyan,
            isLastBold: true,
            f: f,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SECTION 3 — HOURLY
  // ═══════════════════════════════════════════════════════════════════════════

  static pw.Widget _buildHourlySection(HourlyReport h, _Fonts f) {
    final active = h.byHour.where((s) => s.totalBookedMinutes > 0).toList();
    final maxMin =
        active.isEmpty
            ? 1
            : active
                .map((s) => s.totalBookedMinutes)
                .reduce((a, b) => a > b ? a : b);

    final sorted = [...h.byHour]
      ..sort((a, b) => b.totalBookedMinutes.compareTo(a.totalBookedMinutes));
    final top5 = sorted.take(5).toList();

    return _section(
      letter: 'HR',
      title: 'PEAK HOURS',
      accentColor: _kOrange,
      f: f,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                child: _statBox(
                  label: 'PEAK HOUR',
                  value: '${h.peakHour.toString().padLeft(2, '0')}:00',
                  sub: 'busiest slot',
                  color: _kOrange,
                  f: f,
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: _statBox(
                  label: 'DAYS IN RANGE',
                  value: '${h.daysInRange}',
                  sub: 'data points',
                  color: _kCyan,
                  f: f,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          _labelText('BOOKINGS BY HOUR (MINUTES BOOKED)', f),
          pw.SizedBox(height: 8),

          // 24-hour mini bar chart
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: List.generate(24, (i) {
              final mins =
                  h.byHour
                      .firstWhere(
                        (s) => s.hour == i,
                        orElse:
                            () => HourlySlot(
                              hour: i,
                              label: '',
                              totalBookedMinutes: 0,
                              utilisationPct: 0,
                              byPitch: [],
                            ),
                      )
                      .totalBookedMinutes;
              final barH =
                  maxMin == 0
                      ? 2.0
                      : (mins / maxMin * 40).clamp(2, 40).toDouble();
              final isPeak = i == h.peakHour;
              final barColor =
                  isPeak ? _kOrange : (mins > 0 ? _kCyan : _kBorder);
              return pw.Expanded(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Container(height: barH, color: barColor),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      i % 3 == 0 ? i.toString().padLeft(2, '0') : '',
                      style: pw.TextStyle(
                        font: f.regular,
                        fontSize: 6,
                        color: isPeak ? _kOrange : _kDim,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          pw.SizedBox(height: 4),
          pw.Row(
            children: [
              _dot(_kOrange),
              pw.SizedBox(width: 4),
              pw.Text('Peak hour', style: f.dim(fontSize: 9)),
              pw.SizedBox(width: 12),
              _dot(_kCyan),
              pw.SizedBox(width: 4),
              pw.Text('Active', style: f.dim(fontSize: 9)),
              pw.SizedBox(width: 12),
              _dot(_kBorder),
              pw.SizedBox(width: 4),
              pw.Text('No bookings', style: f.dim(fontSize: 9)),
            ],
          ),
          pw.SizedBox(height: 16),
          _labelText('TOP 5 BUSIEST HOURS', f),
          pw.SizedBox(height: 8),
          _table(
            headers: ['Rank', 'Hour', 'Minutes Booked', 'Utilisation'],
            rows:
                top5.asMap().entries.map((e) {
                  final slot = e.value;
                  final util =
                      h.availableMinutesPerHourPerPitch == 0
                          ? '-'
                          : '${(slot.totalBookedMinutes / h.availableMinutesPerHourPerPitch * 100).toStringAsFixed(1)}%';
                  return [
                    '#${e.key + 1}',
                    '${slot.hour.toString().padLeft(2, '0')}:00',
                    '${slot.totalBookedMinutes} min',
                    util,
                  ];
                }).toList(),
            accentColor: _kOrange,
            f: f,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SECTION 4 — EQUIPMENT
  // ═══════════════════════════════════════════════════════════════════════════

  static pw.Widget _buildEquipmentSection(EquipmentReport e, _Fonts f) {
    final maxRev =
        e.byEquipment.isEmpty
            ? 1.0
            : e.byEquipment
                .map((i) => i.revenueTotal)
                .reduce((a, b) => a > b ? a : b);
    final maxRevSafe = maxRev == 0 ? 1.0 : maxRev;

    return _section(
      letter: 'EQ',
      title: 'EQUIPMENT',
      accentColor: _kPurple,
      f: f,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                child: _statBox(
                  label: 'TOTAL QTY',
                  value: '${e.totals.quantityTotal}',
                  color: _kOrange,
                  f: f,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _statBox(
                  label: 'BY OWNER',
                  value: '${e.totals.quantityByOwner}',
                  color: _kCyan,
                  f: f,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _statBox(
                  label: 'BY PLAYER',
                  value: '${e.totals.quantityByPlayer}',
                  color: _kPurple,
                  f: f,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              pw.Expanded(
                child: _statBox(
                  label: 'TOTAL REVENUE',
                  value: '\$${_fmt(e.totals.revenueTotal)}',
                  color: _kGreen,
                  f: f,
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: _statBox(
                  label: 'OWNER REVENUE',
                  value: '\$${_fmt(e.totals.revenueByOwner)}',
                  color: _kCyan,
                  f: f,
                ),
              ),
            ],
          ),

          if (e.byEquipment.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            _labelText('BY EQUIPMENT - REVENUE BARS', f),
            pw.SizedBox(height: 10),
            ...e.byEquipment.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              final pct = item.revenueTotal / maxRevSafe;
              final colors = [_kCyan, _kOrange, _kPurple, _kGreen, _kRed];
              final c = colors[idx % colors.length];
              final name =
                  item.equipmentName.isNotEmpty
                      ? item.equipmentName
                      : 'Equipment ${idx + 1}';
              return pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          name,
                          style: f.base(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Row(
                          children: [
                            pw.Text(
                              'qty: ${item.quantityTotal}',
                              style: f.dim(fontSize: 10),
                            ),
                            pw.SizedBox(width: 12),
                            pw.Text(
                              '\$${_fmt(item.revenueTotal)}',
                              style: f.accent(
                                c,
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Container(
                      height: 8,
                      decoration: const pw.BoxDecoration(
                        color: _kBorder,
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(4),
                        ),
                      ),
                      child: pw.Row(
                        children: [
                          pw.Expanded(
                            flex: (pct.clamp(0.0, 1.0) * 1000).round().clamp(
                              1,
                              1000,
                            ),
                            child: pw.Container(
                              height: 8,
                              decoration: pw.BoxDecoration(
                                gradient: pw.LinearGradient(
                                  colors: [c, _kGreen],
                                ),
                              ),
                            ),
                          ),
                          pw.Expanded(
                            flex: ((1 - pct.clamp(0.0, 1.0)) * 1000)
                                .round()
                                .clamp(1, 1000),
                            child: pw.SizedBox(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 16),
            _labelText('EQUIPMENT DETAIL TABLE', f),
            pw.SizedBox(height: 8),
            _table(
              headers: [
                'Equipment',
                'Qty Owner',
                'Qty Player',
                'Total Qty',
                'Revenue',
              ],
              rows:
                  e.byEquipment.map((item) {
                    final name =
                        item.equipmentName.isNotEmpty
                            ? item.equipmentName
                            : (item.clubEquipmentId.length > 8
                                ? '${item.clubEquipmentId.substring(0, 8)}...'
                                : item.clubEquipmentId);
                    return [
                      name,
                      '${item.quantityByOwner}',
                      '${item.quantityByPlayer}',
                      '${item.quantityTotal}',
                      '\$${_fmt(item.revenueTotal)}',
                    ];
                  }).toList(),
              accentColor: _kPurple,
              f: f,
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // FOOTER
  // ═══════════════════════════════════════════════════════════════════════════

  static pw.Widget _buildFooter(_Fonts f) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 14),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _kBorder)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Football Owner - Management App', style: f.dim(fontSize: 9)),
          pw.Text(
            'Generated ${DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now())}',
            style: f.dim(fontSize: 9),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SHARED PRIMITIVES
  // ═══════════════════════════════════════════════════════════════════════════

  static pw.Widget _section({
    required String letter,
    required String title,
    required PdfColor accentColor,
    required pw.Widget child,
    required _Fonts f,
  }) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 4),
      decoration: pw.BoxDecoration(
        color: _kCard,
        borderRadius: pw.BorderRadius.circular(14),
        border: pw.Border.all(color: _kBorder),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Header bar — borderRadius only works with uniform Border,
          // so we draw the accent bottom line as a separate Container child.
          pw.Container(
            decoration: pw.BoxDecoration(
              color: _kCard2,
              borderRadius: const pw.BorderRadius.only(
                topLeft: pw.Radius.circular(14),
                topRight: pw.Radius.circular(14),
              ),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: pw.Row(
                    children: [
                      pw.Container(
                        width: 28,
                        height: 28,
                        decoration: pw.BoxDecoration(
                          color: PdfColor(
                            accentColor.red,
                            accentColor.green,
                            accentColor.blue,
                            0.15,
                          ),
                          borderRadius: pw.BorderRadius.circular(8),
                        ),
                        child: pw.Center(
                          child: pw.Text(
                            letter,
                            style: f.base(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 10),
                      pw.Text(
                        title,
                        style: f.base(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: _kWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                // Accent bottom line drawn as a plain Container — no borderRadius conflict
                pw.Container(height: 2, color: accentColor),
              ],
            ),
          ),
          pw.Padding(padding: const pw.EdgeInsets.all(18), child: child),
        ],
      ),
    );
  }

  static pw.Widget _heroBox(
    String value,
    String label,
    PdfColor color,
    _Fonts f,
  ) {
    // pdf package: gradient + border + borderRadius together crash.
    // Workaround: outer Container has border+borderRadius, inner has gradient.
    return pw.Container(
      width: double.infinity,
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(
          color: PdfColor(color.red, color.green, color.blue, 0.3),
        ),
      ),
      child: pw.ClipRRect(
        horizontalRadius: 10,
        verticalRadius: 10,
        child: pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 14),
          decoration: pw.BoxDecoration(
            gradient: pw.LinearGradient(
              colors: [
                PdfColor(color.red, color.green, color.blue, 0.15),
                PdfColor(color.red, color.green, color.blue, 0.05),
              ],
            ),
          ),
          child: pw.Column(
            children: [
              pw.Text(label, style: f.dim(fontSize: 9)),
              pw.SizedBox(height: 4),
              pw.Text(
                value,
                style: f.base(
                  fontSize: 36,
                  fontWeight: pw.FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static pw.Widget _statBox({
    required String label,
    required String value,
    required PdfColor color,
    required _Fonts f,
    String sub = '',
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColor(color.red, color.green, color.blue, 0.08),
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(
          color: PdfColor(color.red, color.green, color.blue, 0.25),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: f.accent(color, fontSize: 8, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            value,
            style: f.base(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          if (sub.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            pw.Text(sub, style: f.dim(fontSize: 8)),
          ],
        ],
      ),
    );
  }

  static pw.Widget _barRow(double pct1, double pct2) {
    return pw.Container(
      height: 10,
      decoration: const pw.BoxDecoration(
        color: _kBorder,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Row(
        children: [
          if (pct1 > 0)
            pw.Expanded(
              flex: (pct1 * 1000).round().clamp(1, 1000),
              child: pw.Container(height: 10, color: _kGreen),
            ),
          if (pct2 > 0)
            pw.Expanded(
              flex: (pct2 * 1000).round().clamp(1, 1000),
              child: pw.Container(height: 10, color: _kOrange),
            ),
          pw.Expanded(
            flex: ((1 - pct1 - pct2).clamp(0, 1) * 1000).round().clamp(1, 1000),
            child: pw.SizedBox(),
          ),
        ],
      ),
    );
  }

  static pw.Widget _statusBar(
    String label,
    double pct,
    PdfColor color,
    _Fonts f,
  ) {
    return pw.Row(
      children: [
        pw.SizedBox(
          width: 90,
          child: pw.Text(label, style: f.dim(fontSize: 10)),
        ),
        pw.Expanded(
          child: pw.Container(
            height: 10,
            decoration: const pw.BoxDecoration(
              color: _kBorder,
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(5)),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  flex: (pct.clamp(0.0, 1.0) * 1000).round().clamp(1, 1000),
                  child: pw.Container(
                    height: 10,
                    decoration: pw.BoxDecoration(
                      color: color,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(5),
                      ),
                    ),
                  ),
                ),
                pw.Expanded(
                  flex: ((1 - pct.clamp(0.0, 1.0)) * 1000).round().clamp(
                    1,
                    1000,
                  ),
                  child: pw.SizedBox(),
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 8),
        pw.SizedBox(
          width: 36,
          child: pw.Text(
            '${(pct * 100).toStringAsFixed(0)}%',
            textAlign: pw.TextAlign.right,
            style: f.accent(
              color,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
    required PdfColor accentColor,
    required _Fonts f,
    bool isLastBold = false,
  }) {
    return pw.Table(
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: _kBorder, width: 0.5),
        verticalInside: pw.BorderSide(color: _kBorder, width: 0.5),
        top: pw.BorderSide(color: accentColor, width: 1.5),
        bottom: pw.BorderSide(color: _kBorder, width: 0.5),
        left: pw.BorderSide(color: _kBorder, width: 0.5),
        right: pw.BorderSide(color: _kBorder, width: 0.5),
      ),
      children: [
        // Header
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: PdfColor(
              accentColor.red,
              accentColor.green,
              accentColor.blue,
              0.12,
            ),
          ),
          children:
              headers
                  .map(
                    (h) => pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      child: pw.Text(
                        h,
                        style: f.accent(
                          accentColor,
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                  .toList(),
        ),
        // Rows
        ...rows.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          final isLast = isLastBold && i == rows.length - 1;
          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color:
                  isLast
                      ? PdfColor(
                        accentColor.red,
                        accentColor.green,
                        accentColor.blue,
                        0.06,
                      )
                      : (i % 2 == 0 ? _kCard : _kCard2),
            ),
            children:
                row
                    .map(
                      (cell) => pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: pw.Text(
                          cell,
                          style: f.base(
                            fontSize: 10,
                            color: isLast ? _kWhite : PdfColor(1, 1, 1, 0.75),
                            fontWeight:
                                isLast
                                    ? pw.FontWeight.bold
                                    : pw.FontWeight.normal,
                          ),
                        ),
                      ),
                    )
                    .toList(),
          );
        }),
      ],
    );
  }

  static pw.Widget _badge(String text, PdfColor color, _Fonts f) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: pw.BoxDecoration(
        color: PdfColor(color.red, color.green, color.blue, 0.15),
        borderRadius: pw.BorderRadius.circular(4),
        border: pw.Border.all(
          color: PdfColor(color.red, color.green, color.blue, 0.4),
        ),
      ),
      child: pw.Text(
        text,
        style: f.accent(color, fontSize: 8, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _labelText(String text, _Fonts f) =>
      pw.Text(text, style: f.dim(fontSize: 9));

  static pw.Widget _dot(PdfColor color) => pw.Container(
    width: 8,
    height: 8,
    decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle),
  );

  static String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(2);
  }
}
