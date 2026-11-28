import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/ecosystem_services.dart';
import '../widgets/svg_icons.dart';

class ToolsHubScreen extends StatefulWidget {
  final MethodChannel launcherChannel;
  final bool isAr;
  final Future<void> Function() onForceOtaSync;

  const ToolsHubScreen({
    super.key,
    required this.launcherChannel,
    required this.isAr,
    required this.onForceOtaSync,
  });

  @override
  State<ToolsHubScreen> createState() => _ToolsHubScreenState();
}

class _ToolsHubScreenState extends State<ToolsHubScreen> {
  Map<String, dynamic>? _romVerifyResult;
  Map<String, dynamic>? _n64ConvertResult;
  Map<String, dynamic>? _telemetry;
  String _lastGamepadKey = 'None';
  bool _verifying = false;
  bool _converting = false;
  bool _syncing = false;
  final TextEditingController _m3uTitleCtrl = TextEditingController(text: 'Final_Fantasy_VII');
  final TextEditingController _m3uLinesCtrl = TextEditingController(
    text: 'Final Fantasy VII (USA) (Disc 1).chd\nFinal Fantasy VII (USA) (Disc 2).chd\nFinal Fantasy VII (USA) (Disc 3).chd',
  );

  @override
  void initState() {
    super.initState();
    _loadTelemetry();
  }

