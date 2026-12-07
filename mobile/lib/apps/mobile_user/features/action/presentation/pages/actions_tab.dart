import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_event.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_state.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/widgets/action_tile.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/widgets/mode/mode_selector.dart';

class ActionsTab extends StatefulWidget {
  const ActionsTab({super.key, required this.roomId, required this.room});

  final String roomId;
  final Room room;

  @override
  State<ActionsTab> createState() => _ActionsTabState();
}

class _ActionsTabState extends State<ActionsTab> {
  /* only kick-off the stream once */
  @override
  void initState() {
    super.initState();
    context.read<ActionBloc>().add(ActionsStarted(widget.roomId));
  }

  /* if user navigates to another room _inside_ the same details page
     you would restart here – not needed for your current flow         */
  @override
  void didUpdateWidget(covariant ActionsTab old) {
    super.didUpdateWidget(old);
    if (old.roomId != widget.roomId) {
      context.read<ActionBloc>().add(ActionsStarted(widget.roomId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool readOnly = widget.room.mode.toLowerCase() == 'autopilot';

    return Column(
      children: [
        /* ── mode selector header (manual / autopilot toggle) ───────── */
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ModeSelector(room: widget.room),
        ),

        /* ── live action list ───────────────────────────────────────── */
        Expanded(
          child: BlocBuilder<ActionBloc, ActionState>(
            builder: (_, state) {
              switch (state) {
                case ActionsLoading():
                case ActionInitial():
                  return const _CenteredProgress();
                case ActionsError(:final message):
                  return _CenteredMessage(message, isError: true);
                case ActionsEmpty():
                  return const _CenteredMessage('No actions available');
                case ActionsLoaded(:final list):
                  final allowed = widget.room.availableActions.toSet();
                  final filtered =
                      list.where((a) => allowed.contains(a.name)).toList();

                  if (filtered.isEmpty) {
                    return const _CenteredMessage('No actions available');
                  }

                  return _ActionList(
                    roomId: widget.roomId,
                    readOnly: readOnly,
                    list: filtered,
                  );
                default:
                  return const SizedBox.shrink();
              }
            },
          ),
        ),
      ],
    );
  }
}

/* ========================================================================= */
/* ↓ small, private helper widgets – keep them here unless reused elsewhere  */
/* ========================================================================= */

class _ActionList extends StatelessWidget {
  const _ActionList({
    required this.roomId,
    required this.readOnly,
    required this.list,
  });

  final String roomId;
  final bool readOnly;
  final List<ActionItem> list;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    itemCount: list.length,
    separatorBuilder: (_, __) => const SizedBox(height: 12),
    itemBuilder:
        (_, i) =>
            ActionTile(roomId: roomId, action: list[i], readOnly: readOnly),
  );
}

class _CenteredProgress extends StatelessWidget {
  const _CenteredProgress();
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage(this.msg, {this.isError = false});
  final String msg;
  final bool isError;
  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      msg,
      style: TextStyle(color: isError ? Colors.red : Colors.grey, fontSize: 14),
      textAlign: TextAlign.center,
    ),
  );
}
