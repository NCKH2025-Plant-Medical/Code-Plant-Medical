import 'dart:async';
import 'package:thunghiem1/widgets/error_dialog.dart' as thunghiem1_dialog;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/screens/shell/main_shell.dart';

/// Final step of the Registration flow.
///
/// Receives [firebaseIdToken] (from OTP verification) and [phoneNumber]
/// from [OtpScreen], then collects username + password and calls the
/// FastAPI `/api/auth/register` endpoint.
///
/// On success, [Navigator.popUntil] returns the user all the way back
/// to the Account tab, which will automatically show the logged-in view
/// because [AuthNotifier.isAuthenticated] is now `true`.
class RegisterDetailsScreen extends StatefulWidget {
  const RegisterDetailsScreen({
    super.key,
    required this.firebaseIdToken,
    required this.phoneNumber,
  });

  final String firebaseIdToken;
  final String phoneNumber;

  @override
  State<RegisterDetailsScreen> createState() => _RegisterDetailsScreenState();
}

class _RegisterDetailsScreenState extends State<RegisterDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  Timer? _debounce;
  bool _isCheckingUsername = false;
  bool? _isUsernameAvailable;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onUsernameChanged);
  }

  void _onUsernameChanged() {
    final val = _usernameController.text.trim();
    if (val.isEmpty) {
      setState(() {
        _isUsernameAvailable = null;
        _isCheckingUsername = false;
      });
      return;
    }

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    setState(() {
      _isCheckingUsername = true;
      _isUsernameAvailable = null;
    });

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final auth = context.read<AuthNotifier>();
      final isAvailable = await auth.checkUsername(val);
      if (mounted) {
        setState(() {
          _isCheckingUsername = false;
          _isUsernameAvailable = isAvailable;
        });
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController.removeListener(_onUsernameChanged);
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_isCheckingUsername) return; // Wait for check
    if (_isUsernameAvailable == false) {
      thunghiem1_dialog.showErrorDialog(
        context,
        'Tên đăng nhập đã tồn tại',
        title: 'Lỗi',
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthNotifier>();

    // ── Step 4 & 5: backend register → save JWT → update auth state ────────
    final success = await auth.register(
      username: _usernameController.text.trim(),
      phoneNumber: widget.phoneNumber,
      password: _passwordController.text,
      firebaseIdToken: widget.firebaseIdToken,
    );

    if (!mounted) return;

    if (success) {
      // ── Navigation rule: quay về màn hình Home của shell ────────────────
      // popUntil(first) để đóng toàn bộ stack đăng ký (PhoneInput + OTP +
      // RegisterDetails), sau đó yêu cầu MainShell chuyển về tab Home.
      Navigator.of(context).popUntil((route) => route.isFirst);
      MainShell.goHome();
    } else {
      _showError(auth.errorMessage ?? 'Đăng ký thất bại.');
    }
  }

  void _showError(String msg) {
    thunghiem1_dialog.showErrorDialog(context, msg, title: 'Lỗi');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final isLoading = auth.status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F5),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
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
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hoàn tất đăng ký',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF181D1A),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF181D1A),
                            ),
                            child: const Icon(
                              LucideIcons.check,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Số điện thoại đã xác minh',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF181D1A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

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
                            // Username field
                            const _FieldLabel('Tên đăng nhập'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _usernameController,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                hint: 'Ví dụ: nguyenvana',
                                icon: LucideIcons.user,
                                suffix: _isCheckingUsername
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : (_isUsernameAvailable == true
                                        ? const Icon(
                                            LucideIcons.checkCircle2,
                                            color: Color(0xFF16A34A),
                                            size: 18,
                                          )
                                        : (_isUsernameAvailable == false
                                            ? const Icon(
                                                LucideIcons.xCircle,
                                                color: Color(0xFFDC2626),
                                                size: 18,
                                              )
                                            : null)),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Vui lòng nhập tên đăng nhập';
                                }
                                if (_isUsernameAvailable == false) {
                                  return 'Tên đăng nhập đã tồn tại';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Password field
                            const _FieldLabel('Mật khẩu'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                hint: '••••••••',
                                icon: LucideIcons.lock,
                                suffix: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? LucideIcons.eyeOff
                                        : LucideIcons.eye,
                                    size: 18,
                                    color: const Color(0xFF6C7570),
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Vui lòng nhập mật khẩu';
                                }
                                if (v.length < 6) {
                                  return 'Mật khẩu phải từ 6 ký tự';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Confirm Password field
                            const _FieldLabel('Xác nhận mật khẩu'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _confirmController,
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) =>
                                  isLoading ? null : _submit(),
                              decoration: _inputDecoration(
                                hint: '••••••••',
                                icon: LucideIcons.lock,
                                suffix: IconButton(
                                  icon: Icon(
                                    _obscureConfirm
                                        ? LucideIcons.eyeOff
                                        : LucideIcons.eye,
                                    size: 18,
                                    color: const Color(0xFF6C7570),
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Vui lòng xác nhận mật khẩu';
                                }
                                if (v != _passwordController.text) {
                                  return 'Mật khẩu xác nhận không khớp';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            // Submit button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF97D735),
                                  foregroundColor: const Color(0xFF181D1A),
                                  disabledBackgroundColor:
                                      const Color(0xFF97D735)
                                          .withValues(alpha: 0.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                  elevation: 0,
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Color(0xFF181D1A),
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
                                        'Tạo tài khoản',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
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
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA39E)),
      prefixIcon: Icon(icon, size: 18, color: const Color(0xFF6C7570)),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF2F4F3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9999),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}

// ── Helper widget ─────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Colors.black87,
    ),
  );
}
