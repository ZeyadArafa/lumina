import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart' as share;
import '../data/categories.dart';
import '../models/quote.dart';
import '../services/storage_service.dart';

class QuoteCard extends StatelessWidget {
  final Quote quote;
  final int index;
  final VoidCallback? onFavoriteChanged;

  const QuoteCard({
    super.key,
    required this.quote,
    required this.index,
    this.onFavoriteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final cat = categoryById(quote.category);
    final isFav = StorageService.instance.isFavorite(index);

    return Card(
      elevation: 8,
      shadowColor: primary.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 6, color: cat.color),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: cat.color.withValues(alpha: 0.12),
                      child: Icon(quote.icon, size: 24, color: cat.color),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: cat.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(cat.icon, size: 11, color: cat.color),
                          const SizedBox(width: 3),
                          Text(cat.name, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: cat.color)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    quote.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person, size: 14, color: primary.withValues(alpha: 0.6)),
                      const SizedBox(width: 4),
                      Text(quote.author, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
                const SizedBox(height: 6),
                OverflowBar(
                  spacing: 2,
                  alignment: MainAxisAlignment.center,
                  children: [
                    _ActionButton(
                      icon: isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      label: isFav ? 'Saved' : 'Save',
                      onTap: () async {
                        await StorageService.instance.toggleFavorite(index);
                        onFavoriteChanged?.call();
                      },
                    ),
                    _ActionButton(
                      icon: Icons.copy,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      label: 'Copy',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: '${quote.text} — ${quote.author}'));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Quote copied!'),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                    ),
                    _ActionButton(
                      icon: Icons.share,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      label: 'Share',
                      onTap: () {
                        share.Share.share('"${quote.text}" — ${quote.author}');
                      },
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
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 2),
          Text(label, style: TextStyle(fontSize: 10.5, color: color)),
        ],
      ),
    );
  }
}
