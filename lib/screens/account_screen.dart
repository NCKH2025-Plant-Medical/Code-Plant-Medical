import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/core/app_strings.dart';
import 'package:thunghiem1/screens/history_screen.dart';
import 'package:thunghiem1/screens/review_feedback_screen.dart';
import 'package:thunghiem1/screens/sign_in_screen.dart';
import 'package:thunghiem1/screens/auth/phone_input_screen.dart';
import 'package:thunghiem1/services/app_feedback_service.dart';
import 'package:thunghiem1/theme/app_colors.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to authentication state changes
    final isAuthenticated = context.select<AuthNotifier, bool>(
      (n) => n.isAuthenticated,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCanvas = isDark ? AppColors.darkBackground : const Color(0xFFF5F6F5);

    return Scaffold(
      backgroundColor: bgCanvas,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, isAuthenticated, isDark),
            Expanded(
              child: isAuthenticated
                  ? const _LoggedInView()
                  : const _GuestView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    bool isAuthenticated,
    bool isDark,
  ) {
    final bgSurface = isDark ? AppColors.darkSurface : Colors.white;
    final textPrimary = isDark ? AppColors.darkOnSurface : const Color(0xFF181D1A);
    final borderColor = isDark ? Colors.white12 : const Color(0xFFECEFED);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (Navigator.canPop(context))
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bgSurface,
                  border: Border.all(color: borderColor),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A181D1A),
                      blurRadius: 12,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  LucideIcons.chevronLeft,
                  size: 20,
                  color: textPrimary,
                ),
              ),
            )
          else
            const SizedBox(width: 42),
          if (isAuthenticated)
            Text(
              context.tr('profile_title'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.leaf,
                  size: 18,
                  color: Color(0xFF4A7C2C),
                ),
                const SizedBox(width: 6),
                Text(
                  'Plant Vision',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          if (isAuthenticated) const SizedBox(width: 42),
        ],
      ),
    );
  }
}

class _GuestView extends StatelessWidget {
  const _GuestView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFD4F2A7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              LucideIcons.user,
              size: 26,
              color: Color(0xFF181D1A),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tài khoản',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Color(0xFF181D1A),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/img/LoginBanner.jpg',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 180,
                width: double.infinity,
                color: const Color(0xFFE6F0E8),
                child: const Icon(
                  LucideIcons.sprout,
                  size: 48,
                  color: Color(0xFF2C6B47),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Bộ sưu tập cây của bạn',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF181D1A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Đăng nhập để lưu lịch sử nhận diện, đánh dấu cây yêu thích và đồng bộ trên các thiết bị.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6C7570),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 28),

          // Login Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignInScreen()),
                );
              },
              icon: const Icon(
                LucideIcons.logIn,
                size: 18,
                color: Color(0xFF181D1A),
              ),
              label: const Text(
                'Đăng nhập',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF181D1A),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF97D735),
                foregroundColor: const Color(0xFF181D1A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Register Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const PhoneInputScreen(flow: PhoneAuthFlow.register),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2C6B47),
                side: const BorderSide(color: Color(0xFF97D735), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
              child: const Text(
                'Tạo tài khoản mới',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2C6B47),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoggedInView extends StatelessWidget {
  const _LoggedInView();

  @override
  Widget build(BuildContext context) {
    final authNotifier = context.watch<AuthNotifier>();
    final isLoggingOut = authNotifier.status == AuthStatus.loading;
    final displayName = authNotifier.displayName;
    final avatarUrl = authNotifier.avatarUrl;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Profile Banner Card
          _buildProfileBanner(context, displayName, avatarUrl, authNotifier),
          const SizedBox(height: 14),

          // 2. Stats Card (2 columns)
          _buildStatsCard(context),
          const SizedBox(height: 20),

          // 3. Section: Đóng góp
          const Text(
            'Đóng góp',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF181D1A),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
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
                _ModernMenuTile(
                  icon: LucideIcons.image,
                  title: 'Ảnh đã gửi',
                  subtitle: 'Giúp cải thiện nhận diện AI',
                  onTap: () {
                    final userId = authNotifier.userId;
                    if (userId == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewFeedbackScreen(userId: userId),
                      ),
                    );
                  },
                  isFirst: true,
                ),
                const Divider(
                  height: 1,
                  indent: 68,
                  endIndent: 16,
                  color: Color(0xFFECEFED),
                ),
                _ModernMenuTile(
                  icon: LucideIcons.messageSquare,
                  title: 'Góp ý ứng dụng',
                  subtitle: 'Chia sẻ trải nghiệm của bạn',
                  onTap: () {
                    _showAppFeedbackSheet(context, authNotifier.userId);
                  },
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. Section: Tài khoản
          const Text(
            'Tài khoản',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF181D1A),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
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
                _ModernMenuTile(
                  icon: LucideIcons.userCog,
                  title: 'Chỉnh sửa hồ sơ cá nhân',
                  subtitle: 'Đổi tên và ảnh đại diện',
                  onTap: () => _showEditNameDialog(
                    context,
                    authNotifier,
                    displayName,
                  ),
                  isFirst: true,
                ),
                const Divider(
                  height: 1,
                  indent: 68,
                  endIndent: 16,
                  color: Color(0xFFECEFED),
                ),
                _ModernMenuTile(
                  icon: LucideIcons.keyRound,
                  title: 'Đổi mật khẩu',
                  subtitle: 'Cập nhật mật khẩu đăng nhập',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PhoneInputScreen(
                          flow: PhoneAuthFlow.forgotPassword,
                        ),
                      ),
                    );
                  },
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 5. Logout Button
          _buildLogoutButton(context, isLoggingOut, authNotifier),
        ],
      ),
    );
  }

  Widget _buildProfileBanner(
    BuildContext context,
    String displayName,
    String? avatarUrl,
    AuthNotifier authNotifier,
  ) {
    final initials = displayName.trim().isNotEmpty
        ? displayName
            .trim()
            .substring(0, displayName.trim().length >= 2 ? 2 : 1)
            .toUpperCase()
        : 'TK';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFD4F2A7),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
            child: avatarUrl == null
                ? Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF181D1A),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF181D1A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF16A34A),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Đã kết nối',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF2C6B47),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showEditNameDialog(context, authNotifier, displayName),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.pencil,
                    size: 14,
                    color: Color(0xFF181D1A),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Sửa',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF181D1A),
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

  Widget _buildStatsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A181D1A),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ImagesListScreen()),
                );
              },
              child: const Row(
                children: [
                  Icon(LucideIcons.scan, size: 20, color: Color(0xFF2C6B47)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TODO: Replace with live scan count when backend stats endpoint is wired
                        Text(
                          '24',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF181D1A),
                          ),
                        ),
                        Text(
                          'Cây đã quét',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6C7570),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: Color(0xFF9AA39E),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            height: 36,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: const Color(0xFFECEFED),
          ),
          Expanded(
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ImagesListScreen()),
                );
              },
              child: const Row(
                children: [
                  Icon(
                    LucideIcons.bookmark,
                    size: 20,
                    color: Color(0xFF2C6B47),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TODO: Replace with live saved count when backend stats endpoint is wired
                        Text(
                          '12',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF181D1A),
                          ),
                        ),
                        Text(
                          'Cây đã lưu',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6C7570),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: Color(0xFF9AA39E),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TẠM ẨN: dialog đổi tên (dùng lại khi bật nút sửa tên).
  // ignore: unused_element
  Future<void> _showEditNameDialog(
    BuildContext context,
    AuthNotifier authNotifier,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Đổi tên người dùng',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          maxLength: 50,
          decoration: InputDecoration(
            hintText: 'Nhập tên mới...',
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF3F4F6),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (value) => Navigator.pop(ctx, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Hủy', style: TextStyle(color: Colors.grey.shade700)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (newName == null) return;
    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == currentName) return;

    final ok = await authNotifier.updateDisplayName(trimmed);
    if (!context.mounted) return;
    if (!ok) {
      final msg = authNotifier.errorMessage ?? 'Không thể đổi tên.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Widget _buildLogoutButton(
    BuildContext context,
    bool isLoggingOut,
    AuthNotifier authNotifier,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: isLoggingOut
            ? null
            : () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Text(
                      'Xác nhận đăng xuất',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    content: const Text(
                      'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản này?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Hủy',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          authNotifier.logout();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                );
              },
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFFDC2626),
          side: const BorderSide(color: Color(0xFFECEFED), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
        ),
        child: isLoggingOut
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFFDC2626),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.logOut,
                    size: 20,
                    color: Color(0xFFDC2626),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Đăng xuất',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ModernMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isFirst;
  final bool isLast;

  const _ModernMenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(20) : Radius.zero,
          bottom: isLast ? const Radius.circular(20) : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F0E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: const Color(0xFF2C6B47)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF181D1A),
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6C7570),
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: Color(0xFF9AA39E),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showAppFeedbackSheet(BuildContext context, String? userId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AppFeedbackBottomSheet(userId: userId),
  );
}

