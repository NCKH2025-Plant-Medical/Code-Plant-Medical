import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';
import 'package:thunghiem1/controllers/auth_notifier.dart';
import 'package:thunghiem1/models/plants_model.dart';
import 'package:thunghiem1/screens/plant_detail_sheet.dart';
import 'package:thunghiem1/screens/history_screen.dart';
import 'package:thunghiem1/services/user_plant_api_service.dart';
import 'package:thunghiem1/services/review_feedback_service.dart';

class ResultScreen extends StatefulWidget {
  final Map<String, dynamic> result;
  final String pathImg;
  final String? feedbackImagePath;
  final UserPlantApiService? userPlantApi;

  /// Tọa độ GPS lúc chụp (null nếu không lấy được).
  final Position? capturePosition;

  const ResultScreen({
    super.key,
    required this.result,
    required this.pathImg,
    this.feedbackImagePath,
    this.capturePosition,
    this.userPlantApi,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final UserPlantApiService _userPlantApi;

  bool _isOpeningSheet = false;
  String? _savingPlantId;
  bool get _isSaving => _savingPlantId != null;
  String? _savedPlantId;
  bool _feedbackSent = false;
  bool _feedbackSending = false;
  List<PlantPrediction> _predictions = [];

  @override
  void initState() {
    super.initState();
    _userPlantApi = widget.userPlantApi ?? UserPlantApiService();
    _predictions = PlantPrediction.listFrom(widget.result);
  }

  @override
  void dispose() {
    if (widget.userPlantApi == null) _userPlantApi.dispose();
    super.dispose();
  }

  void _openDetailSheet(PlantPrediction plant) async {
    if (_isOpeningSheet) return;

    setState(() => _isOpeningSheet = true);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PlantDetailSheet(prediction: plant),
    );

    if (mounted) {
      setState(() => _isOpeningSheet = false);
    }
  }

  // ── Lưu vào Lịch sử & Bản đồ ─────────────────────────────────────────────

  /// Lưu cây đã chọn vào lịch sử + bản đồ.
  ///
  /// Yêu cầu:
  ///   • Nút hành động nổi bật kết quả Top Match (hoặc cạnh nút "Xem chi tiết").
  ///   • Nhấn → hiển thị loading spinner trên nút.
  ///   • Gọi API → thành công: Snackbar xanh "Đã lưu cây vào Lịch sử và bản đồ!".
  ///   • Vô hiệu hóa nút (đổi thành "Đã lưu") để tránh bấm trùng.
  Future<void> _saveToHistoryAndMap(PlantPrediction plant) async {
    if (_isSaving || _savedPlantId != null) return;
    setState(() => _savingPlantId = plant.plantId);

    try {
      final saved = await _userPlantApi.saveUserPlant(
        imagePath: widget.pathImg,
        name: plant.commonName,
        plantId: plant.plantId,
        scientificName: plant.scientificName,
        confidence: plant.confidence,
        latitude: widget.capturePosition?.latitude,
        longitude: widget.capturePosition?.longitude,
      );

      if (!mounted) return;
      setState(() => _savedPlantId = plant.plantId);
      _showSaveResult(
        message: saved.hasLocation
            ? 'Đã lưu ảnh, thông tin cây và GPS vào Lịch sử và bản đồ!'
            : 'Đã lưu ảnh và thông tin cây vào Lịch sử. Không có GPS để thêm vào bản đồ.',
        isError: false,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceAll('Exception: ', '');
      _showSaveResult(message: msg, isError: true);
    } finally {
      if (mounted) setState(() => _savingPlantId = null);
    }
  }

  void _showSaveResult({required String message, required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _sendFeedback() async {
    if (_feedbackSending || _feedbackSent || widget.feedbackImagePath == null) {
      return;
    }
    final userId = context.read<AuthNotifier>().userId;
    if (userId == null) {
      _showSaveResult(
        message: 'Vui lòng đăng nhập để gửi và quản lý ảnh của bạn.',
        isError: true,
      );
      return;
    }
    setState(() => _feedbackSending = true);
    try {
      final sent = await ReviewFeedbackService.askAndSubmit(
        context,
        imagePath: widget.feedbackImagePath!,
        prediction: widget.result,
        source: 'user_feedback',
        userId: userId,
      );
      if (!mounted || !sent) return;
      setState(() => _feedbackSent = true);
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
    } catch (_) {
      if (mounted) {
        _showSaveResult(
          message: 'Không thể gửi ảnh. Vui lòng thử lại.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _feedbackSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayList = _predictions.take(3).toList();
    if (displayList.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6F5),
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              const Expanded(
                child: Center(
                  child: Text(
                    'Không nhận diện được loại cây nào',
                    style: TextStyle(color: Color(0xFF6C7570), fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final topMatch = displayList.first;
    final suggestions = displayList.skip(1).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F5),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KẾT QUẢ NHẬN DIỆN TỐI ƯU',
                      style: TextStyle(
                        color: Color(0xFF6C7570),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildTopMatchCard(topMatch),
                    ...topMatch.warnings.map(
                      (warning) => Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  LucideIcons.alertTriangle,
                                  size: 16,
                                  color: Color(0xFFD97706),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Cảnh báo cây dễ nhầm',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              warning['warning_text']?.toString() ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF78350F),
                              ),
                            ),
                            Text(
                              'Dễ nhầm với: ${warning['other_plant']?['common_name'] ?? ''}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF78350F),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (suggestions.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      const Text(
                        'CÁC ĐỀ XUẤT KHÁC',
                        style: TextStyle(
                          color: Color(0xFF6C7570),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...suggestions.map((plant) => _buildSuggestionCard(plant)),
                    ],
                    if (_savedPlantId != null) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ImagesListScreen(),
                          ),
                        ),
                        icon: const Icon(
                          LucideIcons.history,
                          size: 18,
                          color: Color(0xFF2C6B47),
                        ),
                        label: const Text(
                          'Xem lịch sử đã lưu',
                          style: TextStyle(
                            color: Color(0xFF2C6B47),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildWarningBox(),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          LucideIcons.camera,
                          size: 20,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Chụp lại',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF181D1A),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9999),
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

  Widget _buildHeader(BuildContext context) {
    final auth = context.watch<AuthNotifier?>();
    final name = auth?.displayName ?? 'MA';
    final initials = name.trim().isNotEmpty
        ? name.trim().substring(0, name.trim().length >= 2 ? 2 : 1).toUpperCase()
        : 'MA';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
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
          const Text(
            'Kết quả nhận diện',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF181D1A),
              letterSpacing: -0.2,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () {
                  // TODO: Wire share action when share feature is available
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
                    LucideIcons.share2,
                    size: 18,
                    color: Color(0xFF181D1A),
                  ),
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
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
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

  Widget _buildTopMatchCard(PlantPrediction plant) {
    final hasWarnings = plant.warnings.isNotEmpty;

    return Container(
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
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: Image.file(
                  File(widget.pathImg),
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    if (plant.imageUrl != null) {
                      return Image.network(
                        plant.imageUrl!,
                        height: 210,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imageFallback(210),
                      );
                    }
                    return _imageFallback(210);
                  },
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Độ tin cậy ${plant.confidenceLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF181D1A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 14,
                right: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xAA181D1A),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: const Text(
                    'Ảnh bạn chụp',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.commonName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: Color(0xFF181D1A),
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 18,
                  child: Marquee(
                    text: plant.scientificName,
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                      color: Color(0xFF6C7570),
                    ),
                    blankSpace: 30,
                    velocity: 30,
                    pauseAfterRound: const Duration(seconds: 1),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // TODO: Replace with plant family field if added to PlantPrediction model
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4F3),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: const Text(
                        'Thảo dược',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6C7570),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: hasWarnings
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            hasWarnings
                                ? LucideIcons.alertTriangle
                                : LucideIcons.shieldCheck,
                            size: 13,
                            color: hasWarnings
                                ? const Color(0xFFD97706)
                                : const Color(0xFF16A34A),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            hasWarnings ? 'Cần lưu ý' : 'An toàn',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: hasWarnings
                                  ? const Color(0xFFB45309)
                                  : const Color(0xFF15803D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => _openDetailSheet(plant),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF97D735),
                            foregroundColor: const Color(0xFF181D1A),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Xem chi tiết',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF181D1A),
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                LucideIcons.arrowRight,
                                size: 18,
                                color: Color(0xFF181D1A),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _SaveButton(
                      isSaving: _savingPlantId == plant.plantId,
                      isSaved: _savedPlantId == plant.plantId,
                      disabled: _isSaving || _savedPlantId != null,
                      onPressed: () => _saveToHistoryAndMap(plant),
                    ),
                  ],
                ),
                if (widget.feedbackImagePath != null &&
                    widget.result['feedback_token'] != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: _feedbackSent || _feedbackSending
                          ? null
                          : _sendFeedback,
                      icon: _feedbackSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _feedbackSent
                                  ? LucideIcons.checkCircle
                                  : LucideIcons.heartHandshake,
                              size: 18,
                            ),
                      label: Text(
                        _feedbackSent ? 'Đã gửi ảnh' : 'Gửi ảnh cải thiện AI',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2C6B47),
                        side: const BorderSide(color: Color(0xFFD4F2A7), width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback(double height) {
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFFF2F4F3),
      child: const Center(
        child: Icon(
          LucideIcons.leaf,
          size: 40,
          color: Color(0xFF9AA39E),
        ),
      ),
    );
  }

  /// Nút "Lưu" hoặc đề xuất khác
  Widget _buildSuggestionCard(PlantPrediction plant) {
    return GestureDetector(
      onTap: () => _openDetailSheet(plant),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                plant.imageUrl ?? '',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 60,
                  height: 60,
                  color: const Color(0xFFF2F4F3),
                  child: const Icon(
                    LucideIcons.leaf,
                    size: 24,
                    color: Color(0xFF9AA39E),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plant.commonName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF181D1A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 16,
                    child: Marquee(
                      text: plant.scientificName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF6C7570),
                      ),
                      blankSpace: 30,
                      velocity: 30,
                      pauseAfterRound: const Duration(seconds: 1),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Độ tin cậy ${plant.confidenceLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C6B47),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _SaveIconButton(
              isSaving: _savingPlantId == plant.plantId,
              isSaved: _savedPlantId == plant.plantId,
              disabled: _isSaving || _savedPlantId != null,
              onPressed: () => _saveToHistoryAndMap(plant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.info,
            size: 18,
            color: Color(0xFF6C7570),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Nếu chưa chắc chắn, hãy chụp thêm ảnh ở nhiều góc hoặc gửi ảnh cho chuyên gia tư vấn.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6C7570),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Nút lưu ─────────────────────────────────────────────────────────────────

/// Nút lớn "Lưu" cho Top Match.
class _SaveButton extends StatelessWidget {
  final bool isSaving;
  final bool isSaved;
  final bool disabled;
  final VoidCallback onPressed;

  const _SaveButton({
    required this.isSaving,
    required this.isSaved,
    required this.disabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: isSaving || disabled ? null : onPressed,
        icon: isSaving
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF181D1A),
                ),
              )
            : Icon(
                isSaved ? LucideIcons.check : LucideIcons.bookmark,
                color: const Color(0xFF181D1A),
                size: 18,
              ),
        label: Text(
          isSaving ? 'Đang lưu' : (isSaved ? 'Đã lưu' : 'Lưu'),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Color(0xFF181D1A),
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSaved ? const Color(0xFFD4F2A7) : Colors.white,
          foregroundColor: const Color(0xFF181D1A),
          elevation: 0,
          side: const BorderSide(color: Color(0xFFECEFED), width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
        ),
      ),
    );
  }
}

/// Nút icon nhỏ cho danh sách "đề xuất khác".
class _SaveIconButton extends StatelessWidget {
  final bool isSaving;
  final bool isSaved;
  final bool disabled;
  final VoidCallback onPressed;

  const _SaveIconButton({
    required this.isSaving,
    required this.isSaved,
    required this.disabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: ElevatedButton(
        onPressed: isSaving || disabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSaved
              ? const Color(0xFFD4F2A7)
              : const Color(0xFFF2F4F3),
          foregroundColor: const Color(0xFF181D1A),
          elevation: 0,
          padding: EdgeInsets.zero,
          minimumSize: const Size(40, 40),
          shape: const CircleBorder(),
        ),
        child: isSaving
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF181D1A),
                ),
              )
            : Stack(
                alignment: Alignment.center,
                children: [
                  if (!isSaved)
                    SizedBox(
                      width: 0,
                      height: 0,
                      child: Icon(
                        Icons.bookmark_add_outlined,
                        size: 0,
                        color: Colors.transparent,
                      ),
                    ),
                  Icon(
                    isSaved ? LucideIcons.check : LucideIcons.bookmark,
                    size: 18,
                    color: isSaved
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF181D1A),
                  ),
                ],
              ),
      ),
    );
  }
}
