import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../controller/club_controller.dart';
import '../model/club_model.dart';

const _cyan = Color(0xFF00D9FF);
const _green = Color(0xFF00FF88);
const _orange = Color(0xFFFF9F43);
const _space = Color(0xFF050508);
const _card = Color(0xFF0D0D18);

class ClubPage extends StatefulWidget {
  const ClubPage({super.key});

  @override
  State<ClubPage> createState() => _ClubPageState();
}

class _ClubPageState extends State<ClubPage>
    with SingleTickerProviderStateMixin {
  final ClubController controller = Get.put(ClubController());
  late AnimationController _breathingController;
  Worker? _clubWorker;

  bool isEditing = false;
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController openTimeCtrl = TextEditingController();
  final TextEditingController closeTimeCtrl = TextEditingController();
  Map<String, bool> workingDays = {};
  bool flexibleReservation = false;
  bool isActive = false;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    if (controller.club.value != null) _syncValues(controller.club.value!);

    _clubWorker = ever(controller.club, (club) {
      if (club != null && mounted) _syncValues(club);
    });
  }

  void _syncValues(ClubModel club) {
    addressCtrl.text = club.address;
    openTimeCtrl.text = club.openTime;
    closeTimeCtrl.text = club.closeTime;
    workingDays = Map<String, bool>.from(club.workingDays);
    flexibleReservation = club.flexibleReservation;
    isActive = club.isActive;
    if (!isEditing) setState(() {});
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _clubWorker?.dispose();
    addressCtrl.dispose();
    openTimeCtrl.dispose();
    closeTimeCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    await controller.updateClub(
      address: addressCtrl.text,
      openTime: openTimeCtrl.text,
      closeTime: closeTimeCtrl.text,
      workingDays: workingDays,
      flexibleReservation: flexibleReservation,
      isActive: isActive,
    );
    if (controller.error.isEmpty) setState(() => isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: _space,
      ),
    );

    return Scaffold(
      backgroundColor: _space,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _buildAtmosphere(),
          SafeArea(
            child: Obx(() {
              if (controller.isLoading.value && controller.club.value == null) {
                return _buildLoadingState();
              }
              final club = controller.club.value;
              if (club == null) return _buildErrorState();

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Hero banner logo ──────────────────────────────────
                    _buildLogoBanner(club),
                    const SizedBox(height: 24),

                    // ── Club identity ─────────────────────────────────────
                    _buildIdentityCard(club),
                    const SizedBox(height: 20),

                    // ── Address ───────────────────────────────────────────
                    _buildAddressCard(club),
                    const SizedBox(height: 20),

                    // ── Map ───────────────────────────────────────────────
                    _buildMapCard(club),
                    const SizedBox(height: 20),

                    // ── Hours ─────────────────────────────────────────────
                    _buildHoursCard(club),
                    const SizedBox(height: 20),

                    // ── Working days ──────────────────────────────────────
                    _buildWorkingDaysCard(),
                    const SizedBox(height: 20),

                    // ── Flexible reservation ──────────────────────────────
                    _buildFlexibleCard(),
                    const SizedBox(height: 20),

                    // ── Active status ─────────────────────────────────────
                    _buildActiveStatusCard(),

                    if (club.description.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _buildDescriptionCard(club.description),
                    ],

                    if (isEditing) ...[
                      const SizedBox(height: 28),
                      _buildSaveButton(),
                    ],

                    const SizedBox(height: 40),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF0A0A12),
      elevation: 0,
      automaticallyImplyLeading: false,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: Colors.white.withOpacity(0.07)),
      ),
      title: Text(
        'club_management'.tr,
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      centerTitle: true,
      actions: [
        Obx(() {
          if (controller.club.value == null) return const SizedBox();
          return TextButton(
            onPressed:
                () => setState(() {
                  if (isEditing) _syncValues(controller.club.value!);
                  isEditing = !isEditing;
                }),
            child: Text(
              isEditing ? 'cancel'.tr : 'edit'.tr,
              style: const TextStyle(
                color: _cyan,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          );
        }),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Atmosphere ─────────────────────────────────────────────────────────────

  Widget _buildAtmosphere() {
    return AnimatedBuilder(
      animation: _breathingController,
      builder:
          (_, __) => Stack(
            children: [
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
                        _cyan.withOpacity(
                          0.14 + _breathingController.value * 0.05,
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
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _green.withOpacity(
                          0.10 + _breathingController.value * 0.04,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  // ── Loading / Error ────────────────────────────────────────────────────────

  Widget _buildLoadingState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _green.withOpacity(0.3), width: 2),
          ),
          child: const Center(
            child: CircularProgressIndicator(color: _green, strokeWidth: 3),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'LOADING CLUB DATA',
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
      ],
    ),
  );

  Widget _buildErrorState() => Center(
    child: Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
          const SizedBox(height: 16),
          const Text(
            'CONNECTION ERROR',
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            controller.error.value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: controller.fetchClub,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.withOpacity(0.2),
              foregroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.red.withOpacity(0.5)),
              ),
            ),
            child: const Text('RETRY'),
          ),
        ],
      ),
    ),
  );

  // ── HERO BANNER LOGO ───────────────────────────────────────────────────────
  // Rectangular aspect ratio — like a stadium banner

  Widget _buildLogoBanner(ClubModel club) {
    return AnimatedBuilder(
      animation: _breathingController,
      builder:
          (_, __) => Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _green.withOpacity(
                    0.15 + _breathingController.value * 0.12,
                  ),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Image.network(
                club.logo,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => Container(
                      color: _card,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.stadium_outlined,
                            color: Colors.white.withOpacity(0.15),
                            size: 48,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            club.name,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
              ),
            ),
          ),
    );
  }

  // ── Identity Card ──────────────────────────────────────────────────────────

  Widget _buildIdentityCard(ClubModel club) => _solidCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors:
                        isActive
                            ? [_cyan, _green]
                            : [
                              const Color(0xFFFF4444),
                              const Color(0xFFFF8800),
                            ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'active'.tr : 'inactive'.tr,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                club.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              if (club.id.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  // 'ID: ${club.id.substring(0, club.id.length > 8 ? 8 : club.id.length).toUpperCase()}...',
                  '${'club_id'.tr}: ${club.id.substring(0, club.id.length > 8 ? 8 : club.id.length).toUpperCase()}...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.25),
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  // ── Address Card ───────────────────────────────────────────────────────────

  Widget _buildAddressCard(ClubModel club) => _solidCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.location_on_outlined, 'address'.tr, _orange),
        const SizedBox(height: 16),
        isEditing
            ? _buildEditField(
              ctrl: addressCtrl,
              hint: 'address_hint'.tr,
              icon: Icons.edit_location_alt_outlined,
              color: _orange,
            )
            : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: _orange,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      club.address.isNotEmpty ? club.address : 'no_address'.tr,
                      style: TextStyle(
                        color:
                            club.address.isNotEmpty
                                ? Colors.white
                                : Colors.white.withOpacity(0.3),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
      ],
    ),
  );

  // ── Map Card ───────────────────────────────────────────────────────────────
  // Uses flutter_map + OpenStreetMap — completely free, no API key needed.

  // Widget _buildMapCard(ClubModel club) {
  //   final lat = double.tryParse(club.latitude) ?? 0.0;
  //   final lng = double.tryParse(club.longitude) ?? 0.0;
  //   final hasValidCoords = lat != 0.0 && lng != 0.0;
  //   print('LAT: $lat, LNG: $lng');
  //   return _solidCard(
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,

  //       children: [
  //         _sectionHeader(Icons.map_outlined, 'LOCATION', _cyan),
  //         const SizedBox(height: 16),

  //         if (!hasValidCoords)
  //           Container(
  //             height: 120,
  //             decoration: BoxDecoration(
  //               color: Colors.white.withOpacity(0.04),
  //               borderRadius: BorderRadius.circular(16),
  //               border: Border.all(color: Colors.white.withOpacity(0.07)),
  //             ),
  //             child: Center(
  //               child: Column(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Icon(
  //                     Icons.location_off_outlined,
  //                     color: Colors.white.withOpacity(0.2),
  //                     size: 32,
  //                   ),
  //                   const SizedBox(height: 8),
  //                   Text(
  //                     'Location coordinates not set',
  //                     style: TextStyle(
  //                       color: Colors.white.withOpacity(0.3),
  //                       fontSize: 13,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           )
  //         else
  //           // Map container
  //           ClipRRect(
  //             borderRadius: BorderRadius.circular(16),
  //             child: SizedBox(
  //               height: 200,
  //               child: FlutterMap(
  //                 options: MapOptions(
  //                   initialCenter: LatLng(lat, lng),
  //                   initialZoom: 15,
  //                   // Disable all interaction for a clean static preview
  //                   interactionOptions: const InteractionOptions(
  //                     flags: InteractiveFlag.none,
  //                   ),
  //                 ),
  //                 children: [
  //                   // OpenStreetMap tiles — free, no API key
  //                   TileLayer(
  //                     urlTemplate:
  //                         'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  //                     userAgentPackageName: 'com.football_owner.app',
  //                     tileBuilder: (context, tileWidget, tile) {
  //                       // Dark tint overlay to match app theme
  //                       return ColorFiltered(
  //                         colorFilter: const ColorFilter.matrix([
  //                           0.3,
  //                           0,
  //                           0,
  //                           0,
  //                           0,
  //                           0,
  //                           0.4,
  //                           0,
  //                           0,
  //                           0,
  //                           0,
  //                           0,
  //                           0.3,
  //                           0,
  //                           0,
  //                           0,
  //                           0,
  //                           0,
  //                           1,
  //                           0,
  //                         ]),
  //                         child: tileWidget,
  //                       );
  //                     },
  //                   ),
  //                   // Club location marker
  //                   MarkerLayer(
  //                     markers: [
  //                       Marker(
  //                         point: LatLng(lat, lng),
  //                         width: 48,
  //                         height: 48,
  //                         child: Column(
  //                           children: [
  //                             Container(
  //                               width: 32,
  //                               height: 32,
  //                               decoration: BoxDecoration(
  //                                 color: _cyan,
  //                                 shape: BoxShape.circle,
  //                                 boxShadow: [
  //                                   BoxShadow(
  //                                     color: _cyan.withOpacity(0.6),
  //                                     blurRadius: 12,
  //                                     spreadRadius: 2,
  //                                   ),
  //                                 ],
  //                               ),
  //                               child: const Icon(
  //                                 Icons.sports_soccer_rounded,
  //                                 color: _space,
  //                                 size: 18,
  //                               ),
  //                             ),
  //                             // Triangle pointer
  //                             Container(
  //                               width: 0,
  //                               height: 0,
  //                               decoration: const BoxDecoration(
  //                                 border: Border(
  //                                   left: BorderSide(
  //                                     color: Colors.transparent,
  //                                     width: 6,
  //                                   ),
  //                                   right: BorderSide(
  //                                     color: Colors.transparent,
  //                                     width: 6,
  //                                   ),
  //                                   top: BorderSide(color: _cyan, width: 10),
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),

  //         if (hasValidCoords) ...[
  //           const SizedBox(height: 12),
  //           Row(
  //             children: [
  //               Icon(
  //                 Icons.gps_fixed,
  //                 color: Colors.white.withOpacity(0.3),
  //                 size: 13,
  //               ),
  //               const SizedBox(width: 6),
  //               Text(
  //                 '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
  //                 style: TextStyle(
  //                   color: Colors.white.withOpacity(0.3),
  //                   fontSize: 11,
  //                   fontFamily: 'monospace',
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ],
  //     ),
  //   );
  // }
  // ── Map Card ───────────────────────────────────────────────────────────────
  Widget _buildMapCard(ClubModel club) {
    final lat = double.tryParse(club.latitude) ?? 0.0;
    final lng = double.tryParse(club.longitude) ?? 0.0;
    final hasValidCoords = lat != 0.0 && lng != 0.0;

    print('🗺️ [MAP] Building Map Card...');
    print('🗺️ [MAP] Lat: $lat, Lng: $lng, Valid: $hasValidCoords');

    return _solidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.map_outlined, 'location'.tr, _cyan),
          const SizedBox(height: 16),
          if (!hasValidCoords)
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.07)),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      color: Colors.white.withOpacity(0.2),
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'coords_not_set'.tr,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            // Map container
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 250,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(lat, lng),
                    initialZoom: 15,
                    backgroundColor: _card,
                    // ✅ ENABLE ZOOM & PAN
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                  ),
                  children: [
                    // ✅ OpenStreetMap Tiles (Free)
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.football_owner.app',
                      maxZoom: 19,
                      minZoom: 1,
                      // ✅ Removed ColorFiltered - it breaks tile rendering
                      // ✅ Removed deprecated tileErrorBuilder & loadingTileBuilder
                    ),
                    // Club location marker
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(lat, lng),
                          width: 48,
                          height: 48,
                          child: Column(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _cyan,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: _cyan.withOpacity(0.6),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.sports_soccer_rounded,
                                  color: _space,
                                  size: 18,
                                ),
                              ),
                              Container(
                                width: 0,
                                height: 0,
                                decoration: const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: Colors.transparent,
                                      width: 6,
                                    ),
                                    right: BorderSide(
                                      color: Colors.transparent,
                                      width: 6,
                                    ),
                                    top: BorderSide(color: _cyan, width: 10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (hasValidCoords) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.gps_fixed,
                  color: Colors.white.withOpacity(0.3),
                  size: 13,
                ),
                const SizedBox(width: 6),
                Text(
                  '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── Hours Card ─────────────────────────────────────────────────────────────
  // Visual bar spans from open → close only. Labels show actual open/close times.

  Widget _buildHoursCard(ClubModel club) => _solidCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.access_time, 'operating_hours'.tr, _cyan),
        const SizedBox(height: 24),

        // Visual open → close bar
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left label = actual open time
                Row(
                  children: [
                    const Icon(Icons.wb_sunny_outlined, color: _cyan, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      club.openTime.substring(0, 5),
                      style: const TextStyle(
                        color: _cyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  'open'.tr,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.35),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                // Right label = actual close time
                Row(
                  children: [
                    Text(
                      club.closeTime.substring(0, 5),
                      style: const TextStyle(
                        color: _green,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.nights_stay_outlined,
                      color: _green,
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Full-width gradient bar representing the open window
            Container(
              height: 10,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_cyan, _green],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: _cyan.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: -2,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        isEditing
            ? Row(
              children: [
                Expanded(
                  child: _buildTimeField(
                    label: 'open'.tr,
                    controller: openTimeCtrl,
                    icon: Icons.wb_sunny_outlined,
                    color: _cyan,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTimeField(
                    label: 'close'.tr,
                    controller: closeTimeCtrl,
                    icon: Icons.nights_stay_outlined,
                    color: _green,
                  ),
                ),
              ],
            )
            : Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTimeDisplay(
                  'open'.tr,
                  club.openTime,
                  _cyan,
                  Icons.wb_sunny_outlined,
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: Colors.white.withOpacity(0.08),
                ),
                _buildTimeDisplay(
                  'close'.tr,
                  club.closeTime,
                  _green,
                  Icons.nights_stay_outlined,
                ),
              ],
            ),
      ],
    ),
  );

  Widget _buildTimeDisplay(
    String label,
    String time,
    Color color,
    IconData icon,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        label,
        style: TextStyle(
          color: Colors.white.withOpacity(0.35),
          fontSize: 10,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            time.substring(0, 5),
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildTimeField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required Color color,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Column(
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
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Working Days ───────────────────────────────────────────────────────────

  Widget _buildWorkingDaysCard() {
    // const dayKeys = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    const dayKeys = ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];

    return _solidCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.calendar_today, 'working_days'.tr, _green),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(7, (i) {
              final key = i.toString();
              final active = workingDays[key] ?? false;
              return GestureDetector(
                onTap:
                    isEditing
                        ? () => setState(() => workingDays[key] = !active)
                        : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    gradient:
                        active
                            ? const LinearGradient(colors: [_cyan, _green])
                            : null,
                    color: active ? null : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          active
                              ? Colors.transparent
                              : Colors.white.withOpacity(0.09),
                    ),
                    boxShadow:
                        active
                            ? [
                              BoxShadow(
                                color: _green.withOpacity(0.3),
                                blurRadius: 10,
                                spreadRadius: -2,
                              ),
                            ]
                            : [],
                  ),
                  child: Text(
                    dayKeys[i].tr,
                    style: TextStyle(
                      color: active ? _space : Colors.white.withOpacity(0.45),
                      fontWeight: active ? FontWeight.w900 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Toggles ────────────────────────────────────────────────────────────────

  Widget _buildFlexibleCard() => _solidCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'flexible_reservation'.tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'allow_custom_slots'.tr,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.38),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _buildToggle(
          flexibleReservation,
          _green,
          onTap:
              isEditing
                  ? () =>
                      setState(() => flexibleReservation = !flexibleReservation)
                  : null,
        ),
      ],
    ),
  );

  Widget _buildActiveStatusCard() => _solidCard(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'club_status'.tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isActive ? 'club_active_desc'.tr : 'club_inactive_desc'.tr,
                style: TextStyle(
                  color:
                      isActive
                          ? _green.withOpacity(0.7)
                          : Colors.redAccent.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _buildToggle(
          isActive,
          _green,
          inactiveColor: Colors.redAccent.withOpacity(0.25),
          onTap: isEditing ? () => setState(() => isActive = !isActive) : null,
        ),
      ],
    ),
  );

  // ── Description ────────────────────────────────────────────────────────────

  Widget _buildDescriptionCard(String description) => _solidCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(Icons.info_outline, 'about'.tr, Colors.white70),
        const SizedBox(height: 16),
        Text(
          description,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ],
    ),
  );

  // ── Save Button ────────────────────────────────────────────────────────────

  Widget _buildSaveButton() => Obx(
    () => GestureDetector(
      onTap: controller.isUpdating.value ? null : _saveChanges,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient:
              controller.isUpdating.value
                  ? null
                  : const LinearGradient(colors: [_cyan, _green]),
          color:
              controller.isUpdating.value
                  ? Colors.white.withOpacity(0.05)
                  : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow:
              controller.isUpdating.value
                  ? []
                  : [
                    BoxShadow(
                      color: _green.withOpacity(0.35),
                      blurRadius: 20,
                      spreadRadius: -5,
                      offset: const Offset(0, 10),
                    ),
                  ],
        ),
        child: Center(
          child:
              controller.isUpdating.value
                  ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save_rounded, color: _space),
                      SizedBox(width: 8),
                      Text(
                        'save_changes'.tr,
                        style: TextStyle(
                          color: _space,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    ),
  );

  // ── Shared helpers ─────────────────────────────────────────────────────────

  Widget _solidCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white.withOpacity(0.07)),
    ),
    child: child,
  );

  Widget _sectionHeader(IconData icon, String label, Color color) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.13),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      const SizedBox(width: 12),
      Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    ],
  );

  Widget _buildEditField({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    required Color color,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.04),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.35)),
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: ctrl,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: hint,
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildToggle(
    bool value,
    Color activeColor, {
    Color? inactiveColor,
    VoidCallback? onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: 54,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color:
            value
                ? activeColor
                : (inactiveColor ?? Colors.white.withOpacity(0.10)),
        boxShadow:
            value
                ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.4),
                    blurRadius: 10,
                  ),
                ]
                : [],
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 280),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
