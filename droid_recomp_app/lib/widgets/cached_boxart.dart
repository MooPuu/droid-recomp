import 'dart:io';
import 'package:flutter/material.dart';

/// Disk-backed cached network boxart image widget (zero external plugin bloat, 100% offline-ready).
class CachedBoxartImage extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function() fallbackBuilder;

  const CachedBoxartImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    required this.fallbackBuilder,
  });

  @override
  State<CachedBoxartImage> createState() => _CachedBoxartImageState();
}

class _CachedBoxartImageState extends State<CachedBoxartImage> {
  File? _cachedFile;
  bool _failed = false;

  static Directory get _cacheDir => Directory('${Directory.systemTemp.path}/droidrecomp_img_cache');

  static String _hashUrl(String s) {
    int h = 0x811c9dc5;
    for (int i = 0; i < s.length; i++) {
      h ^= s.codeUnitAt(i);
      h = (h * 0x01000193) & 0x7fffffff;
    }
    return 'img_${h.toRadixString(16)}_${s.length}.bin';
  }

  @override
  void initState() {
    super.initState();
    _loadOrFetch();
  }

  @override
  void didUpdateWidget(covariant CachedBoxartImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _cachedFile = null;
      _failed = false;
      _loadOrFetch();
    }
  }

  Future<void> _loadOrFetch() async {
    final u = widget.url.trim();
    if (u.isEmpty || !u.startsWith('http')) {
      if (mounted) setState(() => _failed = true);
      return;
    }
    try {
      final dir = _cacheDir;
      if (!await dir.exists()) await dir.create(recursive: true);
      final f = File('${dir.path}/${_hashUrl(u)}');
      if (await f.exists() && await f.length() > 64) {
        if (mounted) setState(() => _cachedFile = f);
        return;
      }

      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      try {
        final req = await client.getUrl(Uri.parse(u));
        req.headers.set('User-Agent', 'Mozilla/5.0 (Linux; Android 14)');
        final res = await req.close().timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final bytes = await res.fold<List<int>>(<int>[], (acc, chunk) => acc..addAll(chunk));
          if (bytes.length > 64) {
            await f.writeAsBytes(bytes, flush: true);
            if (mounted) setState(() => _cachedFile = f);
            return;
          }
        }
      } finally {
        client.close();
      }
    } catch (_) {}
    if (mounted) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_cachedFile != null) {
      return Image.file(
        _cachedFile!,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: (_, __, ___) => widget.fallbackBuilder(),
      );
    }
    if (_failed) {
      return widget.fallbackBuilder();
    }
    return Image.network(
      widget.url,
      headers: const {'User-Agent': 'Mozilla/5.0 (Linux; Android 14)'},
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (_, __, ___) => widget.fallbackBuilder(),
    );
  }
}
