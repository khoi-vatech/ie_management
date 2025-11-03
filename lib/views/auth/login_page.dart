// login_view.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../utils/app_assets.dart';

import '../../utils/app_state.dart';
import 'login_controller.dart';

/// View chính
class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Theme cục bộ cho form kính
    final inputDecorationTheme = InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      prefixIconColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.55)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Colors.white, width: 1.6),
      ),
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _BlueGradientBackground(),
          Positioned(
            top: 24,
            right: 16,
            child: Switch(
              thumbIcon: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Icon(
                    Icons.dark_mode_outlined,
                    color: Colors.white,
                  );
                }
                return const Icon(Icons.wb_sunny_outlined, color: Colors.white);
              }),
              value: Get.find<AppState>().isDarkMode,
              onChanged: (value) {
                controller.appState.setDarkMode(value);
                controller.localStorageRepo.saveTheme(value);
                Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _GlassCard(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (MediaQuery.of(context).size.width * 0.25).clamp(
                      300,
                      500,
                    ),
                    maxHeight: 600,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo (SVG)
                      _LogoWithVectorShadow(
                        asset: AppAssets.logo,
                        size: 80,
                        offset: const Offset(1, 8),
                        blur: 8, // tăng nếu muốn bóng mềm hơn
                        spreadScale: 1.08, // tăng nếu muốn “lan” rộng hơn
                        opacity: .30,
                      ),

                      const SizedBox(height: 8),
                      Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(inputDecorationTheme: inputDecorationTheme),
                        child: Text(
                          'Đăng nhập',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Username
                      Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(inputDecorationTheme: inputDecorationTheme),
                        child: TextField(
                          cursorColor: Colors.white,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Tài khoản',
                            prefixIcon: _PrefixIconWithDivider(
                              icon: Icons.person_outline,
                            ),
                          ),
                          onChanged: controller.onChangedUsername,
                          onSubmitted: (_) => controller.login(context),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password với Obx + show/hide
                      Obx(
                        () => Theme(
                          data: Theme.of(context).copyWith(
                            inputDecorationTheme: inputDecorationTheme,
                          ),
                          child: TextField(
                            obscureText: !controller.isPasswordVisible.value,
                            cursorColor: Colors.white,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Mật khẩu',
                              prefixIcon: const _PrefixIconWithDivider(
                                icon: Icons.lock_outline,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.isPasswordVisible.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Colors.white,
                                ),
                                onPressed: controller.togglePasswordVisibility,
                              ),
                            ),
                            onChanged: controller.onChangedPassword,
                            onSubmitted: (_) => controller.login(context),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            elevatedButtonTheme: ElevatedButtonThemeData(
                              style:
                                  ElevatedButton.styleFrom(
                                    backgroundColor: const Color(
                                      0xFF00A94F,
                                    ), // xanh FamilyMart
                                    foregroundColor: Colors.white,
                                    elevation: 8,
                                    shadowColor: const Color(
                                      0xFF00A94F,
                                    ).withValues(alpha: 0.45),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    minimumSize: const Size.fromHeight(60),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4,
                                    ),
                                    disabledForegroundColor: Colors.white
                                        .withValues(alpha: 0.38),
                                    disabledBackgroundColor: Colors.white
                                        .withValues(alpha: 0.12),
                                  ).merge(
                                    ButtonStyle(
                                      overlayColor: WidgetStatePropertyAll(
                                        Colors.white.withValues(alpha: 0.08),
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                          child: Obx(
                            () => ElevatedButton(
                              onPressed:
                                  controller.isLoading.value ||
                                      controller.username.value.isEmpty ||
                                      controller.password.value.isEmpty
                                  ? null
                                  : () => controller.login(context),
                              child: controller.isLoading.value
                                  ? const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    )
                                  : const Text('Đăng nhập'),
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
        ],
      ),
    );
  }
}

/// Nền gradient xanh dương → xanh ngọc
class _BlueGradientBackground extends StatelessWidget {
  const _BlueGradientBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF4A90E2), // xanh dương tươi
            Color(0xFF00BFA5), // xanh ngọc
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

/// Card kính (frosted glass)
class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          padding: const EdgeInsets.all(48),
          color: Colors.black.withValues(alpha: 0.10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.65),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.28), // glow
                      blurRadius: 24,
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: 0.20,
                      ), // drop shadow
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.26),
                      Colors.white.withValues(alpha: 0.18),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Prefix icon + divider mảnh giữa icon và vùng nhập
class _PrefixIconWithDivider extends StatelessWidget {
  final IconData icon;
  const _PrefixIconWithDivider({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 10),
          Container(
            width: 1,
            height: 20,
            color: Colors.white.withValues(alpha: 0.55),
          ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _LogoWithVectorShadow extends StatelessWidget {
  const _LogoWithVectorShadow({
    required this.asset,
    this.size = 80,
    this.offset = const Offset(0, 6),
    this.blur = 6,
    this.spreadScale = 1.02, // >1 tí để giả lập spread
    this.opacity = .35,
  });

  final String asset;
  final double size;
  final Offset offset;
  final double blur;
  final double spreadScale;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // SHADOW: cùng hình với SVG nhưng tô đen + blur + dịch xuống
            Transform.translate(
              offset: offset,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: Transform.scale(
                  scale: spreadScale,
                  child: SvgPicture.asset(
                    asset,
                    height: size,
                    fit: BoxFit.contain,
                    // tô toàn bộ vector thành đen (shadow) theo mask của SVG
                    colorFilter: ColorFilter.mode(
                      Colors.black.withValues(alpha: opacity),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),

            // SVG gốc phía trên
            SvgPicture.asset(asset, height: size, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }
}
