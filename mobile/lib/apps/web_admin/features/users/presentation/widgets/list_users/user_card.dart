import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';

class UserCard extends StatelessWidget {
  final AdminUser user;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const UserCard({
    super.key,
    required this.user,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    String buildInitials(AdminUser u) {
      if ((u.firstName ?? '').isNotEmpty || (u.lastName ?? '').isNotEmpty) {
        final f = u.firstName?.characters.first.toUpperCase() ?? '';
        final l = u.lastName?.characters.first.toUpperCase() ?? '';
        return '$f$l';
      }
      return (u.email.characters.first.toUpperCase());
    }

    final fullName =
        [
          user.firstName ?? '',
          user.lastName ?? '',
        ].where((s) => s.isNotEmpty).join(' ').trim();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppAssets.wallBg1),
              fit: BoxFit.cover,
              opacity: 0.15,
            ),
          ),
          child: Column(
            children: [
              // FLEXIBLE CONTENT AREA
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Responsive sizing
                      final avatarRadius =
                          constraints.maxHeight > 120
                              ? 28.0
                              : constraints.maxHeight > 80
                              ? 20.0
                              : 16.0;
                      final fontSize =
                          constraints.maxHeight > 120 ? 13.0 : 11.0;

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Avatar
                          CircleAvatar(
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.6,
                            ),
                            radius: avatarRadius,
                            backgroundImage:
                                (user.avatar != null && user.avatar!.isNotEmpty)
                                    ? NetworkImage(user.avatar!)
                                    : null,
                            child:
                                (user.avatar == null || user.avatar!.isEmpty)
                                    ? FittedBox(
                                      child: Text(
                                        buildInitials(user),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: avatarRadius * 0.7,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )
                                    : null,
                          ),

                          SizedBox(
                            height: constraints.maxHeight > 100 ? 12 : 6,
                          ),

                          // Email - FLEXIBLE
                          Flexible(
                            child: Tooltip(
                              message: user.email,
                              child: Text(
                                user.email,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: fontSize,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: constraints.maxHeight > 100 ? 4 : 2),

                          // Name - FLEXIBLE
                          Flexible(
                            child: Tooltip(
                              message: fullName.isEmpty ? 'No name' : fullName,
                              child: Text(
                                fullName.isEmpty ? '—' : fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: fontSize - 1,
                                  color: Colors.grey.shade600,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // BUTTONS AT BOTTOM
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Hide text on very small screens
                    final showText = constraints.maxWidth > 140;

                    return Row(
                      children: [
                        // Edit button
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: onEdit,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child:
                                    showText
                                        ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.edit_outlined,
                                              size: 16,
                                              color: AppColors.primaryColor,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                'Edit',
                                                maxLines: 1,
                                                overflow: TextOverflow.clip,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.primaryColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                        : Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                          color: AppColors.primaryColor,
                                        ),
                              ),
                            ),
                          ),
                        ),

                        // Divider
                        Container(
                          width: 1,
                          height: 32,
                          color: Colors.grey.shade200,
                        ),

                        // Delete button
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: onDelete,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child:
                                    showText
                                        ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.delete_outline,
                                              size: 16,
                                              color: Colors.red.shade600,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                'Delete',
                                                maxLines: 1,
                                                overflow: TextOverflow.clip,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.red.shade600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                        : Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: Colors.red.shade600,
                                        ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
