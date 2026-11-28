import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'services/ecosystem_services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'widgets/cached_boxart.dart';
import 'widgets/svg_icons.dart';
import 'screens/companion_suite_screen.dart';
import 'screens/tools_hub_screen.dart';
import 'screens/console_shelf_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFFF4EDE4),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppSvgIcon('alert', color: Color(0xFF34F2E8), size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'DroidRecomp',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    details.exceptionAsString(),
                    style: const TextStyle(color: Color(0xFFA7B3C4), fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  };
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0B1220),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const DroidRecompApp());
}

// ============================================================================
// THEME & COLOR TOKENS (DroidRecomp Design System)
// ============================================================================
class RecompTheme {
  // Multi-Theme ExodeUI Liquid Glass System: 'light', 'midnight', 'oled', 'emerald'
  static const Color midnight = Color(0xFF08101E);
  static const Color midnightAlt = Color(0xFF0E192D);
  static const Color cyan = Color(0xFF007AFF);
  static const Color steelBlue = Color(0xFF5856D6);
  static const Color frost = Color(0xFF0B1320);
  static const Color muted = Color(0xFF42526B);
  static const Color line = Color(0xE0FFFFFF);
  static const Color glass = Color(0x94FFFFFF);
  static const Color turnipGold = Color(0xFFD97706);
  static const Color successGreen = Color(0xFF0D9F58);

  static bool isLight(BuildContext context) => Theme.of(context).brightness == Brightness.light;
  static Color text(BuildContext context) => Theme.of(context).colorScheme.onSurface;
  static Color textMuted(BuildContext context) {
    final k = appThemeNotifier.value;
    if (k == 'light') return const Color(0xFF42526B);
    if (k == 'emerald') return const Color(0xFF86EFAC);
    if (k == 'oled') return const Color(0xFFA1A1AA);
    return const Color(0xFF94A3B8);
  }
  static Color cardBg(BuildContext context) {
    final k = appThemeNotifier.value;
    if (k == 'light') return Colors.white.withOpacity(0.62);
    if (k == 'oled') return const Color(0xFF12141C).withOpacity(0.80);
    if (k == 'emerald') return const Color(0xFF09241C).withOpacity(0.68);
    return const Color(0xFF101D36).withOpacity(0.68);
  }
  static Color cardFootBg(BuildContext context) {
    final k = appThemeNotifier.value;
    if (k == 'light') return Colors.white.withOpacity(0.46);
    return Colors.black.withOpacity(0.28);
  }
  static Color border(BuildContext context) {
    final k = appThemeNotifier.value;
    if (k == 'light') return Colors.white.withOpacity(0.88);
    if (k == 'emerald') return const Color(0xFF6EE7B7).withOpacity(0.26);
    if (k == 'oled') return Colors.white.withOpacity(0.15);
    return const Color(0xFF93C5FD).withOpacity(0.24);
  }
  static Color primary(BuildContext context) => Theme.of(context).colorScheme.primary;
  static Color primaryText(BuildContext context) => isLight(context) ? Colors.white : const Color(0xFF04101A);
  static Color btnSoftBg(BuildContext context) => isLight(context) ? Colors.white.withOpacity(0.72) : primary(context).withOpacity(0.16);
  static Color btnSoftText(BuildContext context) => primary(context);
  static Color chipSelectedText(BuildContext context) => primary(context);

  static ThemeData get liquidGlassTheme => themeFor('light');

  static ThemeData themeFor(String key) {
    switch (key) {
      case 'midnight':
        return _buildGlassTheme(
          brightness: Brightness.dark,
          bg: const Color(0xFF08101E),
          surface: const Color(0xCC101D36),
          onSurface: const Color(0xFFF1F5F9),
          accent: const Color(0xFF38BDF8),
          secondary: const Color(0xFF6366F1),
          appBarBg: const Color(0xB80B1528),
          rim: const Color(0x3D93C5FD),
          dialogBg: const Color(0xF00D182E),
        );
      case 'oled':
        return _buildGlassTheme(
          brightness: Brightness.dark,
          bg: const Color(0xFF000000),
          surface: const Color(0xD812141C),
          onSurface: const Color(0xFFFAFAFA),
          accent: const Color(0xFF34F2E8),
          secondary: const Color(0xFF0EA5E9),
          appBarBg: const Color(0xCC06080C),
          rim: const Color(0x28FFFFFF),
          dialogBg: const Color(0xF50A0C10),
        );
      case 'emerald':
        return _buildGlassTheme(
          brightness: Brightness.dark,
          bg: const Color(0xFF041410),
          surface: const Color(0xCC09241C),
          onSurface: const Color(0xFFECFDF5),
          accent: const Color(0xFF34D399),
          secondary: const Color(0xFF0EA5E9),
          appBarBg: const Color(0xBC061A14),
          rim: const Color(0x426EE7B7),
          dialogBg: const Color(0xF0061C16),
        );
      default:
        return _buildGlassTheme(
          brightness: Brightness.light,
          bg: const Color(0xFFF4EDE4),
          surface: const Color(0xCCFFFFFF),
          onSurface: const Color(0xFF0B1320),
          accent: const Color(0xFF007AFF),
          secondary: const Color(0xFF5856D6),
          appBarBg: const Color(0x9EFFFFFF),
          rim: const Color(0xE0FFFFFF),
          dialogBg: const Color(0xF2F6FAFF),
        );
    }
  }

  static ThemeData _buildGlassTheme({
    required Brightness brightness,
    required Color bg,
    required Color surface,
    required Color onSurface,
    required Color accent,
    required Color secondary,
    required Color appBarBg,
    required Color rim,
    required Color dialogBg,
  }) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      visualDensity: VisualDensity.compact,
      scaffoldBackgroundColor: bg,
      cardColor: surface,
      primaryColor: accent,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accent,
        onPrimary: isDark ? const Color(0xFF04101A) : Colors.white,
        secondary: secondary,
        onSecondary: Colors.white,
        error: const Color(0xFFFF3B30),
        onError: Colors.white,
        surface: surface,
        onSurface: onSurface,
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: rim, width: 1.2),
        ),
      ),
      dialogBackgroundColor: dialogBg,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        toolbarHeight: 50,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: onSurface, size: 19),
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 17.5,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: isDark ? accent.withOpacity(0.24) : Colors.white.withOpacity(0.95),
        side: BorderSide(color: rim, width: 1.1),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        labelStyle: TextStyle(color: onSurface, fontWeight: FontWeight.w700, fontSize: 11.5),
      ),
    );
  }
}

// ============================================================================
// DATA MODELS
// ============================================================================
class RecompGame {
  final String id;
  final String name;
  final String game;
  final String origin;
  final String type;
  final String version;
  final String author;
  final String repo;
  final String repoUrl;
  final String apkUrl;
  final String obtainiumUrl;
  final String cover;
  final String hero;
  final String minAndroid;
  final List<String> architectures;
  final bool touchSupported;
  final bool controllerSupported;
  final bool controllerRecommended;
  final bool gyroSupported;
  final String graphicsBackend;
  final bool turnipRecommended;
  final int fpsTarget;
  final String needs;
  final String blurb;
  final String blurbAr;
  final List<String> features;
  final List<String> featuresAr;
  final int downloads;
  final int stars;
  final String status;
  final String updatedAt;
  final String downloadStatus;
  final double apkSizeMb;
  final String engine;

  bool get isAlpha => status.toLowerCase().contains('alpha') || blurb.toLowerCase().contains('alpha');
  bool get isInDev => status.toLowerCase().contains('dev') || blurb.toLowerCase().contains('in dev');
  bool get isPlayable => !isAlpha && !isInDev;

  RecompGame({
    required this.id,
    required this.name,
    required this.game,
    required this.origin,
    required this.type,
    required this.version,
    required this.author,
    required this.repo,
    required this.repoUrl,
    required this.apkUrl,
    required this.obtainiumUrl,
    required this.cover,
    required this.hero,
    required this.minAndroid,
    required this.architectures,
    required this.touchSupported,
    required this.controllerSupported,
    required this.controllerRecommended,
    required this.gyroSupported,
    required this.graphicsBackend,
    required this.turnipRecommended,
    required this.fpsTarget,
    required this.needs,
    required this.blurb,
    this.blurbAr = '',
    required this.features,
    this.featuresAr = const [],
    required this.downloads,
    required this.stars,
    this.status = 'Verified Playable',
    this.updatedAt = '2026-10-24',
    this.downloadStatus = 'apk_ready',
    this.apkSizeMb = 0.0,
    this.engine = 'Static Recomp',
    this.customPackageName,
    this.isCustom = false,
  });

  final String? customPackageName;
  final bool isCustom;

