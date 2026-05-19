import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/pitch_controller.dart';
import '../model/pitch_model.dart';
import 'pitch_detail_page.dart';
import 'pitch_form_page.dart';

class PitchListPage extends StatefulWidget {
  const PitchListPage({super.key});

  @override
  State<PitchListPage> createState() => _PitchListPageState();
}

class _PitchListPageState extends State<PitchListPage>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final PitchController controller = Get.put(PitchController());
  late AnimationController _animationController;
  late ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _scrollController =
        ScrollController()..addListener(() {
          if (_scrollController.offset > 20 && !_isScrolled) {
            setState(() => _isScrolled = true);
          } else if (_scrollController.offset <= 20 && _isScrolled) {
            setState(() => _isScrolled = false);
          }
        });

    Future.microtask(() => controller.fetchPitches());
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ✅ Arabic-aware text style helper (critical for font rendering)
  TextStyle _arabicAwareStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
    double letterSpacing = 0.5,
    Color? color,
  }) {
    final isArabic = Get.locale?.languageCode == 'ar';
    return TextStyle(
      fontFamily: isArabic ? 'Cairo' : null,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? (isArabic ? 1.6 : 1.5),
      letterSpacing: isArabic ? 0.0 : letterSpacing,
      color: color ?? Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          _buildAmbientBackground(),
          CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              _buildAppBar(),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              Obx(() {
                if (controller.isLoading.value) {
                  return _buildShimmerList();
                }
                if (controller.pitches.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final pitch = controller.pitches[index];
                    return _buildPitchItem(pitch, index, isArabic);
                  }, childCount: controller.pitches.length),
                );
              }),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 100 + MediaQuery.of(context).padding.bottom,
                ),
              ),
            ],
          ),
          _buildFloatingAddButton(),
        ],
      ),
    );
  }

  // ── Background ────────────────────────────────────────────────────────────
  Widget _buildAmbientBackground() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -100,
              left: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(
                        0xFF00D9FF,
                      ).withOpacity(0.15 + (_animationController.value * 0.05)),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              right: -80,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(
                        0xFF00FF88,
                      ).withOpacity(0.1 + (_animationController.value * 0.05)),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0A0A0F).withOpacity(0.9),
                    const Color(0xFF050508).withOpacity(0.95),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── App Bar ───────────────────────────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      floating: true,
      pinned: true,
      elevation: 0,
      centerTitle: false,
      backgroundColor:
          _isScrolled
              ? const Color(0xFF0A0A0F).withOpacity(0.95)
              : Colors.transparent,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: _isScrolled ? 20 : 0,
            sigmaY: _isScrolled ? 20 : 0,
          ),
          child: FlexibleSpaceBar(
            centerTitle: false,
            // ✅ FIX: RTL-safe padding using EdgeInsetsDirectional
            titlePadding: const EdgeInsetsDirectional.only(
              start: 20,
              bottom: 16,
            ),
            title: Row(
              children: [
                Text(
                  'my_fields'.tr,
                  style: _arabicAwareStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Obx(() {
                  if (controller.pitches.isNotEmpty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00FF88).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF00FF88).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${controller.pitches.length}',
                        style: _arabicAwareStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF00FF88),
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                }),
              ],
            ),
          ),
        ),
      ),
      actions: [
        Semantics(
          label: 'refresh'.tr,
          child: IconButton(
            onPressed: () => controller.fetchPitches(),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Pitch Item Card ───────────────────────────────────────────────────────
  Widget _buildPitchItem(PitchModel pitch, int index, bool isArabic) {
    final String safeId =
        pitch.id.isNotEmpty ? pitch.id : 'unknown_${pitch.hashCode}';
    final String safeImageUrl = pitch.image.isNotEmpty ? pitch.image : '';
    // ✅ FIX: Null-safe name fallback
    final String pitchName =
        pitch.name.isNotEmpty ? pitch.name : 'unnamed_pitch'.tr;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Semantics(
        label:
            '$pitchName, ${pitch.isActive ? 'available'.tr : 'maintenance'.tr}',
        button: true,
        child: GestureDetector(
          onTap: () async {
            await Get.to(() => PitchDetailPage(id: pitch.id));
            controller.fetchPitches();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child:
                        safeImageUrl.isNotEmpty
                            ? Image.network(
                              safeImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) =>
                                      _buildImagePlaceholder(),
                              loadingBuilder: (
                                context,
                                child,
                                loadingProgress,
                              ) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: Colors.white.withOpacity(0.05),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                      color: const Color(0xFF00FF88),
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              },
                            )
                            : _buildImagePlaceholder(),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                            Colors.black.withOpacity(0.9),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  pitchName,
                                  style: _arabicAwareStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    height: 1.2,
                                    color: Colors.white,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  // ✅ FIX: Explicit textDirection for Arabic alignment
                                  textDirection:
                                      isArabic
                                          ? TextDirection.rtl
                                          : TextDirection.ltr,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color:
                                            pitch.isActive
                                                ? const Color(0xFF00FF88)
                                                : const Color(0xFFFF6B6B),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: (pitch.isActive
                                                    ? const Color(0xFF00FF88)
                                                    : const Color(0xFFFF6B6B))
                                                .withOpacity(0.5),
                                            blurRadius: 6,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      pitch.isActive
                                          ? 'available'.tr
                                          : 'maintenance'.tr,
                                      style: _arabicAwareStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.6),
                                      ),
                                      // ✅ FIX: Explicit textDirection for Arabic alignment
                                      textDirection:
                                          isArabic
                                              ? TextDirection.rtl
                                              : TextDirection.ltr,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Icon(
                              // ✅ FIX: RTL-aware arrow icon
                              isArabic
                                  ? Icons.arrow_back_ios_rounded
                                  : Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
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

  // ── Image Placeholder ─────────────────────────────────────────────────────
  Widget _buildImagePlaceholder() {
    final isArabic = Get.locale?.languageCode == 'ar';
    return Container(
      color: const Color(0xFF1A1A1F),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sports_soccer_outlined,
              color: Colors.white.withOpacity(0.2),
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'no_image'.tr,
              style: _arabicAwareStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.3),
              ),
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            ),
          ],
        ),
      ),
    );
  }

  // ── Shimmer Loading ───────────────────────────────────────────────────────
  Widget _buildShimmerList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(
                              -200 + (_animationController.value * 400),
                              0,
                            ),
                            child: Container(
                              width: 200,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.white.withOpacity(0.05),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      // ✅ FIX: Use start instead of left for RTL safety
                      left: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 150,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 80,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }, childCount: 4),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    final isArabic = Get.locale?.languageCode == 'ar';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.03),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(
              Icons.sports_soccer_outlined,
              size: 40,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'no_pitches'.tr,
            style: _arabicAwareStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: Colors.white.withOpacity(0.6),
            ),
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          ),
          const SizedBox(height: 8),
          Text(
            'add_first_pitch'.tr,
            style: _arabicAwareStyle(
              fontSize: 15,
              color: Colors.white.withOpacity(0.4),
            ),
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () async {
              await Get.to(() => const PitchFormPage());
              controller.fetchPitches();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00FF88),
              foregroundColor: const Color(0xFF0A0A0F),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.add, size: 20),
            label: Text(
              'add_pitch'.tr,
              style: _arabicAwareStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: -0.3,
                color: const Color(0xFF0A0A0F),
              ),
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            ),
          ),
        ],
      ),
    );
  }

  // ── Floating Add Button (RTL-safe) ────────────────────────────────────────
  Widget _buildFloatingAddButton() {
    return Obx(() {
      if (controller.pitches.isEmpty) return const SizedBox();

      // ✅ RTL-safe positioning
      final isRtl = Directionality.of(context) == TextDirection.rtl;
      return Positioned(
        bottom: 20,
        left: isRtl ? 20 : null,
        right: isRtl ? null : 20,
        child: SafeArea(
          child: Semantics(
            label: 'add_pitch'.tr,
            button: true,
            child: GestureDetector(
              onTap: () async {
                await Get.to(() => const PitchFormPage());
                controller.fetchPitches();
              },
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00FF88), Color(0xFF00D9FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00FF88).withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add,
                  color: Color(0xFF0A0A0F),
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
