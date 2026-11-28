import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/ecosystem_services.dart';
import '../widgets/cached_boxart.dart';
import '../widgets/svg_icons.dart';

/// Unified v3.0 Companion Suite Screen:
/// - Tab 1: Engine & Architecture Explorer
/// - Tab 2: Release Radar Chronological Timeline
/// - Tab 3: Ecosystem Analytics & Pure SVG Charts
/// - Tab 4: Side-by-Side Port Comparison Matrix
class CompanionSuiteScreen extends StatefulWidget {
  final List<dynamic> allGames;
  final int emulatorsCount;
  final Set<String> installedIds;
  final Set<String> bookmarkedIds;
  final bool isAr;
  final int initialTab;
  final void Function(dynamic game) onOpenDetail;

  const CompanionSuiteScreen({
    super.key,
    required this.allGames,
    required this.emulatorsCount,
    required this.installedIds,
    required this.bookmarkedIds,
    required this.isAr,
    this.initialTab = 0,
    required this.onOpenDetail,
  });

  @override
  State<CompanionSuiteScreen> createState() => _CompanionSuiteScreenState();
}

class _CompanionSuiteScreenState extends State<CompanionSuiteScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: widget.initialTab.clamp(0, 3));
    CompanionStore.instance.init();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isAr;
    final isGlass = Theme.of(context).brightness == Brightness.light;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const AppSvgIcon('arrow_back', size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isAr ? 'مستكشف المحركات والإحصائيات والمقارنة' : 'Engines, Radar, Analytics & Compare',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: primary,
          labelColor: primary,
          tabs: [
            Tab(icon: const AppSvgIcon('layers', size: 17), text: isAr ? 'المحركات' : 'Engines'),
            Tab(icon: const AppSvgIcon('radar', size: 17), text: isAr ? 'الرادار' : 'Radar'),
            Tab(icon: const AppSvgIcon('chart', size: 17), text: isAr ? 'الإحصائيات' : 'Analytics'),
            Tab(icon: const AppSvgIcon('compare', size: 17), text: isAr ? 'المقارنة' : 'Compare'),
          ],
        ),
      ),
      body: LiquidGlassBackdrop(
        enabled: isGlass,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildEnginesTab(context, isAr),
            _buildRadarTab(context, isAr),
            _buildAnalyticsTab(context, isAr),
            _buildCompareTab(context, isAr),
          ],
        ),
      ),
    );
  }

  Widget _buildEnginesTab(BuildContext context, bool isAr) {
    final Map<String, List<dynamic>> groups = {};
    for (final g in widget.allGames) {
      final eng = (g.engine?.toString().isNotEmpty == true ? g.engine : g.type).toString();
      groups.putIfAbsent(eng, () => []).add(g);
    }
    final sorted = groups.entries.toList()..sort((a, b) => b.value.length.compareTo(a.value.length));
    final primary = Theme.of(context).colorScheme.primary;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sorted.length,
      itemBuilder: (context, idx) {
        final entry = sorted[idx];
        final list = entry.value;
        final apkCount = list.where((x) => x.downloadStatus != 'source_only').length;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LiquidGlassCapsule(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppSvgIcon('memory', size: 18, color: primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${list.length} ${isAr ? "بورت" : "ports"} • $apkCount APK',
                        style: TextStyle(color: primary, fontWeight: FontWeight.w800, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 78,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: list.take(12).length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final g = list[i];
                      return GestureDetector(
                        onTap: () => widget.onOpenDetail(g),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedBoxartImage(
                            url: g.cover.toString(),
                            gameId: g.id.toString(),
                            width: 56,
                            height: 78,
                            fallbackBuilder: () => Container(
                              width: 56,
                              height: 78,
                              color: Colors.black26,
                              child: const Center(child: AppSvgIcon('gamepad', size: 18)),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRadarTab(BuildContext context, bool isAr) {
    final sorted = [...widget.allGames]
      ..sort((a, b) => b.updatedAt.toString().compareTo(a.updatedAt.toString()));
    final top60 = sorted.take(60).toList();
    final primary = Theme.of(context).colorScheme.primary;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: top60.length,
      itemBuilder: (context, idx) {
        final g = top60[idx];
        final isReady = g.downloadStatus != 'source_only';
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => widget.onOpenDetail(g),
            child: LiquidGlassCapsule(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedBoxartImage(
                      url: g.cover.toString(),
                      gameId: g.id.toString(),
                      width: 48,
                      height: 66,
                      fallbackBuilder: () => Container(width: 48, height: 66, color: Colors.black26),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              g.version.toString(),
                              style: TextStyle(color: primary, fontWeight: FontWeight.w800, fontSize: 11.5),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              g.updatedAt.toString(),
                              style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: (isReady ? const Color(0xFF10B981) : Colors.grey).withOpacity(0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isReady ? 'APK${g.apkSizeMb > 0 ? " ${g.apkSizeMb}M" : ""}' : 'Source',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isReady ? const Color(0xFF10B981) : Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(g.name.toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        Text(
                          '${g.originFormatted} • ${g.engine}',
                          style: TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor),
                        ),
                      ],
                    ),
                  ),
                  const AppSvgIcon('chevron_right', size: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsTab(BuildContext context, bool isAr) {
    final total = widget.allGames.isEmpty ? 1 : widget.allGames.length;
    final apkReady = widget.allGames.where((g) => g.downloadStatus != 'source_only').length;
    final playable = widget.allGames.where((g) => g.isPlayable == true).length;
    final byOrigin = <String, int>{};
    for (final g in widget.allGames) {
      final k = g.origin.toString().toUpperCase();
      byOrigin[k] = (byOrigin[k] ?? 0) + 1;
    }
    final topOrigins = byOrigin.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top8 = topOrigins.take(8).toList();
    final maxCnt = top8.isEmpty ? 1 : top8.first.value;

    final primary = Theme.of(context).colorScheme.primary;
    final textHex = Theme.of(context).brightness == Brightness.light ? '#0B1528' : '#F4F8FC';
    final barHex = Theme.of(context).brightness == Brightness.light ? '#0066FF' : '#34F2E8';

    final sb = StringBuffer('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 360 ${top8.length * 30 + 10}">');
    for (int i = 0; i < top8.length; i++) {
      final y = i * 30 + 6;
      final bw = ((top8[i].value / maxCnt) * 190).round().clamp(10, 190);
      sb.write('<text x="4" y="${y + 13}" fill="$textHex" font-size="11" font-weight="bold">${top8[i].key}</text>');
      sb.write('<rect x="86" y="$y" width="195" height="15" rx="7" fill="#94A3B8" fill-opacity="0.22"/>');
      sb.write('<rect x="86" y="$y" width="$bw" height="15" rx="7" fill="$barHex"/>');
      sb.write('<text x="292" y="${y + 13}" fill="$textHex" font-size="11" font-weight="bold">${top8[i].value}</text>');
    }
    sb.write('</svg>');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.9,
          children: [
            _kpiTile(isAr ? 'إجمالي البورتات' : 'Verified Ports', '$total', '$apkReady APK Ready', primary),
            _kpiTile(isAr ? 'جاهزة للعب' : 'Playable Now', '$playable', '${((playable / total) * 100).round()}% Ready', const Color(0xFF10B981)),
            _kpiTile(isAr ? 'المحاكيات' : 'Emulators & GPU', '${widget.emulatorsCount}', 'Pure SVG Icons', Colors.amber),
            _kpiTile(isAr ? 'مكتبتك' : 'Your Library', '${widget.installedIds.length + widget.bookmarkedIds.length}', '${widget.installedIds.length} Installed', primary),
          ],
        ),
        const SizedBox(height: 14),
        LiquidGlassCapsule(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppSvgIcon('chart', size: 18, color: primary),
                  const SizedBox(width: 8),
                  Text(
                    isAr ? 'توزيع البورتات حسب المنصة (SVG Chart)' : 'Top Console & PC Origins (Pure SVG Chart)',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SvgPicture.string(sb.toString(), width: double.infinity, height: top8.length * 30.0 + 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpiTile(String label, String val, String sub, Color accent) {
    return LiquidGlassCapsule(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: accent)),
          Text(sub, style: const TextStyle(fontSize: 10.5)),
        ],
      ),
    );
  }

  Widget _buildCompareTab(BuildContext context, bool isAr) {
    return AnimatedBuilder(
      animation: CompanionStore.instance,
      builder: (context, _) {
        final ids = CompanionStore.instance.compareIds;
        final games = ids
            .map((id) {
              try {
                return widget.allGames.firstWhere((g) => g.id == id);
              } catch (_) {
                return null;
              }
            })
            .whereType<dynamic>()
            .toList();

        if (games.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppSvgIcon('compare', size: 42),
                  const SizedBox(height: 12),
                  Text(
                    isAr ? 'لم تختر ألعاباً للمقارنة بعد' : 'No Ports Selected for Comparison',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isAr
                        ? 'افتح أي لعبة واضغط على زر "مقارنة" لإضافة ما يصل إلى 4 ألعاب جنباً إلى جنب.'
                        : 'Open any game detail page and tap "Compare" to compare up to 4 ports side-by-side.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        final hw = DeviceHardwareInfo.current;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${games.length}/4 ${isAr ? "بورتات قيد المقارنة" : "Ports Selected"}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                TextButton.icon(
                  onPressed: CompanionStore.instance.clearCompare,
                  icon: const AppSvgIcon('trash', size: 15),
                  label: Text(isAr ? 'مسح الكل' : 'Clear'),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text(isAr ? 'المعيار' : 'Spec')),
                  ...games.map((g) => DataColumn(label: Text(g.name.toString(), style: const TextStyle(fontWeight: FontWeight.w800)))),
                ],
                rows: [
                  DataRow(cells: [const DataCell(Text('System')), ...games.map((g) => DataCell(Text(g.originFormatted.toString())))]),
                  DataRow(cells: [const DataCell(Text('Engine')), ...games.map((g) => DataCell(Text(g.engine.toString())))]),
                  DataRow(cells: [const DataCell(Text('Download')), ...games.map((g) => DataCell(Text(g.downloadStatus == 'source_only' ? 'Source Only' : 'APK Ready')))]),
                  DataRow(cells: [const DataCell(Text('APK Size')), ...games.map((g) => DataCell(Text(g.apkSizeMb > 0 ? '${g.apkSizeMb} MB' : 'Varies')))]),
                  DataRow(cells: [const DataCell(Text('Target FPS')), ...games.map((g) => DataCell(Text('${g.fpsTarget} FPS')))]),
                  DataRow(cells: [const DataCell(Text('Est. Perf')), ...games.map((g) => DataCell(Text(hw.estimatePerformance(g.origin.toString(), isAr))))]),
                  DataRow(cells: [const DataCell(Text('Turnip')), ...games.map((g) => DataCell(Text(g.turnipRecommended ? 'Recommended' : 'Standard')))]),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
