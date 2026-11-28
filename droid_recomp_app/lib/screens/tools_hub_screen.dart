import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/ecosystem_services.dart';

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
  bool _verifying = false;
  bool _converting = false;
  bool _syncing = false;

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

  Future<void> _copyBackupToClipboard() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '2.0.0',
      'saved_recomps': prefs.getStringList('saved_recomps') ?? [],
      'installed_recomps': prefs.getStringList('installed_recomps') ?? [],
      'linked_packages_json': prefs.getString('linked_packages_json') ?? '{}',
      'custom_recomps_json': prefs.getString('custom_recomps_json') ?? '[]',
    };
    await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(payload)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isAr ? '✅ تم نسخ النسخة الاحتياطية للمكتبة إلى الحافظة!' : '✅ Library JSON backup copied to clipboard!'),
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
          SnackBar(content: Text(widget.isAr ? '⚠️ لا توجد نسخة احتياطية صالحة في الحافظة' : '⚠️ No valid backup JSON found in clipboard')),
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
          SnackBar(content: Text(widget.isAr ? '🎉 تمت استعادة المكتبة بنجاح!' : '🎉 Library backup restored!')),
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
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final cyan = const Color(0xFF34F2E8);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAr ? 'مركز الأدوات وفحص العتاد' : 'ROM Tools & Hardware Hub',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. HARDWARE INSPECTOR & TURNIP MATCHER
          _buildCard(
            cardColor: cardColor,
            icon: Icons.memory,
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
                      Text(
                        hw.isAdreno
                            ? (hw.isAdreno8xx
                                ? (isAr ? '🔥 معالج Adreno 8xx: يوصى بتعريف Mesa 26.0 CI' : '🔥 Adreno 8xx Detected: Use Mesa 26.0 Automated CI')
                                : (isAr ? '⚡ معالج Adreno مدعوم بالكامل لتعريفات Mesa Turnip' : '⚡ Qualcomm Adreno Detected: Full Mesa Turnip Support'))
                            : (isAr ? 'ℹ️ معالج غير Adreno: يستخدم تعريف النظام المدمج مباشرة' : 'ℹ️ Non-Adreno GPU: Uses built-in system Vulkan drivers'),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          color: hw.isAdreno ? const Color(0xFF10B981) : Colors.amber,
                        ),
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
                              icon: const Icon(Icons.download, size: 15),
                              label: const Text('Kimchi Turnip', style: TextStyle(fontSize: 12)),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => launchUrl(
                                Uri.parse('https://github.com/StevenMXZ/Adreno-Tools-Drivers/releases'),
                                mode: LaunchMode.externalApplication,
                              ),
                              icon: const Icon(Icons.bolt, size: 15),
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

          // 2. STREAMING ROM / ISO HASH VERIFIER
          _buildCard(
            cardColor: cardColor,
            icon: Icons.verified_outlined,
            title: isAr ? 'فاحص بصمة ملفات ROM و ISO (SHA-1 / MD5 / CRC32)' : 'Streaming ROM & ISO Hash Verifier',
            subtitle: isAr
                ? 'يدعم الملفات الضخمة (+4GB ISO) محلياً ويتحقق من مطابقتها مع قاعدة البيانات.'
                : 'Streams 4GB+ ISOs & ROMs with zero RAM spikes and checks known-good retail SHA-1 signatures.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cyan,
                      foregroundColor: const Color(0xFF0B1220),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _verifying ? null : _runRomVerify,
                    icon: _verifying
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.folder_open),
                    label: Text(
                      _verifying
                          ? (isAr ? 'جاري فحص الملف...' : 'Calculating Checksums...')
                          : (isAr ? 'اختر ملف ROM أو ISO للفحص' : 'Pick ROM / ISO File to Verify'),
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
            cardColor: cardColor,
            icon: Icons.swap_horiz_rounded,
            title: isAr ? 'محول صيغ Nintendo 64 الفوري (.v64 / .n64 ← .z64)' : 'N64 ROM Byte-Swapper (.v64 / .n64 → .z64)',
            subtitle: isAr
                ? 'يحوّل ملفات N64 المعكوسة إلى صيغة .z64 القياسية ويحفظها مباشرة في مجلد التنزيلات (Downloads).'
                : 'Converts byte-swapped .v64 or word-swapped .n64 dumps to native Big-Endian .z64 in Downloads/.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cyan),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _converting ? null : _runN64Convert,
                    icon: _converting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(Icons.autorenew, color: cyan),
                    label: Text(
                      _converting
                          ? (isAr ? 'جاري التحويل...' : 'Converting...')
                          : (isAr ? 'اختر ملف N64 وحوّله إلى .z64' : 'Pick .v64 / .n64 File & Convert to .z64'),
                      style: TextStyle(fontWeight: FontWeight.w800, color: cyan),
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
                          '✅ ${isAr ? 'تم حفظ الملف:' : 'Saved to:'} ${_n64ConvertResult!['savedLocation']}',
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

          // 4. OTA LIVE SYNC & LIBRARY BACKUP / RESTORE
          _buildCard(
            cardColor: cardColor,
            icon: Icons.cloud_sync_outlined,
            title: isAr ? 'التحديث الهوائي الفوري (OTA) والنسخ الاحتياطي' : 'OTA Cloud Catalog Sync & Library Backup',
            subtitle: isAr
                ? 'حدّث قوائم البورتات والمحاكيات فوراً من السحابة دون إعادة تثبيت التطبيق، أو انسخ مكتبتك احتياطياً.'
                : 'Fetch the latest catalog & emulator updates over-the-air without reinstalling the APK, or back up your library.',
            child: Column(
              children: [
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
                                SnackBar(content: Text(isAr ? '✅ تم تحديث القوائم من السحابة بنجاح!' : '✅ Catalog & Emulators synced with live server!')),
                              );
                            }
                          },
                    icon: const Icon(Icons.sync, size: 18),
                    label: Text(_syncing ? (isAr ? 'جاري التحديث...' : 'Syncing...') : (isAr ? 'تحديث القوائم الآن (OTA Sync)' : 'Sync Latest Catalog Now (OTA)')),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _copyBackupToClipboard,
                        icon: const Icon(Icons.copy, size: 16),
                        label: Text(isAr ? 'نسخ الاحتياطي' : 'Copy Backup', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _restoreBackupFromClipboard,
                        icon: const Icon(Icons.restore, size: 16),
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
    );
  }

  Widget _buildRomVerifyOutput(Map<String, dynamic> r, bool isAr) {
    final sha1 = r['sha1']?.toString() ?? '';
    final md5 = r['md5']?.toString() ?? '';
    final crc = r['crc32']?.toString() ?? '';
    final magic = r['magic']?.toString().toLowerCase() ?? '';
    final sizeMb = ((r['sizeBytes'] as num? ?? 0) / (1024 * 1024)).toStringAsFixed(2);
    final matched = EcosystemRegistry.instance.matchRomSha1(sha1);
    final n64Info = EcosystemRegistry.instance.n64Magic[magic];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📄 ${r['fileName']} ($sizeMb MB)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
          const SizedBox(height: 6),
          SelectableText('SHA-1: $sha1\nMD5:   $md5\nCRC32: ${crc.toUpperCase()}', style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
          if (n64Info != null) ...[
            const SizedBox(height: 8),
            Text(
              'N64 Header (${magic.toUpperCase()}): ${n64Info['format']} — ${n64Info['note']}',
              style: TextStyle(
                color: (n64Info['valid'] == true) ? const Color(0xFF10B981) : Colors.amber,
                fontWeight: FontWeight.w700,
                fontSize: 11.5,
              ),
            ),
          ],
          if (matched != null) ...[
            const SizedBox(height: 8),
            Text(
              '✅ ${isAr ? 'نسخة أصلية مؤكدة:' : 'Verified Known-Good Dump:'} ${matched['title']}',
              style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kvRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 72, child: Text(k, style: const TextStyle(fontSize: 12, color: Colors.white60, fontWeight: FontWeight.w600))),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }

  Widget _buildCard({
    required Color cardColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF34F2E8).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: const Color(0xFF34F2E8), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white60, height: 1.35)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
