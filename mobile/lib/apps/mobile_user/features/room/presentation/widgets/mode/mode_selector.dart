import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/mode/mode_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/monitoring/monitoring_bloc.dart'; // <-- Add this import if not already

class ModeSelector extends StatelessWidget {
  const ModeSelector({super.key, required this.room});
  final Room room;

  @override
  Widget build(BuildContext context) {
    final isAuto = room.mode == 'autopilot';
    final ModeBloc bloc = context.read<ModeBloc>();

    Widget pill(String txt, bool selected, VoidCallback? onTap) => Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 46,
          decoration: BoxDecoration(
            color: selected ? Theme.of(context).primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Theme.of(context).primaryColor),
          ),
          child: Center(
            child: Text(
              txt,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );

    return BlocListener<ModeBloc, ModeState>(
      listener: (ctx, st) {
        if (st is ModeFailed) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(content: Text('Changing mode failed: ${st.msg}')),
          );
        } else if (st is ModeChangedSuccess) {
          ctx.read<MonitoringBloc>().add(RefreshMonitoring(room.roomId));
        }
      },
      child: Row(
        children: [
          pill(
            'Manual',
            !isAuto,
            isAuto
                ? () => bloc.add(ModeToggleRequested(room.roomId, 'manual'))
                : null,
          ),
          const SizedBox(width: 6),
          pill(
            'Autopilot',
            isAuto,
            isAuto
                ? null
                : () => bloc.add(ModeToggleRequested(room.roomId, 'autopilot')),
          ),
        ],
      ),
    );
  }
}
