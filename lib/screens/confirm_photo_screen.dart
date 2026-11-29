import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;
import 'package:lucide_icons/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/core/image_compress.dart';
import 'package:thunghiem1/screens/results_screen.dart';
import 'package:thunghiem1/services/api_service.dart';
import 'package:thunghiem1/services/review_feedback_service.dart';
import 'package:thunghiem1/widgets/corner_brackets.dart';
import 'package:thunghiem1/widgets/error_dialog.dart';

/// Màn hình xác nhận ảnh trước khi gửi lên server nhận diện
/// Thiết kế bám sát media_1795787290318_088a938b.jpg và plant_vision_universal_ui_skill.md
class ConfirmPhotoScreen extends StatefulWidget {
  final String imagePath;

  const ConfirmPhotoScreen({
    super.key,
    required this.imagePath,
  });

  @override
  State<ConfirmPhotoScreen> createState() => _ConfirmPhotoScreenState();
}

class _ConfirmPhotoScreenState extends State<ConfirmPhotoScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();

  late AnimationController _scanController;
  late Animation<double> _scanAnimation;

  bool _isScanning = false;
  int _rotationQuarterTurns = 0;
  double _brightness = 1.0;
  bool _isCropGuideActive = false;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scanAnimation = CurvedAnimation(
      parent: _scanController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  /// Lấy tọa độ GPS hiện tại (chạy ngầm, không chặn luồng).
  Future<Position?> _getCurrentPosition() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// Xoay ảnh nếu người dùng có bấm công cụ "Xoay ảnh"
  Future<String> _getFinalProcessedImagePath() async {
    if (_rotationQuarterTurns == 0 && _brightness == 1.0) {
      return widget.imagePath;
    }
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      img.Image? decoded = img.decodeImage(bytes);
      if (decoded == null) return widget.imagePath;

      if (_rotationQuarterTurns != 0) {
        decoded = img.copyRotate(decoded, angle: _rotationQuarterTurns * 90);
      }
      if (_brightness > 1.0) {
        decoded = img.adjustColor(decoded, brightness: _brightness);
      }

      final tempDir = await getTemporaryDirectory();
      final processedPath =
          '${tempDir.path}/pv_proc_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(processedPath).writeAsBytes(img.encodeJpg(decoded, quality: 90));
      return processedPath;
    } catch (_) {
      return widget.imagePath;
    }
  }

  /// Xử lý gửi ảnh nhận diện:
  /// - Kích hoạt hiệu ứng laser scanning lên xuống trên ảnh
  /// - Bắt buộc hiệu ứng quét chạy tối thiểu 2 giây để đảm bảo trải nghiệm UX mượt mà
  /// - Gọi compressImageForUpload + predictImage + GPS
  Future<void> _handleConfirmAndPredict() async {
    if (!mounted || _isScanning) return;
    setState(() => _isScanning = true);
    _scanController.repeat(reverse: true);

    final stopwatch = Stopwatch()..start();

    Map<String, dynamic>? result;
    Object? error;
    Position? capturePosition;
    String? feedbackImagePath;

    try {
      final pathToUse = await _getFinalProcessedImagePath();
      final compressedPath = await compressImageForUpload(pathToUse);
      feedbackImagePath = compressedPath;

      final results = await Future.wait<dynamic>([
        _apiService
            .predictImage(compressedPath)
            .timeout(const Duration(seconds: 30)),
        _getCurrentPosition(),
      ]);
      result = results[0] as Map<String, dynamic>;
      capturePosition = results[1] as Position?;
    } on TimeoutException {
      error = Exception('Quá thời gian chờ. Vui lòng thử lại.');
    } catch (e) {
      error = e;
    }

    // Đảm bảo hiệu ứng quét chạy ít nhất 2.0 giây
    stopwatch.stop();
    final remainingMs = 2000 - stopwatch.elapsedMilliseconds;
    if (remainingMs > 0) {
      await Future.delayed(Duration(milliseconds: remainingMs));
    }

    if (!mounted) return;
    setState(() => _isScanning = false);
    _scanController.stop();

    if (error != null) {
      final msg = error.toString().replaceAll('Exception: ', '');
      showErrorDialog(context, msg, title: 'Lỗi');
      return;
    }

    // Kiểm tra kết quả: nếu status là "unknown" hoặc predictions rỗng
    final status = result?['status']?.toString() ?? '';
    final predictions = result?['predictions'];
    final bool isUnknown =
        status == 'unknown' || (predictions is List && predictions.isEmpty);

    if (isUnknown) {
      final message = result?['message']?.toString() ??
          'Không nhận diện được. Vui lòng thử lại với ảnh rõ hơn.';
      final send = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Không nhận diện được'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Đóng'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Gửi ảnh cho chuyên gia'),
            ),
          ],
        ),
      );
      if (send == true && mounted && feedbackImagePath != null) {
        final userId = context.read<AuthNotifier>().userId;
        if (userId == null) {
          showErrorDialog(
            context,
            'Vui lòng đăng nhập để gửi và quản lý ảnh của bạn.',
            title: 'Cần đăng nhập',
          );
          return;
        }
        try {
          final sent = await ReviewFeedbackService.askAndSubmit(
            context,
            imagePath: feedbackImagePath,
            prediction: result!,
            source: 'low_confidence',
            userId: userId,
          );
          if (sent && mounted) {
            await showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Cảm ơn bạn!'),
                content: const Text(
                  'Ảnh đã được gửi để chuyên gia thẩm định và cải thiện AI. '
                  'Bạn có thể xem hoặc rút lại đồng ý trong Hồ sơ cá nhân.',
                ),
                actions: [
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            );
          }
        } catch (_) {
          if (mounted) {
            showErrorDialog(
              context,
              'Không thể gửi ảnh. Vui lòng thử lại.',
              title: 'Lỗi',
            );
          }
        }
      }
      return;
    }

    // Chuyển sang ResultScreen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          result: result!,
          pathImg: widget.imagePath,
          feedbackImagePath: feedbackImagePath,
          capturePosition: capturePosition,
        ),
      ),
    );
  }

  /// Mở xem toàn màn hình để phóng to thu nhỏ kiểm tra chi tiết lá
  void _showFullImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black87,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: RotatedBox(
                  quarterTurns: _rotationQuarterTurns,
                  child: Image.file(
                    File(widget.imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white24,
                  ),
                  child: const Icon(LucideIcons.x, color: Colors.white, size: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F5),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            _buildTopBar(context),

            // Content Scroll
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  children: [
                    // Main Photo Preview Card
                    _buildPhotoCard(context, screenHeight),

                    // Tools Row (Cắt ảnh, Xoay ảnh, Chỉnh sáng)
                    _buildToolsRow(),

                    // Tip Card (Mẹo nhận diện chính xác)
                    _buildTipCard(),

                    // Action Buttons (Xác nhận & Nhận diện, Chụp lại)
                    _buildActionButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Top App Bar với nút Back, Tiêu đề, More và Avatar
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
          GestureDetector(
            onTap: () {
              if (!_isScanning) Navigator.of(context).pop();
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

          // Title
          const Text(
            'Xác nhận nhận diện',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF181D1A),
              letterSpacing: -0.2,
            ),
          ),

          // Right cluster: More + Avatar MA
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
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
                  LucideIcons.moreVertical,
                  size: 18,
                  color: Color(0xFF181D1A),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFD4F2A7),
                ),
                child: const Center(
                  child: Text(
                    'MA',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF181D1A),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Photo Preview Card với 4 góc brackets, nút zoom và hiệu ứng quét Laser
  Widget _buildPhotoCard(BuildContext context, double screenHeight) {
    final cardHeight = (screenHeight * 0.44).clamp(300.0, 420.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      height: cardHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A181D1A),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Photo Image with rotation and brightness matrix
            ColorFiltered(
              colorFilter: ColorFilter.matrix([
                _brightness, 0, 0, 0, 0,
                0, _brightness, 0, 0, 0,
                0, 0, _brightness, 0, 0,
                0, 0, 0, 1, 0,
              ]),
              child: RotatedBox(
                quarterTurns: _rotationQuarterTurns,
                child: Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFFF2F4F3),
                    child: const Center(
                      child: Icon(
                        LucideIcons.leaf,
                        size: 48,
                        color: Color(0xFF9AA39E),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Optional Crop Guide Overlay
            if (_isCropGuideActive)
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF97D735).withValues(alpha: 0.8),
                      width: 1.5,
                    ),
                  ),
                ),
              ),

            // 4 Corner Brackets
            const Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: CustomPaint(
                  painter: CornerBracketsPainter(
                    color: Colors.white,
                    length: 30,
                    strokeWidth: 3.5,
                    radius: 12,
                  ),
                ),
              ),
            ),

            // Center Focus Reticle Dot
            Center(
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: const Color(0xFF97D735),
                    width: 3.5,
                  ),
                ),
              ),
            ),

            // Zoom / Inspect Button (bottom right)
            Positioned(
              right: 16,
              bottom: 16,
              child: GestureDetector(
                onTap: () => _showFullImage(context),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.search,
                    size: 20,
                    color: Color(0xFF181D1A),
                  ),
                ),
              ),
            ),

            // HIỆU ỨNG QUÉT LASER LÊN XUỐNG KHI ĐANG NHẬN DIỆN
            if (_isScanning)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final h = constraints.maxHeight;
                    return AnimatedBuilder(
                      animation: _scanAnimation,
                      builder: (context, child) {
                        final topPos = _scanAnimation.value * (h - 24);
                        return Stack(
                          children: [
                            // Soft Green Ambient Scanner Tint
                            Container(
                              color: const Color(0xFF97D735).withValues(alpha: 0.08),
                            ),

                            // Floating AI Tech Status Badge
                            Positioned(
                              top: 16,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xCC181D1A),
                                    borderRadius: BorderRadius.circular(9999),
                                    border: Border.all(
                                      color: const Color(0xFF97D735).withValues(alpha: 0.7),
                                      width: 1.2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x4097D735),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFF97D735),
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'AI đang phân tích cấu trúc lá...',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Moving Laser Beam with trailing glow
                            Positioned(
                              top: topPos,
                              left: 0,
                              right: 0,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Trailing glow
                                  Container(
                                    height: 28,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          const Color(0xFF97D735).withValues(alpha: 0.0),
                                          const Color(0xFF97D735).withValues(alpha: 0.25),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Core laser beam
                                  Container(
                                    height: 3.5,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0x0097D735),
                                          Color(0xFF97D735),
                                          Color(0xFFFFFFFF),
                                          Color(0xFF97D735),
                                          Color(0x0097D735),
                                        ],
                                        stops: [0.0, 0.2, 0.5, 0.8, 1.0],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color(0xE697D735),
                                          blurRadius: 14,
                                          spreadRadius: 3,
                                        ),
                                        BoxShadow(
                                          color: Colors.white,
                                          blurRadius: 6,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 3 công cụ: Cắt ảnh, Xoay ảnh, Chỉnh sáng
  Widget _buildToolsRow() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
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
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Cắt ảnh
          _buildToolItem(
            icon: LucideIcons.crop,
            label: 'Cắt ảnh',
            isActive: _isCropGuideActive,
            onTap: () {
              setState(() => _isCropGuideActive = !_isCropGuideActive);
            },
          ),

          // Xoay ảnh
          _buildToolItem(
            icon: LucideIcons.rotateCw,
            label: 'Xoay ảnh',
            isActive: _rotationQuarterTurns != 0,
            onTap: () {
              setState(() {
                _rotationQuarterTurns = (_rotationQuarterTurns + 1) % 4;
              });
            },
          ),

          // Chỉnh sáng
          _buildToolItem(
            icon: LucideIcons.sliders,
            label: 'Chỉnh sáng',
            isActive: _brightness > 1.0,
            onTap: () {
              setState(() {
                if (_brightness == 1.0) {
                  _brightness = 1.18;
                } else if (_brightness == 1.18) {
                  _brightness = 1.30;
                } else {
                  _brightness = 1.0;
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToolItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: _isScanning ? null : onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? const Color(0xFFD4F2A7) : const Color(0xFFF2F4F3),
            ),
            child: Icon(
              icon,
              size: 22,
              color: isActive ? const Color(0xFF16A34A) : const Color(0xFF181D1A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: const Color(0xFF181D1A),
            ),
          ),
        ],
      ),
    );
  }

  /// Thẻ Mẹo nhận diện chính xác
  Widget _buildTipCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECEFED)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06181D1A),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFD4F2A7),
            ),
            child: const Center(
              child: Icon(
                LucideIcons.lightbulb,
                size: 20,
                color: Color(0xFF16A34A),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mẹo nhận diện chính xác',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF181D1A),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Đảm bảo toàn bộ phiến lá và gân lá chính nằm rõ trong khung hình để hệ thống Botanica AI phân tích cấu trúc đạt độ chính xác tối ưu.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6C7570),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Nút bấm chính "Xác nhận & Nhận diện" và nút phụ "Chụp lại / Chọn lại"
  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Nút Chính: Xác nhận & Nhận diện
          GestureDetector(
            onTap: _isScanning ? null : _handleConfirmAndPredict,
            child: Container(
              height: 54,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF97D735),
                borderRadius: BorderRadius.circular(9999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x5997D735),
                    blurRadius: 18,
                    spreadRadius: 2,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isScanning)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Color(0xFF181D1A),
                      ),
                    )
                  else
                    const Icon(
                      LucideIcons.sparkles,
                      size: 20,
                      color: Color(0xFF181D1A),
                    ),
                  const SizedBox(width: 10),
                  Text(
                    _isScanning ? 'Đang nhận diện...' : 'Xác nhận & Nhận diện',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF181D1A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Nút Phụ: Chụp lại / Chọn lại
          GestureDetector(
            onTap: () {
              if (!_isScanning) {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(
                  color: const Color(0xFFECEFED),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x06181D1A),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.image,
                    size: 18,
                    color: Color(0xFF181D1A),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Chụp lại / Chọn lại',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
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
}
