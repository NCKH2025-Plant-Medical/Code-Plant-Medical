import 'package:thunghiem1/widgets/error_dialog.dart' as thunghiem1_dialog;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/screens/auth/otp_screen.dart';
import 'package:thunghiem1/theme/app_colors.dart';

/// Screen that collects the user's phone number before sending an OTP.
///
/// [flowType] controls whether this is the Registration flow or the
/// Forgot-Password flow — shared UI, different next-step semantics.
enum PhoneAuthFlow { register, forgotPassword }

class PhoneInputScreen extends StatefulWidget {
  const PhoneInputScreen({super.key, required this.flow});

  final PhoneAuthFlow flow;

  @override
  State<PhoneInputScreen> createState() => _PhoneInputScreenState();
}

class _PhoneInputScreenState extends State<PhoneInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  // Selected dial code — defaults to Vietnam (+84).
  String _dialCode = '+84';

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String get _fullPhoneNumber {
    // Strip leading zero from local number (Vietnamese convention).
    final local = _phoneController.text.trim().replaceAll(RegExp(r'^0'), '');
    return '$_dialCode$local';
  }

  String get _title =>
      widget.flow == PhoneAuthFlow.register ? 'Tạo tài khoản' : 'Quên mật khẩu';

  String get _subtitle => widget.flow == PhoneAuthFlow.register
      ? 'Nhập số điện thoại để nhận mã xác minh'
      : 'Nhập số điện thoại đã đăng ký để đặt lại mật khẩu';

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthNotifier>();
    final success = await auth.sendOtp(
      _fullPhoneNumber,
      isRegister: widget.flow == PhoneAuthFlow.register,
    );

    if (!mounted) return;

    if (success) {
      // Navigate to OTP screen and pass the flow type along.
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OtpScreen(flow: widget.flow)),
      );
    } else {
      // Error is already stored in auth.errorMessage — show SnackBar.
      _showError(auth.errorMessage ?? 'Gửi OTP thất bại.');
    }
  }

  void _showError(String msg) {
    thunghiem1_dialog.showErrorDialog(context, msg, title: 'Lỗi');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final isLoading = auth.status == AuthStatus.loading;
    final isRegister = widget.flow == PhoneAuthFlow.register;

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
                    onTap: () => Navigator.pop(context),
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
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4F2A7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          isRegister ? LucideIcons.smartphone : LucideIcons.keyRound,
                          size: 26,
                          color: const Color(0xFF181D1A),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF181D1A),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6C7570),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Phone Input Card
                      Container(
                        padding: const EdgeInsets.all(18),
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
                            Text(
                              isRegister
                                  ? 'Số điện thoại'
                                  : 'Số điện thoại đã đăng ký',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF181D1A),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _DialCodePicker(
                                  selected: _dialCode,
                                  onChanged: (val) =>
                                      setState(() => _dialCode = val),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) =>
                                        isLoading ? null : _submit(),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Nhập số điện thoại',
                                      hintStyle: const TextStyle(
                                        color: Color(0xFF9AA39E),
                                        fontWeight: FontWeight.w400,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFFF2F4F3),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 15,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(9999),
                                        borderSide: BorderSide.none,
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(9999),
                                        borderSide: const BorderSide(
                                          color: Colors.redAccent,
                                          width: 1,
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(9999),
                                        borderSide: const BorderSide(
                                          color: Colors.redAccent,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Vui lòng nhập số điện thoại';
                                      }
                                      if (v.trim().length < 8) {
                                        return 'Số điện thoại không hợp lệ';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Hint
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.messageSquare,
                            size: 15,
                            color: Color(0xFF6C7570),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isRegister
                                ? 'Mã xác minh sẽ được gửi qua SMS, miễn phí.'
                                : 'Mã xác minh sẽ được gửi qua SMS.',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF6C7570),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: isLoading ? null : _submit,
                          icon: isLoading
                              ? const SizedBox.shrink()
                              : const Icon(
                                  LucideIcons.arrowRight,
                                  size: 18,
                                  color: Color(0xFF181D1A),
                                ),
                          label: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF181D1A),
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Gửi mã xác minh',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF181D1A),
                                  ),
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF97D735),
                            foregroundColor: const Color(0xFF181D1A),
                            disabledBackgroundColor:
                                const Color(0xFF97D735).withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            elevation: 0,
                          ),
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
}

// ── Dial-code picker widget ────────────────────────────────────────────────────

class _DialCodePicker extends StatelessWidget {
  const _DialCodePicker({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  static const _codes = {
    '🇻🇳': '+84',
    '🇺🇸': '+1',
    '🇬🇧': '+44',
    '🇯🇵': '+81',
    '🇰🇷': '+82',
    '🇸🇬': '+65',
  };

  @override
  Widget build(BuildContext context) {
    final flag = _codes.entries
        .firstWhere(
          (e) => e.value == selected,
          orElse: () => const MapEntry('🇻🇳', '+84'),
        )
        .key;

    return GestureDetector(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => _CodePickerSheet(
          codes: _codes,
          selected: selected,
          onPick: (code) {
            onChanged(code);
            Navigator.pop(context);
          },
        ),
      ),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 6),
            Text(
              selected,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _CodePickerSheet extends StatelessWidget {
  const _CodePickerSheet({
    required this.codes,
    required this.selected,
    required this.onPick,
  });

  final Map<String, String> codes;
  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Chọn vùng quốc gia',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...codes.entries.map(
            (e) => ListTile(
              leading: Text(e.key, style: const TextStyle(fontSize: 24)),
              title: Text(e.value),
              trailing: e.value == selected
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => onPick(e.value),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
