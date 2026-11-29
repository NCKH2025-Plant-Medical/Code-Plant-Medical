import 'dart:async';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:thunghiem1/screens/confirm_photo_screen.dart';
import 'package:thunghiem1/widgets/corner_brackets.dart';
import 'package:thunghiem1/widgets/error_dialog.dart';

/// Màn hình Camera nhận diện cây trồng
/// Thiết kế bám sát media_1795787283258_c4bc3d04.jpg và plant_vision_universal_ui_skill.md
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();

  CameraState? _cameraState;
  bool _isProcessing = false;
  bool _showGrid = false;
  String _selectedMode = 'Nhận diện cây';

  /// Mở màn hình xác nhận ảnh trước khi gửi dự đoán
  Future<void> _openConfirmScreen(String path) async {
    if (!mounted || _isProcessing) return;
    _isProcessing = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ConfirmPhotoScreen(imagePath: path),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// Xử lý ảnh chụp hoặc chọn từ thư viện
  Future<void> _handleCapture(BuildContext context, String imagePath) async {
    await _openConfirmScreen(imagePath);
  }

  /// Chọn ảnh từ thư viện thiết bị
  Future<void> _pickFromGallery() async {
    if (_isProcessing) return;
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      if (picked == null) return;
      if (!mounted) return;
      await _handleCapture(context, picked.path);
    } catch (e) {
      if (!mounted) return;
      showErrorDialog(context, e.toString(), title: 'Lỗi');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F5),
      body: SafeArea(
        child: Column(
          children: [
            // Top Action Bar (Nút Đóng X, Flash, Grid)
            _buildTopBar(context),

            // Khung ngắm Camera bo góc 24px với 4 góc brackets và tâm ngắm
            Expanded(
              child: _buildCameraViewfinder(),
            ),

            // Hộp hướng dẫn mẹo đặt lá vào giữa
            _buildTipCard(),

            // Thanh chọn chế độ (Chẩn đoán | Nhận diện cây | Nhật ký vườn)
            _buildModeSelector(),

            // Thanh điều khiển dưới cùng (Thư viện ảnh | Chụp ảnh | Lật camera)
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  /// Thanh tác vụ trên cùng: [X] bên trái, [Flash] [Grid] bên phải
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Nút Đóng (X)
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 44,
              height: 44,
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
                LucideIcons.x,
                size: 20,
                color: Color(0xFF181D1A),
              ),
            ),
          ),

          // Cụm nút bên phải: Flash & Grid
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nút bật/tắt Đèn Flash
              GestureDetector(
                onTap: () {
                  _cameraState?.sensorConfig.switchCameraFlash();
                  setState(() {});
                },
                child: Container(
                  width: 44,
                  height: 44,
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
                  child: StreamBuilder<FlashMode>(
                    stream: _cameraState?.sensorConfig.flashMode$,
                    builder: (context, snapshot) {
                      final isFlashOn = snapshot.data == FlashMode.on ||
                          snapshot.data == FlashMode.always;
                      return Icon(
                        isFlashOn ? LucideIcons.zap : LucideIcons.zapOff,
                        size: 20,
                        color: isFlashOn
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF181D1A),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Nút bật/tắt Lưới Grid 3x3
              GestureDetector(
                onTap: () {
                  setState(() => _showGrid = !_showGrid);
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _showGrid
                        ? const Color(0xFFD4F2A7)
                        : Colors.white,
                    border: Border.all(
                      color: _showGrid
                          ? const Color(0xFF97D735)
                          : const Color(0xFFECEFED),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A181D1A),
                        blurRadius: 12,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    LucideIcons.layoutGrid,
                    size: 20,
                    color: _showGrid
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF181D1A),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Khung ngắm Camera bo góc 24px bọc trong ClipRRect
  Widget _buildCameraViewfinder() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12181D1A),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CameraAwesomeBuilder.custom(
          saveConfig: SaveConfig.photo(),
          onMediaCaptureEvent: (event) {
            if (_isProcessing) return;
            if (event.status == MediaCaptureStatus.success && event.isPicture) {
              event.captureRequest.when(
                single: (single) async {
                  final path = single.file?.path;
                  if (path != null && mounted) {
                    await _handleCapture(context, path);
                  }
                },
              );
            }
          },
          builder: (cameraState, preview) {
            _cameraState = cameraState;
            return Stack(
              fit: StackFit.expand,
              children: [
                // Lưới 3x3 nếu bật
                if (_showGrid) _buildGrid(),

                // 4 góc brackets [ ]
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

                // Tâm ngắm trung tâm (Reticle)
                Center(
                  child: _buildCenterReticle(),
                ),

                // Lưu ý: Đã loại bỏ phần "Đang dò vị trí lá..." theo đúng yêu cầu người dùng
              ],
            );
          },
        ),
      ),
    );
  }

  /// Tâm ngắm trung tâm (Vòng tròn ngoài mờ, chấm tròn giữa xanh viền trắng)
  Widget _buildCenterReticle() {
    return IgnorePointer(
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF97D735).withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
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
            boxShadow: const [
              BoxShadow(
                color: Color(0x3397D735),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lưới grid 3x3 hỗ trợ căn góc chụp
  Widget _buildGrid() {
    return IgnorePointer(
      child: CustomPaint(
        painter: _GridLinesPainter(),
        size: Size.infinite,
      ),
    );
  }

  /// Hộp hướng dẫn mẹo đặt lá cây vào giữa
  Widget _buildTipCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06181D1A),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(
            LucideIcons.info,
            size: 18,
            color: Color(0xFF16A34A),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Đặt hoặc lá cây vào giữa khung hình để nhận diện chính xác hơn.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6C7570),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Thanh chuyển đổi chế độ chụp: Chẩn đoán | Nhận diện cây | Nhật ký vườn
  Widget _buildModeSelector() {
    final modes = ['Chẩn đoán', 'Nhận diện cây', 'Nhật ký vườn'];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F3),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        children: modes.map((mode) {
          final isSelected = _selectedMode == mode;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedMode = mode);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFD4F2A7) : Colors.transparent,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Center(
                  child: Text(
                    mode,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF181D1A)
                          : const Color(0xFF6C7570),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Cụm nút điều khiển đáy: Thư viện ảnh | Chụp ảnh (nổi bật) | Lật camera
  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Nút Thư viện ảnh
          GestureDetector(
            onTap: _pickFromGallery,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A181D1A),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.image,
                    size: 24,
                    color: Color(0xFF181D1A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Thư viện ảnh',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6C7570),
                  ),
                ),
              ],
            ),
          ),

          // Nút Chụp ảnh trung tâm (Vòng sáng ngoài, lõi xanh đậm với icon camera)
          GestureDetector(
            onTap: () {
              if (_isProcessing) return;
              _cameraState?.when(
                onPhotoMode: (picState) => picState.takePhoto(),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFD4F2A7).withValues(alpha: 0.55),
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF97D735),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x5997D735),
                          blurRadius: 16,
                          spreadRadius: 2,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.camera,
                        size: 28,
                        color: Color(0xFF181D1A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Chụp ảnh',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF181D1A),
                  ),
                ),
              ],
            ),
          ),

          // Nút Lật camera
          GestureDetector(
            onTap: () {
              _cameraState?.switchCameraSensor();
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A181D1A),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.refreshCw,
                    size: 22,
                    color: Color(0xFF181D1A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Lật camera',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6C7570),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Painter vẽ lưới đường mảnh 3x3
class _GridLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1.0;

    final stepX = size.width / 3;
    final stepY = size.height / 3;

    // Đường dọc
    canvas.drawLine(Offset(stepX, 0), Offset(stepX, size.height), paint);
    canvas.drawLine(Offset(stepX * 2, 0), Offset(stepX * 2, size.height), paint);

    // Đường ngang
    canvas.drawLine(Offset(0, stepY), Offset(size.width, stepY), paint);
    canvas.drawLine(Offset(0, stepY * 2), Offset(size.width, stepY * 2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
