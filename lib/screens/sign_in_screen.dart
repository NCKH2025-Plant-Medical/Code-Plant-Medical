import 'package:thunghiem1/widgets/error_dialog.dart' as thunghiem1_dialog;
import 'package:thunghiem1/screens/auth/phone_input_screen.dart' as thunghiem1;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/screens/shell/main_shell.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isSocialLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    if (isError) {
      thunghiem1_dialog.showErrorDialog(
        context,
        message,
        title: 'Lỗi đăng nhập',
      );
    } else {
      thunghiem1_dialog.showErrorDialog(context, message, title: 'Thành công');
    }
  }

  /// Sau khi đăng nhập thành công → quay về màn hình Home (không phải Account).
  void _goToHome() {
    MainShell.goHome();
  }

  Future<void> _signInWithEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Vui lòng nhập đầy đủ email và mật khẩu');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthNotifier>();
      final success = await auth.login(username: email, password: password);
      if (mounted) {
        if (success) {
          _goToHome();
        } else {
          _showSnackBar(auth.errorMessage ?? 'Đăng nhập thất bại');
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSocialLogin(Future<bool> Function() loginFn) async {
    setState(() => _isSocialLoading = true);
    try {
      final auth = context.read<AuthNotifier>();
      final success = await loginFn();
      if (mounted) {
        if (success) {
          _goToHome();
        } else if (auth.errorMessage != null) {
          _showSnackBar(auth.errorMessage!);
        }
      }
    } finally {
      if (mounted) setState(() => _isSocialLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: _buildForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFFECEFED)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A181D1A),
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                LucideIcons.chevronLeft,
                size: 20,
                color: Color(0xFF181D1A),
              ),
            ),
          ),
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.leaf, size: 18, color: Color(0xFF4A7C2C)),
              SizedBox(width: 6),
              Text(
                'Plant Vision',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF181D1A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Đăng nhập',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Color(0xFF181D1A),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),

        // Form Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A181D1A),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tên đăng nhập',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF181D1A),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 14.5),
                decoration: InputDecoration(
                  hintText: 'Nhập tên đăng nhập',
                  hintStyle: const TextStyle(color: Color(0xFF9AA39E)),
                  prefixIcon: const Icon(
                    LucideIcons.user,
                    size: 18,
                    color: Color(0xFF6C7570),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF2F4F3),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9999),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Mật khẩu',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF181D1A),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: const TextStyle(fontSize: 14.5),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  hintStyle: const TextStyle(color: Color(0xFF9AA39E)),
                  prefixIcon: const Icon(
                    LucideIcons.lock,
                    size: 18,
                    color: Color(0xFF6C7570),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? LucideIcons.eyeOff : LucideIcons.eye,
                      color: const Color(0xFF6C7570),
                      size: 18,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF2F4F3),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(9999),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Quên mật khẩu
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const thunghiem1.PhoneInputScreen(
                          flow: thunghiem1.PhoneAuthFlow.forgotPassword,
                        ),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Quên mật khẩu?',
                    style: TextStyle(
                      color: Color(0xFF2C6B47),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Nút Đăng nhập
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isLoading || _isSocialLoading ? null : _signInWithEmail,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF97D735),
              foregroundColor: const Color(0xFF181D1A),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF181D1A),
                    ),
                  )
                : const Text(
                    'Đăng nhập',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 20),

        // Divider
        const Row(
          children: [
            Expanded(child: Divider(color: Color(0xFFECEFED), thickness: 1)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Hoặc đăng nhập với',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6C7570),
                ),
              ),
            ),
            Expanded(child: Divider(color: Color(0xFFECEFED), thickness: 1)),
          ],
        ),
        const SizedBox(height: 14),

        // Social Buttons Row: Google | Facebook
        Row(
          children: [
            Expanded(
              child: _buildSocialOutlineButton(
                label: 'Google',
                onPressed: _isSocialLoading || _isLoading
                    ? () {}
                    : () => _handleSocialLogin(
                        () => context.read<AuthNotifier>().signInWithGoogle(),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSocialOutlineButton(
                label: 'Facebook',
                onPressed: _isSocialLoading || _isLoading
                    ? () {}
                    : () => _handleSocialLogin(
                        () => context.read<AuthNotifier>().signInWithFacebook(),
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        Center(
          child: TextButton(
            onPressed: _isSocialLoading || _isLoading
                ? null
                : () => _handleSocialLogin(
                    () => context
                        .read<AuthNotifier>()
                        .signInWithFacebookViaFirebase(),
                  ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Dùng tài khoản Facebook khác',
              style: TextStyle(
                color: Color(0xFF6C7570),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Footer chuyển sang đăng ký
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Chưa có tài khoản? ',
                style: TextStyle(color: Color(0xFF6C7570), fontSize: 13),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const thunghiem1.PhoneInputScreen(
                        flow: thunghiem1.PhoneAuthFlow.register,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Tạo tài khoản',
                  style: TextStyle(
                    color: Color(0xFF2C6B47),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialOutlineButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFECEFED), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          backgroundColor: Colors.white,
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF181D1A),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