  @override
  void dispose() {
    _m3uTitleCtrl.dispose();
    _m3uLinesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTelemetry() async {
    try {
      final res = await widget.launcherChannel.invokeMapMethod<String, dynamic>('getLiveTelemetry');
      if (res != null && mounted) {
        setState(() => _telemetry = res);
      }
    } catch (_) {}
  }

  Future<void> _runRomVerify() async {
    setState(() {
      _verifying = true;
      _romVerifyResult = null;
    });
    try {
      await EcosystemRegistry.instance.ensureLoaded();
      final res = await widget.launcherChannel.invokeMapMethod<String, dynamic>('pickAndVerifyRom');
      if (res != null && mounted) {
        setState(() => _romVerifyResult = res);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _runN64Convert() async {
    setState(() {
      _converting = true;
      _n64ConvertResult = null;
    });
    try {
      await EcosystemRegistry.instance.ensureLoaded();
      final res = await widget.launcherChannel.invokeMapMethod<String, dynamic>('pickAndConvertN64Rom');
      if (res != null && mounted) {
        setState(() => _n64ConvertResult = res);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _converting = false);
    }
  }

  Future<void> _copyM3uToClipboard() async {
    final content = _m3uLinesCtrl.text.trim();
    if (content.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: '$content\n'));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.isAr ? 'تم نسخ محتوى ملف .m3u!' : 'Copied .m3u playlist content to clipboard!')),
      );
    }
  }

  Future<void> _copyStarterPreset(String type) async {
    const presets = {
      'n64recomp': '[Video]\nAspectRatio = 16:9\nHighFPS = 120\nInternalResolutionScale = 3\nVulkanRenderer = true\n',
      'shipwright': '{\n  "Window": { "Backend": "Vulkan", "FpsTarget": 120 },\n  "Enhancements": { "Widescreen": true, "GyroAim": true }\n}\n',
      'dxvk': 'dxvk.hud = fps,gpuload\ndxvk.numCompilerThreads = 4\ndxvk.enableAsync = true\n',
    };
    await Clipboard.setData(ClipboardData(text: presets[type] ?? presets['n64recomp']!));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied $type 120FPS config preset!')),
      );
    }
  }

  Future<void> _copyBackupToClipboard() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '3.0.0',
      'saved_recomps': prefs.getStringList('saved_recomps') ?? [],
      'installed_recomps': prefs.getStringList('installed_recomps') ?? [],
      'linked_packages_json': prefs.getString('linked_packages_json') ?? '{}',
      'custom_recomps_json': prefs.getString('custom_recomps_json') ?? '[]',
    };
    await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(payload)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isAr ? 'تم نسخ النسخة الاحتياطية للمكتبة إلى الحافظة!' : 'Library JSON backup copied to clipboard!'),
        ),
      );
    }
  }

  Future<void> _restoreBackupFromClipboard() async {
    final clip = await Clipboard.getData('text/plain');
    final txt = clip?.text?.trim() ?? '';
    if (txt.isEmpty || !txt.startsWith('{')) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isAr ? 'لا توجد نسخة احتياطية صالحة في الحافظة' : 'No valid backup JSON found in clipboard')),
        );
      }
      return;
    }
    try {
      final data = json.decode(txt) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      if (data['saved_recomps'] is List) {
        await prefs.setStringList('saved_recomps', List<String>.from(data['saved_recomps']));
      }
      if (data['installed_recomps'] is List) {
        await prefs.setStringList('installed_recomps', List<String>.from(data['installed_recomps']));
      }
      if (data['linked_packages_json'] is String) {
        await prefs.setString('linked_packages_json', data['linked_packages_json']);
      }
      if (data['custom_recomps_json'] is String) {
        await prefs.setString('custom_recomps_json', data['custom_recomps_json']);
      }
      await widget.onForceOtaSync();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isAr ? 'تمت استعادة المكتبة بنجاح!' : 'Library backup restored!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Invalid JSON: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hw = DeviceHardwareInfo.current;
    final isAr = widget.isAr;
    final isGlass = Theme.of(context).brightness == Brightness.light;
    final primary = Theme.of(context).colorScheme.primary;

    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent) {
          setState(() => _lastGamepadKey = event.logicalKey.keyLabel.isNotEmpty ? event.logicalKey.keyLabel : event.logicalKey.debugName ?? 'Button');
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const AppSvgIcon('arrow_back', size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            isAr ? 'مركز الأدوات وفحص العتاد والملفات' : 'Companion Tools & Hardware Suite',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          actions: [
            IconButton(
              icon: const AppSvgIcon('sync', size: 18),
              tooltip: 'Refresh Telemetry',
              onPressed: _loadTelemetry,
            ),
          ],
        ),
        body: LiquidGlassBackdrop(
          enabled: isGlass,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 0. LIVE HANDHELD BATTERY, THERMAL, HZ & STORAGE MONITOR
              if (_telemetry != null) ...[
                LiquidGlassCapsule(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _telemetryPill('battery', '${_telemetry!['batteryPct']}%', isAr ? 'البطارية' : 'Battery'),
                      _telemetryPill('thermometer', '${(_telemetry!['tempC'] as num).toStringAsFixed(1)}°C', isAr ? 'الحرارة' : 'Thermal'),
                      _telemetryPill('bolt', '${_telemetry!['refreshHz']} Hz', isAr ? 'الشاشة' : 'Display'),
                      _telemetryPill('storage', '${(_telemetry!['freeStorageGb'] as num).toStringAsFixed(1)} GB', isAr ? 'متاح' : 'Free Disk'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 1. HARDWARE INSPECTOR & TURNIP MATCHER
              _buildCard(
                iconName: 'memory',
                title: isAr ? 'فاحص عتاد الجهاز ومطابق تعريفات Turnip' : 'Live Hardware Inspector & Turnip Matcher',
                subtitle: isAr
                    ? 'تم الكشف تلقائياً عن المعالج والذاكرة لتحديد أفضل البورتات والتعريفات لجهازك.'
                    : 'Auto-detected SoC, Vulkan GPU renderer, and RAM for accurate port & Turnip matching.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kvRow(isAr ? 'الجهاز:' : 'Device:', '${hw.manufacturer} ${hw.model} (Android ${hw.androidRelease})'),
                    _kvRow('SoC:', hw.soc),
                    _kvRow('GPU:', hw.gpuRenderer),
                    _kvRow('RAM:', '${hw.ramGb.toStringAsFixed(1)} GB (${hw.totalRamMb} MB)'),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (hw.isAdreno ? const Color(0xFF10B981) : Colors.amber).withOpacity(0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: (hw.isAdreno ? const Color(0xFF10B981) : Colors.amber).withOpacity(0.4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AppSvgIcon(
                                hw.isAdreno ? 'bolt' : 'info',
                                size: 15,
                                color: hw.isAdreno ? const Color(0xFF10B981) : Colors.amber,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  hw.isAdreno
                                      ? (hw.isAdreno8xx
                                          ? (isAr ? 'معالج Adreno 8xx: يوصى بتعريف Mesa 26.0 CI' : 'Adreno 8xx Detected: Use Mesa 26.0 Automated CI')
                                          : (isAr ? 'معالج Adreno مدعوم بالكامل لتعريفات Mesa Turnip' : 'Qualcomm Adreno Detected: Full Mesa Turnip Support'))
                                      : (isAr ? 'معالج غير Adreno: يستخدم تعريف النظام المدمج مباشرة' : 'Non-Adreno GPU: Uses built-in system Vulkan drivers'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                    color: hw.isAdreno ? const Color(0xFF10B981) : Colors.amber,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (hw.isAdreno) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => launchUrl(
                                    Uri.parse('https://github.com/K11MCH1/AdrenoToolsDrivers/releases'),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  icon: const AppSvgIcon('download', size: 14),
                                  label: const Text('Kimchi Turnip', style: TextStyle(fontSize: 12)),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => launchUrl(
                                    Uri.parse('https://github.com/StevenMXZ/Adreno-Tools-Drivers/releases'),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  icon: const AppSvgIcon('bolt', size: 14),
                                  label: const Text('Mesa 26.0 CI', style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 2. UNIVERSAL ROM, ISO & EMULATOR BIOS HASH VERIFIER
              _buildCard(
                iconName: 'shield',
                title: isAr ? 'فاحص بصمة ملفات ROM و ISO و BIOS' : 'Streaming ROM, ISO & Console BIOS Verifier',
                subtitle: isAr
                    ? 'يدعم الملفات الضخمة (+4GB ISO) ويتحقق من ملفات الألعاب و 18 ملف BIOS للمحاكيات.'
                    : 'Streams 4GB+ ISOs & checks known-good retail SHA-1 dumps + 18 emulator BIOS MD5 signatures.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: isGlass ? Colors.white : const Color(0xFF0B1220),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _verifying ? null : _runRomVerify,
                        icon: _verifying
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : AppSvgIcon('folder', size: 17, color: isGlass ? Colors.white : const Color(0xFF0B1220)),
                        label: Text(
                          _verifying
                              ? (isAr ? 'جاري فحص الملف...' : 'Calculating Checksums...')
                              : (isAr ? 'اختر ملف ROM أو ISO أو BIOS للفحص' : 'Pick ROM / ISO / BIOS File to Verify'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    if (_romVerifyResult != null) ...[
                      const SizedBox(height: 12),
                      _buildRomVerifyOutput(_romVerifyResult!, isAr),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 3. N64 BYTE-SWAPPER (.v64 / .n64 -> .z64)
              _buildCard(
                iconName: 'swap',
                title: isAr ? 'محول صيغ Nintendo 64 الفوري (.v64 / .n64 ← .z64)' : 'N64 ROM Byte-Swapper (.v64 / .n64 → .z64)',
                subtitle: isAr
                    ? 'يحوّل ملفات N64 المعكوسة إلى صيغة .z64 القياسية ويحفظها مباشرة في Downloads.'
                    : 'Converts byte-swapped .v64 or word-swapped .n64 dumps to native Big-Endian .z64 in Downloads/.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primary),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _converting ? null : _runN64Convert,
                        icon: _converting
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : AppSvgIcon('swap', size: 16, color: primary),
                        label: Text(
                          _converting
                              ? (isAr ? 'جاري التحويل...' : 'Converting...')
                              : (isAr ? 'اختر ملف N64 وحوّله إلى .z64' : 'Pick .v64 / .n64 File & Convert to .z64'),
                          style: TextStyle(fontWeight: FontWeight.w800, color: primary),
                        ),
                      ),
                    ),
                    if (_n64ConvertResult != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${isAr ? 'تم حفظ الملف:' : 'Saved to:'} ${_n64ConvertResult!['savedLocation']}',
                              style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 12.5),
                            ),
                            const SizedBox(height: 4),
                            SelectableText(
                              'SHA-1: ${_n64ConvertResult!['sha1']}',
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 4. MULTI-DISC .M3U GENERATOR & 120FPS CONFIG PRESETS
              _buildCard(
                iconName: 'disc',
                title: isAr ? 'مُنشئ قوائم .m3u وإعدادات 120FPS العريضة' : 'Multi-Disc .m3u & 120FPS Config Generator',
                subtitle: isAr
                    ? 'أنشئ قوائم تشغيل للألعاب متعددة الأقراص أو انسخ إعدادات الشاشة العريضة 16:9.'
                    : 'Build multi-disc .m3u playlists or copy starter 16:9 widescreen & 120FPS config presets.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _m3uLinesCtrl,
                      maxLines: 3,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                        labelText: 'Disc Filenames (.chd / .iso / .cue)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _copyM3uToClipboard,
                        icon: const AppSvgIcon('copy', size: 15),
                        label: Text(isAr ? 'نسخ محتوى ملف .m3u' : 'Copy .m3u Playlist Content'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ActionChip(
                          avatar: const AppSvgIcon('sliders', size: 14),
                          label: const Text('N64Recomp .ini', style: TextStyle(fontSize: 11.5)),
                          onPressed: () => _copyStarterPreset('n64recomp'),
                        ),
                        ActionChip(
                          avatar: const AppSvgIcon('sliders', size: 14),
                          label: const Text('Shipwright .json', style: TextStyle(fontSize: 11.5)),
                          onPressed: () => _copyStarterPreset('shipwright'),
                        ),
                        ActionChip(
                          avatar: const AppSvgIcon('bolt', size: 14),
                          label: const Text('Turnip dxvk.conf', style: TextStyle(fontSize: 11.5)),
                          onPressed: () => _copyStarterPreset('dxvk'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 5. LIVE GAMEPAD BUTTON TESTER & OTA BACKUP
              _buildCard(
                iconName: 'gamepad',
                title: isAr ? 'فاحص أزرار يد التحكم والتحديث الهوائي (OTA)' : 'Gamepad Input Tester, OTA Sync & Backup',
                subtitle: isAr
                    ? 'اضغط أي زر في يد التحكم لاختبار الاستجابة، أو حدّث الدليل سحابياً.'
                    : 'Press any physical controller button to verify hardware mapping, or sync catalog over-the-air.',
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: primary.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(isAr ? 'آخر زر تم ضغطه:' : 'Last Controller Input:', style: const TextStyle(fontSize: 12)),
                          Text(_lastGamepadKey, style: TextStyle(fontWeight: FontWeight.w900, color: primary)),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _syncing
                            ? null
                            : () async {
                                setState(() => _syncing = true);
                                await widget.onForceOtaSync();
                                if (mounted) {
                                  setState(() => _syncing = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(isAr ? 'تم تحديث القوائم من السحابة بنجاح!' : 'Catalog & Emulators synced with live server!')),
                                  );
                                }
                              },
                        icon: const AppSvgIcon('sync', size: 16),
                        label: Text(_syncing ? (isAr ? 'جاري التحديث...' : 'Syncing...') : (isAr ? 'تحديث القوائم الآن (OTA Sync)' : 'Sync Latest Catalog Now (OTA)')),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _copyBackupToClipboard,
                            icon: const AppSvgIcon('copy', size: 15),
                            label: Text(isAr ? 'نسخ المكتبة' : 'Copy Backup', style: const TextStyle(fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _restoreBackupFromClipboard,
                            icon: const AppSvgIcon('download', size: 15),
                            label: Text(isAr ? 'استعادة' : 'Restore JSON', style: const TextStyle(fontSize: 12)),
                          ),
                        ),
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
  }

  Widget _telemetryPill(String icon, String value, String label) {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSvgIcon(icon, size: 18, color: primary),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5)),
        Text(label, style: TextStyle(fontSize: 10.5, color: Theme.of(context).hintColor)),
      ],
    );
  }

  Widget _buildRomVerifyOutput(Map<String, dynamic> res, bool isAr) {
    final sha1 = (res['sha1']?.toString() ?? '').toLowerCase();
    final md5 = (res['md5']?.toString() ?? '').toLowerCase();
    final crc32 = (res['crc32']?.toString() ?? '').toUpperCase();
    final magic = (res['magic']?.toString() ?? '').toLowerCase();
    final sizeMb = ((res['sizeBytes'] as num? ?? 0) / (1024 * 1024)).toStringAsFixed(2);
    final match = EcosystemRegistry.instance.matchRomSha1(sha1);
    final biosMatch = EcosystemRegistry.instance.matchBiosMd5(md5);
    final magicInfo = EcosystemRegistry.instance.n64Magic[magic];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${res['fileName']} ($sizeMb MB)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
          const SizedBox(height: 6),
          SelectableText('SHA-1: $sha1', style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Color(0xFF007AFF))),
          SelectableText('MD5:   $md5', style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5)),
          SelectableText('CRC32: $crc32', style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5)),
          if (magicInfo != null) ...[
            const SizedBox(height: 8),
            Text(
              'N64 Header (${magic.toUpperCase()}): ${magicInfo['format']} — ${magicInfo['note']}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: magicInfo['valid'] == true ? const Color(0xFF10B981) : Colors.amber,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            match != null
                ? '${isAr ? 'تطابق مؤكد 100%:' : '100% Verified Retail Dump:'} ${match['title']} (${match['system']})'
                : (biosMatch != null
                    ? 'Verified Console BIOS: ${biosMatch['system']} — ${biosMatch['file']} (${biosMatch['region']})'
                    : (isAr ? 'تم حساب البصمة محلياً بنجاح (بدون رفع أي ملفات).' : 'Checksums verified locally on device.')),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: Color(0xFF10B981),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String iconName,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    return LiquidGlassCapsule(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AppSvgIcon(iconName, color: primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor, height: 1.35)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _kvRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 68, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}
