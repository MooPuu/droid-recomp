import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:droid_recomp_app/main.dart';
import 'package:droid_recomp_app/services/ecosystem_services.dart';
import 'package:droid_recomp_app/widgets/svg_icons.dart';
import 'package:droid_recomp_app/widgets/cached_boxart.dart';

void main() {
  test('Verify all 484 catalog games have verified download metadata and local boxart files', () {
    final file = File('assets/catalog.json');
    expect(file.existsSync(), isTrue);
    final data = json.decode(file.readAsStringSync());
    final apps = data['apps'] as List<dynamic>;
    expect(apps.length, equals(484));

    int apkReadyCount = 0;
    for (int i = 0; i < apps.length; i++) {
      final g = RecompGame.fromJson(apps[i]);
      expect(g.name.isNotEmpty, isTrue);
      expect(g.engine.isNotEmpty, isTrue);
      if (g.downloadStatus != 'source_only') apkReadyCount++;

      // Every single catalog game MUST have its verified local boxart file bundled!
      final coverAsset = CachedBoxartImage.extractBundledAssetPath(g.cover, g.id);
      expect(coverAsset, isNotNull);
      expect(File(coverAsset!).existsSync(), isTrue, reason: 'Missing local cover for ${g.id}');
    }
    expect(apkReadyCount, greaterThanOrEqualTo(430));

    final dusklightJson = apps.firstWhere((a) => a['id'] == 'zelda-twilight-princess-ds-dusklight-ds');
    expect(dusklightJson['origin'], equals('nds'));
    final duskGame = RecompGame.fromJson(dusklightJson);
    expect(duskGame.origin, equals('nds'));
    expect(duskGame.isAlpha, isTrue);
  });

  test('Verify all 60 emulators use pure .svg icons and exist in assets', () {
    final emuFile = File('assets/emulators.json');
    expect(emuFile.existsSync(), isTrue);
    final emuData = json.decode(emuFile.readAsStringSync());
    final emus = emuData['emulators'] as List<dynamic>;
    expect(emus.length, equals(60));
    for (int i = 0; i < emus.length; i++) {
      final e = EmulatorApp.fromJson(emus[i]);
      expect(e.name.isNotEmpty, isTrue);
      expect(e.iconAsset.endsWith('.svg'), isTrue);
      expect(File(e.iconAsset).existsSync(), isTrue, reason: 'Missing SVG icon for ${e.id}');
    }
  });

  test('Check package_registry.json, hashes.json & 18 console BIOS checksums', () {
    final pkgFile = File('assets/package_registry.json');
    expect(pkgFile.existsSync(), isTrue);
    final pkgJson = json.decode(pkgFile.readAsStringSync()) as Map<String, dynamic>;
    expect((pkgJson['games'] as Map).length, equals(484));

    final hashFile = File('assets/hashes.json');
    expect(hashFile.existsSync(), isTrue);
    final hashJson = json.decode(hashFile.readAsStringSync()) as Map<String, dynamic>;
    expect((hashJson['n64_magic'] as Map).containsKey('80371240'), isTrue);
    expect((hashJson['bios_signatures'] as List).length, greaterThanOrEqualTo(18));

    final qrSvg = QrCodeSvgWidget.buildQrSvg('https://moopuu.github.io/droid-recomp/#game/banjo-kazooie-recomp');
    expect(qrSvg.startsWith('<svg'), isTrue);
    expect(qrSvg.contains('<rect'), isTrue);
  });

  test('Check DeviceHardwareInfo compatibility engine, FPS estimator & strict Arabic L10n', () {
    const adrenoHw = DeviceHardwareInfo(
      manufacturer: 'AYN',
      model: 'Odin 2',
      soc: 'QCOM SM8550',
      gpuRenderer: 'Adreno (TM) 740',
      totalRamMb: 12288,
      sdkInt: 34,
      androidRelease: '14',
    );
    final verdict = adrenoHw.evaluateGame(
      origin: 'x360',
      turnipRecommended: true,
      isAlphaOrDev: false,
      isAr: false,
    );
    expect(verdict.label.contains('Optimal'), isTrue);
    expect(verdict.iconName, equals('check_circle'));
    expect(adrenoHw.estimatePerformance('n64', false).contains('120 FPS'), isTrue);

    appLanguageNotifier.value = 'ar';
    expect(AppL10n.tr('Discover'), equals('استكشاف'));
    expect(AppL10n.tr('Setup & ROM Guide'), equals('دليل التثبيت والملفات'));
    expect(AppL10n.tr('Android Recomp Setup Guide'), equals('دليل إعداد مشاريع إعادة البناء للأندرويد'));
    expect(AppL10n.tr('Touch Ready'), equals('جاهز للمس'));
    appLanguageNotifier.value = 'en';
  });
}