class _AppFeedbackBottomSheet extends StatefulWidget {
  final String? userId;
  const _AppFeedbackBottomSheet({this.userId});

  @override
  State<_AppFeedbackBottomSheet> createState() => _AppFeedbackBottomSheetState();
}

class _AppFeedbackBottomSheetState extends State<_AppFeedbackBottomSheet> {
  int _rating = 5;
  String _feedbackType = 'ui';
  final _contentController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;

  final Map<String, String> _types = {
    'ui': 'Giao diện & Trải nghiệm',
    'feature': 'Đề xuất tính năng mới',
    'data': 'Độ chính xác nhận diện',
    'bug': 'Báo lỗi ứng dụng',
    'other': 'Ý kiến khác',
  };

  @override
  void dispose() {
    _contentController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _contentController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập nội dung góp ý.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final success = await AppFeedbackService.sendFeedback(
      rating: _rating,
      feedbackType: _feedbackType,
      content: text,
      userId: widget.userId,
      contactEmail: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Cảm ơn bạn!'),
            ],
          ),
          content: const Text(
            'Ý kiến của bạn đã được gửi đến ban quản trị để cải thiện ứng dụng.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể gửi đóng góp. Vui lòng thử lại sau.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Đóng góp ý kiến về ứng dụng',
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Ý kiến của bạn giúp chúng tôi hoàn thiện ứng dụng PlantVision tốt hơn.',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final starIndex = index + 1;
                return IconButton(
                  icon: Icon(
                    starIndex <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.amber,
                    size: 36,
                  ),
                  onPressed: () => setState(() => _rating = starIndex),
                );
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _feedbackType,
              decoration: InputDecoration(
                labelText: 'Chủ đề đóng góp',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: _types.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _feedbackType = val);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Nhập nội dung chia sẻ, góp ý hoặc lỗi bạn gặp...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'Email liên hệ lại (không bắt buộc)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: _isSubmitting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Gửi đóng góp', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
