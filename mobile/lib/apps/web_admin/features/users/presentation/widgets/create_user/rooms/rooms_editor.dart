import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/rooms/add_room_card.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/rooms/room_card.dart';

class RoomsEditor extends StatefulWidget {
  final List<Map<String, String>> initial;
  final void Function(List<Map<String, String>> rooms) onChanged;
  const RoomsEditor({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  @override
  State<RoomsEditor> createState() => _RoomsEditorState();
}

class _RoomsEditorState extends State<RoomsEditor>
    with TickerProviderStateMixin {
  final List<_RoomItem> _items = [];

  @override
  void initState() {
    super.initState();
    for (final m in widget.initial) {
      _items.add(
        _RoomItem(
          controller: TextEditingController(text: (m['name'] ?? '').trim()),
          mode: (m['mode'] ?? 'manual').trim(),
          key: UniqueKey(),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final it in _items) {
      it.controller.dispose();
    }
    super.dispose();
  }

  void _emit() {
    widget.onChanged(
      _items
          .map((e) => {'name': e.controller.text.trim(), 'mode': e.mode})
          .toList(),
    );
  }

  void _add() {
    setState(() {
      _items.add(
        _RoomItem(
          controller: TextEditingController(),
          mode: 'manual',
          key: UniqueKey(),
        ),
      );
    });
    // Don’t emit yet; emit when user types/chooses mode
  }

  void _removeAt(int index) {
    final item = _items.removeAt(index);
    item.controller.dispose();
    setState(() {});
    _emit();
  }

  void _moveUp(int index) {
    if (index == 0) return;
    final item = _items.removeAt(index);
    _items.insert(index - 1, item);
    setState(() {});
    _emit();
  }

  void _moveDown(int index) {
    if (index >= _items.length - 1) return;
    final item = _items.removeAt(index);
    _items.insert(index + 1, item);
    setState(() {});
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canAddMore = true; // hook for quotas later
    final width = MediaQuery.sizeOf(context).width;
    final twoCols = width >= 980; // responsive: >980px → 2 columns
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with instructions
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary.withValues(alpha: 0.08),
                scheme.primary.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.primary.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.primary.withValues(alpha: 0.8)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.home_work_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configure Rooms',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add rooms and set their operating modes. Each room can run in manual or autopilot mode.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final itemWidth =
                  twoCols
                      ? (constraints.maxWidth - 16) / 2
                      : constraints.maxWidth;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (var i = 0; i < _items.length; i++)
                    SizedBox(
                      key: _items[i].key,
                      width: itemWidth,
                      child: RoomCard(
                        index: i,
                        controller: _items[i].controller,
                        mode: _items[i].mode,
                        onModeChanged: (m) {
                          setState(() => _items[i].mode = m);
                          _emit();
                        },
                        onChanged: () => _emit(),
                        onDelete: () => _removeAt(i),
                        onMoveUp: () => _moveUp(i),
                        onMoveDown: () => _moveDown(i),
                        isFirst: i == 0,
                        isLast: i == _items.length - 1,
                      ),
                    ),
                  // Add card
                  if (canAddMore)
                    SizedBox(width: itemWidth, child: AddRoomCard(onTap: _add)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RoomItem {
  final TextEditingController controller;
  String mode;
  final Key key;

  _RoomItem({required this.controller, required this.mode, required this.key});
}
