import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/utils/sensor_ranges.dart';

class SensorPickerField extends StatelessWidget {
  const SensorPickerField({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.available,
  });

  final String selected;
  final List<String> available;
  final ValueChanged<String?> onChanged;

  String _groupFor(String key) {
    if (key.startsWith('air_')) return 'Air';
    if (key.startsWith('water_')) return 'Water';
    return 'Other';
  }

  String _displayFor(String key) => SensorRanges.nameFor(key);

  String _iconFor(String key) => SensorRanges.iconFor(key);

  String _chipFor(String key) {
    return '${_groupFor(key)} · ${_displayFor(key)}';
  }

  @override
  Widget build(BuildContext context) {
    final label = _chipFor(selected);
    final icon = _iconFor(selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sensor', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                Image.asset(icon, width: 24, height: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.expand_more),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      isDismissible: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder:
          (_) => _GroupedSheet(
            options: available,
            selected: selected,
            groupFor: _groupFor,
            displayFor: _displayFor,
            iconFor: _iconFor,
          ),
    );

    if (picked != null) onChanged(picked);
  }
}

/// Bottom-sheet with section headers: Air / Water / Other
class _GroupedSheet extends StatelessWidget {
  const _GroupedSheet({
    required this.options,
    required this.selected,
    required this.groupFor,
    required this.displayFor,
    required this.iconFor,
  });

  final List<String> options;
  final String selected;
  final String Function(String) groupFor;
  final String Function(String) displayFor;
  final String Function(String) iconFor;

  @override
  Widget build(BuildContext context) {
    // group & sort
    final Map<String, List<String>> grouped = {
      'Air': <String>[],
      'Water': <String>[],
      'Other': <String>[],
    };
    for (final k in options) {
      grouped[groupFor(k)]!.add(k);
    }
    for (final list in grouped.values) {
      list.sort((a, b) => displayFor(a).compareTo(displayFor(b)));
    }

    // build flat entries list
    final entries = <_Entry>[];
    void addSection(String title) {
      final items = grouped[title]!;
      if (items.isEmpty) return;
      entries.add(_Entry.header(title));
      entries.addAll(items.map(_Entry.item));
    }

    addSection('Air');
    addSection('Water');
    addSection('Other');

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── grab handle ───────────────────────────────────────────────
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ),
          ),

          // ── draggable, scrollable content ─────────────────────────────
          Flexible(
            child: DraggableScrollableSheet(
              // Starts around half height
              initialChildSize: 0.55,
              minChildSize: 0.35,
              maxChildSize: 0.90,
              expand: false,
              builder: (context, scrollController) {
                return ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final e = entries[i];
                    return switch (e.type) {
                      _EntryType.header => _SectionHeader(title: e.value!),
                      _EntryType.item => _SensorTile(
                        key: ValueKey(e.value),
                        sensorKey: e.value!,
                        selected: selected,
                        displayFor: displayFor,
                        iconFor: iconFor,
                      ),
                    };
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

enum _EntryType { header, item }

class _Entry {
  final _EntryType type;
  final String? value;
  const _Entry._(this.type, this.value);
  factory _Entry.header(String title) => _Entry._(_EntryType.header, title);
  factory _Entry.item(String key) => _Entry._(_EntryType.item, key);
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.black54,
          fontWeight: FontWeight.w700,
          letterSpacing: .8,
        ),
      ),
    );
  }
}

class _SensorTile extends StatelessWidget {
  const _SensorTile({
    super.key,
    required this.sensorKey,
    required this.selected,
    required this.displayFor,
    required this.iconFor,
  });

  final String sensorKey;
  final String selected;
  final String Function(String) displayFor;
  final String Function(String) iconFor;

  @override
  Widget build(BuildContext context) {
    final icon = iconFor(sensorKey);
    final name = displayFor(sensorKey);
    final chosen = sensorKey == selected;

    return ListTile(
      leading: Image.asset(icon, width: 28, height: 28),
      title: Text(name),
      trailing:
          chosen ? const Icon(Icons.check_circle, color: Colors.green) : null,
      onTap: () => Navigator.pop(context, sensorKey),
    );
  }
}
