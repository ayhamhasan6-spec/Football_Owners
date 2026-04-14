import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controller/login_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final LoginController controller = Get.put(LoginController());

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  final FocusNode phoneFocus = FocusNode();
  final FocusNode passFocus = FocusNode();

  final RxBool showPassword = false.obs;
  final RxBool isPhoneFocused = false.obs;
  final RxBool isPassFocused = false.obs;
  final RxString phoneText = ''.obs;
  final RxString passText = ''.obs;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const Color neonCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color deepSpace = Color(0xFF050508);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _animationController.forward();

    phoneFocus.addListener(() => isPhoneFocused.value = phoneFocus.hasFocus);
    passFocus.addListener(() => isPassFocused.value = passFocus.hasFocus);
  }

  @override
  void dispose() {
    _animationController.dispose();
    phoneController.dispose();
    passController.dispose();
    phoneFocus.dispose();
    passFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: deepSpace,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 20,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 52),
                        _buildFormContainer(),
                        const SizedBox(height: 24),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── BACKGROUND ─────────────────────────────────────────────────────────────

  Widget _buildBackground() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.3, -0.5),
              radius: 1.2,
              colors: [Color(0xFF0a0a12), deepSpace],
            ),
          ),
        ),
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [neonCyan.withOpacity(0.10), Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [neonGreen.withOpacity(0.07), Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── HEADER — logo image ────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo image replaces the text title
        Image.asset(
          'assets/images/7.png',
          height: 175, // ← change this number to resize the logo
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 16),
        Text(
          'app_subtitle'.tr,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.40),
            letterSpacing: 2,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // ── FORM ───────────────────────────────────────────────────────────────────

  Widget _buildFormContainer() {
    return Column(
      children: [
        // Phone
        _buildUnderlineField(
          controller: phoneController,
          focusNode: phoneFocus,
          label: 'mobile_number'.tr,
          hint: 'mobile_hint'.tr,
          icon: Icons.phone_android_rounded,
          accentColor: neonCyan,
          isFocused: isPhoneFocused,
          textObs: phoneText,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          onChanged: (v) {
            phoneText.value = v;
            controller.phone.value = v;
          },
        ),

        const SizedBox(height: 32),

        // Password
        Obx(
          () => _buildUnderlineField(
            controller: passController,
            focusNode: passFocus,
            label: 'password'.tr,
            hint: 'password_hint'.tr,
            icon: Icons.lock_outline_rounded,
            accentColor: neonGreen,
            isFocused: isPassFocused,
            textObs: passText,
            obscureText: !showPassword.value,
            suffixIcon: GestureDetector(
              onTap: () => showPassword.value = !showPassword.value,
              child: Icon(
                showPassword.value
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                color:
                    showPassword.value
                        ? neonGreen
                        : Colors.white.withOpacity(0.35),
                size: 20,
              ),
            ),
            onChanged: (v) {
              passText.value = v;
              controller.password.value = v;
            },
          ),
        ),

        const SizedBox(height: 36),

        // Error
        Obx(
          () => AnimatedSize(
            duration: const Duration(milliseconds: 280),
            child:
                controller.errorMessage.value.isNotEmpty
                    ? Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.09),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withOpacity(0.25)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Colors.redAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              controller.errorMessage.value,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ),

        // Login button
        _buildLoginButton(),
      ],
    );
  }

  // ── UNDERLINE INPUT FIELD ──────────────────────────────────────────────────
  // No container box — just a bottom line that glows in accent color on focus.

  Widget _buildUnderlineField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required IconData icon,
    required Color accentColor,
    required RxBool isFocused,
    required RxString textObs,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    Widget? suffixIcon,
    required Function(String) onChanged,
  }) {
    return Obx(() {
      final focused = isFocused.value;
      final hasText = textObs.value.isNotEmpty;
      final active = focused || hasText;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Floating label
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: active ? 18 : 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: active ? 1.0 : 0.0,
              child: Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: accentColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),

          // Input row — no box, transparent
          Row(
            children: [
              // Leading icon
              Icon(
                icon,
                size: 18,
                color: active ? accentColor : Colors.white.withOpacity(0.30),
              ),
              const SizedBox(width: 12),

              // Text field
              Expanded(
                child: Theme(
                  // Override any app-level InputDecorationTheme that adds
                  // a grey fill or underline — we draw our own bottom line.
                  data: Theme.of(context).copyWith(
                    inputDecorationTheme: const InputDecorationTheme(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    obscureText: obscureText,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.22),
                        fontSize: 15,
                      ),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      suffixIcon:
                          suffixIcon != null
                              ? Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: suffixIcon,
                              )
                              : null,
                    ),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Bottom line — glows in accent color when active
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: focused ? 2.0 : 1.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient:
                  focused
                      ? LinearGradient(
                        colors: [accentColor, accentColor.withOpacity(0.3)],
                      )
                      : null,
              color: focused ? null : Colors.white.withOpacity(0.12),
              boxShadow:
                  focused
                      ? [
                        BoxShadow(
                          color: accentColor.withOpacity(0.45),
                          blurRadius: 8,
                          spreadRadius: 0,
                          offset: const Offset(0, 2),
                        ),
                      ]
                      : [],
            ),
          ),
        ],
      );
    });
  }

  // ── LOGIN BUTTON ───────────────────────────────────────────────────────────

  Widget _buildLoginButton() {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      return GestureDetector(
        onTap:
            isLoading
                ? null
                : () {
                  HapticFeedback.mediumImpact();
                  controller.login();
                },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 56,
          decoration: BoxDecoration(
            gradient:
                isLoading
                    ? LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.08),
                        Colors.white.withOpacity(0.04),
                      ],
                    )
                    : const LinearGradient(
                      colors: [neonCyan, neonGreen],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
            borderRadius: BorderRadius.circular(16),
            boxShadow:
                isLoading
                    ? []
                    : [
                      BoxShadow(
                        color: neonCyan.withOpacity(0.28),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                        spreadRadius: -4,
                      ),
                    ],
          ),
          child: Center(
            child:
                isLoading
                    ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'sign_in'.tr.toUpperCase(),
                          style: const TextStyle(
                            color: deepSpace,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: deepSpace,
                          size: 20,
                        ),
                      ],
                    ),
          ),
        ),
      );
    });
  }

  // ── FOOTER — copyright only ────────────────────────────────────────────────

  Widget _buildFooter() {
    return Text(
      'copyright'.tr,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.20)),
    );
  }
}
