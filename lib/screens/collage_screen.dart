import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' as share;
import '../data/quotes.dart';
import '../models/quote.dart';
import '../services/storage_service.dart';

class CollageScreen extends StatefulWidget {
  const CollageScreen({super.key});

  @override
  State<CollageScreen> createState() => _CollageScreenState();
}

class _CollageScreenState extends State<CollageScreen> {
  final Set<int> _selected = {};
  bool generating = false;

  List<Quote> get _quotes => StorageService.instance.getFavoriteQuotes();
  List<int> get _indices => StorageService.instance.getFavorites().toList()..sort();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final quotes = _quotes;

    return Scaffold(
      appBar: AppBar(
        title: Text('Create Collage (${_selected.length})'),
        centerTitle: true,
        actions: [
          if (_selected.length >= 2)
            TextButton.icon(
              onPressed: _selected.length >= 2 && !generating ? _previewAndShare : null,
              icon: generating
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.share, size: 18),
              label: Text(generating ? '' : 'Share'),
            ),
        ],
      ),
      body: quotes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.photo_library, size: 64, color: primary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('No favorites yet', style: TextStyle(fontSize: 18, color: Colors.grey[500])),
                  const SizedBox(height: 8),
                  Text('Save some quotes first to create a collage', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: quotes.length,
              itemBuilder: (context, index) {
                final q = quotes[index];
                final actualIndex = _indices[index];
                final selected = _selected.contains(actualIndex);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (selected) {
                      _selected.remove(actualIndex);
                    } else {
                      _selected.add(actualIndex);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: selected ? primary.withValues(alpha: 0.08) : theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? primary : theme.dividerColor.withValues(alpha: 0.2),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              '"${q.text}"',
                              textAlign: TextAlign.center,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                color: selected ? primary : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('— ${q.author}', style: TextStyle(fontSize: 9, color: Colors.grey[500])),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _previewAndShare() async {
    final sorted = _selected.toList()..sort();
    final selectedQuotes = sorted.map((i) => motivationalQuotes[i]).toList();
    if (!mounted) return;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _CollagePreviewPage(quotes: selectedQuotes)),
    );
    if (result == true && mounted) setState(() => _selected.clear());
  }
}

class _CollagePreviewPage extends StatelessWidget {
  final List<Quote> quotes;
  const _CollagePreviewPage({required this.quotes});

  @override
  Widget build(BuildContext context) {
    final previewKey = GlobalKey();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Collage Preview'),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: () => _captureAndShare(context, previewKey),
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Share'),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: RepaintBoundary(
            key: previewKey,
            child: Container(
              width: 360,
              constraints: const BoxConstraints(maxHeight: 600),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.amber.shade400, size: 20),
                      const SizedBox(width: 8),
                      Text('MOTIVATIONAL QUOTES', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10, letterSpacing: 2)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...quotes.map((q) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('"${q.text}"', style: const TextStyle(color: Colors.white, fontSize: 14, fontStyle: FontStyle.italic, height: 1.5)),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text('— ${q.author}', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
                        ),
                      ],
                    ),
                  )),
                  const SizedBox(height: 8),
                  Center(
                    child: Text('Created with ❤', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 9)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _captureAndShare(BuildContext context, GlobalKey key) async {
    try {
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/quote_collage.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await share.Share.shareXFiles([share.XFile(file.path)], text: 'My Favorite Quotes');
      if (context.mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to generate collage')));
      }
    }
  }
}
