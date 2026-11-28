import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Singleton registry holding package ID mappings (506+ games & 60 emulators)
/// and retail ROM checksum signatures (hashes.json).
class EcosystemRegistry {
  EcosystemRegistry._();
  static final EcosystemRegistry instance = EcosystemRegistry._();

  Map<String, List<String>> gamePackages = {};
  Map<String, List<String>> emulatorPackages = {};
  Map<String, Map<String, dynamic>> n64Magic = {};
  List<Map<String, dynamic>> knownDumps = [];
  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    try {
      final pkgRaw = await rootBundle.loadString('assets/package_registry.json');
      final pkgJson = json.decode(pkgRaw) as Map<String, dynamic>;
      final gamesMap = pkgJson['games'] as Map<String, dynamic>? ?? {};
      gamePackages = gamesMap.map(
        (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => e.toString()).toList()),
      );
      final emuMap = pkgJson['emulators'] as Map<String, dynamic>? ?? {};
      emulatorPackages = emuMap.map(
        (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => e.toString()).toList()),
      );
    } catch (e) {
      debugPrint('Package registry load note: $e');
    }

    try {
      final hashRaw = await rootBundle.loadString('assets/hashes.json');
      final hashJson = json.decode(hashRaw) as Map<String, dynamic>;
      final magicMap = hashJson['n64_magic'] as Map<String, dynamic>? ?? {};
      n64Magic = magicMap.map((k, v) => MapEntry(k.toLowerCase(), Map<String, dynamic>.from(v as Map)));
      final dumpsList = hashJson['known_dumps'] as List<dynamic>? ?? [];
      knownDumps = dumpsList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      debugPrint('Hashes DB load note: $e');
    }
    _loaded = true;
  }

  String primaryPackageFor(String gameId) {
    final list = gamePackages[gameId];
    if (list != null && list.isNotEmpty) return list.first;
    return 'com.recomp.${gameId.replaceAll('-', '.')}';
  }

  Map<String, dynamic>? matchRomSha1(String sha1Hex) {
    final s = sha1Hex.toLowerCase();
    for (final d in knownDumps) {
      if ((d['sha1']?.toString().toLowerCase() ?? '') == s) return d;
    }
    return null;
  }
}

/// Over-The-Air (OTA) live catalog & emulators synchronizer + App Self-Updater.
class OtaSyncService {
  static const String catalogUrl = 'https://moopuu.github.io/droid-recomp/catalog.json';
  static const String emulatorsUrl = 'https://moopuu.github.io/droid-recomp/emulators.json';
  static const String appReleaseApi = 'https://api.github.com/repos/MooPuu/droid-recomp/releases/latest';
  static const String currentAppVersion = 'v2.0.0';

  static File _cacheFile(String name) => File('${Directory.systemTemp.path}/droidrecomp_ota_$name');

  static Future<String?> readCachedJson(String name) async {
    try {
      final f = _cacheFile(name);
      if (await f.exists()) {
        final txt = await f.readAsString();
        if (txt.trim().startsWith('{')) return txt;
      }
    } catch (_) {}
    return null;
  }

  static Future<String?> _fetchString(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set('User-Agent', 'DroidRecomp-Android/2.0');
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        return await res.transform(utf8.decoder).join();
      }
    } catch (_) {
    } finally {
      client.close();
    }
    return null;
  }

  static Future<({String? catalogJson, String? emulatorsJson})> syncLatestFromCloud() async {
    final results = await Future.wait([
      _fetchString('$catalogUrl?t=${DateTime.now().millisecondsSinceEpoch}'),
      _fetchString('$emulatorsUrl?t=${DateTime.now().millisecondsSinceEpoch}'),
    ]);
    final catStr = results[0];
    final emuStr = results[1];
    if (catStr != null && catStr.contains('"apps"')) {
      try { await _cacheFile('catalog.json').writeAsString(catStr); } catch (_) {}
    }
    if (emuStr != null && emuStr.contains('"emulators"')) {
      try { await _cacheFile('emulators.json').writeAsString(emuStr); } catch (_) {}
    }
    return (catalogJson: catStr, emulatorsJson: emuStr);
  }

  static Future<Map<String, dynamic>?> checkSelfUpdate() async {
    final raw = await _fetchString(appReleaseApi);
    if (raw == null) return null;
    try {
      final data = json.decode(raw) as Map<String, dynamic>;
      final tag = data['tag_name']?.toString() ?? '';
      if (tag.isNotEmpty && tag != currentAppVersion && tag != 'v1.0.0') {
        return data;
      }
    } catch (_) {}
    return null;
  }
}

/// Hardware inspector & per-game compatibility scorer.
class DeviceHardwareInfo {
  final String manufacturer;
  final String model;
  final String soc;
  final String gpuRenderer;
  final int totalRamMb;
  final int sdkInt;
  final String androidRelease;

