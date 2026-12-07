import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/infos/user_info_form.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/modern_wizard_step_indicator.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/rooms/rooms_editor.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/sensors_actions_editor.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/bloc/edit_user/edit_user_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';
import 'package:greenyapp/apps/web_admin/widgets/appbar/web_appbar.dart';
import 'package:greenyapp/apps/web_admin/widgets/sidebar/sidebar_controller.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart' as di;

class EditUserPage extends StatefulWidget {
  final AdminUser user;
  const EditUserPage({super.key, required this.user});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  int _current = 0;

  final _stepLabels = ['User Info', 'Rooms', 'Sensors & Actions'];

  @override
  Widget build(BuildContext context) {
    final sidebarController = SidebarController.maybeOf(context);
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 900;

    return BlocProvider(
      create:
          (_) =>
              EditUserBloc(di.sl<AdminUserRepository>())
                ..add(EditUserStarted(widget.user)),
      child: Scaffold(
        appBar: WebAppbar(
          title: 'Update User',
          onMenuPressed: sidebarController?.isMobile == true
              ? () => Scaffold.of(context).openDrawer()
              : sidebarController?.onToggle,
        ),
        backgroundColor: scheme.surfaceContainerLow,
        body: BlocConsumer<EditUserBloc, EditUserState>(
          listener: (context, state) {
            if (state.done) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('User updated successfully')),
              );
              Navigator.of(context).pop(true);
            } else if (state.error != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error!)));
            }
          },
          builder: (context, state) {
            final bloc = context.read<EditUserBloc>();

            if (state.userId == null) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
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

                      // Step content
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeInOut,
                        switchOutCurve: Curves.easeInOut,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.05, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: _buildStepContent(
                          _current,
                          state,
                          bloc,
                          key: ValueKey(_current),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Modern navigation controls
                      _buildNavigationControls(context, state, bloc),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStepContent(
    int step,
    EditUserState state,
    EditUserBloc bloc, {
    Key? key,
  }) {
    switch (step) {
      case 0:
        return UserInfoForm(
          key: key,
          editMode: true,
          emailReadOnly: true,
          showPasswordField: false,
          initialEmail: state.email,
          initialFirstName: state.firstName,
          initialLastName: state.lastName,
          initialPhoneNumber: state.phoneNumber,
          initialAvatar: state.avatar,
          onNewPasswordChanged: (pwd) {
            bloc.add(
              EditUserInfoChanged(
                password: (pwd ?? '').isEmpty ? null : pwd,
              ),
            );
          },
          onChanged: ({
            required String email,
            required String password, // ignored in edit mode
            String? firstName,
            String? lastName,
            String? phoneNumber,
            String? avatar,
          }) {
            bloc.add(
              EditUserInfoChanged(
                email: email,
                firstName: firstName,
                lastName: lastName,
                phoneNumber: phoneNumber,
                avatar: avatar,
              ),
            );
          },
        );
      case 1:
        return RoomsEditor(
          key: key,
          initial: state.draftRooms,
          onChanged: (rooms) => bloc.add(EditRoomsChanged(rooms)),
        );
      case 2:
        return state.selectionsLoading && !state.selectionsReady
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            : SensorsActionsEditor(
                key: key,
                roomCount: state.draftRooms.length,
                initialSensorsByIndex: state.draftSensorsByIndex,
                initialActionsByIndex: state.draftActionsByIndex,
                onChanged: (sensors, actions) {
                  bloc.add(EditSelectionsChanged(sensors, actions));
                },
              );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNavigationControls(
    BuildContext context,
    EditUserState state,
    EditUserBloc bloc,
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

          // Next/Save button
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
    EditUserState state,
    EditUserBloc bloc,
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
                  // block moving past Rooms if invalid
                  if (_current == 1 && !state.roomsValid) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please fill all room names',
                        ),
                      ),
                    );
                    return;
                  }
                  if (isLast) {
                    bloc.add(EditUserSubmitted());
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
                      ? (state.submitting ? 'Saving...' : 'Save Changes')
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
