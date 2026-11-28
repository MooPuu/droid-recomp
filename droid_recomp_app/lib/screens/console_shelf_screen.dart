import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/cached_boxart.dart';
import '../widgets/svg_icons.dart';

/// Dedicated D-Pad / Gamepad Handheld Console Shelf Mode for Odin 2, Retroid Pocket 5, Razer Edge, and TVs.
/// 100% Pure SVG icons & bundled offline boxart loading.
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
    const cyan = Color(0xFF34F2E8);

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
          backgroundColor: const Color(0xFF070C16),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const AppSvgIcon('arrow_back', color: Colors.white, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                const AppSvgIcon('gamepad', color: cyan, size: 22),
                const SizedBox(width: 8),
                Text(
                  isAr ? 'وضع المنصة المحمولة (Console UI)' : 'Handheld Console Mode',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Colors.white),
                ),
              ],
            ),
            actions: [
              FilterChip(
                label: Text(isAr ? 'المثبتة فقط' : 'Installed Only', style: const TextStyle(fontSize: 11)),
                selected: _installedOnly,
                selectedColor: cyan.withOpacity(0.22),
                onSelected: (v) => setState(() {
                  _installedOnly = v;
                  _selectedIndex = 0;
                }),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (current != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(12)),
                                  child: Text(
                                    current.originFormatted.toString(),
                                    style: const TextStyle(color: Color(0xFF070C16), fontWeight: FontWeight.w900, fontSize: 11),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${current.version} • ${current.engine}',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              current.name.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (isAr && current.blurbAr.toString().isNotEmpty ? current.blurbAr : current.blurb).toString(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cyan,
                          foregroundColor: const Color(0xFF070C16),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        ),
                        onPressed: () => _activateCurrent(launchIfInstalled: true),
                        icon: AppSvgIcon(
                          widget.installedIds.contains(current.id) ? 'play' : 'external',
                          size: 16,
                          color: const Color(0xFF070C16),
                        ),
                        label: Text(
                          widget.installedIds.contains(current.id)
                              ? (isAr ? 'تشغيل' : 'LAUNCH')
                              : (isAr ? 'التفاصيل' : 'DETAILS'),
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                        duration: const Duration(milliseconds: 160),
                        width: focused ? 156 : 140,
                        margin: const EdgeInsets.only(right: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: focused ? cyan : Colors.white12, width: focused ? 3 : 1),
                          boxShadow: focused
                              ? [BoxShadow(color: cyan.withOpacity(0.35), blurRadius: 18, spreadRadius: 1)]
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CachedBoxartImage(
                                url: g.cover.toString(),
                                gameId: g.id.toString(),
                                fit: BoxFit.cover,
                                fallbackBuilder: () => Container(
                                  color: const Color(0xFF0E172A),
                                  child: const Center(child: AppSvgIcon('gamepad', color: Colors.white38, size: 34)),
                                ),
                              ),
                              if (widget.installedIds.contains(g.id))
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const AppSvgIcon('play', size: 12, color: Colors.black),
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

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFF0B1220),
                  border: Border(top: BorderSide(color: Colors.white12)),
                ),
                child: Wrap(
                  spacing: 18,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _hudHint('D-Pad', isAr ? 'تصفح الألعاب' : 'Navigate Shelf'),
                    _hudHint('A', isAr ? 'فتح التفاصيل' : 'Open Details'),
                    _hudHint('X', isAr ? 'تشغيل فوري' : 'Quick Launch'),
                    _hudHint('Y', isAr ? 'فلتر المثبتة' : 'Toggle Installed'),
                    _hudHint('B', isAr ? 'رجوع' : 'Exit Console UI'),
                  ],
                ),
              ),
            ],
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
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF34F2E8).withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFF34F2E8).withOpacity(0.4)),
          ),
          child: Text(key, style: const TextStyle(color: Color(0xFF34F2E8), fontSize: 11, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
      ],
    );
  }
}
