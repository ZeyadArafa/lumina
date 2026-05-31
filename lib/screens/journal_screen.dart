import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  int _version = 0;
  void _refresh() => setState(() => _version++);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = StorageService.instance.getJournalEntries();

    return Scaffold(
      appBar: AppBar(
        title: Text('My Journal (${entries.length})'),
        centerTitle: true,
      ),
      body: entries.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_stories, size: 64, color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('No journal entries yet', style: TextStyle(fontSize: 18, color: Colors.grey[500])),
                  const SizedBox(height: 8),
                  Text('Reflect on a quote to save your thoughts', style: TextStyle(fontSize: 14, color: Colors.grey[400])),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Dismissible(
                  key: ValueKey('journal_$index'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.delete, color: Colors.white, size: 28),
                  ),
                  onDismissed: (_) async {
                    await StorageService.instance.deleteJournalEntry(index);
                    _refresh();
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.format_quote, size: 16, color: theme.colorScheme.primary.withValues(alpha: 0.5)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text('"${entry['quoteText']}"', style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text('— ${entry['quoteAuthor']}', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.4))),
                          ),
                          const Divider(height: 20),
                          Text(entry['text'] as String, style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface)),
                          const SizedBox(height: 8),
                          Text(entry['date'] as String, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
