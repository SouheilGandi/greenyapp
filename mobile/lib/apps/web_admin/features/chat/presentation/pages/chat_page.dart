import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/chat/domain/repositories/admin_chat_repository.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/bloc/admin_chat_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/widgets/chat_panel.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/widgets/conversations_sidebar.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/widgets/user_details_panel.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';
import 'package:greenyapp/apps/web_admin/widgets/appbar/web_appbar.dart';
import 'package:greenyapp/apps/web_admin/widgets/sidebar/sidebar_controller.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart' as di;
import 'package:greenyapp/shared/core/network/socket/chat_socket_client.dart';

class AdminChatPage extends StatelessWidget {
  const AdminChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sidebarController = SidebarController.maybeOf(context);
    final scheme = Theme.of(context).colorScheme;

    return BlocProvider(
      create:
          (_) =>
            AdminChatBloc(
              di.sl<AdminChatRepository>(),
              di.sl<AdminUserRepository>(),
              di.sl<ChatSocketClient>(),
            )..add(AdminChatStarted()),
      child: Scaffold(
        appBar: WebAppbar(
          title: 'Chat',
          onMenuPressed: sidebarController?.isMobile == true
              ? () => Scaffold.of(context).openDrawer()
              : sidebarController?.onToggle,
        ),
        backgroundColor: HSLColor.fromColor(scheme.surface)
            .withLightness(0.98)
            .toColor(),
        body: const _AdminChatLayout(),
      ),
    );
  }
}

class _AdminChatLayout extends StatelessWidget {
  const _AdminChatLayout();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // Mobile: Single column (chat only) - conversations in separate drawer if needed
        if (width < 600) {
          return const Row(
            children: [
              Expanded(child: ChatPanel()),
              // User details can be shown via FAB or button
            ],
          );
        }

        // Tablet: 2 columns (conversations + chat)
        if (width < 900) {
          return Row(
            children: [
              const ConversationsSidebar(width: 240),
              Container(
                width: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      scheme.outline.withValues(alpha: 0.1),
                      scheme.outline.withValues(alpha: 0.05),
                      scheme.outline.withValues(alpha: 0.1),
                    ],
                  ),
                ),
              ),
              const Expanded(child: ChatPanel()),
              // User details hidden on tablet
            ],
          );
        }

        // Desktop: Full 3-column layout
        return Row(
          children: [
            const ConversationsSidebar(width: 280),
            Container(
              width: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scheme.outline.withValues(alpha: 0.1),
                    scheme.outline.withValues(alpha: 0.05),
                    scheme.outline.withValues(alpha: 0.1),
                  ],
                ),
              ),
            ),
            const Expanded(flex: 2, child: ChatPanel()),
            Container(
              width: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scheme.outline.withValues(alpha: 0.1),
                    scheme.outline.withValues(alpha: 0.05),
                    scheme.outline.withValues(alpha: 0.1),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 260, child: UserDetailsPanel()),
          ],
        );
      },
    );
  }
}