  const DeviceHardwareInfo({
    this.manufacturer = 'Android',
    this.model = 'Device',
    this.soc = 'ARM64',
    this.gpuRenderer = 'Vulkan GPU',
    this.totalRamMb = 8192,
    this.sdkInt = 34,
    this.androidRelease = '14',
  });

  bool get isAdreno => gpuRenderer.toLowerCase().contains('adreno') || soc.toLowerCase().contains('qcom') || soc.toLowerCase().contains('sm8');
  bool get isAdreno8xx => RegExp(r'adreno.*8\d\d', caseSensitive: false).hasMatch(gpuRenderer);
  double get ramGb => totalRamMb / 1024.0;

  static DeviceHardwareInfo current = const DeviceHardwareInfo();

  static Future<DeviceHardwareInfo> detect(MethodChannel channel) async {
    try {
      final map = await channel.invokeMapMethod<String, dynamic>('getDeviceHardwareInfo');
      if (map != null) {
        current = DeviceHardwareInfo(
          manufacturer: map['manufacturer']?.toString() ?? 'Android',
          model: map['model']?.toString() ?? 'Device',
          soc: map['soc']?.toString() ?? 'ARM64',
          gpuRenderer: map['gpuRenderer']?.toString() ?? 'Vulkan GPU',
          totalRamMb: (map['totalRamMb'] as num?)?.toInt() ?? 8192,
          sdkInt: (map['sdkInt'] as num?)?.toInt() ?? 34,
          androidRelease: map['androidRelease']?.toString() ?? '14',
        );
      }
    } catch (_) {}
    return current;
  }

  ({String label, Color color}) evaluateGame({
    required String origin,
    required bool turnipRecommended,
    required bool isAlphaOrDev,
    required bool isAr,
  }) {
    const heavyOrigins = {'ps3', 'ps4', 'x360', 'switch', 'wiiu'};
    final isHeavy = heavyOrigins.contains(origin);

    if (isHeavy && !isAdreno) {
      return (
        label: isAr ? '⚠️ يُفضل معالج Snapdragon Adreno وتعريف Turnip' : '⚠️ Adreno + Turnip Recommended for this Platform',
        color: Colors.amber,
      );
    }
    if (isHeavy && totalRamMb < 7200) {
      return (
        label: isAr ? '🔴 يتطلب ذاكرة 8GB+ RAM لأداء مستقر' : '🔴 8GB+ RAM Recommended on Your Device',
        color: Colors.redAccent,
      );
    }
    if (turnipRecommended && isAdreno) {
      return (
        label: isAr ? '🟢 مثالي على معالج $gpuRenderer (مع Turnip)' : '🟢 Optimal on $gpuRenderer (with Turnip)',
        color: const Color(0xFF10B981),
      );
    }
    if (isAlphaOrDev) {
      return (
        label: isAr ? '🔵 متوافق مع جهازك • إصدار قيد التطوير' : '🔵 Compatible with $model • Experimental Build',
        color: const Color(0xFF38BDF8),
      );
    }
    return (
      label: isAr ? '🟢 أداء مثالي على جهازك (60+ FPS)' : '🟢 Optimal on $model (60+ FPS)',
      color: const Color(0xFF10B981),
    );
  }
}

/// Resolves GitHub Release .apk assets, downloads with progress, and triggers native PackageInstaller.
class DirectApkInstallerService {
  static Future<Map<String, dynamic>?> fetchLatestGithubRelease(String repoSlug) async {
    if (repoSlug.isEmpty || !repoSlug.contains('/')) return null;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse('https://api.github.com/repos/$repoSlug/releases/latest'));
      req.headers.set('User-Agent', 'DroidRecomp-Android/2.0');
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final txt = await res.transform(utf8.decoder).join();
        return json.decode(txt) as Map<String, dynamic>;
      }
    } catch (_) {
    } finally {
      client.close();
    }
    return null;
  }

  static Map<String, dynamic>? pickBestApkAsset(Map<String, dynamic> releaseJson) {
    final assets = releaseJson['assets'] as List<dynamic>? ?? [];
    final apks = assets
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((a) => (a['name']?.toString().toLowerCase() ?? '').endsWith('.apk'))
        .toList();
    if (apks.isEmpty) return null;
    for (final a in apks) {
      final n = a['name']?.toString().toLowerCase() ?? '';
      if (n.contains('arm64') || n.contains('v8a') || n.contains('aarch64')) return a;
    }
    return apks.first;
  }

  static Future<String> downloadApkWithProgress({
    required String url,
    required String fileName,
    required void Function(int received, int total) onProgress,
  }) async {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final outFile = File('${Directory.systemTemp.path}/$safeName');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set('User-Agent', 'DroidRecomp-Android/2.0');
      final res = await req.close();
      if (res.statusCode >= 400) {
        throw Exception('HTTP ${res.statusCode}');
      }
      final total = res.contentLength;
      int received = 0;
      final sink = outFile.openWrite();
      await for (final chunk in res) {
        sink.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }
      await sink.flush();
      await sink.close();
      return outFile.path;
    } finally {
      client.close();
    }
  }
}
