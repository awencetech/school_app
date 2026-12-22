import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../routes/app_routes.dart';
import 'create_user_screen.dart';
import '../../services/user_service.dart';
import '../../models/user.dart';
import 'update_user_screen.dart';
import 'user_id_list_content.dart';

class AdminCreateIdScreen extends StatefulWidget {
  const AdminCreateIdScreen({super.key});

  @override
  State<AdminCreateIdScreen> createState() => _AdminCreateIdScreenState();
}

class _AdminCreateIdScreenState extends State<AdminCreateIdScreen> {
  final List<User> _admins = [];
  final UserService _userService = UserService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAdmins();
  }

  Future<void> _loadAdmins() async {
    setState(() => _isLoading = true);
    try {
      final users = await _userService.getUsers(role: 'admin');
      setState(() {
        _admins.clear();
        _admins.addAll(users);
      });
    } catch (e) {
      // ignore
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addAdmin() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => const CreateUserScreen(role: 'admin'),
          ),
        )
        .then((created) {
          if (created == true) _loadAdmins();
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        title: const Text('Admin Create ID'),
      ),
      body: UserIdListContent(
        users: _admins,
        isLoading: _isLoading,
        emptyTitle: 'No Admins',
        emptyIcon: Icons.admin_panel_settings_outlined,
        showAdminRole: true,
        onAddUser: _addAdmin,
        onEditUser: (admin) {
          if (admin.id != null) _editAdmin(admin.id!);
        },
      ),
      bottomNavigationBar: AdminBottomNavigationBar(
        currentIndex: 0,
        onItemSelected: (index) {
          switch (index) {
            case 0:
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.adminDashboard,
                (route) => false,
              );
              break;
            case 1:
              Navigator.of(context).pushNamed(AppRoutes.adminDashboard);
              break;
            case 2:
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.adminDashboard,
                (route) => false,
              );
              break;
            case 3:
              Navigator.of(context).pushNamed(AppRoutes.supportQuery);
              break;
            case 4:
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
              break;
          }
        },
      ),
    );
  }

  Future<void> _editAdmin(String id) async {
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => UpdateUserScreen(userId: id)));
    if (updated == true) _loadAdmins();
  }
}