  factory RecompGame.fromJson(Map<String, dynamic> json) {
    final input = json['input'] as Map<String, dynamic>? ?? {};
    final graphics = json['graphics'] as Map<String, dynamic>? ?? {};
    final feats = json['features'] as List<dynamic>? ?? [];

    return RecompGame(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      game: json['game'] ?? json['name'] ?? '',
      origin: json['origin'] ?? 'other',
      type: json['type'] ?? 'Static Recomp',
      version: json['version'] ?? 'v1.0.0',
      author: json['author'] ?? 'Community Porters',
      repo: json['repo'] ?? '',
      repoUrl: json['repo_url'] ?? '',
      apkUrl: json['apk_url'] ?? '',
      obtainiumUrl: json['obtainium_url'] ?? '',
      cover: json['cover'] ?? '',
      hero: json['hero'] ?? json['cover'] ?? '',
      minAndroid: json['min_android'] ?? 'Android 8.0+',
      architectures: List<String>.from(json['architectures'] ?? ['arm64-v8a']),
      touchSupported: input['touch'] ?? true,
      controllerSupported: input['controller'] ?? true,
      controllerRecommended: input['controller_recommended'] ?? false,
      gyroSupported: input['gyro'] ?? false,
      graphicsBackend: graphics['backend'] ?? 'Vulkan 1.3',
      turnipRecommended: graphics['turnip_recommended'] ?? false,
      fpsTarget: graphics['fps_target'] ?? 60,
      needs: json['needs'] ?? 'Original game ROM / data files required.',
      blurb: json['blurb'] ?? '',
      blurbAr: json['blurb_ar'] ?? '',
      features: feats.map((e) => e.toString()).toList(),
      featuresAr: (json['features_ar'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      downloads: json['downloads'] ?? 10000,
      stars: json['stars'] ?? 1500,
      status: json['status'] ?? 'Verified Playable',
      updatedAt: json['updated_at'] ?? json['release_date'] ?? '2026-10-24',
      downloadStatus: json['download_status']?.toString() ?? 'apk_ready',
      apkSizeMb: (json['apk_size_mb'] as num?)?.toDouble() ?? 0.0,
      engine: json['engine']?.toString() ?? (json['type']?.toString() ?? 'Static Recomp'),
      customPackageName: json['package_name'] ?? json['customPackageName'],
      isCustom: json['isCustom'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'game': game,
      'origin': origin,
      'type': type,
      'version': version,
      'status': status,
      'updated_at': updatedAt,
      'author': author,
      'repo': repo,
      'repo_url': repoUrl,
      'apk_url': apkUrl,
      'obtainium_url': obtainiumUrl,
      'cover': cover,
      'hero': hero,
      'min_android': minAndroid,
      'architectures': architectures,
      'input': {
        'touch': touchSupported,
        'controller': controllerSupported,
        'controller_recommended': controllerRecommended,
        'gyro': gyroSupported,
      },
      'graphics': {
        'backend': graphicsBackend,
        'turnip_recommended': turnipRecommended,
        'fps_target': fpsTarget,
      },
      'needs': needs,
      'blurb': blurb,
      'features': features,
      'downloads': downloads,
      'stars': stars,
      'package_name': customPackageName,
      'isCustom': isCustom,
    };
  }

  String get originFormatted {
    switch (origin) {
      case 'n64': return 'Nintendo 64';
      case 'x360': return 'Xbox 360';
      case 'xbox': return 'Xbox';
      case 'gc': return 'GameCube';
      case 'wii': return 'Wii';
      case 'wiiu': return 'Wii U';
      case 'switch': return 'Nintendo Switch';
      case '3ds': return 'Nintendo 3DS';
      case 'ps1': return 'PlayStation 1';
      case 'ps2': return 'PlayStation 2';
      case 'ps3': return 'PlayStation 3';
      case 'ps4': return 'PlayStation 4';
      case 'psp': return 'PSP';
      case 'vita': return 'PS Vita';
      case 'apple_arcade': return 'Apple Arcade / iOS';
      case 'pc_classic': return 'Classic PC';
      case 'snes': return 'SNES';
      case 'nes': return 'NES';
      case 'gba': return 'GBA';
      case 'gbc': return 'Game Boy Color';
      case 'gb': return 'Game Boy';
      case 'nds': return 'Nintendo DS';
      case 'genesis': return 'Sega Genesis';
      case 'saturn': return 'Sega Saturn';
      case 'dreamcast': return 'Dreamcast';
      case 'arcade': return 'Arcade';
      case 'android': return 'Android Port';
      default: return origin.toUpperCase();
    }
  }
}

// ============================================================================
// EMULATOR MODEL
// ============================================================================
class EmulatorApp {
  final String id;
  final String name;
  final String system;
  final String systemName;
  final String developer;
  final String version;
  final String icon;
  final String iconAsset;
  final String description;
  final String descriptionAr;
  final List<String> features;
  final List<String> featuresAr;
  final String minAndroid;
  final String graphicsBackend;
  final bool turnipRecommended;
  final bool isPaid;
  final String price;
  final String license;
  final String apkUrl;
  final String repoUrl;
  final String obtainiumUrl;
  final String category;

  EmulatorApp({
    required this.id,
    required this.name,
    required this.system,
    required this.systemName,
    required this.developer,
    required this.version,
    required this.icon,
    this.iconAsset = 'assets/logo.svg',
    required this.description,
    this.descriptionAr = '',
    required this.features,
    this.featuresAr = const [],
    required this.minAndroid,
    required this.graphicsBackend,
    required this.turnipRecommended,
    required this.isPaid,
    required this.price,
    required this.license,
    required this.apkUrl,
    required this.repoUrl,
    required this.obtainiumUrl,
    required this.category,
  });

  factory EmulatorApp.fromJson(Map<String, dynamic> json) {
    return EmulatorApp(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      system: json['system'] ?? '',
      systemName: json['system_name'] ?? '',
      developer: json['developer'] ?? '',
      version: json['version'] ?? '',
      icon: json['icon'] ?? '',
      iconAsset: json['icon_asset']?.toString() ?? 'assets/icons/emulators/${json['id'] ?? 'nethersx2'}.svg',
      description: json['description'] ?? '',
      descriptionAr: json['description_ar'] ?? '',
      features: List<String>.from(json['features'] ?? []),
      featuresAr: List<String>.from(json['features_ar'] ?? []),
      minAndroid: json['min_android'] ?? 'Android 8.0+',
      graphicsBackend: json['graphics_backend'] ?? 'Vulkan 1.3',
      turnipRecommended: json['turnip_recommended'] ?? false,
      isPaid: json['is_paid'] ?? false,
      price: json['price'] ?? (json['is_paid'] == true ? 'Paid' : 'Free'),
      license: json['license'] ?? (json['is_paid'] == true ? 'Commercial' : 'Free / Open Source'),
      apkUrl: json['apk_url'] ?? '',
      repoUrl: json['repo_url'] ?? '',
      obtainiumUrl: json['obtainium_url'] ?? '',
      category: json['category'] ?? 'Modern 3D',
    );
  }
}

// ============================================================================
// MAIN APP ROOT & THEME STATE
// ============================================================================

// ============================================================================
// LOCALIZATION (ENGLISH & ARABIC)
// ============================================================================
final ValueNotifier<String> appLanguageNotifier = ValueNotifier<String>('en');

class AppL10n {
  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'Discover': 'Discover',
      'Browse': 'Browse',
      'Emulators': 'Emulators',
      'Library': 'Library',
      'Search': 'Search',
      'Setup & ROM Guide': 'Setup & ROM Guide',
      'Search recomps & ports...': 'Search recomps & ports...',
      'Install': 'Install',
      'Installed': 'Installed',
      'Verified Playable': 'Verified Playable',
      'Turnip Rec.': 'Turnip Rec.',
      'Touch': 'Touch',
      'Controller': 'Controller',
      'All Systems': 'All Systems',
      'Top Rated': 'Top Rated',
      'Handheld Verified': 'Handheld Verified',
      'Classic PC': 'Classic PC',
      'Features': 'Features',
      'System Requirements': 'System Requirements',
      'Obtainium Sync': 'Obtainium Sync',
      'Direct APK': 'Direct APK',
      'Source Code': 'Source Code',
      'Launch': 'Launch',
      'Close': 'Close',
      'Cancel': 'Cancel',
      'Top Community Recomps': 'Top Community Recomps',
      'Nintendo 64 Recompilations': 'Nintendo 64 Recompilations',
      'Handheld Optimized Recomps': 'Handheld Optimized Recomps',
      'Xbox 360 Recompilations': 'Xbox 360 Recompilations',
      'Classic PC & Engine Ports': 'Classic PC & Engine Ports',
      'See all': 'See all',
      'View full charts': 'View full charts',
      'Browse PC': 'Browse PC',
      'NO GAME FILES DISTRIBUTED': 'NO GAME FILES DISTRIBUTED',
      'legalCalloutNotice': 'DroidRecomp indexes only open-source native Android game recompilations. Zero copyrighted ROMs or disc images are hosted. Users must supply their own legally owned backups.',
      'Overview': 'Overview',
      'Bookmarks': 'Bookmarks',
      'Custom Ports': 'Custom Ports',
      'Submit Port': 'Submit Port',
      'All Recomps & Ports': 'All Recomps & Ports',
      'No installed recomps yet': 'No installed recomps yet',
      'No bookmarked games yet': 'No bookmarked games yet',
      'Download APK (ARM64)': 'Download APK (ARM64)',
      '1-Click Obtainium Sync': '1-Click Obtainium Sync',
      'Bookmark to Library': 'Bookmark to Library',
      'In Your Library': 'In Your Library',
      '+ Mark as Installed': '+ Mark as Installed',
      'Installed on Device': 'Installed on Device',
      'Installed on This Device': 'Installed on This Device',
      'Not marked as installed': 'Not marked as installed',
      'Remove': 'Remove',
      '+ Mark Installed': '+ Mark as Installed',
      'LAUNCH GAME': 'LAUNCH GAME',
      'Turnip Driver Tested': 'Turnip Driver Tested',
      'All Types': 'All Types',
      'All Controls': 'All Controls',
      'Showing verified ports': 'Showing verified ports',
      'Required Game Files:': 'Required Game Files:',
      'Asset Setup Guide': 'Asset Setup Guide',
      'Android Recomp Setup Guide': 'Android Recomp Setup Guide',
      'guideSub': 'Learn how static recompilations work on mobile devices and how to supply your own game assets legally.',
      'Download Native ARM64 APK': 'Download Native ARM64 APK',
      'guideStep1Body': 'Each recomp compiles to a clean, native Android APK. Download the build directly from the developer’s GitHub release or sync it using Obtainium.',
      'Extract Your Original Game ROM': 'Extract Your Original Game ROM',
      'guideStep2Body': 'Because recompilations distribute zero copyrighted game assets, you must dump your own retail ROM or disc image (e.g. .z64, .iso, PC data files).',
      'Scoped Storage & Asset Placement': 'Scoped Storage & Asset Placement',
      'guideStep3Body': 'Place your extracted assets in your internal storage directory at /Android/data/{package_name}/files/ or use the app’s built-in Storage Access Framework (SAF) folder selector.',
      'Obtainium Integration': 'Obtainium Integration',
      'guideObtainiumBody': 'Obtainium allows you to track and auto-update your installed recompilations straight from GitHub releases in the background without Google Play.',
      'Get Obtainium App': 'Get Obtainium App',
      'Open-Source Android Recompilation Hub': 'Open-Source Android Recompilation Hub',
      'Touch Ready': 'Touch Ready',
      'Alpha': 'Alpha',
      'In Dev': 'In Dev',
      'Playable': 'Playable',
      'Sort By': 'Sort By',
      'Most Downloaded': 'Most Downloaded',
      'Highest Rated (★)': 'Highest Rated (★)',
      'Recently Updated': 'Recently Updated',
      'Playable First': 'Playable First',
      'Title (A–Z)': 'Title (A–Z)',
      'All Statuses': 'All Statuses',
      'Alpha / In Dev': 'Alpha / In Dev',
      'No recomps match your filters': 'No recomps match your filters',
      'Recomps': 'Recomps',
      'No emulators match your filter': 'No emulators match your filter',
      'Minimum Android': 'Minimum Android',
      'Graphics Backend': 'Graphics Backend',
      'Official Releases / Repo': 'Official Releases / Repo',
      'Phone Apps': 'Phone Apps',
      'Manual': 'Manual',
      'Catalog': 'Catalog',
      'Submit via GitHub': 'Submit via GitHub',
      'No launchable applications found on device': 'No launchable applications found on device',
      'Add': 'Add',
      'Save to My Launcher': 'Save to My Launcher',
      'No catalog games found': 'No catalog games found',
      'Add Installed Game': 'Add Installed Game',
      '+ Add Game': '+ Add Game',
      'Search 500+ Android recompilations...': 'Search 500+ Android recompilations...',
      'No results for': 'No results for',
      'Select App for': 'Select App for',
      'Select the installed APK on your device to link and launch:': 'Select the installed APK on your device to link and launch:',
      'Search apps on phone...': 'Search apps on phone...',
      'No matching applications found on phone': 'No matching applications found on phone',
      'Link & Launch': 'Link & Launch',
      'Haven’t installed the APK yet?': 'Haven’t installed the APK yet?',
      'Download APK': 'Download APK',
      'Linked': 'Linked',
      'No app linked yet • Tap to link installed app': 'No app linked yet • Tap to link installed app',
      'Change': 'Change',
      'Scanning device applications...': 'Scanning device applications...',
      'Added custom game': 'Added custom game',
      'Linked to': 'Linked to',
    },
    'ar': {
      'Discover': 'استكشاف',
      'Browse': 'تصفح',
      'Emulators': 'المحاكيات',
      'Library': 'المكتبة',
      'Search': 'بحث',
      'Setup & ROM Guide': 'دليل التثبيت والملفات',
      'Search recomps & ports...': 'ابحث في الألعاب والبورتات...',
      'Install': 'تثبيت',
      'Installed': 'مثبت',
      'Verified Playable': 'مؤكد قابل للعب',
      'Turnip Rec.': 'يوصى بـ Turnip',
      'Touch': 'شاشة لمس',
      'Controller': 'يد تحكم',
      'All Systems': 'جميع الأنظمة',
      'Top Rated': 'الأعلى تقييماً',
      'Handheld Verified': 'متوافق مع المحمولة',
      'Classic PC': 'ألعاب الحاسوب',
      'Features': 'الميزات',
      'System Requirements': 'متطلبات التشغيل',
      'Obtainium Sync': 'مزامنة أوبتينيوم',
      'Direct APK': 'APK مباشر',
      'Source Code': 'كود المصدر',
      'Launch': 'تشغيل',
      'Close': 'إغلاق',
      'Cancel': 'إلغاء',
      'Top Community Recomps': 'أفضل مشاريع إعادة البناء المجتمعية',
      'Nintendo 64 Recompilations': 'مشاريع إعادة بناء نينتندو 64',
      'Handheld Optimized Recomps': 'متوافق مع الأجهزة المحمولة',
      'Xbox 360 Recompilations': 'مشاريع إعادة بناء إكس بوكس 360',
      'Classic PC & Engine Ports': 'بورتات ومحركات Classic PC',
      'See all': 'عرض الكل',
      'View full charts': 'عرض القائمة الكاملة',
      'Browse PC': 'تصفح ألعاب الحاسوب',
      'NO GAME FILES DISTRIBUTED': 'لا يتم توزيع أي ملفات ألعاب',
      'legalCalloutNotice': 'يفهرس DroidRecomp مشاريع إعادة البناء والبورتات مفتوحة المصدر فقط لأجهزة أندرويد. لا يتم استضافة أي ملفات ROM أو نسخ أقراص محمية بحقوق النشر. يجب على المستخدمين توفير نسخهم الاحتياطية المملوكة قانونياً.',
      'Overview': 'نظرة عامة',
      'Bookmarks': 'المفضلة',
      'Custom Ports': 'البورتات المخصصة',
      'Submit Port': 'إرسال بورت',
      'All Recomps & Ports': 'جميع البورتات ومشاريع إعادة البناء',
      'No installed recomps yet': 'لا توجد ألعاب مثبتة بعد',
      'No bookmarked games yet': 'لا توجد ألعاب في المفضلة بعد',
      'Download APK (ARM64)': 'تحميل APK (ARM64)',
      '1-Click Obtainium Sync': 'مزامنة Obtainium بنقرة واحدة',
      'Bookmark to Library': 'إضافة للمكتبة',
      'In Your Library': 'في مكتبتك',
      '+ Mark as Installed': '+ تحديد كمثبت',
      'Installed on Device': 'تم التثبيت على الجهاز',
      'Installed on This Device': 'تم التثبيت على الجهاز',
      'Not marked as installed': 'غير محدد كمثبت',
      'Remove': 'إلغاء',
      '+ Mark Installed': '+ تحديد كمثبت',
      'LAUNCH GAME': 'تشغيل اللعبة',
      'Turnip Driver Tested': 'تم اختبار تعريف Turnip ⚡',
      'All Types': 'جميع الأنواع',
      'All Controls': 'جميع أساليب التحكم',
      'Showing verified ports': 'عرض بورتات ومشاريع إعادة بناء مؤكدة',
      'Required Game Files:': 'ملفات اللعبة المطلوبة:',
      'Asset Setup Guide': 'دليل إعداد الملفات',
      'Android Recomp Setup Guide': 'دليل إعداد مشاريع إعادة البناء للأندرويد',
      'guideSub': 'تعرف على كيفية عمل مشاريع إعادة البناء المباشرة على الأجهزة المحمولة وكيفية توفير ملفات ألعابك بشكل قانوني.',
      'Download Native ARM64 APK': 'تحميل حزمة APK الأصلية لمعمارية ARM64',
      'guideStep1Body': 'تُبنى كل إعادة بناء كحزمة APK أصلية ومباشرة للأندرويد. حمّل الإصدار مباشرة من مستودع المطور على GitHub أو زامن عبر تطبيق أوبتينيوم.',
      'Extract Your Original Game ROM': 'استخراج ملفات اللعبة الأصلية (ROM)',
      'guideStep2Body': 'نظراً لأن مشاريع إعادة البناء لا تتضمن أي ملفات ألعاب محمية بحقوق النشر، يجب عليك استخراج نسختك الخاصة من شريط اللعبة أو القرص (مثل .z64 أو .iso أو ملفات الحاسوب).',
      'Scoped Storage & Asset Placement': 'التخزين المعزول ونقل الملفات',
      'guideStep3Body': 'ضع الملفات المستخرجة في مجلد التخزين الداخلي /Android/data/{package_name}/files/ أو استخدم منتقي المجلدات المدمج في اللعبة (SAF).',
      'Obtainium Integration': 'مزامنة تطبيق Obtainium',
      'guideObtainiumBody': 'يتيح لك تطبيق Obtainium تتبع وتحديث ألعابك المعاد بناؤها تلقائياً مباشرة من إصدارات GitHub في الخلفية دون الحاجة لمتجر Google Play.',
      'Get Obtainium App': 'الحصول على تطبيق Obtainium',
      'Open-Source Android Recompilation Hub': 'دليل ومنصة مشاريع إعادة بناء أندرويد مفتوحة المصدر',
      'Touch Ready': 'جاهز للمس',
      'Alpha': 'ألفا',
      'In Dev': 'قيد التطوير',
      'Playable': 'جاهز للعب',
      'Sort By': 'الترتيب',
      'Most Downloaded': 'الأكثر تحميلاً',
      'Highest Rated (★)': 'الأعلى تقييماً (★)',
      'Recently Updated': 'الأحدث تحديثاً',
      'Playable First': 'الجاهزة للعب أولاً',
      'Title (A–Z)': 'الاسم (أ - ي)',
      'All Statuses': 'جميع الحالات',
      'Alpha / In Dev': 'ألفا / قيد التطوير',
      'No recomps match your filters': 'لا توجد ألعاب تطابق عوامل التصفية',
      'Recomps': 'ألعاب',
      'No emulators match your filter': 'لا توجد محاكيات تطابق عامل التصفية',
      'Minimum Android': 'الحد الأدنى للأندرويد',
      'Graphics Backend': 'محرك الرسوميات',
      'Official Releases / Repo': 'الإصدارات الرسمية / المستودع',
      'Phone Apps': 'تطبيقات الهاتف',
      'Manual': 'يدوي',
      'Catalog': 'الكتالوج',
      'Submit via GitHub': 'إرسال عبر GitHub',
      'No launchable applications found on device': 'لم يتم العثور على تطبيقات قابلة للتشغيل على الجهاز',
      'Add': 'إضافة',
      'Save to My Launcher': 'حفظ في مشغلي',
      'No catalog games found': 'لم يتم العثور على ألعاب في الكتالوج',
      'Add Installed Game': 'إضافة لعبة مثبتة',
      '+ Add Game': '+ إضافة لعبة',
      'Search 500+ Android recompilations...': 'ابحث في أكثر من 500 لعبة وبورت أندرويد معاد بناؤها...',
      'No results for': 'لا توجد نتائج لـ',
      'Select App for': 'اختر التطبيق لـ',
      'Select the installed APK on your device to link and launch:': 'اختر حزمة APK المثبتة على هاتفك لربطها وتشغيلها:',
      'Search apps on phone...': 'ابحث في تطبيقات الهاتف...',
      'No matching applications found on phone': 'لم يتم العثور على تطبيقات مطابقة على الهاتف',
      'Link & Launch': 'ربط وتشغيل',
      'Haven’t installed the APK yet?': 'لم تقم بتثبيت حزمة APK بعد؟',
      'Download APK': 'تحميل APK',
      'Linked': 'مرتبط',
      'No app linked yet • Tap to link installed app': 'لم يتم ربط تطبيق بعد • اضغط للربط بالتطبيق المثبت',
      'Change': 'تغيير',
      'Scanning device applications...': 'جاري فحص التطبيقات على الهاتف...',
      'Added custom game': 'تمت إضافة اللعبة المخصصة',
      'Linked to': 'مرتبط بـ',
    }
  };

  static String tr(String key) {
    final lang = appLanguageNotifier.value;
    if (_localizedValues.containsKey(lang) && _localizedValues[lang]!.containsKey(key)) {
      return _localizedValues[lang]![key]!;
    }
    return key;
  }
}


class DroidRecompApp extends StatelessWidget {
  const DroidRecompApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, langCode, _) {
        final isArabic = langCode == 'ar';
        return ValueListenableBuilder<String>(
          valueListenable: appThemeNotifier,
          builder: (context, themeKey, _) {
            final theme = RecompTheme.themeFor(themeKey);
            final isDark = theme.brightness == Brightness.dark;
            SystemChrome.setSystemUIOverlayStyle(
              SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
                systemNavigationBarColor: theme.scaffoldBackgroundColor,
                systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
              ),
            );
            return MaterialApp(
              title: isArabic ? 'درويد ريكومب' : 'DroidRecomp',
              debugShowCheckedModeBanner: false,
              theme: theme,
              locale: Locale(langCode),
              builder: (context, child) {
                return Directionality(
                  textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                  child: child!,
                );
              },
              home: const MainNavigationScreen(),
            );
          },
        );
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  List<RecompGame> _allGames = [];
  List<RecompGame> _customGames = [];
  List<EmulatorApp> _allEmulators = [];
  bool _isLoading = true;
  Set<String> _bookmarkedIds = {};
  Set<String> _installedIds = {};
  Map<String, String> _linkedPackages = {};
  List<Map<dynamic, dynamic>> _deviceApps = [];
  static const MethodChannel _launcherChannel = MethodChannel('com.droidrecomp/launcher');

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    EcosystemRegistry.instance.ensureLoaded();
    CompanionStore.instance.init();
    DeviceHardwareInfo.detect(_launcherChannel).then((_) {
      if (mounted) setState(() {});
    });
    _loadCatalog();
    _loadEmulators();
    _loadBookmarks();
    _loadInstalled();
    _runBackgroundOtaSync();
  }

  Future<void> _runBackgroundOtaSync() async {
    final synced = await OtaSyncService.syncLatestFromCloud();
    if (!mounted) return;
    if (synced.catalogJson != null) {
      try {
        final data = json.decode(synced.catalogJson!);
        final apps = data['apps'] as List<dynamic>? ?? [];
        if (apps.isNotEmpty) {
          final catalogList = apps.map((a) => RecompGame.fromJson(a)).toList();
          setState(() => _allGames = [..._customGames, ...catalogList]);
        }
      } catch (_) {}
    }
    if (synced.emulatorsJson != null) {
      try {
        final data = json.decode(synced.emulatorsJson!);
        final list = data['emulators'] as List<dynamic>? ?? [];
        if (list.isNotEmpty) {
          setState(() => _allEmulators = list.map((e) => EmulatorApp.fromJson(e)).toList());
        }
      } catch (_) {}
    }
  }


  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('app_language') ?? 'en';
    appLanguageNotifier.value = savedLang;
    final savedTheme = prefs.getString('app_theme') ?? 'light';
    if (['light', 'midnight', 'oled', 'emerald'].contains(savedTheme)) {
      appThemeNotifier.value = savedTheme;
    }
  }

  Future<void> _setTheme(String key) async {
    appThemeNotifier.value = key;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme', key);
    if (mounted) setState(() {});
  }

  void _showThemePickerSheet() {
    final isAr = appLanguageNotifier.value == 'ar';
    final options = [
      ('light', isAr ? 'زجاج فاتح (Light Glass)' : 'Light Glass', const Color(0xFFF4EDE4), const Color(0xFF007AFF)),
      ('midnight', isAr ? 'زجاج ليلي (Midnight Glass)' : 'Dark Midnight Glass', const Color(0xFF08101E), const Color(0xFF38BDF8)),
      ('oled', isAr ? 'زجاج أوليد أسود (OLED Glass)' : 'OLED Black Glass', const Color(0xFF000000), const Color(0xFF34F2E8)),
      ('emerald', isAr ? 'زجاج زمردي (Emerald Glass)' : 'Cyber Emerald Glass', const Color(0xFF041410), const Color(0xFF34D399)),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).dialogBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr ? 'سمات Liquid Glass' : 'Liquid Glass Themes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: RecompTheme.text(context)),
                ),
                const SizedBox(height: 10),
                ...options.map((opt) {
                  final active = appThemeNotifier.value == opt.$1;
                  return ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    tileColor: active ? opt.$4.withOpacity(0.14) : null,
                    leading: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [opt.$3, opt.$4]),
                        border: Border.all(color: opt.$4, width: 1.5),
                      ),
                    ),
                    title: Text(
                      opt.$2,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        color: active ? opt.$4 : RecompTheme.text(context),
                      ),
                    ),
                    trailing: active ? AppSvgIcon('check', size: 17, color: opt.$4) : null,
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      _setTheme(opt.$1);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleLanguage() async {
    final newLang = appLanguageNotifier.value == 'en' ? 'ar' : 'en';
    appLanguageNotifier.value = newLang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', newLang);
    setState(() {});
  }



  Future<void> _loadCatalog() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customJson = prefs.getString('custom_recomps_json');
      if (customJson != null && customJson.isNotEmpty) {
        try {
          final List<dynamic> decoded = json.decode(customJson);
          _customGames = decoded.map((c) => RecompGame.fromJson(c)).toList();
        } catch (_) {}
      }

      final cachedCatalog = await OtaSyncService.readCachedJson('catalog.json');
      final jsonString = cachedCatalog ?? await rootBundle.loadString('assets/catalog.json');
      final data = json.decode(jsonString);
      final apps = data['apps'] as List<dynamic>? ?? [];
      final catalogList = apps.map((a) => RecompGame.fromJson(a)).toList();
      setState(() {
        _allGames = [..._customGames, ...catalogList];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading catalog asset: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addCustomGame(RecompGame game) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _customGames.insert(0, game);
      _allGames.insert(0, game);
      _installedIds.add(game.id);
    });
    final encoded = json.encode(_customGames.map((g) => g.toJson()).toList());
    await prefs.setString('custom_recomps_json', encoded);
    await prefs.setStringList('installed_recomps', _installedIds.toList());
  }

  Future<void> _removeCustomGame(String id) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _customGames.removeWhere((g) => g.id == id);
      _allGames.removeWhere((g) => g.id == id);
      _installedIds.remove(id);
    });
    final encoded = json.encode(_customGames.map((g) => g.toJson()).toList());
    await prefs.setString('custom_recomps_json', encoded);
    await prefs.setStringList('installed_recomps', _installedIds.toList());
  }

  Future<void> _loadEmulators() async {
    try {
      final cachedEmus = await OtaSyncService.readCachedJson('emulators.json');
      final jsonString = cachedEmus ?? await rootBundle.loadString('assets/emulators.json');
      final data = json.decode(jsonString);
      final list = data['emulators'] as List<dynamic>? ?? [];
      setState(() {
        _allEmulators = list.map((e) => EmulatorApp.fromJson(e)).toList();
      });
    } catch (e) {
      debugPrint('Error loading emulators asset: $e');
    }
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_recomps') ?? [];
    setState(() {
      _bookmarkedIds = list.toSet();
    });
  }

  Future<void> _toggleBookmark(String id) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_bookmarkedIds.contains(id)) {
        _bookmarkedIds.remove(id);
      } else {
        _bookmarkedIds.add(id);
      }
    });
    await prefs.setStringList('saved_recomps', _bookmarkedIds.toList());
  }

  static const Map<String, List<String>> _knownPackageVariants = {
    'banjo-kazooie-recomp': [
      'com.aurelio.banjokazooie',
      'com.n64recomp.banjokazooie',
      'com.banjokazooie.recomp',
      'com.recomp.bk',
      'com.banjokazooie',
      'org.libsdl.banjokazooie',
      'com.n64.banjokazooie',
    ],
    'super-mario-64-ghostship': [
      'com.n64.sm64',
      'com.sm64.android',
      'com.retro.sm64',
      'org.sm64.app',
      'com.sm64',
      'com.ghostship.sm64',
    ],
    'zelda-ocarina-of-time-shipwright': [
      'com.soh.android',
      'org.shipwright.soh',
      'com.zelda.oot',
      'com.shipwright.oot',
      'org.harbourmasters.soh',
    ],
    '2-ship-2-harkinian-2s2h': [
      'com.soh.twoship',
      'com.twoship.android',
      'org.harbourmasters.2s2h',
      'com.majora.recomp',
    ],
    'another-metroid-2-remake-am2r': [
      'com.am2r.android',
      'com.am2r.remake',
      'com.am2r.app',
      'com.am2r',
    ],
    'morrowind-openmw': [
      'org.libsdl.app',
      'com.libsdl.openmw',
      'org.openmw.android',
      'com.openmw.android',
    ],
    'diablo-1-devilutionx': [
      'org.diasurgical.devilutionx',
      'com.diasurgical.devilutionx',
    ],
    'sonic-mania-decompilation-android': [
      'org.sonicteam.sonicmania',
      'com.sonic.mania',
      'com.sonicmania.android',
    ],
    'sonic-1-forever': ['com.sonic1.forever', 'org.teamforever.sonic1'],
    'sonic-2-absolute': ['com.sonic2.absolute', 'org.teamforever.sonic2'],
    'sonic-cd-restoration': ['com.soniccd.restoration', 'org.teamforever.soniccd'],
    'half-life-amp-goldsrc-games': ['in.celest.xash3d.hl', 'in.celest.xash3d'],
    'half-life-2-amp-portal': ['org.srceng.source', 'com.valvesoftware.source'],
    'fallout-1': ['com.alexander.fo1'],
    'fallout-2': ['com.alexander.fo2'],
    'celeste-classic-android': ['com.celeste.android'],
    'hollow-knight-mobile': ['com.teamcherry.hollowknight'],
    'balatro-mobile': ['com.localthunk.balatro'],
    'pizza-tower-android': ['com.tourdepizza.pizzatower'],
    'crash-team-racing': ['com.recomp.ctr'],
    'silent-hill': ['com.recomp.silenthill'],
    'halo-combat-evolved': ['com.recomp.halo'],
    'resident-evil-4': ['com.recomp.re4'],
    'metroid-prime': ['com.recomp.metroidprime'],
    'perfect-dark-recomp': ['com.fgs.perfectdark', 'com.n64recomp.perfectdark', 'com.recomp.perfectdark'],
    'undertale-android': ['com.undertale.android', 'com.tobyfox.undertale'],
    'cuphead-mobile': ['com.studiomdhr.cuphead'],
    'crosscode-android': ['com.crosscode.android'],
    'gta-iii-re3': ['com.re3.android'],
    'gta-vice-city-revc': ['com.revc.android'],
  };

  List<String> _getGameKeywords(String id, String name) {
    if (id.contains('banjo')) return ['banjo'];
    if (id.contains('mario-64')) return ['mario'];
    if (id.contains('ocarina') || id.contains('shipwright')) return ['harkinian', 'oot'];
    if (id.contains('2s2h') || id.contains('majora')) return ['twoship', 'majora'];
    if (id.contains('am2r') || id.contains('another-metroid')) return ['am2r'];
    if (id.contains('sonic-mania')) return ['sonic', 'mania'];
    if (id.contains('sonic-1')) return ['sonic', '1'];
    if (id.contains('sonic-2')) return ['sonic', '2'];
    if (id.contains('sonic-cd')) return ['sonic', 'cd'];
    if (id.contains('hollow-knight')) return ['hollow', 'knight'];
    if (id.contains('balatro')) return ['balatro'];
    if (id.contains('celeste')) return ['celeste'];
    if (id.contains('pizza-tower')) return ['pizza', 'tower'];
    if (id.contains('undertale')) return ['undertale'];
    if (id.contains('fallout')) return ['fallout'];
    if (id.contains('diablo') || id.contains('devilution')) return ['devilution', 'diablo'];
    if (id.contains('morrowind') || id.contains('openmw')) return ['openmw'];
    if (id.contains('half-life') || id.contains('xash3d')) return ['xash'];
    if (id.contains('portal') || id.contains('source')) return ['srceng'];
    if (id.contains('crash-team-racing') || id.contains('ctr')) return ['ctr'];
    if (id.contains('silent-hill')) return ['silent', 'hill'];
    if (id.contains('halo')) return ['halo'];
    if (id.contains('resident-evil') || id.contains('re4')) return ['re4'];
    if (id.contains('metroid-prime')) return ['metroid', 'prime'];
    if (id.contains('perfect-dark')) return ['perfect', 'dark'];
    if (id.contains('cuphead')) return ['cuphead'];
    if (id.contains('crosscode')) return ['crosscode'];
    if (id.contains('gta-iii') || id.contains('re3')) return ['re3'];
    if (id.contains('vice-city') || id.contains('revc')) return ['revc'];
    if (id.contains('wipeout')) return ['wipeout'];
    if (id.contains('quake')) return ['quake'];
    if (id.contains('doom')) return ['doom'];
    if (id.contains('wolfenstein')) return ['wolfenstein'];

    final stopWords = {
      'the', 'a', 'an', 'and', 'or', 'of', 'for', 'to', 'in', 'on', 'at',
      'recomp', 'recompilation', 'decomp', 'decompilation', 'port', 'native',
      'android', 'arm64', 'mobile', 'engine', 'edition', 'remake', 'classic', 'game'
    };
    final words = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3 && !stopWords.contains(w))
        .toList();
    if (words.isNotEmpty) {
      return [words.first];
    }
    return [];
  }

  String? _findMatchingPackage(RecompGame game, List<Map<dynamic, dynamic>> deviceApps) {
    if (game.customPackageName != null && game.customPackageName!.isNotEmpty) {
      return game.customPackageName;
    }
    if (_linkedPackages.containsKey(game.id)) {
      final savedPkg = _linkedPackages[game.id]!;
      for (final a in deviceApps) {
        if (a['packageName']?.toString().toLowerCase() == savedPkg.toLowerCase()) {
          return savedPkg;
        }
      }
    }

    final registryList = EcosystemRegistry.instance.gamePackages[game.id];
    final knownList = <String>[
      ...?registryList,
      ...(_knownPackageVariants[game.id] ?? const <String>[]),
    ];
    if (knownList.isNotEmpty) {
      for (final kp in knownList) {
        for (final a in deviceApps) {
          if (a['packageName']?.toString().toLowerCase() == kp.toLowerCase()) {
            return a['packageName']?.toString();
          }
        }
      }
    }

    final keywords = _getGameKeywords(game.id, game.name);
    if (keywords.isNotEmpty) {
      for (final a in deviceApps) {
        final label = (a['label']?.toString() ?? '').toLowerCase();
        final pkg = (a['packageName']?.toString() ?? '').toLowerCase();
        bool matches = false;
        for (final kw in keywords) {
          if (label.contains(kw) || pkg.contains(kw)) {
            matches = true;
            break;
          }
        }
        if (matches) {
          return a['packageName']?.toString();
        }
      }
    }

    return null;
  }

  Future<void> _loadInstalled() async {
    final prefs = await SharedPreferences.getInstance();

    final linkedJson = prefs.getString('linked_packages_json');
    if (linkedJson != null) {
      try {
        final decoded = json.decode(linkedJson);
        if (decoded is Map) {
          _linkedPackages = decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
        }
      } catch (_) {}
    }

    final savedList = prefs.getStringList('installed_recomps') ?? [];
    _installedIds = savedList.toSet();

    try {
      final List<dynamic>? rawApps = await _launcherChannel.invokeMethod('getInstalledApps');
      if (rawApps != null) {
        _deviceApps = rawApps.cast<Map<dynamic, dynamic>>();
        bool changed = false;

        for (final game in _allGames) {
          final matchedPkg = _findMatchingPackage(game, _deviceApps);
          if (matchedPkg != null) {
            _linkedPackages[game.id] = matchedPkg;
            if (!_installedIds.contains(game.id)) {
              _installedIds.add(game.id);
              changed = true;
            }
          }
        }

        if (changed || _linkedPackages.isNotEmpty) {
          await prefs.setStringList('installed_recomps', _installedIds.toList());
          await prefs.setString('linked_packages_json', json.encode(_linkedPackages));
        }
      }
    } catch (_) {}

    if (mounted) setState(() {});
  }

  Future<void> _toggleInstalled(String id) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_installedIds.contains(id)) {
        _installedIds.remove(id);
      } else {
        _installedIds.add(id);
      }
    });
    await prefs.setStringList('installed_recomps', _installedIds.toList());
  }

  Future<void> _launchGame(RecompGame game) async {
    CompanionStore.instance.recordLaunch(game.id);
    String? pkg = _linkedPackages[game.id];

    if (pkg == null) {
      if (_deviceApps.isEmpty) {
        try {
          final List<dynamic>? rawApps = await _launcherChannel.invokeMethod('getInstalledApps');
          if (rawApps != null) {
            _deviceApps = rawApps.cast<Map<dynamic, dynamic>>();
          }
        } catch (_) {}
      }
      pkg = _findMatchingPackage(game, _deviceApps);
      if (pkg != null) {
        _linkedPackages[game.id] = pkg;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('linked_packages_json', json.encode(_linkedPackages));
      }
    }

    if (pkg != null && pkg.isNotEmpty) {
      try {
        final bool? launched = await _launcherChannel.invokeMethod('launchApp', {'packageName': pkg});
        if (launched == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Launching ${game.name}...'),
                backgroundColor: const Color(0xFF0B1220),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: RecompTheme.cyan),
                ),
              ),
            );
          }
          return;
        }
      } catch (_) {}
    }

    if (mounted) {
      _showAppPickerDialog(game);
    }
  }

  void _showAppPickerDialog(RecompGame game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: RecompTheme.isLight(context) ? Colors.white : RecompTheme.midnightAlt,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        String filter = '';
        List<Map<dynamic, dynamic>> apps = List.from(_deviceApps);
        bool loading = apps.isEmpty;

        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            if (loading && apps.isEmpty) {
              _launcherChannel.invokeMethod('getInstalledApps').then((res) {
                if (res != null && res is List) {
                  apps = res.cast<Map<dynamic, dynamic>>();
                  _deviceApps = apps;
                }
                loading = false;
                setSheetState(() {});
              }).catchError((_) {
                loading = false;
                setSheetState(() {});
              });
            }

            final filteredApps = filter.isEmpty
                ? apps
                : apps.where((a) {
                    final l = (a['label']?.toString() ?? '').toLowerCase();
                    final p = (a['packageName']?.toString() ?? '').toLowerCase();
                    return l.contains(filter.toLowerCase()) || p.contains(filter.toLowerCase());
                  }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const AppSvgIcon('gamepad', color: RecompTheme.cyan),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${AppL10n.tr('Select App for')} ${game.name}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: RecompTheme.text(context),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: AppSvgIcon('close', color: RecompTheme.textMuted(context)),
                        onPressed: () => Navigator.pop(sheetCtx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppL10n.tr('Select the installed APK on your device to link and launch:'),
                    style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: RecompTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: RecompTheme.border(context)),
                    ),
                    child: TextField(
                      onChanged: (val) => setSheetState(() => filter = val),
                      style: TextStyle(color: RecompTheme.text(context), fontSize: 13),
                      decoration: InputDecoration(
                        icon: AppSvgIcon('search', size: 18, color: RecompTheme.textMuted(context)),
                        hintText: AppL10n.tr('Search apps on phone...'),
                        hintStyle: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: loading && apps.isEmpty
                        ? Center(child: CircularProgressIndicator(color: RecompTheme.primary(context)))
                        : filteredApps.isEmpty
                            ? Center(
                                child: Text(
                                  AppL10n.tr('No matching applications found on phone'),
                                  style: TextStyle(color: RecompTheme.textMuted(context)),
                                ),
                              )
                            : ListView.builder(
                                itemCount: filteredApps.length,
                                itemBuilder: (ctx, idx) {
                                  final app = filteredApps[idx];
                                  final label = app['label']?.toString() ?? '';
                                  final pkg = app['packageName']?.toString() ?? '';
                                  final isCurrentlyLinked = _linkedPackages[game.id] == pkg;

                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: RecompTheme.cardBg(context),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isCurrentlyLinked ? RecompTheme.primary(context) : RecompTheme.border(context),
                                        ),
                                      ),
                                      child: AppSvgIcon('phone', color: isCurrentlyLinked ? RecompTheme.primary(context) : RecompTheme.textMuted(context)),
                                    ),
                                    title: Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: RecompTheme.text(context))),
                                    subtitle: Text(pkg, style: TextStyle(fontSize: 11, color: RecompTheme.textMuted(context))),
                                    trailing: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: RecompTheme.primary(context),
                                        foregroundColor: RecompTheme.primaryText(context),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                      icon: const AppSvgIcon('play', size: 15),
                                      label: Text(
                                        isCurrentlyLinked ? AppL10n.tr('Launch') : AppL10n.tr('Link & Launch'),
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
                                      ),
                                      onPressed: () async {
                                        Navigator.pop(sheetCtx);
                                        _linkedPackages[game.id] = pkg;
                                        _installedIds.add(game.id);
                                        final prefs = await SharedPreferences.getInstance();
                                        await prefs.setStringList('installed_recomps', _installedIds.toList());
                                        await prefs.setString('linked_packages_json', json.encode(_linkedPackages));
                                        setState(() {});

                                        try {
                                          await _launcherChannel.invokeMethod('launchApp', {'packageName': pkg});
                                        } catch (_) {}
                                      },
                                    ),
                                  );
                                },
                              ),
                  ),
                  if (game.apkUrl.isNotEmpty) ...[
                    Divider(color: RecompTheme.border(context)),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppL10n.tr('Haven’t installed the APK yet?'),
                            style: TextStyle(fontSize: 12, color: RecompTheme.textMuted(context)),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: RecompTheme.cardBg(context),
                              foregroundColor: RecompTheme.primary(context),
                              side: BorderSide(color: RecompTheme.primary(context)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            icon: const AppSvgIcon('download', size: 14),
                            label: Text(AppL10n.tr('Download APK'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              launchUrl(Uri.parse(game.apkUrl), mode: LaunchMode.externalApplication);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: RecompTheme.cyan),
        ),
      );
    }

    final screens = [
      DiscoverTab(games: _allGames, onOpenDetail: _openGameDetail),
      BrowseTab(games: _allGames, onOpenDetail: _openGameDetail),
      EmulatorsTab(emulators: _allEmulators),
      LibraryTab(
        allGames: _allGames,
        installedIds: _installedIds,
        bookmarkedIds: _bookmarkedIds,
        onOpenDetail: _openGameDetail,
        onToggleInstalled: _toggleInstalled,
        onToggleBookmark: _toggleBookmark,
        onLaunchGame: _launchGame,
        onAddCustomGame: _addCustomGame,
        onRemoveCustomGame: _removeCustomGame,
        launcherChannel: _launcherChannel,
      ),
      const GuideTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 50,
        titleSpacing: 12,
        title: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  color: RecompTheme.cardBg(context),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: RecompTheme.border(context)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SvgPicture.asset(
                    'assets/logo.svg',
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(fontSize: 17, fontFamily: 'Roboto', color: RecompTheme.text(context)),
                    children: [
                      const TextSpan(text: 'Droid', style: TextStyle(fontWeight: FontWeight.w600)),
                      TextSpan(text: 'Recomp', style: TextStyle(fontWeight: FontWeight.w900, color: RecompTheme.primary(context))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: _showThemePickerSheet,
            tooltip: appLanguageNotifier.value == 'ar' ? 'تغيير سمة الزجاج' : 'Switch Liquid Glass Theme',
            icon: AppSvgIcon('glass', size: 18, color: RecompTheme.primary(context)),
          ),
          ValueListenableBuilder<String>(
            valueListenable: appLanguageNotifier,
            builder: (context, langCode, _) {
              final isAr = langCode == 'ar';
              return IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _toggleLanguage,
                tooltip: isAr ? 'Switch Language to English' : 'التحويل إلى العربية',
                icon: AppSvgIcon('globe', size: 18, color: RecompTheme.text(context)),
              );
            },
          ),
          PopupMenuButton<String>(
            tooltip: appLanguageNotifier.value == 'ar' ? 'المزيد والأدوات' : 'More & Companion Tools',
            icon: AppSvgIcon('more', size: 19, color: RecompTheme.text(context)),
            color: Theme.of(context).dialogBackgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: RecompTheme.border(context)),
            ),
            onSelected: (val) {
              final isAr = appLanguageNotifier.value == 'ar';
              if (val == 'suite') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanionSuiteScreen(
                      allGames: _allGames,
                      emulatorsCount: _allEmulators.length,
                      installedIds: _installedIds,
                      bookmarkedIds: _bookmarkedIds,
                      isAr: isAr,
                      onOpenDetail: (g) => _openGameDetail(g as RecompGame),
                    ),
                  ),
                );
              } else if (val == 'tools') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ToolsHubScreen(
                      launcherChannel: _launcherChannel,
                      isAr: isAr,
                      onForceOtaSync: () async {
                        await _runBackgroundOtaSync();
                        await _loadBookmarks();
                        await _loadInstalled();
                      },
                    ),
                  ),
                );
              } else if (val == 'console') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ConsoleShelfScreen(
                      allGames: _allGames,
                      installedIds: _installedIds,
                      isAr: isAr,
                      onOpenDetail: (g) => _openGameDetail(g as RecompGame),
                      onLaunchGame: (g) => _launchGame(g as RecompGame),
                    ),
                  ),
                );
              } else if (val == 'random') {
                final pool = _allGames.where((g) => g.downloadStatus != 'source_only' && g.isPlayable).toList();
                if (pool.isNotEmpty) {
                  pool.shuffle();
                  _openGameDetail(pool.first);
                }
              } else if (val == 'guide') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(
                        title: Text(AppL10n.tr('Setup & ROM Guide'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                      ),
                      body: const GuideTab(),
                    ),
                  ),
                );
              }
            },
            itemBuilder: (ctx) {
              final isAr = appLanguageNotifier.value == 'ar';
              return [
                PopupMenuItem(
                  value: 'suite',
                  child: Row(children: [
                    AppSvgIcon('layers', size: 17, color: RecompTheme.primary(ctx)),
                    const SizedBox(width: 10),
                    Text(isAr ? 'المحركات والرادار والإحصائيات' : 'Engines, Radar & Analytics', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'tools',
                  child: Row(children: [
                    AppSvgIcon('tools', size: 17, color: RecompTheme.primary(ctx)),
                    const SizedBox(width: 10),
                    Text(isAr ? 'مركز الأدوات وفحص العتاد' : 'ROM Tools & Hardware Hub', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'console',
                  child: Row(children: [
                    AppSvgIcon('gamepad', size: 17, color: RecompTheme.primary(ctx)),
                    const SizedBox(width: 10),
                    Text(isAr ? 'وضع المنصة المحمولة' : 'Handheld Console Mode', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'random',
                  child: Row(children: [
                    AppSvgIcon('dice', size: 17, color: RecompTheme.primary(ctx)),
                    const SizedBox(width: 10),
                    Text(isAr ? 'اختر لي لعبة عشوائية' : 'Surprise Me (Random Port)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'guide',
                  child: Row(children: [
                    AppSvgIcon('book', size: 17, color: RecompTheme.primary(ctx)),
                    const SizedBox(width: 10),
                    Text(AppL10n.tr('Setup & ROM Guide'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ];
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      extendBody: true,
      body: LiquidGlassBackdrop(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 76),
          child: screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: ExodeFloatingGlassDock(
        currentIndex: _currentIndex,
        tabs: [
          (icon: 'explore', label: AppL10n.tr('Discover')),
          (icon: 'grid', label: AppL10n.tr('Browse')),
          (icon: 'memory', label: AppL10n.tr('Emulators')),
          (icon: 'gamepad', label: AppL10n.tr('Library')),
        ],
        onSelectTab: (index) => setState(() => _currentIndex = index),
        onSearchTap: () {
          showSearch(
            context: context,
            delegate: GameSearchDelegate(games: _allGames, onSelect: _openGameDetail),
          );
        },      ),
    );
  }

  void _openGameDetail(RecompGame game) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameDetailScreen(
          game: game,
          isBookmarked: _bookmarkedIds.contains(game.id),
          isInstalled: _installedIds.contains(game.id),
          linkedPackage: _linkedPackages[game.id],
          onToggleBookmark: () => _toggleBookmark(game.id),
          onToggleInstalled: () => _toggleInstalled(game.id),
          onLaunchGame: () => _launchGame(game),
          onPickApp: () => _showAppPickerDialog(game),
        ),
      ),
    );
  }
}

// ============================================================================
// TAB 1: DISCOVER
// ============================================================================
class DiscoverTab extends StatefulWidget {
  final List<RecompGame> games;
  final Function(RecompGame) onOpenDetail;

  const DiscoverTab({super.key, required this.games, required this.onOpenDetail});

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  final PageController _pageController = PageController();
  int _heroIndex = 0;
  Timer? _carouselTimer;

  @override
  void initState() {
    super.initState();
    _startCarouselTimer();
  }

  void _startCarouselTimer() {
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final slidesCount = _getSlides().length;
      if (slidesCount <= 1) return;
      final next = (_heroIndex + 1) % slidesCount;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<RecompGame> _getSlides() {
    final featuredKeys = [
      'zelda-64-recomp-android',
      'forza-horizon',
      'banjo-kazooie-recomp',
      'sonic-unleashed-recompiled',
      'dusklight',
      'diablo-hellfire',
      'super-mario-64',
      'balatro',
    ];
    final List<RecompGame> featured = [];
    for (final k in featuredKeys) {
      try {
        final g = widget.games.firstWhere((item) => item.id.contains(k) || item.id == k);
        if (!featured.any((f) => f.id == g.id)) {
          featured.add(g);
        }
      } catch (_) {}
    }
    return featured.length >= 3 ? featured : widget.games.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final slides = _getSlides();
    final topRanked = [...widget.games]..sort((a, b) => b.downloads.compareTo(a.downloads));
    final n64Games = widget.games.where((g) => g.origin == 'n64').toList();
    final handheldGames = widget.games.where((g) => g.controllerSupported || g.controllerRecommended).toList();
    final x360Games = widget.games.where((g) => g.origin == 'x360').toList();
    final pcPorts = widget.games.where((g) => g.origin == 'pc_classic').toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 10),
      children: [
        // Compact Featured Hero Carousel
        if (slides.isNotEmpty)
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (idx) => setState(() => _heroIndex = idx),
                  itemBuilder: (context, idx) {
                    final g = slides[idx];
                    return GestureDetector(
                      onTap: () => widget.onOpenDetail(g),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: RecompTheme.border(context)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Background Hero Image (Bundled Offline-First!)
                              CachedBoxartImage(
                                url: g.hero.isNotEmpty ? g.hero : g.cover,
                                gameId: g.id,
                                fit: BoxFit.cover,
                                fallbackBuilder: () => Container(
                                  color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : RecompTheme.midnightAlt,
                                  child: Center(
                                    child: AppSvgIcon('gamepad', color: RecompTheme.primary(context), size: 42),
                                  ),
                                ),
                              ),
                              // Cinematic Dark Gradient Overlay
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.18),
                                      Colors.black.withOpacity(0.66),
                                      Colors.black.withOpacity(0.94),
                                    ],
                                  ),
                                ),
                              ),
                              // Compact Hero Content
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Wrap(
                                      spacing: 5,
                                      runSpacing: 4,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                          decoration: BoxDecoration(
                                            color: RecompTheme.primary(context),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            g.originFormatted,
                                            textDirection: TextDirection.ltr,
                                            style: TextStyle(color: RecompTheme.primaryText(context), fontSize: 9.5, fontWeight: FontWeight.w800),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.18),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            g.type,
                                            textDirection: TextDirection.ltr,
                                            style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        if (g.turnipRecommended)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                            decoration: BoxDecoration(
                                              color: RecompTheme.turnipGold.withOpacity(0.22),
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(color: RecompTheme.turnipGold),
                                            ),
                                            child: Text(
                                              AppL10n.tr('Turnip Rec.'),
                                              style: const TextStyle(color: RecompTheme.turnipGold, fontSize: 9.5, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.14),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            '${g.fpsTarget} FPS',
                                            textDirection: TextDirection.ltr,
                                            style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      g.name,
                                      textDirection: TextDirection.ltr,
                                      style: const TextStyle(
                                        fontSize: 18.5,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        letterSpacing: -0.3,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      getTranslatedBlurb(g),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFFE2E8F0),
                                        height: 1.3,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 9),
                                    Row(
                                      children: [
                                        SizedBox(
                                          height: 32,
                                          child: ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: RecompTheme.primary(context),
                                              foregroundColor: RecompTheme.primaryText(context),
                                              padding: const EdgeInsets.symmetric(horizontal: 12),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                                              elevation: 2,
                                            ),
                                            icon: AppSvgIcon('download', size: 14, color: RecompTheme.primaryText(context)),
                                            label: Text(
                                              appLanguageNotifier.value == 'ar' ? 'التفاصيل والتحميل' : 'Download & Details',
                                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
                                            ),
                                            onPressed: () => widget.onOpenDetail(g),
                                          ),
                                        ),
                                        if (g.obtainiumUrl.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          SizedBox(
                                            height: 32,
                                            child: OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                backgroundColor: Colors.white.withOpacity(0.14),
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                                side: BorderSide(color: Colors.white.withOpacity(0.35)),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                                              ),
                                              icon: const AppSvgIcon('sync', size: 13, color: Colors.white),
                                              label: const Text(
                                                'Obtainium',
                                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
                                              ),
                                              onPressed: () => launchUrl(Uri.parse(g.obtainiumUrl), mode: LaunchMode.externalApplication),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // Indicator dots
                Positioned(
                  bottom: 22,
                  right: 28,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(slides.length, (dotIdx) {
                      final isSelected = dotIdx == _heroIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isSelected ? 22 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isSelected ? RecompTheme.cyan : Colors.white.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 24),

        if (CompanionStore.instance.recentPlayedIds().isNotEmpty) ...[
          _buildSectionHeader(context, appLanguageNotifier.value == 'ar' ? 'متابعة اللعب مؤخراً' : 'Continue Playing', icon: 'clock'),
          _buildHorizontalRow(
            CompanionStore.instance
                .recentPlayedIds()
                .map((id) {
                  try { return widget.games.firstWhere((x) => x.id == id); } catch (_) { return null; }
                })
                .whereType<RecompGame>()
                .take(8)
                .toList(),
          ),
          const SizedBox(height: 24),
        ],
        // Section: Top Ranked
        _buildSectionHeader(context, AppL10n.tr('Top Community Recomps'), icon: 'star_fill'),
        _buildHorizontalRow(topRanked.take(10).toList(), showRank: true),

        const SizedBox(height: 24),

        // Section: N64 Recomps
        _buildSectionHeader(context, AppL10n.tr('Nintendo 64 Recompilations'), icon: 'gamepad'),
        _buildHorizontalRow(n64Games.take(10).toList()),

        const SizedBox(height: 24),

        // Section: Handheld Optimized
        _buildSectionHeader(context, AppL10n.tr('Handheld Optimized Recomps'), icon: 'gamepad'),
        _buildHorizontalRow(handheldGames.take(10).toList()),

        const SizedBox(height: 24),

        // Section: Xbox 360 Static Recomps
        _buildSectionHeader(context, AppL10n.tr('Xbox 360 Recompilations'), icon: 'disc'),
        _buildHorizontalRow(x360Games.take(10).toList()),

        const SizedBox(height: 24),

        // Section: Classic PC Source Ports
        _buildSectionHeader(context, AppL10n.tr('Classic PC & Engine Ports'), icon: 'computer'),
        _buildHorizontalRow(pcPorts.take(10).toList()),

        const SizedBox(height: 20),

        // BYOR Legal Callout
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: RecompTheme.cardBg(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: RecompTheme.border(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppL10n.tr('NO GAME FILES DISTRIBUTED'),
                style: TextStyle(color: RecompTheme.primary(context), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8),
              ),
              const SizedBox(height: 6),
              Text(
                AppL10n.tr('legalCalloutNotice'),
                style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            'DroidRecomp By Mahdi Kareem © 2026',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: RecompTheme.textMuted(context),
              letterSpacing: 0.4,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {String? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Row(
        children: [
          if (icon != null) ...[
            AppSvgIcon(icon, color: RecompTheme.primary(context), size: 16),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: RecompTheme.text(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalRow(List<RecompGame> list, {bool showRank = false}) {
    return SizedBox(
      height: 206,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final g = list[i];
          return GestureDetector(
            onTap: () => widget.onOpenDetail(g),
            child: Container(
              width: 122,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: RecompTheme.cardBg(context),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: RecompTheme.border(context)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        child: CachedBoxartImage(
                          url: g.cover,
                          gameId: g.id,
                          height: 148,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          fallbackBuilder: () => Container(
                            height: 148,
                            color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : RecompTheme.midnightAlt,
                            child: AppSvgIcon('gamepad', color: RecompTheme.textMuted(context), size: 30),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black.withOpacity(0.75)],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (showRank)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B1220).withOpacity(0.88),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: RecompTheme.cyan.withOpacity(0.5)),
                            ),
                            child: Text(
                              '#${i + 1}',
                              style: const TextStyle(color: RecompTheme.cyan, fontSize: 10, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            g.originFormatted,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(7, 6, 7, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.name,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: RecompTheme.text(context)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1.5),
                        Text(
                          g.type,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontSize: 9.8, color: RecompTheme.textMuted(context)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// TAB 2: BROWSE & QUAD-FILTER
// ============================================================================
class BrowseTab extends StatefulWidget {
  final List<RecompGame> games;
  final Function(RecompGame) onOpenDetail;

  const BrowseTab({super.key, required this.games, required this.onOpenDetail});

  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  String _selectedOrigin = 'all';
  final String _selectedType = 'all';
  String _selectedStatus = 'all';
  String _selectedSort = 'popular';
  bool _turnipOnly = false;
  bool _touchOnly = false;
  String _downloadFilter = 'all';

  final origins = const [
    {'id': 'all', 'name': 'All Systems'},
    {'id': 'n64', 'name': 'Nintendo 64'},
    {'id': 'x360', 'name': 'Xbox 360'},
    {'id': 'xbox', 'name': 'Xbox'},
    {'id': 'gc', 'name': 'GameCube'},
    {'id': 'wii', 'name': 'Wii'},
    {'id': 'wiiu', 'name': 'Wii U'},
    {'id': 'switch', 'name': 'Nintendo Switch'},
    {'id': '3ds', 'name': 'Nintendo 3DS'},
    {'id': 'ps1', 'name': 'PlayStation 1'},
    {'id': 'ps2', 'name': 'PlayStation 2'},
    {'id': 'ps3', 'name': 'PlayStation 3'},
    {'id': 'ps4', 'name': 'PlayStation 4'},
    {'id': 'psp', 'name': 'PSP'},
    {'id': 'vita', 'name': 'PS Vita'},
    {'id': 'apple_arcade', 'name': 'Apple Arcade / iOS'},
    {'id': 'pc_classic', 'name': 'Classic PC'},
    {'id': 'snes', 'name': 'SNES'},
    {'id': 'nes', 'name': 'NES'},
    {'id': 'gba', 'name': 'GBA'},
    {'id': 'gbc', 'name': 'Game Boy Color'},
    {'id': 'gb', 'name': 'Game Boy'},
    {'id': 'nds', 'name': 'Nintendo DS'},
    {'id': 'genesis', 'name': 'Sega Genesis'},
    {'id': 'saturn', 'name': 'Sega Saturn'},
    {'id': 'dreamcast', 'name': 'Dreamcast'},
    {'id': 'arcade', 'name': 'Arcade'},
  ];

  @override
  Widget build(BuildContext context) {
    var filtered = widget.games;

    if (_selectedOrigin != 'all') {
      filtered = filtered.where((g) => g.origin == _selectedOrigin).toList();
    }
    if (_selectedType != 'all') {
      filtered = filtered.where((g) => g.type == _selectedType).toList();
    }
    if (_selectedStatus == 'playable') {
      filtered = filtered.where((g) => g.isPlayable).toList();
    } else if (_selectedStatus == 'indev') {
      filtered = filtered.where((g) => g.isAlpha || g.isInDev).toList();
    }
    if (_turnipOnly) {
      filtered = filtered.where((g) => g.turnipRecommended).toList();
    }
    if (_touchOnly) {
      filtered = filtered.where((g) => g.touchSupported).toList();
    }
    if (_downloadFilter == 'apk_ready') {
      filtered = filtered.where((g) => g.downloadStatus != 'source_only').toList();
    } else if (_downloadFilter == 'source_only') {
      filtered = filtered.where((g) => g.downloadStatus == 'source_only').toList();
    }

    filtered = List<RecompGame>.from(filtered);
    if (_selectedSort == 'popular') {
      filtered.sort((a, b) => b.downloads.compareTo(a.downloads));
    } else if (_selectedSort == 'stars') {
      filtered.sort((a, b) => b.stars.compareTo(a.stars));
    } else if (_selectedSort == 'recent') {
      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } else if (_selectedSort == 'status') {
      int score(RecompGame g) => g.isPlayable ? 1 : 0;
      filtered.sort((a, b) => score(b).compareTo(score(a)));
    } else if (_selectedSort == 'az') {
      filtered.sort((a, b) => a.name.compareTo(b.name));
    }

    final sysName = _selectedOrigin == 'all'
        ? AppL10n.tr('All Systems')
        : origins.firstWhere((o) => o['id'] == _selectedOrigin, orElse: () => {'name': _selectedOrigin})['name']!;

    return Column(
      children: [
        // Horizontal Origin Pills
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: origins.length,
            itemBuilder: (context, idx) {
              final o = origins[idx];
              final isSelected = _selectedOrigin == o['id'];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(o['name']!),
                  selected: isSelected,
                  selectedColor: RecompTheme.primary(context).withOpacity(0.18),
                  backgroundColor: RecompTheme.cardBg(context),
                  labelStyle: TextStyle(
                    color: isSelected ? RecompTheme.primary(context) : RecompTheme.textMuted(context),
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: isSelected ? RecompTheme.primary(context) : RecompTheme.border(context),
                  ),
                  onSelected: (val) {
                    setState(() => _selectedOrigin = o['id']!);
                  },
                ),
              );
            },
          ),
        ),

        // Quick Toggle Row (Turnip, Touch, Status & Sort)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Text(
                    _selectedStatus == 'playable'
                        ? '${AppL10n.tr('Playable')}'
                        : (_selectedStatus == 'indev' ? '${AppL10n.tr('Alpha / In Dev')}' : AppL10n.tr('All Statuses')),
                    style: const TextStyle(fontSize: 11),
                  ),
                  selected: _selectedStatus != 'all',
                  onSelected: (_) {
                    setState(() {
                      if (_selectedStatus == 'all') {
                        _selectedStatus = 'playable';
                      } else if (_selectedStatus == 'playable') {
                        _selectedStatus = 'indev';
                      } else {
                        _selectedStatus = 'all';
                      }
                    });
                  },
                  selectedColor: _selectedStatus == 'playable'
                      ? RecompTheme.successGreen.withOpacity(0.2)
                      : Colors.amber.withOpacity(0.2),
                  backgroundColor: RecompTheme.cardBg(context),
                  side: BorderSide(
                    color: _selectedStatus == 'playable'
                        ? RecompTheme.successGreen
                        : (_selectedStatus == 'indev' ? Colors.amber : RecompTheme.border(context)),
                  ),
                  labelStyle: TextStyle(
                    color: _selectedStatus == 'playable'
                        ? RecompTheme.successGreen
                        : (_selectedStatus == 'indev' ? Colors.amber : RecompTheme.textMuted(context)),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  tooltip: AppL10n.tr('Sort By'),
                  onSelected: (val) => setState(() => _selectedSort = val),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'popular', child: Text(AppL10n.tr('Most Downloaded'))),
                    PopupMenuItem(value: 'stars', child: Text(AppL10n.tr('Highest Rated (★)'))),
                    PopupMenuItem(value: 'recent', child: Text(AppL10n.tr('Recently Updated'))),
                    PopupMenuItem(value: 'status', child: Text(AppL10n.tr('Playable First'))),
                    PopupMenuItem(value: 'az', child: Text(AppL10n.tr('Title (A–Z)'))),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: RecompTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: RecompTheme.border(context)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppSvgIcon('sort', size: 14, color: RecompTheme.textMuted(context)),
                        const SizedBox(width: 4),
                        Text(AppL10n.tr('Sort By'), style: TextStyle(fontSize: 11, color: RecompTheme.textMuted(context), fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(AppL10n.tr('Turnip Driver Tested'), style: const TextStyle(fontSize: 11)),
                  selected: _turnipOnly,
                  onSelected: (val) => setState(() => _turnipOnly = val),
                  selectedColor: RecompTheme.turnipGold.withOpacity(0.2),
                  backgroundColor: RecompTheme.cardBg(context),
                  side: BorderSide(color: _turnipOnly ? RecompTheme.turnipGold : RecompTheme.border(context)),
                  labelStyle: TextStyle(color: _turnipOnly ? RecompTheme.turnipGold : RecompTheme.textMuted(context), fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(
                    _downloadFilter == 'all'
                        ? (appLanguageNotifier.value == 'ar' ? 'التحميل: الكل' : 'Download: All')
                        : (_downloadFilter == 'apk_ready' ? 'APK Ready' : 'Source Only'),
                    style: const TextStyle(fontSize: 11),
                  ),
                  selected: _downloadFilter != 'all',
                  onSelected: (_) => setState(() {
                    _downloadFilter = _downloadFilter == 'all' ? 'apk_ready' : (_downloadFilter == 'apk_ready' ? 'source_only' : 'all');
                  }),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(AppL10n.tr('Touch Ready'), style: const TextStyle(fontSize: 11)),
                  selected: _touchOnly,
                  onSelected: (val) => setState(() => _touchOnly = val),
                  selectedColor: RecompTheme.successGreen.withOpacity(0.2),
                  backgroundColor: RecompTheme.cardBg(context),
                  side: BorderSide(color: _touchOnly ? RecompTheme.successGreen : RecompTheme.border(context)),
                  labelStyle: TextStyle(color: _touchOnly ? RecompTheme.successGreen : RecompTheme.textMuted(context), fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 14),
                Text(
                  '$sysName: ${filtered.length}',
                  style: TextStyle(fontSize: 12, color: RecompTheme.textMuted(context), fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),

        Divider(color: RecompTheme.border(context), height: 1),

        // Games Grid
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(AppL10n.tr('No recomps match your filters'), style: TextStyle(color: RecompTheme.textMuted(context))),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final game = filtered[idx];
                    return Card(
                      color: RecompTheme.cardBg(context),
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: RecompTheme.border(context)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedBoxartImage(
                            url: game.cover,
                            gameId: game.id,
                            width: 50,
                            height: 70,
                            fit: BoxFit.cover,
                            fallbackBuilder: () => Container(
                              width: 50,
                              height: 70,
                              color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : RecompTheme.midnightAlt,
                              child: AppSvgIcon('gamepad', color: RecompTheme.textMuted(context)),
                            ),
                          ),
                        ),
                        title: Text(
                          game.name,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: RecompTheme.text(context)),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 3),
                            Text(
                              '${game.originFormatted} • ${game.version} • ${game.updatedAt}',
                              textDirection: TextDirection.ltr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, color: RecompTheme.textMuted(context)),
                            ),
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 5,
                              runSpacing: 4,
                              children: [
                                if (game.isAlpha)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withOpacity(0.18),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.amber.withOpacity(0.4)),
                                    ),
                                    child: Text(AppL10n.tr('Alpha'), style: const TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.w700)),
                                  )
                                else if (game.isInDev)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.18),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: Colors.orange.withOpacity(0.4)),
                                    ),
                                    child: Text(AppL10n.tr('In Dev'), style: const TextStyle(color: Colors.orange, fontSize: 9, fontWeight: FontWeight.w700)),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: RecompTheme.successGreen.withOpacity(0.18),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: RecompTheme.successGreen.withOpacity(0.4)),
                                    ),
                                    child: Text(AppL10n.tr('Playable'), style: const TextStyle(color: RecompTheme.successGreen, fontSize: 9, fontWeight: FontWeight.w700)),
                                  ),
                                if (game.turnipRecommended)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: RecompTheme.turnipGold.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(AppL10n.tr('Turnip Rec.'), style: const TextStyle(color: RecompTheme.turnipGold, fontSize: 9, fontWeight: FontWeight.w700)),
                                  ),
                                if (game.touchSupported)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: RecompTheme.successGreen.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(AppL10n.tr('Touch'), style: const TextStyle(color: RecompTheme.successGreen, fontSize: 9, fontWeight: FontWeight.w700)),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        trailing: AppSvgIcon('chevron_right', color: RecompTheme.primary(context)),
                        onTap: () => widget.onOpenDetail(game),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ============================================================================
// TAB: ANDROID EMULATORS HUB
// ============================================================================
class EmulatorsTab extends StatefulWidget {
  final List<EmulatorApp> emulators;

  const EmulatorsTab({super.key, required this.emulators});

  @override
  State<EmulatorsTab> createState() => _EmulatorsTabState();
}

class _EmulatorsTabState extends State<EmulatorsTab> {
  String _selectedSystem = 'all';
  String _searchQuery = '';

  final List<Map<String, String>> _categories = const [
    {'id': 'all', 'label': 'All Emulators'},
    {'id': 'free', 'label': 'Free Only'},
    {'id': 'paid', 'label': 'Paid / Pro'},
    {'id': 'ps2', 'label': 'PlayStation 2'},
    {'id': 'ps3', 'label': 'PlayStation 3'},
    {'id': 'switch', 'label': 'Nintendo Switch'},
    {'id': 'wiiu', 'label': 'Wii U'},
    {'id': 'pc_win', 'label': 'PC & Translation'},
    {'id': 'engines_mobile', 'label': 'Engines & Mobile'},
    {'id': 'gc_wii', 'label': 'GameCube & Wii'},
    {'id': '3ds', 'label': 'Nintendo 3DS'},
    {'id': 'nds', 'label': 'Nintendo DS'},
    {'id': 'psp_vita', 'label': 'PSP & PS Vita'},
    {'id': 'ps1', 'label': 'PlayStation 1'},
    {'id': 'dc_saturn', 'label': 'Dreamcast & Saturn'},
    {'id': 'n64', 'label': 'Nintendo 64'},
    {'id': 'gba', 'label': 'Game Boy Advance & Color'},
    {'id': 'snes', 'label': 'Super Nintendo (SNES)'},
    {'id': 'multi', 'label': 'Multi-System'},
    {'id': 'drivers', 'label': 'Turnip Drivers'},
  ];

  void _showEmulatorDetailSheet(EmulatorApp emu) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: RecompTheme.isLight(context) ? Colors.white : RecompTheme.midnightAlt,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        expand: false,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: RecompTheme.textMuted(context).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: RecompTheme.cardBg(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: RecompTheme.border(context)),
                  ),
                  child: SvgPicture.asset(
                    emu.iconAsset,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        emu.name,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: RecompTheme.text(context)),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        emu.systemName,
                        style: TextStyle(fontSize: 13, color: RecompTheme.primary(context), fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'by ${emu.developer} • ${emu.version}',
                        style: TextStyle(fontSize: 12, color: RecompTheme.textMuted(context)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(
                  label: Text(
                    emu.isPaid ? emu.price : 'Free',
                    style: TextStyle(
                      fontSize: 11,
                      color: emu.isPaid ? const Color(0xFFB45309) : const Color(0xFF047857),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  backgroundColor: emu.isPaid ? const Color(0x33F59E0B) : const Color(0x3310B981),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Chip(
                  label: Text(emu.license, style: TextStyle(fontSize: 11, color: RecompTheme.text(context))),
                  backgroundColor: RecompTheme.cardBg(context),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Chip(
                  label: Text(emu.category, style: TextStyle(fontSize: 11, color: RecompTheme.primaryText(context), fontWeight: FontWeight.w800)),
                  backgroundColor: RecompTheme.primary(context),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                Chip(
                  label: Text(emu.graphicsBackend, style: TextStyle(fontSize: 11, color: RecompTheme.text(context))),
                  backgroundColor: RecompTheme.cardBg(context),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                if (emu.turnipRecommended)
                  const Chip(
                    label: Text('Turnip Rec.', style: TextStyle(fontSize: 11, color: RecompTheme.turnipGold, fontWeight: FontWeight.w700)),
                    backgroundColor: Color(0x22F59E0B),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(appLanguageNotifier.value == 'ar' ? 'نظرة عامة' : 'Overview', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: RecompTheme.text(context))),
            const SizedBox(height: 6),
            Text(
              appLanguageNotifier.value == 'ar' && emu.descriptionAr.isNotEmpty ? emu.descriptionAr : emu.description,
              style: TextStyle(fontSize: 13, color: RecompTheme.textMuted(context), height: 1.45),
            ),
            const SizedBox(height: 18),
            Text(appLanguageNotifier.value == 'ar' ? 'الميزات والتحسينات الرئيسية' : 'Key Features', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: RecompTheme.text(context))),
            const SizedBox(height: 8),
            ...(appLanguageNotifier.value == 'ar' && emu.featuresAr.isNotEmpty ? emu.featuresAr : emu.features).map(
              (f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSvgIcon('check_circle', color: RecompTheme.primary(context), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(f, style: TextStyle(fontSize: 12, color: RecompTheme.text(context))),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RecompTheme.isLight(context) ? const Color(0xFFF1F5F9) : RecompTheme.glass,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: RecompTheme.border(context)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppL10n.tr('Minimum Android'), style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12)),
                      Text(emu.minAndroid, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: RecompTheme.text(context))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppL10n.tr('Graphics Backend'), style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12)),
                      Text(emu.graphicsBackend, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: RecompTheme.text(context))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (emu.apkUrl.isNotEmpty)
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: emu.isPaid ? const Color(0xFFF59E0B) : RecompTheme.primary(context),
                        foregroundColor: emu.isPaid ? const Color(0xFF0B1220) : RecompTheme.primaryText(context),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: AppSvgIcon(emu.isPaid ? 'bag' : 'download', size: 18),
                      label: Text(
                        emu.isPaid ? (emu.apkUrl.contains('google.com') ? 'Google Play' : 'Get App') : AppL10n.tr('Download APK (ARM64)'),
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      onPressed: () => launchUrl(Uri.parse(emu.apkUrl), mode: LaunchMode.externalApplication),
                    ),
                  ),
                if (emu.obtainiumUrl.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: RecompTheme.btnSoftText(context),
                      backgroundColor: RecompTheme.btnSoftBg(context),
                      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
                      side: BorderSide(color: RecompTheme.primary(context).withOpacity(0.35)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: AppSvgIcon('sync', color: RecompTheme.primary(context), size: 18),
                    label: const Text('Obtainium', style: TextStyle(fontWeight: FontWeight.w700)),
                    onPressed: () => launchUrl(Uri.parse(emu.obtainiumUrl), mode: LaunchMode.externalApplication),
                  ),
                ],
                if (emu.repoUrl.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: AppSvgIcon('external', color: RecompTheme.textMuted(context)),
                    tooltip: 'Official Releases / Repo',
                    onPressed: () => launchUrl(Uri.parse(emu.repoUrl), mode: LaunchMode.externalApplication),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var filtered = widget.emulators.where((e) {
      if (_selectedSystem != 'all') {
        if (_selectedSystem == 'free') {
          if (e.isPaid) return false;
        } else if (_selectedSystem == 'paid') {
          if (!e.isPaid) return false;
        } else if (_selectedSystem == 'psp_vita') {
          if (e.system != 'psp' && e.system != 'ps_vita') return false;
        } else if (_selectedSystem == 'n64') {
          if (e.system != 'n64') return false;
        } else if (_selectedSystem == 'gba') {
          if (e.system != 'gba' && e.system != 'gbc') return false;
        } else if (_selectedSystem == 'snes') {
          if (e.system != 'snes') return false;
        } else if (_selectedSystem == 'dc_saturn') {
          if (e.system != 'dc_saturn') return false;
        } else if (_selectedSystem == 'engines_mobile') {
          if (e.system != 'engines_mobile') return false;
        } else if (e.system != _selectedSystem) {
          return false;
        }
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesName = e.name.toLowerCase().contains(q);
        final matchesSys = e.systemName.toLowerCase().contains(q);
        final matchesDev = e.developer.toLowerCase().contains(q);
        final matchesDesc = e.description.toLowerCase().contains(q);
        final matchesLicense = e.license.toLowerCase().contains(q);
        final matchesPrice = e.price.toLowerCase().contains(q);
        if (!matchesName && !matchesSys && !matchesDev && !matchesDesc && !matchesLicense && !matchesPrice) {
          return false;
        }
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Header & Search
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          decoration: BoxDecoration(
            color: RecompTheme.isLight(context) ? Colors.white : RecompTheme.midnightAlt,
            border: Border(bottom: BorderSide(color: RecompTheme.border(context))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search emulators, systems, drivers...',
                  hintStyle: TextStyle(color: RecompTheme.textMuted(context), fontSize: 13),
                  prefixIcon: AppSvgIcon('search', color: RecompTheme.textMuted(context)),
                  filled: true,
                  fillColor: RecompTheme.isLight(context) ? const Color(0xFFF1F5F9) : RecompTheme.glass,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: RecompTheme.border(context)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: RecompTheme.border(context)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: RecompTheme.primary(context)),
                  ),
                ),
                style: TextStyle(color: RecompTheme.text(context), fontSize: 13),
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, idx) {
                    final cat = _categories[idx];
                    final isSelected = _selectedSystem == cat['id'];
                    return ChoiceChip(
                      label: Text(
                        cat['label']!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? RecompTheme.primaryText(context) : RecompTheme.text(context),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: RecompTheme.primary(context),
                      backgroundColor: RecompTheme.isLight(context) ? const Color(0xFFF1F5F9) : RecompTheme.glass,
                      side: BorderSide(color: isSelected ? RecompTheme.primary(context) : RecompTheme.border(context)),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      onSelected: (_) => setState(() => _selectedSystem = cat['id']!),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // Emulators List
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(AppL10n.tr('No emulators match your filter'), style: TextStyle(color: RecompTheme.textMuted(context))),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final emu = filtered[idx];
                    return Card(
                      color: RecompTheme.cardBg(context),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: RecompTheme.border(context)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _showEmulatorDetailSheet(emu),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: RecompTheme.cardBg(context),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: RecompTheme.border(context)),
                                    ),
                                    child: SvgPicture.asset(
                                      emu.iconAsset,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                emu.name,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15,
                                                  color: RecompTheme.text(context),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: emu.isPaid ? const Color(0x33F59E0B) : const Color(0x3310B981),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: emu.isPaid ? const Color(0x66F59E0B) : const Color(0x6610B981)),
                                              ),
                                              child: Text(
                                                emu.isPaid ? emu.price : 'Free',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                  color: emu.isPaid ? const Color(0xFFD97706) : const Color(0xFF059669),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : Colors.white.withOpacity(0.08),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                emu.version,
                                                style: TextStyle(fontSize: 10, color: RecompTheme.textMuted(context)),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          emu.systemName,
                                          style: TextStyle(
                                            color: RecompTheme.primary(context),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                        Text(
                                          'by ${emu.developer}',
                                          style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                emu.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, color: RecompTheme.textMuted(context), height: 1.4),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  if (emu.apkUrl.isNotEmpty)
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: emu.isPaid ? const Color(0xFFF59E0B) : RecompTheme.primary(context),
                                          foregroundColor: emu.isPaid ? const Color(0xFF0B1220) : RecompTheme.primaryText(context),
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          elevation: 2,
                                        ),
                                        icon: AppSvgIcon(emu.isPaid ? 'bag' : 'download', size: 16),
                                        label: Text(
                                          emu.isPaid ? (emu.apkUrl.contains('google.com') ? 'Google Play' : 'Get App') : AppL10n.tr('Download APK (ARM64)'),
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                                        ),
                                        onPressed: () => launchUrl(Uri.parse(emu.apkUrl), mode: LaunchMode.externalApplication),
                                      ),
                                    ),
                                  const SizedBox(width: 8),
                                  if (emu.obtainiumUrl.isNotEmpty)
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: RecompTheme.btnSoftText(context),
                                        backgroundColor: RecompTheme.btnSoftBg(context),
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                        side: BorderSide(color: RecompTheme.primary(context).withOpacity(0.35)),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      icon: AppSvgIcon('sync', color: RecompTheme.primary(context), size: 15),
                                      label: const Text('Obtainium', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                                      onPressed: () => launchUrl(Uri.parse(emu.obtainiumUrl), mode: LaunchMode.externalApplication),
                                    ),
                                  IconButton(
                                    icon: AppSvgIcon('info', color: RecompTheme.textMuted(context), size: 20),
                                    tooltip: 'Details',
                                    onPressed: () => _showEmulatorDetailSheet(emu),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ============================================================================
// TAB 3: LIBRARY & LAUNCHER (INSTALLED & BOOKMARKS)
// ============================================================================
class LibraryTab extends StatefulWidget {
  final List<RecompGame> allGames;
  final Set<String> installedIds;
  final Set<String> bookmarkedIds;
  final Function(RecompGame) onOpenDetail;
  final Function(String) onToggleInstalled;
  final Function(String) onToggleBookmark;
  final Function(RecompGame) onLaunchGame;
  final Function(RecompGame) onAddCustomGame;
  final Function(String) onRemoveCustomGame;
  final MethodChannel launcherChannel;

  const LibraryTab({
    super.key,
    required this.allGames,
    required this.installedIds,
    required this.bookmarkedIds,
    required this.onOpenDetail,
    required this.onToggleInstalled,
    required this.onToggleBookmark,
    required this.onLaunchGame,
    required this.onAddCustomGame,
    required this.onRemoveCustomGame,
    required this.launcherChannel,
  });

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  int _selectedSubTab = 0; // 0 = Installed, 1 = Bookmarks

  void _showAddInstalledSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: RecompTheme.isLight(context) ? Colors.white : RecompTheme.midnightAlt,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        int sheetTab = 0; // 0 = Phone Apps, 1 = Manual Port, 2 = Catalog
        String filter = '';
        List<Map<dynamic, dynamic>> deviceApps = [];
        bool loadingApps = true;

        String phoneAppFilter = '';

        // Fetch installed apps on device
        widget.launcherChannel.invokeMethod('getInstalledApps').then((res) {
          if (res != null && res is List) {
            deviceApps = res.cast<Map<dynamic, dynamic>>();
          }
          loadingApps = false;
        }).catchError((_) {
          loadingApps = false;
        });

        // Form controllers for manual entry
        final nameCtrl = TextEditingController();
        final pkgCtrl = TextEditingController();
        final coverCtrl = TextEditingController();
        String selectedOrigin = 'pc_classic';

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            if (loadingApps && deviceApps.isEmpty) {
              widget.launcherChannel.invokeMethod('getInstalledApps').then((res) {
                if (res != null && res is List) {
                  deviceApps = res.cast<Map<dynamic, dynamic>>();
                }
                loadingApps = false;
                setModalState(() {});
              }).catchError((_) {
                loadingApps = false;
                setModalState(() {});
              });
            }
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          AppSvgIcon('plus', color: RecompTheme.primary(context)),
                          const SizedBox(width: 8),
                          Text(
                            'Add Game to Library',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: RecompTheme.text(context)),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: AppSvgIcon('close', color: RecompTheme.textMuted(context)),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Sub-tabs in modal
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('📱 Phone Apps', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          selected: sheetTab == 0,
                          selectedColor: RecompTheme.primary(context),
                          backgroundColor: RecompTheme.cardBg(context),
                          side: BorderSide(color: sheetTab == 0 ? RecompTheme.primary(context) : RecompTheme.border(context)),
                          labelStyle: TextStyle(color: sheetTab == 0 ? RecompTheme.primaryText(context) : RecompTheme.text(context)),
                          onSelected: (_) => setModalState(() => sheetTab = 0),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('✍️ Manual', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          selected: sheetTab == 1,
                          selectedColor: RecompTheme.primary(context),
                          backgroundColor: RecompTheme.cardBg(context),
                          side: BorderSide(color: sheetTab == 1 ? RecompTheme.primary(context) : RecompTheme.border(context)),
                          labelStyle: TextStyle(color: sheetTab == 1 ? RecompTheme.primaryText(context) : RecompTheme.text(context)),
                          onSelected: (_) => setModalState(() => sheetTab = 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('Catalog', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          selected: sheetTab == 2,
                          selectedColor: RecompTheme.primary(context),
                          backgroundColor: RecompTheme.cardBg(context),
                          side: BorderSide(color: sheetTab == 2 ? RecompTheme.primary(context) : RecompTheme.border(context)),
                          labelStyle: TextStyle(color: sheetTab == 2 ? RecompTheme.primaryText(context) : RecompTheme.text(context)),
                          onSelected: (_) => setModalState(() => sheetTab = 2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // TAB CONTENT
                  Expanded(
                    child: sheetTab == 0
                        ? _buildPhoneAppsPicker(deviceApps, loadingApps, phoneAppFilter, (f) => setModalState(() => phoneAppFilter = f), setModalState, ctx)
                        : sheetTab == 1
                            ? _buildManualEntryForm(nameCtrl, pkgCtrl, coverCtrl, selectedOrigin, (orig) => setModalState(() => selectedOrigin = orig), ctx)
                            : _buildCatalogPicker(filter, (f) => setModalState(() => filter = f), ctx),
                  ),

                  // Global submission promo footer
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: RecompTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: RecompTheme.border(context)),
                    ),
                    child: Row(
                      children: [
                        AppSvgIcon('globe', color: RecompTheme.primary(context), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Want to submit this game to the official catalog?',
                            style: TextStyle(fontSize: 11, color: RecompTheme.textMuted(context)),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            launchUrl(
                              Uri.parse('https://github.com/MooPuu/droid-recomp/issues/new?title=%5BRecomp+Submission%5D'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                          child: Text('Submit via GitHub', style: TextStyle(color: RecompTheme.primary(context), fontSize: 11, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPhoneAppsPicker(List<Map<dynamic, dynamic>> apps, bool loading, String filter, Function(String) onFilterChanged, StateSetter setModalState, BuildContext sheetCtx) {
    if (loading && apps.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: RecompTheme.primary(context)),
            const SizedBox(height: 12),
            Text(AppL10n.tr('Scanning device applications...'), style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12)),
          ],
        ),
      );
    }
    if (apps.isEmpty) {
      return Center(child: Text(AppL10n.tr('No launchable applications found on device'), style: TextStyle(color: RecompTheme.textMuted(context))));
    }

    final filtered = filter.isEmpty
        ? apps
        : apps.where((a) {
            final l = (a['label']?.toString() ?? '').toLowerCase();
            final p = (a['packageName']?.toString() ?? '').toLowerCase();
            return l.contains(filter.toLowerCase()) || p.contains(filter.toLowerCase());
          }).toList();

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: RecompTheme.cardBg(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: RecompTheme.border(context)),
          ),
          child: TextField(
            onChanged: onFilterChanged,
            style: TextStyle(color: RecompTheme.text(context), fontSize: 13),
            decoration: InputDecoration(
              icon: AppSvgIcon('search', size: 18, color: RecompTheme.textMuted(context)),
              hintText: AppL10n.tr('Search apps on phone...'),
              hintStyle: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Text(AppL10n.tr('No matching applications found on phone'), style: TextStyle(color: RecompTheme.textMuted(context))))
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (ctx, idx) {
                    final item = filtered[idx];
                    final label = item['label']?.toString() ?? 'App';
                    final pkg = item['packageName']?.toString() ?? '';

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: RecompTheme.cardBg(context),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: RecompTheme.border(context)),
                        ),
                        child: AppSvgIcon('phone', color: RecompTheme.primary(context)),
                      ),
                      title: Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: RecompTheme.text(context))),
                      subtitle: Text(pkg, style: TextStyle(fontSize: 11, color: RecompTheme.textMuted(context))),
                      trailing: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: RecompTheme.primary(context),
                          foregroundColor: RecompTheme.primaryText(context),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const AppSvgIcon('plus', size: 15),
                        label: Text(AppL10n.tr('Add'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                        onPressed: () {
              final newGame = RecompGame(
                id: 'custom_${pkg.replaceAll(RegExp(r"[^a-zA-Z0-9]"), "_")}_${DateTime.now().millisecondsSinceEpoch}',
                name: label,
                game: label,
                origin: 'pc_classic',
                type: 'Custom Sideload',
                version: 'v1.0',
                author: 'User Sideload',
                repo: '',
                repoUrl: '',
                apkUrl: '',
                obtainiumUrl: '',
                cover: 'https://images.igdb.com/igdb/image/upload/t_cover_big/co1x4n.jpg',
                hero: '',
                minAndroid: 'Android 8.0+',
                architectures: ['arm64-v8a'],
                touchSupported: true,
                controllerSupported: true,
                controllerRecommended: true,
                gyroSupported: false,
                graphicsBackend: 'Vulkan / OpenGL',
                turnipRecommended: false,
                fpsTarget: 60,
                needs: 'Installed from device application',
                blurb: 'Sideloaded custom game.',
                features: ['Device Sideloaded App', '1-Tap Launcher'],
                downloads: 1,
                stars: 5,
                customPackageName: pkg,
                isCustom: true,
              );
              widget.onAddCustomGame(newGame);
              Navigator.pop(sheetCtx);
            },
          ),
        );
      },
    ),
  ),
],
);
  }

  Widget _buildManualEntryForm(
    TextEditingController nameCtrl,
    TextEditingController pkgCtrl,
    TextEditingController coverCtrl,
    String selectedOrigin,
    Function(String) onOriginChange,
    BuildContext sheetCtx,
  ) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        TextField(
          controller: nameCtrl,
          style: TextStyle(color: RecompTheme.text(context)),
          decoration: InputDecoration(
            labelText: 'Game Title *',
            hintText: 'e.g. Portal (Source Engine), AM2R',
            hintStyle: TextStyle(color: RecompTheme.textMuted(context)),
            filled: true,
            fillColor: RecompTheme.cardBg(context),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: RecompTheme.border(context))),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: pkgCtrl,
          style: TextStyle(color: RecompTheme.text(context)),
          decoration: InputDecoration(
            labelText: 'Android Package Name *',
            hintText: 'e.g. org.srceng.source, com.am2r.android',
            hintStyle: TextStyle(color: RecompTheme.textMuted(context)),
            filled: true,
            fillColor: RecompTheme.cardBg(context),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: RecompTheme.border(context))),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: selectedOrigin,
          style: TextStyle(color: RecompTheme.text(context)),
          decoration: InputDecoration(
            labelText: 'Original Platform *',
            filled: true,
            fillColor: RecompTheme.cardBg(context),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: RecompTheme.border(context))),
          ),
          dropdownColor: RecompTheme.isLight(context) ? Colors.white : RecompTheme.midnightAlt,
          items: const [
            DropdownMenuItem(value: 'n64', child: Text('Nintendo 64')),
            DropdownMenuItem(value: 'x360', child: Text('Xbox 360')),
            DropdownMenuItem(value: 'xbox', child: Text('Xbox')),
            DropdownMenuItem(value: 'gc', child: Text('GameCube')),
            DropdownMenuItem(value: 'wii', child: Text('Wii')),
            DropdownMenuItem(value: 'switch', child: Text('Nintendo Switch')),
            DropdownMenuItem(value: 'ps1', child: Text('PlayStation 1')),
            DropdownMenuItem(value: 'ps2', child: Text('PlayStation 2')),
            DropdownMenuItem(value: 'ps3', child: Text('PlayStation 3')),
            DropdownMenuItem(value: 'psp', child: Text('PSP')),
            DropdownMenuItem(value: 'apple_arcade', child: Text('Apple Arcade / iOS')),
            DropdownMenuItem(value: 'pc_classic', child: Text('Classic PC / Source Port')),
            DropdownMenuItem(value: 'snes', child: Text('SNES')),
            DropdownMenuItem(value: 'nes', child: Text('NES')),
            DropdownMenuItem(value: 'gba', child: Text('GBA')),
            DropdownMenuItem(value: 'gbc', child: Text('Game Boy Color')),
            DropdownMenuItem(value: 'gb', child: Text('Game Boy')),
            DropdownMenuItem(value: 'genesis', child: Text('Sega Genesis')),
            DropdownMenuItem(value: 'saturn', child: Text('Sega Saturn')),
            DropdownMenuItem(value: 'dreamcast', child: Text('Dreamcast')),
            DropdownMenuItem(value: 'arcade', child: Text('Arcade')),
          ],
          onChanged: (val) {
            if (val != null) onOriginChange(val);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: coverCtrl,
          style: TextStyle(color: RecompTheme.text(context)),
          decoration: InputDecoration(
            labelText: 'Cover Box Art URL (Optional)',
            hintText: 'https://... (Leave blank for default art)',
            hintStyle: TextStyle(color: RecompTheme.textMuted(context)),
            filled: true,
            fillColor: RecompTheme.cardBg(context),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: RecompTheme.border(context))),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: RecompTheme.primary(context),
            foregroundColor: RecompTheme.primaryText(context),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () {
            final name = nameCtrl.text.trim();
            final pkg = pkgCtrl.text.trim();
            if (name.isEmpty || pkg.isEmpty) return;

            final newGame = RecompGame(
              id: 'custom_${pkg.replaceAll(RegExp(r"[^a-zA-Z0-9]"), "_")}_${DateTime.now().millisecondsSinceEpoch}',
              name: name,
              game: name,
              origin: selectedOrigin,
              type: 'Custom Sideload',
              version: 'v1.0',
              author: 'User Sideload',
              repo: '',
              repoUrl: '',
              apkUrl: '',
              obtainiumUrl: '',
              cover: coverCtrl.text.trim().isNotEmpty
                  ? coverCtrl.text.trim()
                  : 'https://images.igdb.com/igdb/image/upload/t_cover_big/co1x4n.jpg',
              hero: coverCtrl.text.trim(),
              minAndroid: 'Android 8.0+',
              architectures: ['arm64-v8a'],
              touchSupported: true,
              controllerSupported: true,
              controllerRecommended: true,
              gyroSupported: false,
              graphicsBackend: 'Vulkan / OpenGL',
              turnipRecommended: false,
              fpsTarget: 60,
              needs: 'Custom sideloaded files',
              blurb: 'User-added personal recompilation.',
              features: ['Custom Personal Game', '1-Tap Launcher'],
              downloads: 1,
              stars: 5,
              customPackageName: pkg,
              isCustom: true,
            );
            widget.onAddCustomGame(newGame);
            Navigator.pop(sheetCtx);
          },
          child: const Text('Save to My Launcher', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        ),
      ],
    );
  }

  Widget _buildCatalogPicker(String filter, Function(String) onFilterChange, BuildContext sheetCtx) {
    final uninstalled = widget.allGames.where((g) {
      final isNotInstalled = !widget.installedIds.contains(g.id);
      if (!isNotInstalled) return false;
      if (filter.isEmpty) return true;
      return g.name.toLowerCase().contains(filter.toLowerCase()) ||
          g.originFormatted.toLowerCase().contains(filter.toLowerCase());
    }).toList();

    return Column(
      children: [
        TextField(
          style: TextStyle(color: RecompTheme.text(context)),
          decoration: InputDecoration(
            hintText: 'Search 500+ catalog recomps...',
            hintStyle: TextStyle(color: RecompTheme.textMuted(context)),
            prefixIcon: AppSvgIcon('search', color: RecompTheme.textMuted(context)),
            filled: true,
            fillColor: RecompTheme.cardBg(context),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: RecompTheme.border(context))),
          ),
          onChanged: (val) => onFilterChange(val),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: uninstalled.isEmpty
              ? Center(child: Text('No catalog games found', style: TextStyle(color: RecompTheme.textMuted(context))))
              : ListView.builder(
                  itemCount: uninstalled.length,
                  itemBuilder: (ctx, idx) {
                    final game = uninstalled[idx];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: CachedBoxartImage(
                          url: game.cover,
                          gameId: game.id,
                          width: 44,
                          height: 60,
                          fit: BoxFit.cover,
                          fallbackBuilder: () => Container(
                            width: 44,
                            height: 60,
                            color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : RecompTheme.midnight,
                            child: AppSvgIcon('gamepad', color: RecompTheme.textMuted(context)),
                          ),
                        ),
                      ),
                      title: Text(game.name, textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: RecompTheme.text(context))),
                      subtitle: Text('${game.originFormatted} • ${game.type}', style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12)),
                      trailing: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: RecompTheme.primary(context),
                          foregroundColor: RecompTheme.primaryText(context),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        icon: const AppSvgIcon('plus', size: 16),
                        label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        onPressed: () {
                          widget.onToggleInstalled(game.id);
                          Navigator.pop(sheetCtx);
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final installedGames = widget.allGames.where((g) => widget.installedIds.contains(g.id)).toList();
    final bookmarkedGames = widget.allGames.where((g) => widget.bookmarkedIds.contains(g.id)).toList();

    return Column(
      children: [
        // Top Sub-tabs Switcher
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: RecompTheme.isLight(context) ? Colors.white : RecompTheme.midnightAlt,
            border: Border(bottom: BorderSide(color: RecompTheme.border(context))),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedSubTab = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedSubTab == 0 ? RecompTheme.primary(context) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selectedSubTab == 0 ? RecompTheme.primary(context) : RecompTheme.border(context),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppSvgIcon('gamepad', size: 18, color: _selectedSubTab == 0 ? RecompTheme.primaryText(context) : RecompTheme.text(context)),
                        const SizedBox(width: 8),
                        Text(
                          'Installed (${installedGames.length})',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: _selectedSubTab == 0 ? RecompTheme.primaryText(context) : RecompTheme.text(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedSubTab = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedSubTab == 1 ? RecompTheme.primary(context) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selectedSubTab == 1 ? RecompTheme.primary(context) : RecompTheme.border(context),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppSvgIcon('bookmark_fill', size: 18, color: _selectedSubTab == 1 ? RecompTheme.primaryText(context) : RecompTheme.text(context)),
                        const SizedBox(width: 8),
                        Text(
                          'Bookmarks (${bookmarkedGames.length})',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: _selectedSubTab == 1 ? RecompTheme.primaryText(context) : RecompTheme.text(context),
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

        // Subtab View
        Expanded(
          child: _selectedSubTab == 0
              ? _buildInstalledView(installedGames)
              : _buildBookmarksView(bookmarkedGames),
        ),
      ],
    );
  }

  Widget _buildInstalledView(List<RecompGame> installedGames) {
    if (installedGames.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSvgIcon('gamepad', size: 64, color: RecompTheme.primary(context).withOpacity(0.5)),
              const SizedBox(height: 16),
              Text(
                'No Installed Games Marked Yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: RecompTheme.text(context)),
              ),
              const SizedBox(height: 8),
              Text(
                'Add the recompilations you have installed to launch them with 1 tap right from DroidRecomp.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: RecompTheme.textMuted(context), height: 1.4),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: RecompTheme.primary(context),
                  foregroundColor: RecompTheme.primaryText(context),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                icon: const AppSvgIcon('plus'),
                label: const Text('Add Installed Game', style: TextStyle(fontWeight: FontWeight.w800)),
                onPressed: _showAddInstalledSheet,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        // Sub-header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${installedGames.length} Recomps Ready to Launch',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: RecompTheme.textMuted(context)),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: RecompTheme.primary(context),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                icon: const AppSvgIcon('plus', size: 16),
                label: const Text('+ Add Game', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                onPressed: _showAddInstalledSheet,
              ),
            ],
          ),
        ),

        // List of Installed Games
        ...installedGames.map((game) {
          return Card(
            color: RecompTheme.cardBg(context),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: RecompTheme.border(context)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => widget.onOpenDetail(game),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Cover Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedBoxartImage(
                        url: game.cover,
                        gameId: game.id,
                        width: 60,
                        height: 84,
                        fit: BoxFit.cover,
                        fallbackBuilder: () => Container(
                          width: 60,
                          height: 84,
                          color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : RecompTheme.midnightAlt,
                          child: AppSvgIcon('gamepad', color: RecompTheme.primary(context)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Game Info & Actions
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: RecompTheme.primary(context).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  game.originFormatted,
                                  style: TextStyle(color: RecompTheme.primary(context), fontSize: 10, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const AppSvgIcon('trash', size: 20, color: Colors.redAccent),
                                tooltip: 'Remove from installed',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => widget.onToggleInstalled(game.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            game.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: RecompTheme.text(context)),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            game.type,
                            style: TextStyle(fontSize: 11, color: RecompTheme.textMuted(context)),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: RecompTheme.primary(context),
                                foregroundColor: RecompTheme.primaryText(context),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 3,
                              ),
                              icon: const AppSvgIcon('play', size: 20),
                              label: const Text(
                                'LAUNCH',
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.8),
                              ),
                              onPressed: () => widget.onLaunchGame(game),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBookmarksView(List<RecompGame> bookmarkedGames) {
    if (bookmarkedGames.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppSvgIcon('bookmark', size: 64, color: RecompTheme.textMuted(context).withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'No Bookmarks Yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: RecompTheme.text(context)),
            ),
            const SizedBox(height: 8),
            Text(
              'Bookmark recompilations to track releases and quick-access their links.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: RecompTheme.textMuted(context)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookmarkedGames.length,
      itemBuilder: (context, idx) {
        final g = bookmarkedGames[idx];
        return Card(
          color: RecompTheme.cardBg(context),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: RecompTheme.border(context)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedBoxartImage(
                url: g.cover,
                gameId: g.id,
                width: 48,
                height: 66,
                fit: BoxFit.cover,
                fallbackBuilder: () => Container(
                  width: 48,
                  height: 66,
                  color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : RecompTheme.midnightAlt,
                  child: AppSvgIcon('gamepad', color: RecompTheme.textMuted(context)),
                ),
              ),
            ),
            title: Text(g.name, textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: RecompTheme.text(context))),
            subtitle: Text('${g.originFormatted} • ${g.version}', style: TextStyle(color: RecompTheme.textMuted(context))),
            trailing: IconButton(
              icon: AppSvgIcon('bookmark', color: RecompTheme.primary(context)),
              onPressed: () => widget.onToggleBookmark(g.id),
            ),
            onTap: () => widget.onOpenDetail(g),
          ),
        );
      },
    );
  }
}

// ============================================================================
// TAB 4: SETUP GUIDE & LEGAL
// ============================================================================
class GuideTab extends StatelessWidget {
  const GuideTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          AppL10n.tr('Android Recomp Setup Guide'),
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: RecompTheme.text(context)),
        ),
        const SizedBox(height: 8),
        Text(
          AppL10n.tr('guideSub'),
          style: TextStyle(fontSize: 13, color: RecompTheme.textMuted(context), height: 1.4),
        ),
        const SizedBox(height: 24),

        _buildStepCard(
          context,
          '1',
          AppL10n.tr('Download Native ARM64 APK'),
          AppL10n.tr('guideStep1Body'),
        ),
        _buildStepCard(
          context,
          '2',
          AppL10n.tr('Extract Your Original Game ROM'),
          AppL10n.tr('guideStep2Body'),
        ),
        _buildStepCard(
          context,
          '3',
          AppL10n.tr('Scoped Storage & Asset Placement'),
          AppL10n.tr('guideStep3Body'),
        ),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: RecompTheme.cardBg(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: RecompTheme.primary(context).withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppSvgIcon('sync', color: RecompTheme.primary(context)),
                  const SizedBox(width: 8),
                  Text(AppL10n.tr('Obtainium Integration'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: RecompTheme.text(context))),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppL10n.tr('guideObtainiumBody'),
                style: TextStyle(fontSize: 12, color: RecompTheme.textMuted(context), height: 1.4),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: RecompTheme.primary(context),
                  foregroundColor: RecompTheme.primaryText(context),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => launchUrl(Uri.parse('https://github.com/ImranR98/Obtainium')),
                icon: const AppSvgIcon('external', size: 16),
                label: Text(AppL10n.tr('Get Obtainium App'), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Center(
          child: Column(
            children: [
              Text(
                'DroidRecomp By Mahdi Kareem © 2026',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: RecompTheme.textMuted(context),
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppL10n.tr('Open-Source Android Recompilation Hub'),
                style: TextStyle(
                  fontSize: 11,
                  color: RecompTheme.textMuted(context).withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _buildStepCard(BuildContext context, String number, String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RecompTheme.cardBg(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RecompTheme.border(context)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: RecompTheme.primary(context).withOpacity(0.18),
            child: Text(number, style: TextStyle(color: RecompTheme.primary(context), fontWeight: FontWeight.w800, fontSize: 12)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: RecompTheme.text(context))),
                const SizedBox(height: 4),
                Text(body, style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// GAME DETAIL SCREEN
// ============================================================================

String getTranslatedBlurb(RecompGame game) {
  if (appLanguageNotifier.value != 'ar') return game.blurb;
  if (game.blurbAr.isNotEmpty) return game.blurbAr;
  final blurb = game.blurb;
  final name = game.name;

  if (blurb.contains('High-fidelity native Android recompilation')) {
    return 'نسخة أندرويد أصلية عالية الدقة ومعاد بناؤها للعبة $name. تعمل بشكل أصلي ومباشر بدون استهلاك المحاكي مع تحسينات حديثة.';
  }
  if (blurb.contains('High-performance native Android port')) {
    return 'بورت أندرويد أصلي عالي الأداء للعبة $name. يعمل بشكل أصلي ومباشر على معمارية ARM64 مع تحسينات حديثة.';
  }
  if (blurb.contains('Native Android port of')) {
    return 'بورت أندرويد أصلي للعبة $name. يعمل بشكل أصلي على أندرويد مع تحسينات الأداء والتحكم.';
  }
  if (blurb.contains('Native Android source port of')) {
    return 'بورت أندرويد أصلي من الكود المصدري للعبة $name. يعمل بشكل مباشر على معمارية ARM64.';
  }

  String t = blurb;
  final replacements = [
    ['Runs natively without emulator overhead with modern enhancements.', 'تعمل بشكل أصلي ومباشر بدون استهلاك المحاكي مع تحسينات حديثة.'],
    ['Runs natively on ARM64 architecture with modern enhancements.', 'يعمل بشكل أصلي ومباشر على معمارية ARM64 مع تحسينات حديثة.'],
    ['Runs natively on Android without emulation.', 'يعمل بشكل أصلي على أندرويد بدون محاكاة.'],
    ['Full single-player and multiplayer support.', 'دعم كامل للعب الفردي والجماعي.'],
    ['Bring your own legally owned game files.', 'يتطلب توفير ملفات اللعبة المملوكة بشكل قانوني.'],
  ];
  for (final pair in replacements) {
    t = t.replaceAll(pair[0], pair[1]);
  }
  return t;
}

class GameDetailScreen extends StatelessWidget {
  final RecompGame game;
  final bool isBookmarked;
  final bool isInstalled;
  final String? linkedPackage;
  final VoidCallback onToggleBookmark;
  final VoidCallback onToggleInstalled;
  final VoidCallback onLaunchGame;
  final VoidCallback? onPickApp;

  const GameDetailScreen({
    super.key,
    required this.game,
    required this.isBookmarked,
    required this.isInstalled,
    this.linkedPackage,
    required this.onToggleBookmark,
    required this.onToggleInstalled,
    required this.onLaunchGame,
    this.onPickApp,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidGlassBackdrop(
        child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 205,
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withOpacity(0.45),
                  shape: const CircleBorder(),
                ),
                icon: const AppSvgIcon('arrow_back', color: Colors.white, size: 18),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedBoxartImage(
                    url: game.hero.isNotEmpty ? game.hero : game.cover,
                    gameId: game.id,
                    fit: BoxFit.cover,
                    fallbackBuilder: () => Container(color: RecompTheme.midnightAlt),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.55, 1.0],
                        colors: [
                          Colors.black.withOpacity(0.32),
                          Colors.transparent,
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.45),
                    shape: const CircleBorder(),
                  ),
                  icon: AppSvgIcon('gamepad', size: 18, color: isInstalled ? RecompTheme.primary(context) : Colors.white),
                  tooltip: isInstalled ? 'Installed' : 'Mark Installed',
                  onPressed: onToggleInstalled,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(3, 8, 8, 8),
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.45),
                    shape: const CircleBorder(),
                  ),
                  icon: AppSvgIcon(isBookmarked ? 'bookmark_fill' : 'bookmark', size: 18, color: isBookmarked ? RecompTheme.primary(context) : Colors.white),
                  tooltip: isBookmarked ? 'Bookmarked' : 'Bookmark',
                  onPressed: onToggleBookmark,
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Wrapping Badges (Zero Horizontal Clipping!)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: RecompTheme.primary(context),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          game.originFormatted,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(color: RecompTheme.primaryText(context), fontSize: 10.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: game.customPackageName != null
                              ? Colors.purple.withOpacity(0.18)
                              : RecompTheme.primary(context).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: game.customPackageName != null
                                ? Colors.purpleAccent
                                : RecompTheme.primary(context),
                          ),
                        ),
                        child: Text(
                          game.customPackageName != null ? 'Community' : 'Master Verified',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: game.customPackageName != null
                                ? Colors.purpleAccent
                                : RecompTheme.primary(context),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: RecompTheme.cardBg(context),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: RecompTheme.border(context)),
                        ),
                        child: Text(
                          game.type,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(color: RecompTheme.text(context), fontSize: 10.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (game.turnipRecommended)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: RecompTheme.turnipGold.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: RecompTheme.turnipGold),
                          ),
                          child: Text(
                            AppL10n.tr('Turnip Rec.'),
                            style: const TextStyle(color: RecompTheme.turnipGold, fontSize: 10.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      if (game.isAlpha)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.amber),
                          ),
                          child: Text(AppL10n.tr('Alpha'), style: const TextStyle(color: Colors.amber, fontSize: 10.5, fontWeight: FontWeight.w700)),
                        )
                      else if (game.isInDev)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange),
                          ),
                          child: Text(AppL10n.tr('In Dev'), style: const TextStyle(color: Colors.orange, fontSize: 10.5, fontWeight: FontWeight.w700)),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: RecompTheme.successGreen.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: RecompTheme.successGreen),
                          ),
                          child: Text(AppL10n.tr('Playable'), style: const TextStyle(color: RecompTheme.successGreen, fontSize: 10.5, fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Title & Author (Zero Overflow!)
                  Text(
                    game.name,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: RecompTheme.text(context)),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'by ${game.author}',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 12, color: RecompTheme.textMuted(context)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: RecompTheme.cardBg(context),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: RecompTheme.border(context)),
                        ),
                        child: Text(
                          '${game.version} • ${game.updatedAt}',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: RecompTheme.text(context)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Installed / Launcher Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isInstalled ? RecompTheme.primary(context).withOpacity(0.12) : RecompTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isInstalled ? RecompTheme.primary(context) : RecompTheme.border(context),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppSvgIcon(isInstalled ? 'check_circle' : 'gamepad', color: isInstalled ? RecompTheme.primary(context) : RecompTheme.textMuted(context), size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isInstalled ? AppL10n.tr('Installed on This Device') : AppL10n.tr('Not marked as installed'),
                                style: TextStyle(
                                  color: isInstalled ? RecompTheme.primary(context) : RecompTheme.textMuted(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: onToggleInstalled,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                minimumSize: Size.zero,
                              ),
                              child: Text(
                                isInstalled ? AppL10n.tr('Remove') : AppL10n.tr('+ Mark Installed'),
                                style: TextStyle(
                                  color: isInstalled ? Colors.redAccent : RecompTheme.primary(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isInstalled) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: RecompTheme.primary(context),
                                foregroundColor: RecompTheme.primaryText(context),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const AppSvgIcon('play', size: 22),
                              label: Text(
                                AppL10n.tr('LAUNCH GAME'),
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5),
                              ),
                              onPressed: onLaunchGame,
                            ),
                          ),
                          if (onPickApp != null) ...[
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: onPickApp,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                                child: Row(
                                  children: [
                                    AppSvgIcon('link', size: 14, color: RecompTheme.primary(context)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        linkedPackage != null
                                            ? '${AppL10n.tr('Linked')}: $linkedPackage'
                                            : AppL10n.tr('No app linked yet • Tap to link installed app'),
                                        style: TextStyle(fontSize: 11, color: RecompTheme.textMuted(context)),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      AppL10n.tr('Change'),
                                      style: TextStyle(fontSize: 11, color: RecompTheme.primary(context), fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  Builder(
                    builder: (ctx) {
                      final verdict = DeviceHardwareInfo.current.evaluateGame(
                        origin: game.origin,
                        turnipRecommended: game.turnipRecommended,
                        isAlphaOrDev: game.isAlpha || game.isInDev,
                        isAr: appLanguageNotifier.value == 'ar',
                      );
                      final perfEst = DeviceHardwareInfo.current.estimatePerformance(game.origin, appLanguageNotifier.value == 'ar');
                      return Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: verdict.color.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: verdict.color.withOpacity(0.45)),
                            ),
                            child: Row(
                              children: [
                                AppSvgIcon(verdict.iconName, size: 16, color: verdict.color),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${verdict.label} • $perfEst',
                                    style: TextStyle(color: verdict.color, fontWeight: FontWeight.w800, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          AnimatedBuilder(
                            animation: CompanionStore.instance,
                            builder: (context, _) {
                              final curStars = CompanionStore.instance.ratings[game.id] ?? 0;
                              final inCompare = CompanionStore.instance.compareIds.contains(game.id);
                              final isAr = appLanguageNotifier.value == 'ar';
                              return Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(5, (i) {
                                      final n = i + 1;
                                      return InkWell(
                                        onTap: () => CompanionStore.instance.setRating(game.id, n),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                                          child: AppSvgIcon(n <= curStars ? 'star_fill' : 'star', size: 16, color: Colors.amber),
                                        ),
                                      );
                                    }),
                                  ),
                                  ActionChip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: const AppSvgIcon('qr', size: 13),
                                    label: const Text('QR', style: TextStyle(fontSize: 11)),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: Text(game.name, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              QrCodeSvgWidget(data: 'https://moopuu.github.io/droid-recomp/#game/${game.id}', size: 170),
                                              const SizedBox(height: 8),
                                              Text(isAr ? 'امسح الرمز بكاميرا الهاتف' : 'Scan with any Android camera', style: const TextStyle(fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  ActionChip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: const AppSvgIcon('compare', size: 13),
                                    label: Text(
                                      inCompare ? (isAr ? 'في المقارنة' : 'Compared') : (isAr ? 'مقارنة' : 'Compare'),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    onPressed: () {
                                      CompanionStore.instance.toggleCompare(game.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(inCompare ? (isAr ? 'أزيلت من المقارنة' : 'Removed from Compare') : (isAr ? 'أضيفت للمقارنة' : 'Added to Compare'))),
                                      );
                                    },
                                  ),
                                  ActionChip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: const AppSvgIcon('pin', size: 13),
                                    label: Text(isAr ? 'اختصار' : 'Shortcut', style: const TextStyle(fontSize: 11)),
                                    onPressed: () async {
                                      const ch = MethodChannel('com.droidrecomp/launcher');
                                      await ch.invokeMethod('pinGameShortcut', {
                                        'gameId': game.id,
                                        'gameName': game.name,
                                        'packageName': linkedPackage ?? EcosystemRegistry.instance.primaryPackageFor(game.id),
                                      });
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Compact Single-Line Action Buttons (Zero 2-Line Wrapping!)
                  if (game.repo.contains('/'))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: RecompTheme.successGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                          ),
                          onPressed: () => _showInAppApkInstallSheet(context, game),
                          icon: const AppSvgIcon('download', size: 16, color: Colors.white),
                          label: Text(
                            appLanguageNotifier.value == 'ar' ? 'تثبيت APK مباشر من داخل التطبيق' : 'Direct In-App APK Install',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                          ),
                        ),
                      ),
                    ),

                  Row(
                    children: [
                      if (game.apkUrl.isNotEmpty)
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: RecompTheme.primary(context),
                                foregroundColor: RecompTheme.primaryText(context),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                              ),
                              onPressed: () => launchUrl(Uri.parse(game.apkUrl), mode: LaunchMode.externalApplication),
                              icon: AppSvgIcon('download', size: 15, color: RecompTheme.primaryText(context)),
                              label: Text(
                                AppL10n.tr('Direct APK'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      if (game.apkUrl.isNotEmpty && game.obtainiumUrl.isNotEmpty)
                        const SizedBox(width: 8),
                      if (game.obtainiumUrl.isNotEmpty)
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: RecompTheme.btnSoftText(context),
                                backgroundColor: RecompTheme.btnSoftBg(context),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                side: BorderSide(color: RecompTheme.primary(context).withOpacity(0.35)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                              ),
                              onPressed: () => launchUrl(Uri.parse(game.obtainiumUrl), mode: LaunchMode.externalApplication),
                              icon: AppSvgIcon('sync', size: 15, color: RecompTheme.primary(context)),
                              label: Text(
                                AppL10n.tr('Obtainium'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Overview / Blurb
                  Text(appLanguageNotifier.value == 'ar' ? (game.type.toLowerCase().contains('recomp') ? 'حول هذه النسخة المعاد بناؤها' : 'حول هذا البورت') : (game.type.toLowerCase().contains('recomp') ? 'About this Recompilation' : 'About this Port'), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: RecompTheme.text(context))),
                  const SizedBox(height: 8),
                  Text(
                    getTranslatedBlurb(game),
                    style: TextStyle(fontSize: 14, color: RecompTheme.textMuted(context), height: 1.5),
                  ),

                  const SizedBox(height: 24),

                  // Features List
                  Text(appLanguageNotifier.value == 'ar' ? 'الميزات والتحسينات الرئيسية' : 'Key Features & Enhancements', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: RecompTheme.text(context))),
                  const SizedBox(height: 10),
                  ...((appLanguageNotifier.value == 'ar' && game.featuresAr.isNotEmpty) ? game.featuresAr : game.features).map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          AppSvgIcon('check_circle', color: RecompTheme.primary(context), size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Text(f, style: TextStyle(fontSize: 13, color: RecompTheme.text(context)))),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Required Assets Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: RecompTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: RecompTheme.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppL10n.tr('Required Game Files:'),
                          style: TextStyle(color: RecompTheme.primary(context), fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(game.needs, style: TextStyle(color: RecompTheme.text(context), fontSize: 12, height: 1.4)),
                        const SizedBox(height: 12),
                        Builder(
                          builder: (ctx) {
                            final pkg = linkedPackage ?? EcosystemRegistry.instance.primaryPackageFor(game.id);
                            final pathStr = '/Android/data/$pkg/files/';
                            final isAr = appLanguageNotifier.value == 'ar';
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAr ? 'مجلد ملفات اللعبة على الهاتف:' : 'Target Scoped Storage Folder:',
                                  style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 11, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                SelectableText(pathStr, style: TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: RecompTheme.primary(context))),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(text: pathStr));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(isAr ? 'تم نسخ المسار' : 'Folder path copied!')),
                                        );
                                      },
                                      icon: const AppSvgIcon('copy', size: 14),
                                      label: Text(isAr ? 'نسخ المسار' : 'Copy Path', style: const TextStyle(fontSize: 11.5)),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        const MethodChannel('com.droidrecomp/launcher').invokeMethod('openAppDataFolder', {'packageName': pkg});
                                      },
                                      icon: const AppSvgIcon('folder', size: 14),
                                      label: Text(isAr ? 'فتح مجلد الملفات' : 'Open Data Folder', style: const TextStyle(fontSize: 11.5)),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        final url = 'https://moopuu.github.io/droid-recomp/#game/${game.id}';
                                        Clipboard.setData(ClipboardData(text: url));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(isAr ? 'تم نسخ رابط اللعبة' : 'Direct share link copied!')),
                                        );
                                      },
                                      icon: const AppSvgIcon('share', size: 14),
                                      label: Text(isAr ? 'مشاركة الرابط' : 'Share Link', style: const TextStyle(fontSize: 11.5)),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Technical Facts Table
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: RecompTheme.cardBg(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: RecompTheme.border(context)),
                    ),
                    child: Column(
                      children: [
                        _buildFactRow(context, 'Target System', game.originFormatted),
                        _buildFactRow(context, 'Port Architecture', game.type),
                        _buildFactRow(context, 'Min Android', game.minAndroid),
                        _buildFactRow(context, 'Input Scheme', game.touchSupported ? 'Touch + Physical Gamepad' : 'Physical Gamepad Only'),
                        _buildFactRow(context, 'Graphics Renderer', game.graphicsBackend),
                        _buildFactRow(context, 'Target Framerate', '${game.fpsTarget} FPS'),
                        _buildFactRow(context, 'Version', game.version),
                      ],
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

  Widget _buildFactRow(BuildContext context, String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: TextStyle(color: RecompTheme.textMuted(context), fontSize: 12)),
          Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: RecompTheme.text(context), fontSize: 12)),
        ],
      ),
    );
  }

  void _showInAppApkInstallSheet(BuildContext context, RecompGame game) {
    final isAr = appLanguageNotifier.value == 'ar';
    const chan = MethodChannel('com.droidrecomp/launcher');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: RecompTheme.midnightAlt,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) {
        bool loadingRel = true;
        bool downloading = false;
        double progress = 0.0;
        String statusText = isAr ? 'جاري البحث عن حزمة APK في GitHub...' : 'Resolving latest ARM64 .apk on GitHub...';
        Map<String, dynamic>? rel;
        Map<String, dynamic>? apkAsset;
        bool started = false;

        return StatefulBuilder(
          builder: (ctx, setSheet) {
            if (!started) {
              started = true;
              DirectApkInstallerService.fetchLatestGithubRelease(game.repo).then((r) {
                if (!ctx.mounted) return;
                setSheet(() {
                  loadingRel = false;
                  rel = r;
                  apkAsset = r != null ? DirectApkInstallerService.pickBestApkAsset(r) : null;
                  if (apkAsset == null) {
                    statusText = isAr
                        ? 'لم يتم العثور على ملف .apk مباشر في أحدث إصدار — يمكنك فتح صفحة الإصدارات.'
                        : 'No direct .apk asset in latest release — open Releases page below.';
                  }
                });
              });
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${game.name}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: RecompTheme.frost),
                  ),
                  const SizedBox(height: 8),
                  if (loadingRel)
                    Row(
                      children: [
                        const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(statusText, style: const TextStyle(color: RecompTheme.muted, fontSize: 13))),
                      ],
                    )
                  else if (apkAsset != null) ...[
                    Text(
                      '${apkAsset!['name']} (${((apkAsset!['size'] as num? ?? 0) / (1024 * 1024)).toStringAsFixed(2)} MB)',
                      style: const TextStyle(color: Color(0xFF34F2E8), fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    if (rel?['body'] != null && rel!['body'].toString().trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 140),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(8)),
                        child: SingleChildScrollView(
                          child: Text(rel!['body'].toString(), style: const TextStyle(fontSize: 11.5, color: RecompTheme.frost)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    if (downloading) ...[
                      LinearProgressIndicator(value: progress > 0 ? progress : null, color: const Color(0xFF10B981)),
                      const SizedBox(height: 6),
                      Text(statusText, style: const TextStyle(fontSize: 12, color: RecompTheme.muted)),
                    ] else
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                          icon: const AppSvgIcon('download'),
                          label: Text(
                            isAr ? 'تحميل وتثبيت الآن' : 'Download & Install Now',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          onPressed: () async {
                            final canInst = await chan.invokeMethod<bool>('canInstallPackages') ?? true;
                            if (!canInst) {
                              await chan.invokeMethod('requestInstallPermission');
                              return;
                            }
                            setSheet(() {
                              downloading = true;
                              statusText = isAr ? 'جاري التنزيل...' : 'Downloading APK...';
                            });
                            try {
                              final savedPath = await DirectApkInstallerService.downloadApkWithProgress(
                                url: apkAsset!['browser_download_url'].toString(),
                                fileName: apkAsset!['name'].toString(),
                                onProgress: (rec, tot) {
                                  if (!ctx.mounted) return;
                                  setSheet(() {
                                    progress = tot > 0 ? rec / tot : 0.0;
                                    statusText = '${(rec / (1024 * 1024)).toStringAsFixed(1)} MB / ${tot > 0 ? (tot / (1024 * 1024)).toStringAsFixed(1) : "?"} MB';
                                  });
                                },
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                              await chan.invokeMethod('installApk', {'filePath': savedPath});
                            } catch (e) {
                              if (ctx.mounted) {
                                setSheet(() {
                                  downloading = false;
                                  statusText = 'Error: $e';
                                });
                              }
                            }
                          },
                        ),
                      ),
                  ] else ...[
                    Text(statusText, style: const TextStyle(color: RecompTheme.muted, fontSize: 13)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          launchUrl(Uri.parse(game.apkUrl.isNotEmpty ? game.apkUrl : game.repoUrl), mode: LaunchMode.externalApplication);
                        },
                        icon: const AppSvgIcon('external'),
                        label: Text(isAr ? 'فتح صفحة الإصدارات في المتصفح' : 'Open Releases Page in Browser'),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// SEARCH DELEGATE
// ============================================================================
class GameSearchDelegate extends SearchDelegate<RecompGame?> {
  final List<RecompGame> games;
  final Function(RecompGame) onSelect;

  GameSearchDelegate({required this.games, required this.onSelect});

  @override
  ThemeData appBarTheme(BuildContext context) {
    final isLight = RecompTheme.isLight(context);
    if (isLight) {
      return ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF0F172A)),
          titleTextStyle: TextStyle(color: Color(0xFF0F172A), fontSize: 18),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          hintStyle: TextStyle(color: Color(0xFF64748B)),
          border: InputBorder.none,
        ),
      );
    }
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: RecompTheme.midnight,
      appBarTheme: const AppBarTheme(
        backgroundColor: RecompTheme.midnightAlt,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: RecompTheme.muted),
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(icon: const AppSvgIcon('close'), onPressed: () => query = ''),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(icon: const AppSvgIcon('arrow_back'), onPressed: () => close(context, null));
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    final q = query.trim().toLowerCase();
    final results = q.isEmpty
        ? []
        : games.where((g) {
            return g.name.toLowerCase().contains(q) ||
                g.game.toLowerCase().contains(q) ||
                g.origin.toLowerCase().contains(q) ||
                g.author.toLowerCase().contains(q);
          }).toList();

    if (q.isEmpty) {
      return Center(child: Text(AppL10n.tr('Search 500+ Android recompilations...'), style: TextStyle(color: RecompTheme.textMuted(context))));
    }

    if (results.isEmpty) {
      return Center(child: Text('No results for "$query"', style: TextStyle(color: RecompTheme.textMuted(context))));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, idx) {
        final g = results[idx] as RecompGame;
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: CachedBoxartImage(
              url: g.cover,
              gameId: g.id,
              width: 40,
              height: 55,
              fit: BoxFit.cover,
              fallbackBuilder: () => Container(
                width: 40,
                height: 55,
                color: RecompTheme.isLight(context) ? const Color(0xFFE2E8F0) : RecompTheme.midnightAlt,
                child: AppSvgIcon('gamepad', color: RecompTheme.textMuted(context), size: 22),
              ),
            ),
          ),
          title: Text(g.name, textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: RecompTheme.text(context))),
          subtitle: Text('${g.originFormatted} • ${g.type}', style: TextStyle(color: RecompTheme.textMuted(context))),
          onTap: () {
            close(context, g);
            onSelect(g);
          },
        );
      },
    );
  }
}
