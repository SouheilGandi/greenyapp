import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_event.dart';

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.roomId,
    required this.action,
    required this.readOnly,
  });

  final String roomId;
  final ActionItem action;
  final bool readOnly;

  static const _icons = <String, String>{
    'waterflow': 'assets/icons/water.png',
    'nutrientA': 'assets/icons/nutrient-a.png',
    'nutrientB': 'assets/icons/nutrient-b.png',
    'phDown': 'assets/icons/ph.png',
  };

  String _label(String k) => switch (k) {
    'waterflow' => 'Water flow',
    'nutrientA' => 'Nutrient A',
    'nutrientB' => 'Nutrient B',
    'phDown' => 'pH Down',
    _ => k.toUpperCase(),
  };

  @override
  Widget build(BuildContext context) {
    final iconPath = _icons[action.name];

    return Card(
      elevation: 1.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            if (iconPath != null)
              Image.asset(iconPath, width: 28)
            else
              const Icon(Icons.extension, size: 28),
            const SizedBox(width: 16),
            Expanded(child: Text(_label(action.name))),
            Switch(
              value: action.state,
              onChanged:
                  readOnly
                      ? null
                      : (v) {
                        HapticFeedback.selectionClick();
                        context.read<ActionBloc>().add(
                          ToggleAction(
                            roomId: roomId,
                            name: action.name,
                            state: v,
                          ),
                        );
                      },
            ),
          ],
        ),
      ),
    );
  }
}
