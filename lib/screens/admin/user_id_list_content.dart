import 'package:flutter/material.dart';

import '../../models/user.dart';
import '../../theme/app_colors.dart';

class UserIdListContent extends StatelessWidget {
  const UserIdListContent({
    super.key,
    required this.users,
    required this.isLoading,
    required this.emptyTitle,
    required this.emptyIcon,
    required this.onAddUser,
    required this.onEditUser,
    this.showAdminRole = false,
  });

  final List<User> users;
  final bool isLoading;
  final String emptyTitle;
  final IconData emptyIcon;
  final VoidCallback onAddUser;
  final ValueChanged<User> onEditUser;
  final bool showAdminRole;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: onAddUser,
            icon: const Icon(Icons.person_add_outlined, size: 18),
            label: const Text('Add User'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : users.isEmpty
            ? _EmptyState(title: emptyTitle, icon: emptyIcon)
            : LayoutBuilder(
                builder: (context, constraints) => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: users.length,
                      itemBuilder: (context, index) => _UserCard(
                        user: users[index],
                        index: index,
                        showAdminRole: showAdminRole,
                        onEdit: () => onEditUser(users[index]),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    ],
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'No users found.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.index,
    required this.showAdminRole,
    required this.onEdit,
  });

  final User user;
  final int index;
  final bool showAdminRole;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isSuperAdmin = user.role.toLowerCase() == 'superadmin';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: user.id == null ? null : onEdit,
        title: Text(
          '${index + 1}. User ID: ${user.userId}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: showAdminRole
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Email: ${user.email}'),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: isSuperAdmin
                            ? Colors.deepPurple.shade50
                            : Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        child: Text(
                          isSuperAdmin ? 'Super Admin' : 'Admin',
                          style: TextStyle(
                            color: isSuperAdmin
                                ? Colors.deepPurple.shade700
                                : AppColors.topBar,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Text('Email: ${user.email}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
