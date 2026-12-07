import 'package:flutter/material.dart';
import '../../../data/models/admin_user.dart';
import 'user_card.dart';

class UserGrid extends StatelessWidget {
  final List<AdminUser> users;
  final void Function(AdminUser user)? onTapUser;
  final void Function(AdminUser user)? onEditUser;
  final void Function(AdminUser user)? onDeleteUser;
  const UserGrid({
    super.key,
    required this.users,
    this.onTapUser,
    this.onEditUser,
    this.onDeleteUser,
  });

  @override
  Widget build(BuildContext context) {
    // responsive columns
    final width = MediaQuery.of(context).size.width;
    final cross =
        width >= 1400
            ? 6
            : width >= 1100
            ? 5
            : width >= 900
            ? 4
            : 3;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cross,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: .9,
      ),
      itemBuilder: (_, i) {
        final u = users[i];
        return UserCard(
          user: u,
          onTap: onTapUser == null ? null : () => onTapUser!(u),
          onEdit: onEditUser == null ? null : () => onEditUser!(u),
          onDelete: onDeleteUser == null ? null : () => onDeleteUser!(u),
        );
      },
    );
  }
}
