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
  // ✅ Replaced typeCtrl with selectedType (RxString for dropdown)
  final RxString selectedType = ''.obs;
  late TextEditingController sizeHighCtrl;
  late TextEditingController sizeWidthCtrl;
  late TextEditingController priceFirstCtrl;
  late TextEditingController priceSecondCtrl;
  late TextEditingController timeIntervalCtrl;

  File? pickedImage;
  final _focusNodes = <String, FocusNode>{};
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);

    final p = widget.pitch;
    nameCtrl = TextEditingController(text: p?.name ?? '');
    // ✅ Initialize selectedType from existing pitch or default
    selectedType.value = p?.type ?? '';
    sizeHighCtrl = TextEditingController(text: p?.sizeHigh ?? '');
    sizeWidthCtrl = TextEditingController(text: p?.sizeWidth ?? '');
    priceFirstCtrl = TextEditingController(text: p?.priceFirst ?? '');
    priceSecondCtrl = TextEditingController(text: p?.priceSecond ?? '');
    timeIntervalCtrl = TextEditingController(text: p?.timeInterval ?? '');

    if (p?.timeInterval != null && p!.timeInterval!.isNotEmpty) {
      final parts = p.timeInterval!.split(':');
      if (parts.length >= 2) {
        _selectedTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 0,
          minute: int.tryParse(parts[1]) ?? 0,
        );
        timeIntervalCtrl.text = _formatTimeDisplay(_selectedTime);
      }
    }

    [
      'name',
      'sizeHigh',
      'sizeWidth',
      'priceFirst',
      'priceSecond',
      'time',
    ].forEach((key) => _focusNodes[key] = FocusNode());

    // ✅ Fetch pitch types for dropdown
    if (controller.pitchTypes.isEmpty) {
      controller.fetchPitchTypes();
    }
  }

  @override
  void dispose() {
    _breathingController.dispose();
    nameCtrl.dispose();
    sizeHighCtrl.dispose();
    sizeWidthCtrl.dispose();
    priceFirstCtrl.dispose();
    priceSecondCtrl.dispose();
    timeIntervalCtrl.dispose();
    _focusNodes.values.forEach((node) => node.dispose());
    super.dispose();
  }

  TextStyle _arabicAwareStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
    double letterSpacing = 0.2,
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

  String _formatTimeDisplay(TimeOfDay? time) {
    if (time == null) return '';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _showApiError(String message) {
    final errorMsg = message.isEmpty ? 'unknown_error'.tr : message;
    Get.snackbar(
      'error'.tr,
      errorMsg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.9),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
    );
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file != null) {
        setState(() => pickedImage = File(file.path));
        HapticFeedback.lightImpact();
      }
    } catch (e) {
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

  Future<void> _pickTime() async {
    final isArabic = Get.locale?.languageCode == 'ar';
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: const Color(0xFF00D9FF),
              onPrimary: const Color(0xFF050508),
              surface: const Color(0xFF0D0D18),
              onSurface: Colors.white,
            ),
            textTheme: TextTheme(
              headlineSmall: _arabicAwareStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              bodyLarge: _arabicAwareStyle(fontSize: 16),
            ),
          ),
          child: Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
        timeIntervalCtrl.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00';
      });
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }

    final isEdit = widget.pitch != null;
    if (!isEdit && (pickedImage == null || !pickedImage!.existsSync())) {
      Get.snackbar(
        'error'.tr,
        'image_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      HapticFeedback.heavyImpact();
      return;
    }

    // ✅ Validate type is selected
    if (selectedType.value.trim().isEmpty) {
      Get.snackbar(
        'error'.tr,
        'required_field'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    final name = nameCtrl.text.trim();
    final type = selectedType.value.trim(); // ✅ From dropdown
    final sizeHigh = sizeHighCtrl.text.trim();
    final sizeWidth = sizeWidthCtrl.text.trim();
    final priceFirst = priceFirstCtrl.text.trim();
    final priceSecond = priceSecondCtrl.text.trim();
    final timeInterval =
        timeIntervalCtrl.text.trim().isNotEmpty
            ? timeIntervalCtrl.text.trim()
            : '00:00:00';

    try {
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

      if (controller.error.value.isNotEmpty) {
        _showApiError(controller.error.value);
        return;
      }

      Get.back();
    } catch (e) {
      _showApiError('network_error'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.pitch != null;
    final isArabic = Get.locale?.languageCode == 'ar';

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
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            _buildAtmosphere(isArabic),
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsetsDirectional.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildImageUploadSection(isEdit),
                      const SizedBox(height: 32),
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
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 16),
                      // ✅ GLASSMORPHIC DROPDOWN FOR TYPE
                      _buildTypeDropdown(
                        label: 'surface_type'.tr,
                        hint: 'surface_type_hint'.tr,
                        icon: Icons.grass,
                        accentColor: const Color(0xFF00D9FF),
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 32),
                      _buildSectionHeader('dimensions'.tr, Icons.straighten),
                      const SizedBox(height: 16),
                      _buildNeonInput(
                        controller: sizeHighCtrl,
                        label: 'length'.tr,
                        hint: '105',
                        icon: Icons.height,
                        focusNode: _focusNodes['sizeHigh']!,
                        accentColor: const Color(0xFFFFD700),
                        keyboardType: TextInputType.number,
                        suffix: 'meter_unit'.tr,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 16),
                      _buildNeonInput(
                        controller: sizeWidthCtrl,
                        label: 'width'.tr,
                        hint: '68',
                        icon: Icons.width_normal,
                        focusNode: _focusNodes['sizeWidth']!,
                        accentColor: const Color(0xFFFFD700),
                        keyboardType: TextInputType.number,
                        suffix: 'meter_unit'.tr,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 32),
                      _buildSectionHeader(
                        'pricing'.tr,
                        Icons.payments_outlined,
                      ),
                      const SizedBox(height: 16),
                      _buildNeonInput(
                        controller: priceFirstCtrl,
                        label: 'standard_rate'.tr,
                        hint: '50',
                        icon: Icons.schedule,
                        focusNode: _focusNodes['priceFirst']!,
                        accentColor: const Color(0xFF00D9FF),
                        keyboardType: TextInputType.number,
                        prefix: 'dollar_unit'.tr,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 16),
                      _buildNeonInput(
                        controller: priceSecondCtrl,
                        label: 'peak_rate'.tr,
                        hint: '80',
                        icon: Icons.local_fire_department,
                        focusNode: _focusNodes['priceSecond']!,
                        accentColor: const Color(0xFF00FF88),
                        keyboardType: TextInputType.number,
                        prefix: 'dollar_unit'.tr,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 32),
                      _buildSectionHeader(
                        'settings'.tr,
                        Icons.settings_outlined,
                      ),
                      const SizedBox(height: 16),
                      _buildTimePickerInput(
                        label: 'time_slot_duration'.tr,
                        hint: 'time_slot_hint'.tr,
                        icon: Icons.timelapse,
                        accentColor: const Color(0xFFFF6B6B),
                        suffix: 'time_unit'.tr,
                        isArabic: isArabic,
                      ),
                      const SizedBox(height: 40),
                      _buildSubmitButton(isEdit),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ GLASSMORPHIC DROPDOWN FOR PITCH TYPE
  // Widget _buildTypeDropdown({
  //   required String label,
  //   required String hint,
  //   required IconData icon,
  //   required Color accentColor,
  //   required bool isArabic,
  // }) {
  //   final focusNode = FocusNode();
  //   final hasValue = selectedType.value.isNotEmpty;

  //   return Obx(() {
  //     final isLoading = controller.isLoadingTypes.value;
  //     final types = controller.pitchTypes;

  //     return Focus(
  //       onFocusChange: (hasFocus) => setState(() {}),
  //       child: AnimatedContainer(
  //         duration: const Duration(milliseconds: 300),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(20),
  //           boxShadow:
  //               focusNode.hasFocus
  //                   ? [
  //                     BoxShadow(
  //                       color: accentColor.withOpacity(0.3),
  //                       blurRadius: 20,
  //                       spreadRadius: -5,
  //                     ),
  //                   ]
  //                   : [],
  //         ),
  //         child: ClipRRect(
  //           borderRadius: BorderRadius.circular(20),
  //           child: BackdropFilter(
  //             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
  //             child: AnimatedContainer(
  //               duration: const Duration(milliseconds: 300),
  //               padding: const EdgeInsetsDirectional.symmetric(
  //                 horizontal: 20,
  //                 vertical: 4,
  //               ),
  //               decoration: BoxDecoration(
  //                 color:
  //                     focusNode.hasFocus
  //                         ? Colors.white.withOpacity(0.08)
  //                         : Colors.white.withOpacity(0.03),
  //                 borderRadius: BorderRadius.circular(20),
  //                 border: Border.all(
  //                   color:
  //                       focusNode.hasFocus
  //                           ? accentColor.withOpacity(0.6)
  //                           : Colors.white.withOpacity(0.1),
  //                   width: focusNode.hasFocus ? 2 : 1,
  //                 ),
  //               ),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   const SizedBox(height: 12),
  //                   Row(
  //                     children: [
  //                       AnimatedContainer(
  //                         duration: const Duration(milliseconds: 300),
  //                         padding: const EdgeInsets.all(8),
  //                         decoration: BoxDecoration(
  //                           color:
  //                               focusNode.hasFocus
  //                                   ? accentColor.withOpacity(0.2)
  //                                   : Colors.white.withOpacity(0.05),
  //                           borderRadius: BorderRadius.circular(10),
  //                         ),
  //                         child: Icon(
  //                           icon,
  //                           size: 18,
  //                           color:
  //                               focusNode.hasFocus
  //                                   ? accentColor
  //                                   : Colors.white.withOpacity(0.4),
  //                         ),
  //                       ),
  //                       const SizedBox(width: 12),
  //                       Expanded(
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Text(
  //                               label,
  //                               style: _arabicAwareStyle(
  //                                 fontSize: 12,
  //                                 fontWeight: FontWeight.w700,
  //                                 letterSpacing: 1,
  //                                 color:
  //                                     focusNode.hasFocus
  //                                         ? accentColor
  //                                         : Colors.white.withOpacity(0.4),
  //                               ),
  //                             ),
  //                             const SizedBox(height: 4),
  //                             isLoading
  //                                 ? SizedBox(
  //                                   height: 20,
  //                                   child: LinearProgressIndicator(
  //                                     backgroundColor: Colors.white.withOpacity(
  //                                       0.1,
  //                                     ),
  //                                     valueColor: AlwaysStoppedAnimation(
  //                                       accentColor,
  //                                     ),
  //                                   ),
  //                                 )
  //                                 : DropdownButtonHideUnderline(
  //                                   child: DropdownButton<String>(
  //                                     isExpanded: true,
  //                                     value:
  //                                         hasValue ? selectedType.value : null,
  //                                     hint: Text(
  //                                       hint,
  //                                       style: _arabicAwareStyle(
  //                                         fontSize: 14,
  //                                         color: Colors.white.withOpacity(0.2),
  //                                       ),
  //                                     ),
  //                                     dropdownColor: const Color(0xFF0D0D18),
  //                                     icon: Icon(
  //                                       Icons.arrow_drop_down,
  //                                       color: accentColor.withOpacity(0.8),
  //                                       size: 20,
  //                                     ),
  //                                     iconSize: 20,
  //                                     elevation: 8,
  //                                     style: _arabicAwareStyle(
  //                                       fontSize: 16,
  //                                       fontWeight: FontWeight.w600,
  //                                       color: Colors.white,
  //                                     ),
  //                                     // ✅ RTL-safe dropdown
  //                                     alignment:
  //                                         isArabic
  //                                             ? AlignmentDirectional.centerEnd
  //                                             : Alignment.centerLeft,
  //                                     items:
  //                                         types.map((String type) {
  //                                           return DropdownMenuItem<String>(
  //                                             value: type,
  //                                             child: Text(
  //                                               type,
  //                                               textAlign:
  //                                                   isArabic
  //                                                       ? TextAlign.right
  //                                                       : TextAlign.left,
  //                                             ),
  //                                           );
  //                                         }).toList(),
  //                                     onChanged: (String? newValue) {
  //                                       if (newValue != null) {
  //                                         selectedType.value = newValue;
  //                                         HapticFeedback.lightImpact();
  //                                       }
  //                                     },
  //                                   ),
  //                                 ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 8),
  //                   AnimatedContainer(
  //                     duration: const Duration(milliseconds: 300),
  //                     height: 2,
  //                     width: focusNode.hasFocus ? 50 : 0,
  //                     decoration: BoxDecoration(
  //                       color: accentColor,
  //                       borderRadius: BorderRadius.circular(1),
  //                       boxShadow:
  //                           focusNode.hasFocus
  //                               ? [
  //                                 BoxShadow(
  //                                   color: accentColor.withOpacity(0.8),
  //                                   blurRadius: 10,
  //                                   spreadRadius: 2,
  //                                 ),
  //                               ]
  //                               : [],
  //                     ),
  //                   ),
  //                   const SizedBox(height: 4),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     );
  //   });
  // }

  // ✅ SAFE DROPDOWN — No blur, works on all screens, respects system nav bar
  Widget _buildTypeDropdown({
    required String label,
    required String hint,
    required IconData icon,
    required Color accentColor,
    required bool isArabic,
  }) {
    return Obx(() {
      final isLoading = controller.isLoadingTypes.value;
      final types = controller.pitchTypes;

      return FormField<String>(
        validator: (value) {
          if (selectedType.value.trim().isEmpty) {
            return 'required_field'.tr;
          }
          return null;
        },
        builder: (fieldState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        fieldState.hasError
                            ? Colors.red.withOpacity(0.6)
                            : selectedType.value.isNotEmpty
                            ? accentColor.withOpacity(0.5)
                            : Colors.white.withOpacity(0.1),
                    width: fieldState.hasError ? 2 : 1.5,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap:
                        isLoading
                            ? null
                            : () => _showTypeBottomSheet(
                              context: context,
                              types: types,
                              selected: selectedType.value,
                              accentColor: accentColor,
                              isArabic: isArabic,
                              onSelect: (val) {
                                selectedType.value = val;
                                fieldState.didChange(val);
                                HapticFeedback.lightImpact();
                              },
                            ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, size: 18, color: accentColor),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  label,
                                  style: _arabicAwareStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                isLoading
                                    ? SizedBox(
                                      height: 16,
                                      width: 80,
                                      child: LinearProgressIndicator(
                                        backgroundColor: Colors.white
                                            .withOpacity(0.1),
                                        valueColor: AlwaysStoppedAnimation(
                                          accentColor,
                                        ),
                                        minHeight: 2,
                                      ),
                                    )
                                    : Text(
                                      selectedType.value.isNotEmpty
                                          ? selectedType.value
                                          : hint,
                                      style: _arabicAwareStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            selectedType.value.isNotEmpty
                                                ? Colors.white
                                                : Colors.white.withOpacity(0.3),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                              ],
                            ),
                          ),
                          Icon(
                            isLoading
                                ? Icons.hourglass_empty
                                : Icons.arrow_drop_down,
                            color: accentColor.withOpacity(0.8),
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (fieldState.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 16, right: 16),
                  child: Text(
                    fieldState.errorText!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                    textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  ),
                ),
            ],
          );
        },
      );
    });
  }

  // ✅ BOTTOM SHEET — SafeArea pushes content above system nav buttons
  void _showTypeBottomSheet({
    required BuildContext context,
    required List<String> types,
    required String selected,
    required Color accentColor,
    required bool isArabic,
    required Function(String) onSelect,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (ctx) {
        return SafeArea(
          minimum: const EdgeInsets.only(
            left: 12,
            right: 12,
            bottom: 16, // KEY FIX: guarantees gap above back/home buttons
          ),
          child: Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: Container(
              constraints: BoxConstraints(
                maxHeight:
                    screenHeight * 0.55, // Leave room for nav bar + safe area
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF12121F),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 24,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 4),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'select_surface_type'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => Navigator.pop(ctx),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.close,
                                color: Colors.white.withOpacity(0.6),
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(
                    color: Colors.white.withOpacity(0.08),
                    height: 1,
                    indent: 20,
                    endIndent: 20,
                  ),
                  // Scrollable list
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: types.length,
                      separatorBuilder:
                          (_, __) => Divider(
                            color: Colors.white.withOpacity(0.05),
                            height: 1,
                            indent: 72,
                            endIndent: 20,
                          ),
                      itemBuilder: (context, index) {
                        final type = types[index];
                        final isSelected = type == selected;

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              onSelect(type);
                              Navigator.pop(ctx);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? accentColor.withOpacity(0.15)
                                              : Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                      border:
                                          isSelected
                                              ? Border.all(
                                                color: accentColor.withOpacity(
                                                  0.4,
                                                ),
                                                width: 1.5,
                                              )
                                              : null,
                                    ),
                                    child: Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.grass_outlined,
                                      color:
                                          isSelected
                                              ? accentColor
                                              : Colors.white.withOpacity(0.4),
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      type,
                                      style: _arabicAwareStyle(
                                        fontSize: 15,
                                        fontWeight:
                                            isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                        color:
                                            isSelected
                                                ? Colors.white
                                                : Colors.white.withOpacity(
                                                  0.85,
                                                ),
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: accentColor.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.check_rounded,
                                        color: accentColor,
                                        size: 18,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ✅ BOTTOM SHEET SELECTOR — Handles any screen size safely
  // void _showTypeBottomSheet({
  //   required BuildContext context,
  //   required List<String> types,
  //   required String selected,
  //   required Color accentColor,
  //   required bool isArabic,
  //   required Function(String) onSelect,
  // }) {
  //   final screenHeight = MediaQuery.of(context).size.height;
  //   final maxSheetHeight = screenHeight * 0.6; // Never exceed 60% of screen

  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     isScrollControlled: true,
  //     builder: (context) {
  //       return Directionality(
  //         textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
  //         child: Container(
  //           constraints: BoxConstraints(maxHeight: maxSheetHeight),
  //           margin: const EdgeInsets.all(12),
  //           decoration: BoxDecoration(
  //             color: const Color(0xFF12121F),
  //             borderRadius: BorderRadius.circular(24),
  //             border: Border.all(color: Colors.white.withOpacity(0.08)),
  //           ),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               // Handle bar
  //               Center(
  //                 child: Container(
  //                   margin: const EdgeInsets.only(top: 12, bottom: 8),
  //                   width: 40,
  //                   height: 4,
  //                   decoration: BoxDecoration(
  //                     color: Colors.white.withOpacity(0.2),
  //                     borderRadius: BorderRadius.circular(2),
  //                   ),
  //                 ),
  //               ),
  //               // Title
  //               Padding(
  //                 padding: const EdgeInsets.symmetric(
  //                   horizontal: 20,
  //                   vertical: 8,
  //                 ),
  //                 child: Text(
  //                   'select_surface_type'.tr,
  //                   style: _arabicAwareStyle(
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.w800,
  //                     color: Colors.white,
  //                   ),
  //                 ),
  //               ),
  //               const Divider(color: Colors.white10, height: 1),
  //               // List
  //               Flexible(
  //                 child: ListView.separated(
  //                   shrinkWrap: true,
  //                   padding: const EdgeInsets.symmetric(vertical: 8),
  //                   itemCount: types.length,
  //                   separatorBuilder:
  //                       (_, __) => const Divider(
  //                         color: Colors.white10,
  //                         height: 1,
  //                         indent: 56,
  //                         endIndent: 20,
  //                       ),
  //                   itemBuilder: (context, index) {
  //                     final type = types[index];
  //                     final isSelected = type == selected;

  //                     return ListTile(
  //                       dense: true,
  //                       visualDensity: VisualDensity.compact,
  //                       contentPadding: const EdgeInsets.symmetric(
  //                         horizontal: 20,
  //                       ),
  //                       leading: Container(
  //                         width: 36,
  //                         height: 36,
  //                         decoration: BoxDecoration(
  //                           color:
  //                               isSelected
  //                                   ? accentColor.withOpacity(0.2)
  //                                   : Colors.white.withOpacity(0.05),
  //                           borderRadius: BorderRadius.circular(10),
  //                         ),
  //                         child: Icon(
  //                           isSelected
  //                               ? Icons.check_circle
  //                               : Icons.grass_outlined,
  //                           color: isSelected ? accentColor : Colors.white54,
  //                           size: 20,
  //                         ),
  //                       ),
  //                       title: Text(
  //                         type,
  //                         style: _arabicAwareStyle(
  //                           fontSize: 15,
  //                           fontWeight:
  //                               isSelected ? FontWeight.w700 : FontWeight.w500,
  //                           color: isSelected ? Colors.white : Colors.white70,
  //                         ),
  //                       ),
  //                       trailing:
  //                           isSelected
  //                               ? Icon(
  //                                 Icons.check,
  //                                 color: accentColor,
  //                                 size: 20,
  //                               )
  //                               : null,
  //                       onTap: () {
  //                         onSelect(type);
  //                         Navigator.pop(context);
  //                       },
  //                     );
  //                   },
  //                 ),
  //               ),
  //               const SizedBox(height: 8),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  // Widget _buildTimePickerInput({
  //   required String label,
  //   required String hint,
  //   required IconData icon,
  //   required Color accentColor,
  //   required String suffix,
  //   required bool isArabic,
  // }) {
  //   final hasValue = _selectedTime != null;
  //   final focusNode = _focusNodes['time']!;

  //   return Focus(
  //     onFocusChange: (hasFocus) => setState(() {}),
  //     child: AnimatedContainer(
  //       duration: const Duration(milliseconds: 300),
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(20),
  //         boxShadow:
  //             focusNode.hasFocus
  //                 ? [
  //                   BoxShadow(
  //                     color: accentColor.withOpacity(0.3),
  //                     blurRadius: 20,
  //                     spreadRadius: -5,
  //                   ),
  //                 ]
  //                 : [],
  //       ),
  //       child: ClipRRect(
  //         borderRadius: BorderRadius.circular(20),
  //         child: BackdropFilter(
  //           filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
  //           child: AnimatedContainer(
  //             duration: const Duration(milliseconds: 300),
  //             padding: const EdgeInsetsDirectional.symmetric(
  //               horizontal: 20,
  //               vertical: 4,
  //             ),
  //             decoration: BoxDecoration(
  //               color:
  //                   focusNode.hasFocus
  //                       ? Colors.white.withOpacity(0.08)
  //                       : Colors.white.withOpacity(0.03),
  //               borderRadius: BorderRadius.circular(20),
  //               border: Border.all(
  //                 color:
  //                     focusNode.hasFocus
  //                         ? accentColor.withOpacity(0.6)
  //                         : Colors.white.withOpacity(0.1),
  //                 width: focusNode.hasFocus ? 2 : 1,
  //               ),
  //             ),
  //             child: InkWell(
  //               onTap: _pickTime,
  //               borderRadius: BorderRadius.circular(20),
  //               child: Semantics(
  //                 label:
  //                     '$label: ${hasValue ? _formatTimeDisplay(_selectedTime) : hint}',
  //                 button: true,
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     const SizedBox(height: 12),
  //                     Row(
  //                       children: [
  //                         AnimatedContainer(
  //                           duration: const Duration(milliseconds: 300),
  //                           padding: const EdgeInsets.all(8),
  //                           decoration: BoxDecoration(
  //                             color:
  //                                 focusNode.hasFocus
  //                                     ? accentColor.withOpacity(0.2)
  //                                     : Colors.white.withOpacity(0.05),
  //                             borderRadius: BorderRadius.circular(10),
  //                           ),
  //                           child: Icon(
  //                             icon,
  //                             size: 18,
  //                             color:
  //                                 focusNode.hasFocus
  //                                     ? accentColor
  //                                     : Colors.white.withOpacity(0.4),
  //                           ),
  //                         ),
  //                         const SizedBox(width: 12),
  //                         Expanded(
  //                           child: Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               Text(
  //                                 label,
  //                                 style: _arabicAwareStyle(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w700,
  //                                   letterSpacing: 1,
  //                                   color:
  //                                       focusNode.hasFocus
  //                                           ? accentColor
  //                                           : Colors.white.withOpacity(0.4),
  //                                 ),
  //                               ),
  //                               const SizedBox(height: 4),
  //                               Text(
  //                                 hasValue
  //                                     ? _formatTimeDisplay(_selectedTime)
  //                                     : hint,
  //                                 style: _arabicAwareStyle(
  //                                   fontSize: 16,
  //                                   fontWeight: FontWeight.w600,
  //                                   color:
  //                                       hasValue
  //                                           ? Colors.white
  //                                           : Colors.white.withOpacity(0.2),
  //                                 ),
  //                                 textAlign:
  //                                     isArabic
  //                                         ? TextAlign.right
  //                                         : TextAlign.left,
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                         if (suffix.isNotEmpty)
  //                           Padding(
  //                             padding: EdgeInsetsDirectional.only(start: 8),
  //                             child: Text(
  //                               suffix,
  //                               style: _arabicAwareStyle(
  //                                 fontSize: 14,
  //                                 color: Colors.white.withOpacity(0.4),
  //                               ),
  //                             ),
  //                           ),
  //                       ],
  //                     ),
  //                     const SizedBox(height: 8),
  //                     AnimatedContainer(
  //                       duration: const Duration(milliseconds: 300),
  //                       height: 2,
  //                       width: focusNode.hasFocus ? 50 : 0,
  //                       decoration: BoxDecoration(
  //                         color: accentColor,
  //                         borderRadius: BorderRadius.circular(1),
  //                         boxShadow:
  //                             focusNode.hasFocus
  //                                 ? [
  //                                   BoxShadow(
  //                                     color: accentColor.withOpacity(0.8),
  //                                     blurRadius: 10,
  //                                     spreadRadius: 2,
  //                                   ),
  //                                 ]
  //                                 : [],
  //                       ),
  //                     ),
  //                     const SizedBox(height: 4),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildTimePickerInput({
    required String label,
    required String hint,
    required IconData icon,
    required Color accentColor,
    required String suffix,
    required bool isArabic,
  }) {
    final hasValue = _selectedTime != null;
    final focusNode = _focusNodes['time']!;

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
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 20,
                vertical: 4,
              ),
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
              child: InkWell(
                onTap: _pickTime,
                borderRadius: BorderRadius.circular(20),
                child: Semantics(
                  label:
                      '$label: ${hasValue ? _formatTimeDisplay(_selectedTime) : hint}',
                  button: true,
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      label,
                                      style: _arabicAwareStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1,
                                        color:
                                            focusNode.hasFocus
                                                ? accentColor
                                                : Colors.white.withOpacity(0.4),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    // ✅ HINT BUTTON
                                    GestureDetector(
                                      onTap:
                                          () => _showHintPopup(
                                            context,
                                            title: 'time_slot_hint_label'.tr,
                                            message:
                                                'time_slot_hint_description'.tr,
                                            accentColor: Colors.grey,
                                            isArabic: isArabic,
                                          ),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.withOpacity(0.15),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.info_outline_rounded,
                                          size: 14,
                                          color: Colors.grey.withOpacity(0.9),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hasValue
                                      ? _formatTimeDisplay(_selectedTime)
                                      : hint,
                                  style: _arabicAwareStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        hasValue
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.2),
                                  ),
                                  textAlign:
                                      isArabic
                                          ? TextAlign.right
                                          : TextAlign.left,
                                ),
                              ],
                            ),
                          ),
                          if (suffix.isNotEmpty)
                            Padding(
                              padding: EdgeInsetsDirectional.only(start: 8),
                              child: Text(
                                suffix,
                                style: _arabicAwareStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.4),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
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
        ),
      ),
    );
  }

  void _showHintPopup(
    BuildContext context, {
    required String title,
    required String message,
    required Color accentColor,
    required bool isArabic,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Directionality(
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.grey.withOpacity(0.4),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 25,
                      spreadRadius: -10,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.info_rounded,
                            size: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          title,
                          style: _arabicAwareStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => Navigator.pop(ctx),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      message,
                      style: _arabicAwareStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.85),
                        height: 1.6,
                      ),
                      textAlign: isArabic ? TextAlign.right : TextAlign.left,
                    ),
                  ],
                ),
              ),
            ),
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
        style: _arabicAwareStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildAtmosphere(bool isArabic) {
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
          style: _arabicAwareStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: Colors.white.withOpacity(0.4),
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

    return Semantics(
      label: 'upload_pitch_image'.tr,
      button: true,
      child: GestureDetector(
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
                hasImage
                    ? (pickedImage != null
                        ? Image.file(pickedImage!, fit: BoxFit.cover)
                        : Image.network(
                          widget.pitch!.image,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => _buildImagePlaceholder(),
                        ))
                    : _buildImagePlaceholder(),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                      ],
                      stops: const [0.6, 1.0],
                    ),
                  ),
                ),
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
                          const SizedBox(width: 4),
                          Text(
                            'new_image'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF050508),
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
            style: _arabicAwareStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'image_recommended_size'.tr,
            style: _arabicAwareStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.2),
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
    required bool isArabic,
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
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 20,
                vertical: 4,
              ),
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
                          style: _arabicAwareStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          validator: validator,
                          textDirection:
                              isArabic ? TextDirection.rtl : TextDirection.ltr,
                          textAlign:
                              isArabic ? TextAlign.right : TextAlign.left,
                          decoration: InputDecoration(
                            labelText: label,
                            labelStyle: _arabicAwareStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color:
                                  focusNode.hasFocus
                                      ? accentColor
                                      : Colors.white.withOpacity(0.4),
                            ),
                            hintText: hint,
                            hintStyle: _arabicAwareStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.2),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            prefixIcon:
                                prefix != null
                                    ? Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        end: 8,
                                      ),
                                      child: Text(
                                        prefix,
                                        style: _arabicAwareStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: accentColor.withOpacity(0.8),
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
                                      padding: const EdgeInsetsDirectional.only(
                                        start: 8,
                                      ),
                                      child: Text(
                                        suffix,
                                        style: _arabicAwareStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.4),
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

      return Semantics(
        label: isEdit ? 'save_changes'.tr : 'create_pitch'.tr,
        button: true,
        child: GestureDetector(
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
                          const SizedBox(width: 12),
                          Text(
                            'saving'.tr,
                            style: _arabicAwareStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                              color: Colors.white70,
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
                            style: _arabicAwareStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              color: const Color(0xFF050508),
                            ),
                          ),
                        ],
                      ),
            ),
          ),
        ),
      );
    });
  }
}
