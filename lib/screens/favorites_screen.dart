import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' as share;
import 'collage_screen.dart';
import '../services/storage_service.dart';
import '../widgets/quote_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  int _version = 0;

  void _refresh() => setState(() => _version++);

  Future<void> _exportFavorites() async {
    final favs = StorageService.instance.getFavorites().toList()..sort();
    if (favs.isEmpty) return;
    final buffer = StringBuffer();
    buffer.writeln('My Favorite Quotes');
    buffer.writeln('=' * 50);
    buffer.writeln();
    for (int i = 0; i < favs.length; i++) {
      final q = StorageService.instance.quoteByIndex(favs[i]);
      buffer.writeln('${i + 1}. "${q.text}"');
      buffer.writeln('   — ${q.author}');
      buffer.writeln();
    }
    buffer.writeln('=' * 50);
    buffer.writeln('Exported from Lumina');
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/my_favorite_quotes.txt');
    await file.writeAsString(buffer.toString());
    final xFile = XFile(file.path);
    await share.Share.shareXFiles([xFile], text: 'My Favorite Quotes');
  }

  @override
  void initState() {
    super.initState();
    StorageService.favoritesNotifier.addListener(_refresh);
  }

  @override
  void dispose() {
    StorageService.favoritesNotifier.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final favs = StorageService.instance.getFavorites().toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites (${favs.length})'),
        centerTitle: true,
        actions: [
          if (favs.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.file_upload_outlined),
              tooltip: 'Export favorites',
              onPressed: _exportFavorites,
            ),
            IconButton(
              icon: const Icon(Icons.photo_library_outlined),
              tooltip: 'Create collage',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CollageScreen())),
            ),
          ],
        ],
      ),
      body: favs.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: primary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('No favorites yet', style: TextStyle(fontSize: 18, color: Colors.grey[500])),
                  const SizedBox(height: 8),
                  Text('Tap the heart on any quote to save it', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              itemBuilder: (context, index) {
                final quoteIndex = favs[index];
                final quote = StorageService.instance.quoteByIndex(quoteIndex);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Dismissible(
                    key: ValueKey(quoteIndex),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white, size: 28),
                    ),
                    onDismissed: (_) async {
                      final storage = StorageService.instance;
                      final favs = storage.getFavorites();
                      favs.remove(quoteIndex);
                      await storage.toggleFavorite(quoteIndex);
                      _refresh();
                    },
                    child: QuoteCard(
                      quote: quote,
                      index: quoteIndex,
                      onFavoriteChanged: _refresh,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
