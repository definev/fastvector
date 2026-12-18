import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import '../models/sample_catalog.dart';

Future<void> showCreditsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Credits', style: heading)),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              for (final source in SampleSource.values)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 12),
                  title: Text(source.shortAuthor, style: label),
                  subtitle: Text(source.license, style: note),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(source.author, style: label),
                    Text(source.notes, style: note),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(source.url, style: note),
                        ),
                        IconButton(
                          tooltip: 'Copy source URL',
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: source.url),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('URL copied')),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              TextButton(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: 'FastLottie',
                ),
                child: const Text('Software & font licenses'),
              ),
            ],
          ),
        ),
      ),
    );
