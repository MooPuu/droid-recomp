import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/cached_boxart.dart';
import '../widgets/svg_icons.dart';

/// Handheld Console Shelf Mode — Styled exclusively with ExodeUI Liquid Glass UI Kit.
class ConsoleShelfScreen extends StatefulWidget {
  final List<dynamic> allGames;
  final Set<String> installedIds;
  final bool isAr;
  final void Function(dynamic game) onOpenDetail;
  final void Function(dynamic game) onLaunchGame;

  const ConsoleShelfScreen({
    super.key,
    required this.allGames,
    required this.installedIds,
    required this.isAr,
    required this.onOpenDetail,
    required this.onLaunchGame,
  });

  @override
  State<ConsoleShelfScreen> createState() => _ConsoleShelfScreenState();
}

class _ConsoleShelfScreenState extends State<ConsoleShelfScreen> {
  int _selectedIndex = 0;
  bool _installedOnly = false;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _rootFocus = FocusNode();

  List<dynamic> get _items {
    if (_installedOnly) {
      final inst = widget.allGames.where((g) => widget.installedIds.contains(g.id)).toList();
      if (inst.isNotEmpty) return inst;
    }
    return widget.allGames.take(80).toList();
  }

  void _moveSelection(int delta) {
    final list = _items;
    if (list.isEmpty) return;
    setState(() {
      _selectedIndex = (_selectedIndex + delta).clamp(0, list.length - 1);
    });
    _scrollController.animateTo(
      (_selectedIndex * 162.0 - 120.0).clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _activateCurrent({bool launchIfInstalled = false}) {
    final list = _items;
    if (list.isEmpty) return;
    final game = list[_selectedIndex.clamp(0, list.length - 1)];
    if (launchIfInstalled && widget.installedIds.contains(game.id)) {
      widget.onLaunchGame(game);
    } else {
      widget.onOpenDetail(game);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _rootFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _items;
    final current = list.isNotEmpty ? list[_selectedIndex.clamp(0, list.length - 1)] : null;
    final isAr = widget.isAr;
    final accent = Theme.of(context).colorScheme.primary;
    final ink = Theme.of(context).colorScheme.onSurface;
    final muted = Theme.of(context).brightness == Brightness.light ? const Color(0xFF42526B) : const Color(0xFF94A3B8);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _moveSelection(isAr ? -1 : 1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _moveSelection(isAr ? 1 : -1),
        const SingleActivator(LogicalKeyboardKey.select): () => _activateCurrent(),
        const SingleActivator(LogicalKeyboardKey.enter): () => _activateCurrent(),
        const SingleActivator(LogicalKeyboardKey.gameButtonA): () => _activateCurrent(),
        const SingleActivator(LogicalKeyboardKey.gameButtonX): () => _activateCurrent(launchIfInstalled: true),
        const SingleActivator(LogicalKeyboardKey.gameButtonY): () => setState(() {
              _installedOnly = !_installedOnly;
              _selectedIndex = 0;
            }),
        const SingleActivator(LogicalKeyboardKey.gameButtonB): () => Navigator.of(context).maybePop(),
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).maybePop(),
      },
      child: Focus(
        focusNode: _rootFocus,
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            leading: IconButton(
              icon: AppSvgIcon('arrow_back', color: ink, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                AppSvgIcon('gamepad', color: accent, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isAr ? 'وضع المنصة المحمولة' : 'Handheld Console Mode',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: ink),
                  ),
                ),
              ],
            ),
            actions: [
              FilterChip(
                label: Text(isAr ? 'المثبتة فقط' : 'Installed Only', style: const TextStyle(fontSize: 11)),
                selected: _installedOnly,
                selectedColor: accent.withOpacity(0.18),
                onSelected: (v) => setState(() {
                  _installedOnly = v;
                  _selectedIndex = 0;
                }),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: LiquidGlassBackdrop(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (current != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: LiquidGlassCapsule(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                      decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(999)),
                                      child: Text(
                                        current.originFormatted.toString(),
                                        textDirection: TextDirection.ltr,
                                        style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.w900, fontSize: 10.5),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${current.version} • ${current.engine}',
                                        textDirection: TextDirection.ltr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: muted, fontSize: 11.5, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  current.name.toString(),
                                  textDirection: TextDirection.ltr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  (isAr && current.blurbAr.toString().isNotEmpty ? current.blurbAr : current.blurb).toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                            onPressed: () => _activateCurrent(launchIfInstalled: true),
                            icon: AppSvgIcon(
                              widget.installedIds.contains(current.id) ? 'play' : 'external',
                              size: 15,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                            label: Text(
                              widget.installedIds.contains(current.id)
                                  ? (isAr ? 'تشغيل' : 'LAUNCH')
                                  : (isAr ? 'التفاصيل' : 'DETAILS'),
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final shelfHeight = constraints.maxHeight.clamp(150.0, 248.0);
                      final baseW = shelfHeight * 0.67;
                      return Center(
                        child: SizedBox(
                          height: shelfHeight,
                          child: ListView.builder(
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            itemCount: list.length,
                            itemBuilder: (context, idx) {
                              final g = list[idx];
                              final focused = idx == _selectedIndex;
                              return GestureDetector(
                                onTap: () {
                                  setState(() => _selectedIndex = idx);
                                  _activateCurrent();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: focused ? baseW * 1.07 : baseW,
                                  margin: const EdgeInsets.symmetric(horizontal: 6),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: focused ? accent : Colors.white.withOpacity(0.35), width: focused ? 3.0 : 1.2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: focused ? accent.withOpacity(0.35) : Colors.black.withOpacity(0.22),
                                        blurRadius: focused ? 20 : 10,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        CachedBoxartImage(
                                          url: g.cover.toString(),
                                          gameId: g.id.toString(),
                                          fit: BoxFit.cover,
                                          fallbackBuilder: () => Container(
                                            color: Theme.of(context).cardColor,
                                            child: Center(child: AppSvgIcon('gamepad', color: ink, size: 32)),
                                          ),
                                        ),
                                if (widget.installedIds.contains(g.id))
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0D9F58),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const AppSvgIcon('play', size: 12, color: Colors.white),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: LiquidGlassCapsule(
                    borderRadius: 999,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        _hudHint('D-Pad', isAr ? 'تصفح' : 'Navigate'),
                        _hudHint('A', isAr ? 'التفاصيل' : 'Details'),
                        _hudHint('X', isAr ? 'تشغيل' : 'Launch'),
                        _hudHint('Y', isAr ? 'المثبتة' : 'Installed'),
                        _hudHint('B', isAr ? 'رجوع' : 'Back'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _hudHint(String key, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white),
          ),
          child: Text(key, style: const TextStyle(color: Color(0xFF007AFF), fontSize: 11, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Color(0xFF0B1320), fontSize: 11.5, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
