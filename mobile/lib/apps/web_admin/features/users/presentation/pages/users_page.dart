import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/bloc/list_users/users_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/list_users/empty_state.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/list_users/user_grid.dart';
import 'package:greenyapp/apps/web_admin/widgets/appbar/web_appbar.dart';
import 'package:greenyapp/apps/web_admin/widgets/sidebar/sidebar_controller.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import '../../domain/repositories/admin_user_repository.dart';
import '../../../../../../shared/core/di/service_locator.dart' as di;
import '../../data/models/admin_user.dart';


class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _searchExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDelete(BuildContext context, AdminUser user) async {
    return await showDialog<bool>(
          context: context,
          useRootNavigator: true,
          barrierDismissible: false,
          builder:
              (dialogCtx) => AlertDialog(
                title: const Text('Delete user'),
                content: Text(
                  'Are you sure you want to delete "${user.email}"? This action cannot be undone.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    ),
                    onPressed: () => Navigator.of(dialogCtx).pop(true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final sidebarController = SidebarController.maybeOf(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocProvider(
      create:
          (_) =>
              UsersBloc(di.sl<AdminUserRepository>())
                ..add(UsersFetchRequested()),
      child: Scaffold(
        appBar: WebAppbar(
          title: 'Users',
          onMenuPressed:
              sidebarController?.isMobile == true
                  ? () => Scaffold.of(context).openDrawer()
                  : sidebarController?.onToggle,
          actions: [
            const SizedBox(width: 16),
            Builder(
              builder: (context) {
                // On mobile: show icon, expand on tap
                // On desktop: show full search bar
                if (screenWidth < 600) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchExpanded) ...[
                        Container(
                          width: screenWidth - 150,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey, width: 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            onChanged: (value) {
                              context.read<UsersBloc>().add(
                                UsersSearchQueryChanged(value),
                              );
                              setState(() {});
                            },
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              prefixIcon: const Icon(Icons.search, size: 20),
                              suffixIcon:
                                  _searchController.text.isNotEmpty
                                      ? IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          context.read<UsersBloc>().add(
                                            UsersSearchQueryChanged(''),
                                          );
                                          setState(() {});
                                        },
                                        icon: const Icon(Icons.clear, size: 20),
                                      )
                                      : null,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 8,
                              ),
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: .15),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() => _searchExpanded = false);
                            _searchController.clear();
                            context.read<UsersBloc>().add(
                              UsersSearchQueryChanged(''),
                            );
                          },
                        ),
                      ] else
                        IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () {
                            setState(() => _searchExpanded = true);
                          },
                        ),
                    ],
                  );
                }

                // Desktop/tablet: show full search bar
                final searchWidth = screenWidth < 900 ? 200.0 : 260.0;

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey, width: 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  width: searchWidth,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      context.read<UsersBloc>().add(
                        UsersSearchQueryChanged(value),
                      );
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'Search users...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon:
                          _searchController.text.isNotEmpty
                              ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<UsersBloc>().add(
                                    UsersSearchQueryChanged(''),
                                  );
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear),
                              )
                              : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: .15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(color: Colors.black),
                  ),
                );
              },
            ),
            const SizedBox(width: 16),
          ],
        ),
        backgroundColor: Colors.white,
        floatingActionButton: Builder(
          builder: (context) {
            final screenWidth = MediaQuery.of(context).size.width;
            final isMobile = screenWidth < 600;

            return FloatingActionButton.extended(
              onPressed: () async {
                final result = await context.push('/users/create');
                if (result == true && context.mounted) {
                  context.read<UsersBloc>().add(UsersFetchRequested());
                }
              },
              elevation: 6,
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_rounded, size: 24),
              label:
                  isMobile
                      ? const SizedBox.shrink()
                      : const Text(
                        'New User',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
              shape:
                  isMobile
                      ? const CircleBorder()
                      : RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
            );
          },
        ),
        body: BlocConsumer<UsersBloc, UsersState>(
          listener: (context, state) {
            if (state is UsersError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is UsersLoading) {
              return Center(child: CircularProgressIndicator());
            }
            if (state is UsersError) {
              return Center(
                child: Text('Failed to load users.\n${state.message}'),
              );
            }
            if (state is UsersLoaded) {
              if (state.allUsers.isEmpty) {
                return EmptyState(title: "No users found");
              }
              if (state.users.isEmpty) {
                return Center(
                  child: Text('No users match "${state.searchQuery}".'),
                );
              }

              return UserGrid(
                users: state.users,
                onTapUser: (u) => context.go('/users/edit/${u.id}', extra: u),
                onEditUser: (u) => context.go('/users/edit/${u.id}', extra: u),
                onDeleteUser: (u) async {
                  final confirmed = await _confirmDelete(context, u);
                  if (!confirmed || !context.mounted) return;

                  context.read<UsersBloc>().add(UserDeleteRequested(u.id));
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
