import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:droid_recomp_app/main.dart';
import 'package:droid_recomp_app/services/ecosystem_services.dart';

void main() {
  test('Check if catalog.json and emulators.json load and parse cleanly', () {
    final file = File('assets/catalog.json');
    expect(file.existsSync(), isTrue);
    final jsonStr = file.readAsStringSync();
    final data = json.decode(jsonStr);
    final apps = data['apps'] as List<dynamic>;
    expect(apps.length, greaterThanOrEqualTo(500));

    int success = 0;
    for (int i = 0; i < apps.length; i++) {
      try {
        final g = RecompGame.fromJson(apps[i]);
        expect(g.name.isNotEmpty, isTrue);
        success++;
      } catch (e, stack) {
        fail('Crash on app $i: ${apps[i]['name']} - $e\n$stack');
      }
    }
    expect(success, equals(apps.length));

    final dusklightJson = apps.firstWhere((a) => a['id'] == 'zelda-twilight-princess-ds-dusklight-ds');
    expect(dusklightJson['origin'], equals('nds'));
    expect(dusklightJson['status'], equals('Active Alpha'));
    final duskGame = RecompGame.fromJson(dusklightJson);
    expect(duskGame.origin, equals('nds'));
    expect(duskGame.isAlpha, isTrue);
    expect(duskGame.updatedAt.isNotEmpty, isTrue);

    final emuFile = File('assets/emulators.json');
    expect(emuFile.existsSync(), isTrue);
    final emuData = json.decode(emuFile.readAsStringSync());
    final emus = emuData['emulators'] as List<dynamic>;
    expect(emus.length, greaterThanOrEqualTo(60));
    for (int i = 0; i < emus.length; i++) {
      try {
        final e = EmulatorApp.fromJson(emus[i]);
        expect(e.name.isNotEmpty, isTrue);
      } catch (e, stack) {
        fail('Crash on emu $i: ${emus[i]['name']} - $e\n$stack');
      }
    }
  });

  test('Check package_registry.json and hashes.json ecosystem resources', () {
    final pkgFile = File('assets/package_registry.json');
    expect(pkgFile.existsSync(), isTrue);
    final pkgJson = json.decode(pkgFile.readAsStringSync()) as Map<String, dynamic>;
    final gamesMap = pkgJson['games'] as Map<String, dynamic>;
    final emusMap = pkgJson['emulators'] as Map<String, dynamic>;
    expect(gamesMap.length, greaterThanOrEqualTo(500));
    expect(emusMap.length, greaterThanOrEqualTo(50));

    final hashFile = File('assets/hashes.json');
    expect(hashFile.existsSync(), isTrue);
    final hashJson = json.decode(hashFile.readAsStringSync()) as Map<String, dynamic>;
    final n64Magic = hashJson['n64_magic'] as Map<String, dynamic>;
    final knownDumps = hashJson['known_dumps'] as List<dynamic>;
    expect(n64Magic.containsKey('80371240'), isTrue);
    expect(n64Magic.containsKey('37804012'), isTrue);
    expect(n64Magic.containsKey('40123780'), isTrue);
    expect(knownDumps.length, greaterThanOrEqualTo(10));
  });

  test('Check DeviceHardwareInfo compatibility engine and APK asset resolver', () {
    const adrenoHw = DeviceHardwareInfo(
      manufacturer: 'AYN',
      model: 'Odin 2',
      soc: 'QCOM SM8550',
      gpuRenderer: 'Adreno (TM) 740',
      totalRamMb: 12288,
      sdkInt: 34,
      androidRelease: '14',
    );
    expect(adrenoHw.isAdreno, isTrue);
    final optimalVerdict = adrenoHw.evaluateGame(
      origin: 'x360',
      turnipRecommended: true,
      isAlphaOrDev: false,
      isAr: false,
    );
    expect(optimalVerdict.label.contains('Optimal'), isTrue);

    const maliLowRamHw = DeviceHardwareInfo(
      manufacturer: 'Generic',
      model: 'Phone',
      soc: 'MT6895',
      gpuRenderer: 'Mali-G610 MC6',
      totalRamMb: 6144,
      sdkInt: 33,
      androidRelease: '13',
    );
    expect(maliLowRamHw.isAdreno, isFalse);
    final heavyVerdictAr = maliLowRamHw.evaluateGame(
      origin: 'switch',
      turnipRecommended: true,
      isAlphaOrDev: true,
      isAr: true,
    );
    expect(heavyVerdictAr.label.contains('Adreno'), isTrue);

    final picked = DirectApkInstallerService.pickBestApkAsset({
      'assets': [
        {'name': 'Game-Windows-x64.zip', 'browser_download_url': 'https://example.com/win.zip'},
        {'name': 'Game-Android-x86_64.apk', 'browser_download_url': 'https://example.com/x86.apk'},
        {'name': 'Game-Android-arm64-v8a.apk', 'browser_download_url': 'https://example.com/arm64.apk'},
      ]
    });
    expect(picked, isNotNull);
    expect(picked!['name'], equals('Game-Android-arm64-v8a.apk'));
  });

  test('Check AppL10n translations & strict Arabic terminology', () {
    expect(AppL10n.tr('Discover'), equals('Discover'));
    expect(AppL10n.tr('▶ LAUNCH GAME'), equals('▶ LAUNCH GAME'));
    expect(AppL10n.tr('Android Recomp Setup Guide'), equals('Android Recomp Setup Guide'));
    expect(AppL10n.tr('Download Native ARM64 APK'), equals('Download Native ARM64 APK'));
    expect(AppL10n.tr('Extract Your Original Game ROM'), equals('Extract Your Original Game ROM'));
    expect(AppL10n.tr('Scoped Storage & Asset Placement'), equals('Scoped Storage & Asset Placement'));

    appLanguageNotifier.value = 'ar';
    expect(AppL10n.tr('Discover'), equals('استكشاف'));
    expect(AppL10n.tr('▶ LAUNCH GAME'), equals('▶ تشغيل اللعبة'));
    expect(AppL10n.tr('Setup & ROM Guide'), equals('دليل التثبيت والملفات'));
    expect(AppL10n.tr('Android Recomp Setup Guide'), equals('دليل إعداد مشاريع إعادة البناء للأندرويد'));
    expect(AppL10n.tr('Download Native ARM64 APK'), equals('تحميل حزمة APK الأصلية لمعمارية ARM64'));
    expect(AppL10n.tr('Extract Your Original Game ROM'), equals('استخراج ملفات اللعبة الأصلية (ROM)'));
    expect(AppL10n.tr('Scoped Storage & Asset Placement'), equals('التخزين المعزول ونقل الملفات'));
    expect(AppL10n.tr('Obtainium Integration'), equals('مزامنة تطبيق Obtainium'));
    expect(AppL10n.tr('Get Obtainium App'), equals('الحصول على تطبيق Obtainium'));
    expect(AppL10n.tr('Touch Ready'), equals('جاهز للمس'));
    appLanguageNotifier.value = 'en';
  });
}
