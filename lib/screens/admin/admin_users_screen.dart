import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/user_model.dart';
import '../../providers/user_provider.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  @override
  void initState() {
    super.initState();
    context.read<UserProvider>().loadAllUsers();
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'admin':
        return AppColors.error;
      case 'driver':
        return AppColors.statusOutForDelivery;
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final userProv = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l.get('manageUsers'))),
      body: userProv.allUsers.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: userProv.allUsers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final user = userProv.allUsers[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _roleColor(user.role).withOpacity(0.1),
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                        style: TextStyle(
                            color: _roleColor(user.role),
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    title: Text(user.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(user.email,
                        style: const TextStyle(fontSize: 12)),
                    trailing: _RoleDropdown(
                      user: user,
                      onChanged: (role) async {
                        await userProv.changeRole(user.id, role);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _RoleDropdown extends StatelessWidget {
  final UserModel user;
  final ValueChanged<String> onChanged;

  const _RoleDropdown({required this.user, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: user.role,
      underline: const SizedBox(),
      items: const [
        DropdownMenuItem(value: 'customer', child: Text('Customer')),
        DropdownMenuItem(value: 'driver', child: Text('Driver')),
        DropdownMenuItem(value: 'admin', child: Text('Admin')),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
