import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/pitch_controller.dart';
import '../model/pitch_model.dart';

class PitchFormPage extends StatefulWidget {
  final PitchModel? pitch;
  const PitchFormPage({super.key, this.pitch});

  @override
  State<PitchFormPage> createState() => _PitchFormPageState();
}

class _PitchFormPageState extends State<PitchFormPage>
    with SingleTickerProviderStateMixin {
  final PitchController controller = Get.find();
  late AnimationController _breathingController;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameCtrl;
  late TextEditingController typeCtrl;
  late TextEditingController sizeHighCtrl;
  late TextEditingController sizeWidthCtrl;
  late TextEditingController priceFirstCtrl;
  late TextEditingController priceSecondCtrl;
  late TextEditingController timeIntervalCtrl;

  File? pickedImage;
  final _focusNodes = <String, FocusNode>{};

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);

    final p = widget.pitch;
    nameCtrl = TextEditingController(text: p?.name ?? '');
    typeCtrl = TextEditingController(text: p?.type ?? '');
    sizeHighCtrl = TextEditingController(text: p?.sizeHigh ?? '');
    sizeWidthCtrl = TextEditingController(text: p?.sizeWidth ?? '');
    priceFirstCtrl = TextEditingController(text: p?.priceFirst ?? '');
    priceSecondCtrl = TextEditingController(text: p?.priceSecond ?? '');
    timeIntervalCtrl = TextEditingController(text: p?.timeInterval ?? '');

    // Initialize focus nodes
    [
      'name',
      'type',
      'sizeHigh',
      'sizeWidth',
      'priceFirst',
      'priceSecond',
      'time',
    ].forEach((key) => _focusNodes[key] = FocusNode());
  }

  @override
  void dispose() {
    _breathingController.dispose();
    nameCtrl.dispose();
    typeCtrl.dispose();
    sizeHighCtrl.dispose();
    sizeWidthCtrl.dispose();
    priceFirstCtrl.dispose();
    priceSecondCtrl.dispose();
    timeIntervalCtrl.dispose();
    _focusNodes.values.forEach((node) => node.dispose());
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file != null) {
      setState(() => pickedImage = File(file.path));
      HapticFeedback.lightImpact();
    } else {
      Get.snackbar(
        'error'.tr,
        'pick_image_error'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }

    final name = nameCtrl.text.trim();
    final type = typeCtrl.text.trim();
    final sizeHigh = sizeHighCtrl.text.trim();
    final sizeWidth = sizeWidthCtrl.text.trim();
    final priceFirst = priceFirstCtrl.text.trim();
    final priceSecond = priceSecondCtrl.text.trim();
    final timeInterval = timeIntervalCtrl.text.trim();

    if (widget.pitch == null) {
      await controller.createPitch(
        name: name,
        imageFile: pickedImage,
        type: type,
        sizeHigh: sizeHigh,
        sizeWidth: sizeWidth,
        priceFirst: priceFirst,
        priceSecond: priceSecond,
        timeInterval: timeInterval,
      );
    } else {
      await controller.updatePitch(
        id: widget.pitch!.id,
        name: name,
        imageFile: pickedImage,
        type: type,
        sizeHigh: sizeHigh,
        sizeWidth: sizeWidth,
        priceFirst: priceFirst,
        priceSecond: priceSecond,
        timeInterval: timeInterval,
      );
    }

    if (controller.error.isEmpty) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.pitch != null;
    final isLoading = widget.pitch != null && widget.pitch!.image.isNotEmpty;

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      extendBodyBehindAppBar: true,
      appBar: _buildGlassAppBar(isEdit),
      body: Stack(
        children: [
          // Background
          _buildAtmosphere(),

          // Form Content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Image Upload Section
                    _buildImageUploadSection(isEdit),

                    const SizedBox(height: 32),

                    // Section: Basic Info
                    _buildSectionHeader('basic_info'.tr, Icons.info_outline),
                    const SizedBox(height: 16),

                    _buildNeonInput(
                      controller: nameCtrl,
                      label: 'field_name'.tr,
                      hint: 'field_name_hint'.tr,
                      icon: Icons.sports_soccer,
                      focusNode: _focusNodes['name']!,
                      accentColor: const Color(0xFF00FF88),
                      validator:
                          (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'required_field'.tr
                                  : null,
                    ),

                    const SizedBox(height: 16),

                    _buildNeonInput(
                      controller: typeCtrl,
                      label: 'surface_type'.tr,
                      hint: 'surface_type_hint'.tr,
                      icon: Icons.grass,
                      focusNode: _focusNodes['type']!,
                      accentColor: const Color(0xFF00D9FF),
                    ),

                    const SizedBox(height: 32),

                    // Section: Dimensions
                    // _buildSectionHeader('DIMENSIONS', Icons.straighten),
                    _buildSectionHeader(
                      'dimensions'.tr,
                      Icons.straighten,
                    ), // ✅ already exists!

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildNeonInput(
                            controller: sizeHighCtrl,
                            label: 'length'.tr,
                            hint: '105',
                            icon: Icons.height,
                            focusNode: _focusNodes['sizeHigh']!,
                            accentColor: const Color(0xFFFFD700),
                            keyboardType: TextInputType.text,
                            suffix: 'meter_unit'.tr,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildNeonInput(
                            controller: sizeWidthCtrl,
                            label: 'width'.tr,
                            hint: '68',
                            icon: Icons.width_normal,
                            focusNode: _focusNodes['sizeWidth']!,
                            accentColor: const Color(0xFFFFD700),
                            keyboardType: TextInputType.text,
                            suffix: 'meter_unit'.tr,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Section: Pricing
                    // _buildSectionHeader('PRICING', Icons.payments_outlined),
                    _buildSectionHeader(
                      'pricing'.tr,
                      Icons.payments_outlined,
                    ), // ✅ already exists!

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildNeonInput(
                            controller: priceFirstCtrl,
                            label: 'Standard Rate',
                            hint: '50',
                            icon: Icons.schedule,
                            focusNode: _focusNodes['priceFirst']!,
                            accentColor: const Color(0xFF00D9FF),
                            keyboardType: TextInputType.text,
                            prefix: '\$',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildNeonInput(
                            controller: priceSecondCtrl,
                            label: 'peak_rate'.tr,
                            hint: '80',
                            icon: Icons.local_fire_department,
                            focusNode: _focusNodes['priceSecond']!,
                            accentColor: const Color(0xFF00FF88),
                            keyboardType: TextInputType.text,
                            prefix: 'dollar_unit'.tr,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Section: Settings
                    // _buildSectionHeader('SETTINGS', Icons.settings_outlined),
                    _buildSectionHeader(
                      'settings'.tr,
                      Icons.settings_outlined,
                    ), // ✅ already exists!
                    const SizedBox(height: 16),

                    _buildNeonInput(
                      controller: timeIntervalCtrl,
                      label: 'time_slot_duration'.tr,
                      hint: 'time_slot_hint'.tr,
                      icon: Icons.timelapse,
                      focusNode: _focusNodes['time']!,
                      accentColor: const Color(0xFFFF6B6B),
                      keyboardType: TextInputType.text,
                      suffix: 'time_unit'.tr,
                    ),

                    const SizedBox(height: 40),

                    // Submit Button
                    _buildSubmitButton(isEdit),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildGlassAppBar(bool isEdit) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
            ),
          ),
        ),
      ),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
        ),
        onPressed: () => Get.back(),
      ),
      title: Text(
        isEdit ? 'edit_pitch_title'.tr : 'new_pitch'.tr,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildAtmosphere() {
    return AnimatedBuilder(
      animation: _breathingController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -50,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(
                        0xFF00D9FF,
                      ).withOpacity(0.1 + (_breathingController.value * 0.05)),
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
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(
                        0xFF00FF88,
                      ).withOpacity(0.08 + (_breathingController.value * 0.05)),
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

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.3), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(height: 1, color: Colors.white.withOpacity(0.1)),
        ),
      ],
    );
  }

  Widget _buildImageUploadSection(bool isEdit) {
    final hasImage =
        pickedImage != null ||
        (isEdit && widget.pitch?.image.isNotEmpty == true);

    return GestureDetector(
      onTap: _pickImage,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color:
                hasImage
                    ? const Color(0xFF00FF88).withOpacity(0.5)
                    : Colors.white.withOpacity(0.2),
            width: hasImage ? 2 : 1,
          ),
          boxShadow:
              hasImage
                  ? [
                    BoxShadow(
                      color: const Color(0xFF00FF88).withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                  ]
                  : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image or Placeholder
              hasImage
                  ? (pickedImage != null
                      ? Image.file(pickedImage!, fit: BoxFit.cover)
                      : Image.network(
                        widget.pitch!.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
                      ))
                  : _buildImagePlaceholder(),

              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                    stops: const [0.6, 1.0],
                  ),
                ),
              ),

              // Edit Icon
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          hasImage
                              ? const Color(0xFF00FF88)
                              : Colors.white.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (hasImage
                                ? const Color(0xFF00FF88)
                                : Colors.white)
                            .withOpacity(0.3),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Icon(
                    hasImage ? Icons.edit : Icons.camera_alt,
                    color: hasImage ? const Color(0xFF00FF88) : Colors.white,
                    size: 28,
                  ),
                ),
              ),

              // Change Indicator
              if (hasImage && pickedImage != null)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00FF88),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00FF88).withOpacity(0.4),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check, color: Color(0xFF050508), size: 14),
                        SizedBox(width: 4),
                        Text(
                          'new_image'.tr,
                          style: TextStyle(
                            color: Color(0xFF050508),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.white.withOpacity(0.03),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 48,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'upload_pitch_image'.tr,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'image_recommended_size'.tr,
            style: TextStyle(
              color: Colors.white.withOpacity(0.2),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeonInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required FocusNode focusNode,
    required Color accentColor,
    TextInputType keyboardType = TextInputType.text,
    String? prefix,
    String? suffix,
    String? Function(String?)? validator,
  }) {
    return Focus(
      onFocusChange: (hasFocus) => setState(() {}),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow:
              focusNode.hasFocus
                  ? [
                    BoxShadow(
                      color: accentColor.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                  ]
                  : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              decoration: BoxDecoration(
                color:
                    focusNode.hasFocus
                        ? Colors.white.withOpacity(0.08)
                        : Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color:
                      focusNode.hasFocus
                          ? accentColor.withOpacity(0.6)
                          : Colors.white.withOpacity(0.1),
                  width: focusNode.hasFocus ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              focusNode.hasFocus
                                  ? accentColor.withOpacity(0.2)
                                  : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          icon,
                          size: 18,
                          color:
                              focusNode.hasFocus
                                  ? accentColor
                                  : Colors.white.withOpacity(0.4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          keyboardType: keyboardType,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          validator: validator,
                          decoration: InputDecoration(
                            labelText: label,
                            labelStyle: TextStyle(
                              color:
                                  focusNode.hasFocus
                                      ? accentColor
                                      : Colors.white.withOpacity(0.4),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                            hintText: hint,
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.2),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            prefixIcon:
                                prefix != null
                                    ? Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Text(
                                        prefix,
                                        style: TextStyle(
                                          color: accentColor.withOpacity(0.8),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    )
                                    : null,
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 0,
                              minHeight: 0,
                            ),
                            suffixIcon:
                                suffix != null
                                    ? Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Text(
                                        suffix,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.4),
                                          fontSize: 14,
                                        ),
                                      ),
                                    )
                                    : null,
                            suffixIconConstraints: const BoxConstraints(
                              minWidth: 0,
                              minHeight: 0,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Bottom accent line
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 2,
                    width: focusNode.hasFocus ? 50 : 0,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(1),
                      boxShadow:
                          focusNode.hasFocus
                              ? [
                                BoxShadow(
                                  color: accentColor.withOpacity(0.8),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ]
                              : [],
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton(bool isEdit) {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;

      return GestureDetector(
        onTap: isSubmitting ? null : _submit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            gradient:
                isSubmitting
                    ? LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.05),
                        Colors.white.withOpacity(0.02),
                      ],
                    )
                    : const LinearGradient(
                      colors: [Color(0xFF00D9FF), Color(0xFF00FF88)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
            borderRadius: BorderRadius.circular(20),
            boxShadow:
                isSubmitting
                    ? []
                    : [
                      BoxShadow(
                        color: const Color(0xFF00FF88).withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: -5,
                        offset: const Offset(0, 10),
                      ),
                    ],
          ),
          child: Center(
            child:
                isSubmitting
                    ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'saving'.tr,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isEdit ? Icons.save : Icons.add_circle,
                          color: const Color(0xFF050508),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEdit ? 'save_changes'.tr : 'create_pitch'.tr,
                          style: const TextStyle(
                            color: Color(0xFF050508),
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
      );
    });
  }
}
