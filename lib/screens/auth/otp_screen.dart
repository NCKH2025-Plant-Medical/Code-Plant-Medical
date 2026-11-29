import 'package:thunghiem1/widgets/error_dialog.dart' as thunghiem1_dialog;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/screens/auth/phone_input_screen.dart';
import 'package:thunghiem1/screens/auth/register_details_screen.dart';
import 'package:thunghiem1/screens/auth/reset_password_screen.dart';

/// OTP verification screen — shared by both the Register and ForgotPassword
/// flows via [PhoneAuthFlow].
///
/// On successful OTP verification:
/// - Register flow  → navigates to [RegisterDetailsScreen] with the Firebase
///   id-token, which then calls the backend and pops back to Account tab.
/// - ForgotPassword → navigates to [ResetPasswordScreen] with the id-token.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.flow});

  final PhoneAuthFlow flow;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  // ── OTP input ──────────────────────────────────────────────────────────────
  final _pinController = TextEditingController();
  final _pinFocus = FocusNode();

  // ── Countdown timer ───────────────────────────────────────────────────────
  static const _countdownSeconds = 60;
  int _secondsLeft = _countdownSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocus.dispose();
    _timer?.cancel();
    super.dispose();
  }

  // ── Countdown logic ───────────────────────────────────────────────────────

  void _startCountdown() {
    _secondsLeft = _countdownSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft == 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  bool get _canResend => _secondsLeft == 0;

  // ── Resend OTP ─────────────────────────────────────────────────────────────

  Future<void> _resend() async {
    if (!_canResend) return;
    _pinController.clear();
    final auth = context.read<AuthNotifier>();
    final success = await auth.resendOtp();
    if (!mounted) return;
    if (success) {
      _startCountdown();
      thunghiem1_dialog.showErrorDialog(
        context,
        'Mã xác minh mới đã được gửi tới ${auth.pendingPhone ?? ""}',
        title: 'Thành công',
      );
    } else {
      _showError(auth.errorMessage ?? 'Gửi lại thất bại.');
    }
  }

  // ── Verify OTP → backend call ─────────────────────────────────────────────

  /// Called when the user taps "Xác nhận" or when Pinput auto-submits
  /// after all 6 digits are entered.
  Future<void> _verify(String code) async {
    if (code.length != 6) {
      _showError('Vui lòng nhập đủ 6 chữ số.');
      return;
    }

    final auth = context.read<AuthNotifier>();

    // ── Step 2: verify OTP with Firebase → get firebase_id_token ───────────
    final idToken = await auth.verifyOtp(code);

    if (!mounted) return;

    if (idToken == null) {
      // Error set by notifier; show it and clear the pin for retry.
      _showError(auth.errorMessage ?? 'Mã OTP không hợp lệ.');
      _pinController.clear();
      return;
    }

    // ── Navigate to the appropriate details screen ──────────────────────────
    if (widget.flow == PhoneAuthFlow.register) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RegisterDetailsScreen(
            firebaseIdToken: idToken,
            phoneNumber: auth.pendingPhone ?? '',
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(
            firebaseIdToken: idToken,
            phoneNumber: auth.pendingPhone ?? '',
          ),
        ),
      );
    }
  }

  void _showError(String msg) {
    thunghiem1_dialog.showErrorDialog(context, msg, title: 'Lỗi');
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final isLoading = auth.status == AuthStatus.loading;
    final phone = auth.pendingPhone ?? '';

    // ── Pinput theme ───────────────────────────────────────────────────────
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 54,
      textStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF181D1A),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.transparent, width: 1.5),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: const Color(0xFF97D735), width: 2),
        color: Colors.white,
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: const Color(0xFFE6F0E8),
        border: Border.all(color: const Color(0xFF2C6B47), width: 1.5),
      ),
    );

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
                    onTap: () {
                      _timer?.cancel();
                      Navigator.pop(context);
                    },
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
                        LucideIcons.messageSquare,
                        size: 26,
                        color: Color(0xFF181D1A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Nhập mã xác minh',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF181D1A),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Nhập mã 6 số đã gửi qua SMS đến ',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6C7570),
                          ),
                        ),
                        Text(
                          phone,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF181D1A),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            _timer?.cancel();
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Đổi số điện thoại',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2C6B47),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // OTP Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 22,
                      ),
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
                      child: Center(
                        child: Pinput(
                          controller: _pinController,
                          focusNode: _pinFocus,
                          length: 6,
                          defaultPinTheme: defaultPinTheme,
                          focusedPinTheme: focusedPinTheme,
                          submittedPinTheme: submittedPinTheme,
                          keyboardType: TextInputType.number,
                          autofocus: true,
                          onCompleted: isLoading ? null : (pin) => _verify(pin),
                          hapticFeedbackType: HapticFeedbackType.lightImpact,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Countdown / Resend
                    Center(
                      child: _canResend
                          ? TextButton(
                              onPressed: isLoading ? null : _resend,
                              child: const Text(
                                'Gửi lại mã xác minh',
                                style: TextStyle(
                                  color: Color(0xFF2C6B47),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Gửi lại mã sau ',
                                  style: TextStyle(
                                    color: Color(0xFF6C7570),
                                    fontSize: 14,
                                  ),
                                ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Text(
                                    '00:${_secondsLeft.toString().padLeft(2, '0')}',
                                    key: ValueKey(_secondsLeft),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF181D1A),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 24),

                    // Verify button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => _verify(_pinController.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF97D735),
                          foregroundColor: const Color(0xFF181D1A),
                          disabledBackgroundColor: const Color(0xFFF2F4F3),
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
                                'Xác nhận',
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
            ),
          ],
        ),
      ),
    );
  }
}
