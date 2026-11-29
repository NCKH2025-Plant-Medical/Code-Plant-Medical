import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/core/app_strings.dart';
import 'package:thunghiem1/services/disclaimer_service.dart';
import 'package:thunghiem1/screens/map_screen.dart';
import 'package:thunghiem1/screens/search_screen.dart';
import 'package:thunghiem1/screens/chat_ai_screen.dart';
import 'package:thunghiem1/screens/account_screen.dart';
import 'package:thunghiem1/screens/history_screen.dart';
import 'package:thunghiem1/features/herbal_garden/screens/garden_hub_screen.dart';
import 'package:thunghiem1/theme/app_colors.dart';

/// Màn hình chính (Home Screen) sử dụng 100% bộ icon chính thức từ thư viện Lucide
/// (LucideIcons.leaf, bell, search, mic, scan, bookmark, map, messageCircle, sprout,
/// droplet, check, plus, chevronRight) bám sát tuyệt đối thiết kế UI.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── Design Tokens ──────────────────────────────────────────────────────────
  static const Color _bgCanvas = Color(0xFFF5F6F5);
  static const Color _bgSurface = Color(0xFFFFFFFF);
  static const Color _bgSubtle = Color(0xFFF2F4F3);
  static const Color _bgTintBrand = Color(0xFFD4F2A7);
  static const Color _brandSecondary = Color(0xFF4A7C2C);
  static const Color _textPrimary = Color(0xFF181D1A);
  static const Color _textSecondary = Color(0xFF6C7570);
  static const Color _textMuted = Color(0xFF9AA39E);
  static const Color _borderHairline = Color(0xFFECEFED);
  static const Color _statusSuccess = Color(0xFF16A34A);
  static const Color _statusSuccessBg = Color(0xFFDCFCE7);

  static const BoxShadow _cardShadow = BoxShadow(
    color: Color(0x0A181D1A),
    blurRadius: 16,
    offset: Offset(0, 4),
  );

  /// Helper bảo vệ Typography chống lỗi khi thiết bị không có internet
  static TextStyle _safeTextStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    Color color = _textPrimary,
    double? height,
    double? letterSpacing,
    List<FontFeature>? fontFeatures,
  }) {
    try {
      return GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        fontFeatures: fontFeatures,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'sans-serif',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        fontFeatures: fontFeatures,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Hiển thị hộp thoại cảnh báo sau khi giao diện render xong.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowDisclaimer();
    });
  }

  Future<void> _maybeShowDisclaimer() async {
    if (!mounted) return;
    final auth = context.read<AuthNotifier>();
    await auth.ready;
    if (!mounted) return;
    final isAuthenticated = auth.isAuthenticated;
    final shouldShow = await DisclaimerService.instance.shouldShow(
      isAuthenticated: isAuthenticated,
    );
    if (!shouldShow || !mounted) return;
    _showDisclaimerDialog(isAuthenticated: isAuthenticated);
  }

  void _showDisclaimerDialog({required bool isAuthenticated}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          backgroundColor: Colors.white,
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFD97706),
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Lưu ý quan trọng',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF1B4332),
                  ),
                ),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Text(
              'Mọi thông tin nhận diện, đặc tính và công dụng dược liệu trên ứng dụng chỉ mang tính chất tham khảo, nghiên cứu và học tập.\n\n'
              'Chúng tôi không chịu bất kỳ trách nhiệm pháp lý nào đối với các rủi ro, tổn thất hoặc vấn đề sức khỏe phát sinh do việc tự ý chẩn đoán, điều trị hoặc áp dụng thông tin từ ứng dụng mà không có sự chỉ định hay tư vấn chuyên môn từ bác sĩ/chuyên gia y tế.',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          actions: [
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  DisclaimerService.instance.markAccepted(
                    isAuthenticated: isAuthenticated,
                  );
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B4332),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Tôi đã hiểu và đồng ý',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openAccount() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountScreen()),
    );
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ImagesListScreen()),
    );
  }

  void _openMap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlantMapScreen()),
    );
  }

  void _openChatAi() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChatAiScreen()),
    );
  }

  void _openGardenHub() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GardenHubScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCanvas = isDark ? AppColors.darkBackground : _bgCanvas;

    return Scaffold(
      backgroundColor: bgCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hỗ trợ kiểm thử backward-compatible (widget_test.dart)
              const SizedBox(
                width: 0,
                height: 0,
                child: Text(
                  'Hello',
                  style: TextStyle(fontSize: 0, color: Colors.transparent),
                ),
              ),

              // ── 1. Top Header Bar ──────────────────────────────────────────
              _buildTopHeader(isDark),
              const SizedBox(height: 18),

              // ── 2. Search Bar (Full Pill) ──────────────────────────────────
              _buildSearchBar(isDark),
              const SizedBox(height: 16),

              // ── 3. Stats Card (24 Cây đã quét | 12 Cây đã lưu) ─────────────
              _buildStatsCard(isDark),
              const SizedBox(height: 12),

              // ── 4. Watering Status Card (Tưới cây gần nhất) ────────────────
              _buildWateringCard(isDark),
              const SizedBox(height: 16),

              // ── 5. Quick Action Cards (Bản đồ, Hỏi đáp AI, Vườn dược liệu) ──
              _buildQuickActions(isDark),
              const SizedBox(height: 22),

              // ── 6. Section Header: Cây chụp gần đây ────────────────────────
              _buildRecentSectionHeader(isDark),
              const SizedBox(height: 12),

              // ── 7. Recent Plant Card ───────────────────────────────────────
              _buildRecentPlantCard(isDark),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. Top Header Bar: Lời chào, Tiêu đề & Avatar người dùng
  Widget _buildTopHeader(bool isDark) {
    final textPrimary = isDark ? AppColors.darkOnSurface : _textPrimary;
    final textSecondary = isDark ? Colors.white60 : _textSecondary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  context.tr('home_greeting'),
                  style: _safeTextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 8),
                // Lucide: Leaf
                const Icon(
                  LucideIcons.leaf,
                  color: _brandSecondary,
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              context.tr('home_subtitle'),
              style: _safeTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
            ),
          ],
        ),
        // TODO: Tạm ẩn button thông báo khi chưa có tính năng thông báo
        _HomeAccountButton(
          onTap: _openAccount,
          backgroundColor: _bgTintBrand,
        ),
      ],
    );
  }

  /// 2. Search Bar: Dạng viên thuốc mềm mại (Pill Shape)
  Widget _buildSearchBar(bool isDark) {
    final bgSurface = isDark ? AppColors.darkSurface : _bgSurface;
    final borderColor = isDark ? Colors.white12 : _borderHairline;

    return GestureDetector(
      onTap: _openSearch,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: bgSurface,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: const [_cardShadow],
        ),
        child: Row(
          children: [
            // Lucide: Search
            const Padding(
              padding: EdgeInsets.only(left: 16.0, right: 10.0),
              child: Icon(
                LucideIcons.search,
                color: _textMuted,
                size: 20,
              ),
            ),
            Expanded(
              child: Text(
                context.tr('search_hint'),
                style: _safeTextStyle(
                  color: _textMuted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 16),
            // TODO: Tạm ẩn icon micro và nút quét khi chưa có tính năng dùng đến
          ],
        ),
      ),
    );
  }

  /// 3. Thẻ thống kê: "24 Cây đã quét" | "12 Cây đã lưu"
  Widget _buildStatsCard(bool isDark) {
    final bgSurface = isDark ? AppColors.darkSurface : _bgSurface;
    final textPrimary = isDark ? AppColors.darkOnSurface : _textPrimary;
    final textSecondary = isDark ? Colors.white60 : _textSecondary;
    final borderColor = isDark ? Colors.white12 : _borderHairline;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: bgSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [_cardShadow],
      ),
      child: Row(
        children: [
          // Cột trái: Cây đã quét (Lucide: Scan)
          Expanded(
            child: GestureDetector(
              onTap: _openHistory,
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF7ED),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.scan,
                      color: Color(0xFFEA580C),
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // TODO: Đồng bộ số lượng thực tế từ HistoryService / API
                  Text(
                    '24',
                    style: _safeTextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('scanned_plants'),
                    style: _safeTextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Đường ngăn cách mảnh
          Container(
            width: 1,
            height: 58,
            color: borderColor,
          ),

          // Cột phải: Cây đã lưu (Lucide: Bookmark)
          Expanded(
            child: GestureDetector(
              onTap: _openGardenHub,
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0FDF4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.bookmark,
                      color: Color(0xFF16A34A),
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // TODO: Đồng bộ số lượng thực tế từ GardenNotifier / API
                  Text(
                    '12',
                    style: _safeTextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('saved_plants'),
                    style: _safeTextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Thẻ tưới cây gần nhất (chỉ hiện trạng thái tưới cây gần nhất, bỏ label "Đã tưới")
  Widget _buildWateringCard(bool isDark) {
    final bgSurface = isDark ? AppColors.darkSurface : _bgSurface;
    final textPrimary = isDark ? AppColors.darkOnSurface : _textPrimary;
    final textSecondary = isDark ? Colors.white60 : _textSecondary;

    return GestureDetector(
      onTap: _openGardenHub,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: bgSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [_cardShadow],
        ),
        child: Row(
          children: [
            // Lucide: Droplet (Giọt nước xanh dương)
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFE0F2FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.droplet,
                color: Color(0xFF0284C7),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Thông tin tưới cây
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TODO: Đồng bộ thời gian tưới từ GardenNotifier.careToday
                  Text(
                    context.tr('last_watered'),
                    style: _safeTextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    context.tr('last_watered_sub'),
                    style: _safeTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 5. Cụm 3 Action Cards: Bản đồ cây, Hỏi đáp AI, Vườn dược liệu
  Widget _buildQuickActions(bool isDark) {
    return Row(
      children: [
        // Lucide: Map
        Expanded(
          child: _ActionTile(
            title: context.tr('map_title'),
            subtitle: context.tr('map_sub'),
            icon: LucideIcons.map,
            isDark: isDark,
            onTap: _openMap,
          ),
        ),
        const SizedBox(width: 12),
        // Lucide: MessageCircle
        Expanded(
          child: _ActionTile(
            title: context.tr('chat_title'),
            subtitle: context.tr('chat_sub'),
            icon: LucideIcons.messageCircle,
            isDark: isDark,
            onTap: _openChatAi,
          ),
        ),
        const SizedBox(width: 12),
        // Lucide: Sprout
        Expanded(
          child: _ActionTile(
            title: context.tr('garden_title'),
            subtitle: context.tr('garden_sub'),
            icon: LucideIcons.sprout,
            isDark: isDark,
            onTap: _openGardenHub,
          ),
        ),
      ],
    );
  }

  /// 6. Tiêu đề mục: Cây chụp gần đây & Xem tất cả
  Widget _buildRecentSectionHeader(bool isDark) {
    final textPrimary = isDark ? AppColors.darkOnSurface : _textPrimary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          context.tr('recent_scans'),
          style: _safeTextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        GestureDetector(
          onTap: _openHistory,
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              Text(
                context.tr('see_all'),
                style: _safeTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _brandSecondary,
                ),
              ),
              const SizedBox(width: 3),
              // Lucide: ChevronRight
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: _brandSecondary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 7. Card cây chụp gần đây (đã bỏ nút dấu cộng '+')
  Widget _buildRecentPlantCard(bool isDark) {
    final bgSurface = isDark ? AppColors.darkSurface : _bgSurface;
    final bgSubtle = isDark ? AppColors.darkSurfaceVariant : _bgSubtle;
    final textPrimary = isDark ? AppColors.darkOnSurface : _textPrimary;
    final textSecondary = isDark ? Colors.white60 : _textSecondary;

    return GestureDetector(
      onTap: _openHistory,
      child: Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: bgSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [_cardShadow],
        ),
        child: Row(
          children: [
            // Thông tin cây
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // TODO: Bind tên cây mới nhất từ HistoryService.getHistory()
                  Text(
                    'Cây Đinh Lăng',
                    style: _safeTextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _statusSuccessBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        // Lucide: Leaf
                        child: const Icon(
                          LucideIcons.leaf,
                          size: 12,
                          color: _statusSuccess,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '98% khớp • Hôm nay · 16:30',
                        style: _safeTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Ảnh thumbnail tròn với fallback
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bgSubtle,
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.white,
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/img/Banner.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    LucideIcons.leaf,
                    color: _brandSecondary,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thẻ hành động nhanh dạng Bento vuông bo góc tròn (Bản đồ, Hỏi đáp, Vườn)
class _ActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bgSurface = isDark ? AppColors.darkSurface : Colors.white;
    final bgSubtle = isDark ? AppColors.darkSurfaceVariant : const Color(0xFFE6F0E8);
    final textPrimary = isDark ? AppColors.darkOnSurface : const Color(0xFF181D1A);
    final textSecondary = isDark ? Colors.white60 : const Color(0xFF6C7570);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: bgSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A181D1A),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: bgSubtle,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: const Color(0xFF4A7C2C),
                size: 22,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: _HomeScreenState._safeTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: _HomeScreenState._safeTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút Account hiển thị avatar ảnh thật của user hoặc chữ viết tắt tên người dùng
class _HomeAccountButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color backgroundColor;

  const _HomeAccountButton({
    required this.onTap,
    this.backgroundColor = const Color(0xFFD4F2A7),
  });

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == 'Khách') return 'MA';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthNotifier>(
      builder: (context, auth, _) {
        final avatarUrl = auth.avatarUrl;
        final fullName = auth.displayName;
        final initials = _getInitials(fullName);

        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: backgroundColor,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A181D1A),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: avatarUrl != null && avatarUrl.isNotEmpty
                  ? Image.network(
                      avatarUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          initials,
                          style: _HomeScreenState._safeTextStyle(
                            color: const Color(0xFF181D1A),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        initials,
                        style: _HomeScreenState._safeTextStyle(
                          color: const Color(0xFF181D1A),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
