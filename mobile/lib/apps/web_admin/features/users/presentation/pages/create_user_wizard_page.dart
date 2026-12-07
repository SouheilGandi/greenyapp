import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/bloc/create_user/create_user_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/modern_wizard_step_indicator.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/rooms/rooms_editor.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/sensors_actions_editor.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/infos/user_info_form.dart';
import 'package:greenyapp/apps/web_admin/widgets/appbar/web_appbar.dart';
import 'package:greenyapp/apps/web_admin/widgets/sidebar/sidebar_controller.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart' as di;

class CreateUserWizardPage extends StatefulWidget {
  const CreateUserWizardPage({super.key});

  @override
  State<CreateUserWizardPage> createState() => _CreateUserWizardPageState();
}

class _CreateUserWizardPageState extends State<CreateUserWizardPage> {
  int _current = 0;

  // Local cache of rooms for stepper navigation
  List<Map<String, String>> _rooms = const [];

  // Form key for the rooms step (validates names)
  final _roomsFormKey = GlobalKey<FormState>();

  final _stepLabels = ['User Info', 'Rooms', 'Sensors & Actions'];

  @override
  Widget build(BuildContext context) {
    final sidebarController = SidebarController.maybeOf(context);
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 900;

    return BlocProvider(
      create: (_) => CreateUserBloc(di.sl<AdminUserRepository>()),
      child: BlocConsumer<CreateUserBloc, CreateUserState>(
        listener: (context, state) {
          if (state.done) Navigator.of(context).pop(true);
          if (state.error != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error!)));
            });
          }
        },
        builder: (context, state) {
          final bloc = context.read<CreateUserBloc>();

          return Scaffold(
            appBar: WebAppbar(
              title: 'Create User',
              onMenuPressed: sidebarController?.isMobile == true
                  ? () => Scaffold.of(context).openDrawer()
                  : sidebarController?.onToggle,
            ),
            backgroundColor: scheme.surfaceContainerLow,
            body: SingleChildScrollView(
              padding: EdgeInsets.all(isCompact ? 16 : 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Modern step indicator
                      ModernWizardStepIndicator(
                        currentStep: _current,
                        stepLabels: _stepLabels,
                      ),

                      const SizedBox(height: 32),

                      // Step content - IndexedStack preserves state
                      IndexedStack(
                        index: _current,
                        children: [
                          _buildStepContent(0, bloc),
                          _buildStepContent(1, bloc),
                          _buildStepContent(2, bloc),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Modern navigation controls
                      _buildNavigationControls(context, state, bloc),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepContent(int step, CreateUserBloc bloc) {
    switch (step) {
      case 0:
        return UserInfoForm(
          onChanged: ({
            required email,
            required password,
            String? firstName,
            String? lastName,
            String? phoneNumber,
            String? avatar,
          }) {
            bloc.add(
              UserInfoChanged(
                email: email,
                password: password,
                firstName: firstName,
                lastName: lastName,
                phoneNumber: phoneNumber,
                avatar: avatar,
              ),
            );
          },
        );
      case 1:
        return Form(
          key: _roomsFormKey,
          autovalidateMode: AutovalidateMode.disabled,
          child: RoomsEditor(
            initial: _rooms,
            onChanged: (rooms) {
              _rooms = rooms;
              // Propagate to Bloc as TempRoom list
              bloc.add(
                RoomsChanged(
                  rooms
                      .map(
                        (r) => TempRoom(
                          name: (r['name'] ?? '').trim(),
                          mode: (r['mode'] ?? 'manual').trim(),
                        ),
                      )
                      .toList(),
                ),
              );
            },
          ),
        );
      case 2:
        return SensorsActionsEditor(
          roomCount: _rooms.length,
          onChanged: (sensors, actions) {
            bloc.add(SensorsActionsChanged(sensors, actions));
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNavigationControls(
    BuildContext context,
    CreateUserState state,
    CreateUserBloc bloc,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isLast = _current == 2;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 600;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment:
            isCompact ? MainAxisAlignment.center : MainAxisAlignment.end,
        children: [
          // Back button
          if (_current > 0)
            OutlinedButton.icon(
              onPressed: state.submitting
                  ? null
                  : () => setState(() => _current -= 1),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              label: const Text('Back'),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

          if (_current > 0) const SizedBox(width: 16),

          // Next/Create button
          _buildPrimaryButton(
            context,
            state,
            bloc,
            isLast,
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(
    BuildContext context,
    CreateUserState state,
    CreateUserBloc bloc,
    bool isLast,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withValues(alpha: 0.8)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: state.submitting
              ? null
              : () {
                  // When moving from step 1 → 2 (Rooms → Sensors&Actions),
                  // or pressing Create (last step), validate rooms.
                  final movingPastRooms = (!isLast && _current == 1);
                  final creatingNow = isLast;

                  if (movingPastRooms || creatingNow) {
                    final ok = _roomsFormKey.currentState?.validate() ?? true;
                    if (!ok) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please fill all room names',
                            ),
                          ),
                        );
                      });
                      return;
                    }
                  }

                  if (creatingNow) {
                    bloc.add(Submitted());
                  } else {
                    setState(() => _current += 1);
                  }
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.submitting) ...[
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  isLast
                      ? (state.submitting ? 'Creating...' : 'Create User')
                      : 'Next',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!isLast) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
