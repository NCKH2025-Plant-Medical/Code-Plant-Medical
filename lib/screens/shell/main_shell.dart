import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:thunghiem1/core/app_strings.dart';
import 'package:thunghiem1/screens/camera_screen.dart';
import 'package:thunghiem1/screens/home_screen.dart';
import 'package:thunghiem1/screens/setting_screen.dart';
import 'package:thunghiem1/theme/app_colors.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Key để các màn hình khác (vd: sau khi đăng nhập) yêu cầu shell
  /// chuyển về tab Home.
  static final GlobalKey<MainShellState> shellKey = GlobalKey<MainShellState>();

  /// Đóng toàn bộ route đang mở và đưa người dùng về tab Home.
  static void goHome() {
    final state = shellKey.currentState;
    if (state == null) return;

    state.goToHome();

    // Nếu đang ở route con (Sign In, OTP, ...) thì pop về shell.
    final navigator = Navigator.maybeOf(state.context);
    if (navigator != null && navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    }
  }

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  // index 0 = Home, 1 = Setting (Camera được push, không nằm trong stack)
  int _currentIndex = 0;

  /// Chuyển về tab Home.
  void goToHome() {
    if (!mounted) return;
    setState(() => _currentIndex = 0);
  }

  void _onTap(int navIndex) {
    if (navIndex == 1) {
      // Nút Camera ở chính giữa → mở màn hình chụp, giữ nguyên tab hiện tại
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CameraScreen()),
      );
    } else {
      // 0 → Home, 2 → Setting
      setState(() => _currentIndex = navIndex > 1 ? navIndex - 1 : navIndex);
    }
  }

  /// Chỉ số tương ứng Home / Setting (Camera không có tab riêng)
  int get _navIndex => _currentIndex == 0 ? 0 : 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [HomeScreen(), SettingScreen()],
      ),
      bottomNavigationBar: _AppBottomBar(
        currentIndex: _navIndex,
        onTap: _onTap,
      ),
    );
  }
}

/// Bottom bar tuỳ biến theo design system Lucide: Trang chủ - [Camera nổi bật ở giữa] - Cài đặt.
class _AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _AppBottomBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D181D1A),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Hai tab hai bên (Lucide: Home & Settings)
              Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      icon: LucideIcons.home,
                      label: context.tr('nav_home'),
                      isSelected: currentIndex == 0,
                      onTap: () => onTap(0),
                    ),
                  ),
                  const SizedBox(width: 80),
                  Expanded(
                    child: _NavItem(
                      icon: LucideIcons.settings,
                      label: context.tr('nav_settings'),
                      isSelected: currentIndex == 2,
                      onTap: () => onTap(2),
                    ),
                  ),
                ],
              ),

              // Nút Camera nổi bật, màu xanh mạ non ở chính giữa (Lucide: Camera)
              Positioned(
                top: -18,
                child: GestureDetector(
                  onTap: () => onTap(1),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFF97D735),
                      shape: BoxShape.circle,
                      border: Border.all(color: surface, width: 4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x5997D735),
                          blurRadius: 18,
                          spreadRadius: 2,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.camera,
                        color: Color(0xFF181D1A),
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? Colors.white : const Color(0xFF181D1A);
    const inactiveColor = Color(0xFF9AA39E);
    final color = isSelected ? activeColor : inactiveColor;

    TextStyle textStyle;
    try {
      textStyle = GoogleFonts.plusJakartaSans(
        color: color,
        fontSize: 11,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      );
    } catch (_) {
      textStyle = TextStyle(
        fontFamily: 'sans-serif',
        color: color,
        fontSize: 11,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 3),
          Text(label, style: textStyle),
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(top: 2),
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Color(0xFF97D735),
                shape: BoxShape.circle,
              ),
            )
          else
            const SizedBox(height: 6),
        ],
      ),
    );
  }
}
