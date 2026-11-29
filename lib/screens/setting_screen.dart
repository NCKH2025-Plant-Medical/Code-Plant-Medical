import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:thunghiem1/app.dart';
import 'package:thunghiem1/core/app_strings.dart';
import 'package:thunghiem1/theme/app_colors.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _initialized = false;

  late String _draftLanguage;
  late ThemeMode _draftThemeMode;
  late double _draftFontScale;
  late bool _draftAutoFlash;
  late bool _draftSaveToGallery;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final themeNotifier = ThemeScope.of(context);
      _draftLanguage = themeNotifier.languageCode;
      _draftThemeMode = themeNotifier.themeMode;
      _draftFontScale = themeNotifier.fontScale;
      _draftAutoFlash = themeNotifier.autoFlash;
      _draftSaveToGallery = themeNotifier.saveToGallery;
      _initialized = true;
    }
  }

  bool _hasUnsavedChanges(dynamic themeNotifier) {
    return _draftLanguage != themeNotifier.languageCode ||
        _draftThemeMode != themeNotifier.themeMode ||
        _draftFontScale != themeNotifier.fontScale ||
        _draftAutoFlash != themeNotifier.autoFlash ||
        _draftSaveToGallery != themeNotifier.saveToGallery;
  }

  double get _previewFontSize {
    if (_draftFontScale <= 0.92) return 13.0;
    if (_draftFontScale <= 1.05) return 15.0;
    if (_draftFontScale <= 1.2) return 17.5;
    return 20.0;
  }

  Future<void> _confirmAndApply(dynamic themeNotifier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(LucideIcons.checkCircle2, color: Color(0xFF16A34A)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr('confirm_apply_title'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Text(
          context.tr('confirm_apply_body'),
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF97D735),
              foregroundColor: const Color(0xFF181D1A),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            child: Text(
              context.tr('confirm'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await themeNotifier.applySettings(
      themeMode: _draftThemeMode,
      languageCode: _draftLanguage,
      fontScale: _draftFontScale,
      autoFlash: _draftAutoFlash,
      saveToGallery: _draftSaveToGallery,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('settings_saved'))),
    );
  }

  Future<void> _confirmAndReset(dynamic themeNotifier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(LucideIcons.rotateCcw, color: Color(0xFFDC2626)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.tr('confirm_reset_title'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Text(
          context.tr('confirm_reset_body'),
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
            child: Text(
              context.tr('confirm'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await themeNotifier.resetToDefaults();
    if (!mounted) return;
    setState(() {
      _draftLanguage = 'vi';
      _draftThemeMode = ThemeMode.light;
      _draftFontScale = 1.0;
      _draftAutoFlash = true;
      _draftSaveToGallery = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('settings_reset'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = ThemeScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCanvas = isDark ? AppColors.darkBackground : const Color(0xFFF5F6F5);
    final bgSurface = isDark ? AppColors.darkSurface : Colors.white;
    final bgSubtle = isDark ? AppColors.darkSurfaceVariant : const Color(0xFFF2F4F3);
    final textPrimary = isDark ? AppColors.darkOnSurface : const Color(0xFF181D1A);
    final textSecondary = isDark ? Colors.white60 : const Color(0xFF6C7570);
    final borderColor = isDark ? Colors.white12 : const Color(0xFFECEFED);
    final hasChanges = _hasUnsavedChanges(themeNotifier);

    return Scaffold(
      backgroundColor: bgCanvas,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, bgSurface, textPrimary, borderColor),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  _buildLanguageCard(
                    bgSurface,
                    bgSubtle,
                    textPrimary,
                    textSecondary,
                  ),
                  const SizedBox(height: 16),
                  _buildThemeSection(
                    bgSurface,
                    textPrimary,
                    textSecondary,
                    borderColor,
                    isDark,
                  ),
                  const SizedBox(height: 16),
                  _buildFontSizeSection(
                    bgSurface,
                    bgSubtle,
                    textPrimary,
                    textSecondary,
                    borderColor,
                    isDark,
                  ),
                  const SizedBox(height: 16),
                  _buildCameraSupportSection(
                    bgSurface,
                    textPrimary,
                    textSecondary,
                    borderColor,
                    isDark,
                  ),
                  const SizedBox(height: 20),
                  // Nút xác nhận thay đổi (chỉ áp dụng khi người dùng xác nhận)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed:
                          hasChanges ? () => _confirmAndApply(themeNotifier) : null,
                      icon: Icon(
                        LucideIcons.check,
                        size: 18,
                        color: hasChanges
                            ? const Color(0xFF181D1A)
                            : textSecondary,
                      ),
                      label: Text(
                        context.tr('apply_changes'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: hasChanges
                              ? const Color(0xFF181D1A)
                              : textSecondary,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF97D735),
                        disabledBackgroundColor: bgSubtle,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildResetCard(
                    themeNotifier,
                    bgSurface,
                    textSecondary,
                    isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    Color bgSurface,
    Color textPrimary,
    Color borderColor,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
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
          Text(
            context.tr('settings_title'),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildLanguageCard(
    Color bgSurface,
    Color bgSubtle,
    Color textPrimary,
    Color textSecondary,
  ) {
    final options = [
      {'code': 'vi', 'label': context.tr('lang_vi')},
      {'code': 'en', 'label': context.tr('lang_en')},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              context.tr('app_language'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: bgSubtle,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: options.map((opt) {
                final code = opt['code']!;
                final label = opt['label']!;
                final active = _draftLanguage == code;
                return GestureDetector(
                  onTap: () {
                    setState(() => _draftLanguage = code);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFFD4F2A7) : Colors.transparent,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? const Color(0xFF181D1A) : textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSection(
    Color bgSurface,
    Color textPrimary,
    Color textSecondary,
    Color borderColor,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('theme_title'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.tr('theme_sub'),
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildThemeOption(
                title: context.tr('theme_light'),
                subtitle: context.tr('theme_light_sub'),
                icon: LucideIcons.sun,
                isSelected: _draftThemeMode == ThemeMode.light,
                onTap: () => setState(() => _draftThemeMode = ThemeMode.light),
                bgSurface: bgSurface,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                borderColor: borderColor,
              ),
              const SizedBox(width: 8),
              _buildThemeOption(
                title: context.tr('theme_dark'),
                subtitle: context.tr('theme_dark_sub'),
                icon: LucideIcons.moon,
                isSelected: _draftThemeMode == ThemeMode.dark,
                onTap: () => setState(() => _draftThemeMode = ThemeMode.dark),
                bgSurface: bgSurface,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                borderColor: borderColor,
              ),
              const SizedBox(width: 8),
              _buildThemeOption(
                title: context.tr('theme_auto'),
                subtitle: context.tr('theme_auto_sub'),
                icon: LucideIcons.settings,
                isSelected: _draftThemeMode == ThemeMode.system,
                onTap: () => setState(() => _draftThemeMode = ThemeMode.system),
                bgSurface: bgSurface,
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                borderColor: borderColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color bgSurface,
    required Color textPrimary,
    required Color textSecondary,
    required Color borderColor,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFD4F2A7) : bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF97D735) : borderColor,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? const Color(0xFF181D1A) : textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? const Color(0xFF181D1A) : textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? const Color(0xFF2C6B47) : textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFontSizeSection(
    Color bgSurface,
    Color bgSubtle,
    Color textPrimary,
    Color textSecondary,
    Color borderColor,
    bool isDark,
  ) {
    final options = [
      {'label': context.tr('font_medium'), 'scale': 0.9},
      {'label': context.tr('font_large'), 'scale': 1.0},
      {'label': context.tr('font_xlarge'), 'scale': 1.15},
      {'label': context.tr('font_huge'), 'scale': 1.3},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('font_title'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            context.tr('font_sub'),
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: bgSubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('font_preview_label'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr('font_preview_sample'),
                  style: TextStyle(
                    fontSize: _previewFontSize,
                    color: textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.2,
            children: options.map((opt) {
              final scale = opt['scale'] as double;
              final label = opt['label'] as String;
              final active = (_draftFontScale - scale).abs() < 0.02;
              return GestureDetector(
                onTap: () {
                  setState(() => _draftFontScale = scale);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFFD4F2A7) : bgSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: active ? const Color(0xFF97D735) : borderColor,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? const Color(0xFF181D1A) : textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraSupportSection(
    Color bgSurface,
    Color textPrimary,
    Color textSecondary,
    Color borderColor,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('camera_support'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildSwitchRow(
            icon: LucideIcons.zap,
            title: context.tr('auto_flash'),
            subtitle: context.tr('auto_flash_sub'),
            value: _draftAutoFlash,
            onChanged: (v) => setState(() => _draftAutoFlash = v),
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            isDark: isDark,
          ),
          Divider(height: 20, color: borderColor),
          _buildSwitchRow(
            icon: LucideIcons.download,
            title: context.tr('save_gallery'),
            subtitle: context.tr('save_gallery_sub'),
            value: _draftSaveToGallery,
            onChanged: (v) => setState(() => _draftSaveToGallery = v),
            textPrimary: textPrimary,
            textSecondary: textSecondary,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color textPrimary,
    required Color textSecondary,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF2C6B47).withValues(alpha: 0.25)
                : const Color(0xFFE6F0E8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(LucideIcons.zap, size: 18, color: Color(0xFF2C6B47)),
        ).buildWithIcon(icon, isDark),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: const Color(0xFF97D735),
          activeColor: Colors.white,
        ),
      ],
    );
  }

  Widget _buildResetCard(
    dynamic themeNotifier,
    Color bgSurface,
    Color textSecondary,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: () => _confirmAndReset(themeNotifier),
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFFDC2626).withValues(alpha: 0.2)
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                LucideIcons.rotateCcw,
                size: 18,
                color: Color(0xFFDC2626),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('reset_defaults'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  Text(
                    context.tr('reset_defaults_sub'),
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

extension on Container {
  Widget buildWithIcon(IconData icon, bool isDark) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF2C6B47).withValues(alpha: 0.25)
            : const Color(0xFFE6F0E8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 18, color: const Color(0xFF2C6B47)),
    );
  }
}
