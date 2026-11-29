import 'package:flutter/material.dart';
import 'package:thunghiem1/app.dart';

class AppStrings {
  static String of(BuildContext context, String key) {
    String lang = 'vi';
    try {
      lang = ThemeScope.of(context).languageCode;
    } catch (_) {
      lang = 'vi';
    }
    final map = lang == 'en' ? _en : _vi;
    return map[key] ?? _vi[key] ?? key;
  }

  static const Map<String, String> _vi = {
    'home_greeting': 'Chào bạn!',
    'home_subtitle': 'Welcome to Plant Vision',
    'search_hint': 'Tìm tên cây, công dụng, dược tính...',
    'scanned_plants': 'Cây đã quét',
    'saved_plants': 'Cây đã lưu',
    'last_watered': 'Tưới cây gần nhất: 3 giờ trước',
    'last_watered_sub': 'Cây Đinh Lăng · 16:30 hôm nay',
    'map_title': 'Bản đồ cây',
    'map_sub': 'Cây quanh bạn',
    'chat_title': 'Hỏi đáp AI',
    'chat_sub': 'Tư vấn thảo dược',
    'garden_title': 'Vườn dược liệu',
    'garden_sub': 'Vườn của bạn',
    'recent_scans': 'Cây chụp gần đây',
    'see_all': 'Xem tất cả',
    'nav_home': 'Trang chủ',
    'nav_settings': 'Cài đặt',
    'settings_title': 'Cài đặt',
    'app_language': 'Ngôn ngữ ứng dụng',
    'lang_vi': 'Tiếng Việt',
    'lang_en': 'Tiếng Anh',
    'theme_title': 'Chế độ nền',
    'theme_sub': 'Chọn màu dễ nhìn nhất cho mắt',
    'theme_light': 'Sáng',
    'theme_light_sub': 'Nền trắng, chữ đen',
    'theme_dark': 'Tối',
    'theme_dark_sub': 'Nền đen, chữ trắng',
    'theme_auto': 'Tự động',
    'theme_auto_sub': 'Theo máy',
    'font_title': 'Kích thước chữ',
    'font_sub': 'Cỡ chữ lớn giúp đọc dễ dàng hơn',
    'font_preview_label': 'XEM TRƯỚC CHỮ MẪU',
    'font_preview_sample':
        'Cây Đinh Lăng: lá nhỏ, vị đắng nhẹ, tính mát. Giúp bồi bổ sức khỏe, thông huyết mạch.',
    'font_medium': 'Vừa',
    'font_large': 'Lớn (Khuyến nghị)',
    'font_xlarge': 'Rất lớn',
    'font_huge': 'Khổng lồ',
    'camera_support': 'Hỗ trợ chụp ảnh & nhận diện',
    'auto_flash': 'Tự động bật Flash khi thiếu sáng',
    'auto_flash_sub': 'Hỗ trợ chụp trong tối, bụi rậm, tán cây',
    'save_gallery': 'Lưu ảnh đã chụp vào thư viện máy',
    'save_gallery_sub': 'Để dễ dàng chia sẻ cho người thân',
    'reset_defaults': 'Khôi phục cài đặt ban đầu',
    'reset_defaults_sub': 'Nền sáng, chữ khuyến nghị và cài đặt mặc định',
    'apply_changes': 'Xác nhận & Lưu thay đổi',
    'confirm_apply_title': 'Xác nhận thay đổi cài đặt?',
    'confirm_apply_body':
        'Các thay đổi về ngôn ngữ, chế độ nền và cỡ chữ sẽ được áp dụng cho toàn bộ ứng dụng.',
    'confirm_reset_title': 'Khôi phục cài đặt ban đầu?',
    'confirm_reset_body':
        'Ứng dụng sẽ quay về nền sáng, cỡ chữ khuyến nghị và ngôn ngữ Tiếng Việt mặc định.',
    'cancel': 'Hủy',
    'confirm': 'Xác nhận',
    'settings_saved': 'Đã áp dụng cài đặt mới.',
    'settings_reset': 'Đã khôi phục cài đặt mặc định.',
    'chat_ai_sub': 'Plant Vision · Trợ lý dược liệu',
    'chat_hint': 'Nhắn cho Plant Vision...',
    'account_title': 'Tài khoản',
    'profile_title': 'Hồ sơ cá nhân',
    'login': 'Đăng nhập',
    'create_account': 'Tạo tài khoản mới',
    'logout': 'Đăng xuất',
  };

  static const Map<String, String> _en = {
    'home_greeting': 'Hello!',
    'home_subtitle': 'Welcome to Plant Vision',
    'search_hint': 'Search plants, benefits, properties...',
    'scanned_plants': 'Scanned plants',
    'saved_plants': 'Saved plants',
    'last_watered': 'Last watered: 3 hours ago',
    'last_watered_sub': 'Polyscias fruticosa · 16:30 today',
    'map_title': 'Plant Map',
    'map_sub': 'Plants near you',
    'chat_title': 'AI Assistant',
    'chat_sub': 'Herbal advice',
    'garden_title': 'Herbal Garden',
    'garden_sub': 'Your garden',
    'recent_scans': 'Recent scans',
    'see_all': 'See all',
    'nav_home': 'Home',
    'nav_settings': 'Settings',
    'settings_title': 'Settings',
    'app_language': 'App language',
    'lang_vi': 'Vietnamese',
    'lang_en': 'English',
    'theme_title': 'Theme mode',
    'theme_sub': 'Choose the most comfortable view for your eyes',
    'theme_light': 'Light',
    'theme_light_sub': 'White bg, dark text',
    'theme_dark': 'Dark',
    'theme_dark_sub': 'Dark bg, light text',
    'theme_auto': 'Auto',
    'theme_auto_sub': 'Follow system',
    'font_title': 'Font size',
    'font_sub': 'Larger text makes reading easier',
    'font_preview_label': 'SAMPLE TEXT PREVIEW',
    'font_preview_sample':
        'Polyscias fruticosa: small leaves, mildly bitter, cooling nature. Supports vitality and circulation.',
    'font_medium': 'Medium',
    'font_large': 'Large (Recommended)',
    'font_xlarge': 'Extra Large',
    'font_huge': 'Huge',
    'camera_support': 'Camera & Recognition Support',
    'auto_flash': 'Auto Flash in low light',
    'auto_flash_sub': 'Helps capture in dark or shaded foliage',
    'save_gallery': 'Save captured photos to gallery',
    'save_gallery_sub': 'Easily share with family & friends',
    'reset_defaults': 'Restore default settings',
    'reset_defaults_sub': 'Light theme, recommended font size and defaults',
    'apply_changes': 'Confirm & Save Changes',
    'confirm_apply_title': 'Confirm settings changes?',
    'confirm_apply_body':
        'Language, theme mode, and font size changes will apply across the entire app.',
    'confirm_reset_title': 'Restore default settings?',
    'confirm_reset_body':
        'The app will revert to Light theme, Recommended font size, and Vietnamese language.',
    'cancel': 'Cancel',
    'confirm': 'Confirm',
    'settings_saved': 'New settings applied.',
    'settings_reset': 'Restored to default settings.',
    'chat_ai_sub': 'Plant Vision · Herbal Assistant',
    'chat_hint': 'Message Plant Vision...',
    'account_title': 'Account',
    'profile_title': 'Personal Profile',
    'login': 'Sign In',
    'create_account': 'Create new account',
    'logout': 'Log Out',
  };
}

extension AppStringsContext on BuildContext {
  String tr(String key) => AppStrings.of(this, key);
}
