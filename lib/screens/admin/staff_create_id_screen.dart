import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../routes/app_routes.dart';
import 'create_user_screen.dart';
import '../../services/user_service.dart';
import '../../models/user.dart';
import 'update_user_screen.dart';
import 'user_id_list_content.dart';

class StaffCreateIdScreen extends StatefulWidget {
  const StaffCreateIdScreen({super.key});

  @override
  State<StaffCreateIdScreen> createState() => _StaffCreateIdScreenState();
}

class _StaffCreateIdScreenState extends State<StaffCreateIdScreen> {
  final List<User> _staff = [];
  final UserService _userService = UserService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    setState(() => _isLoading = true);
    try {
      final users = await _userService.getUsers(role: 'staff');
      setState(() {
        _staff
          ..clear()
          ..addAll(users);
      });
    } catch (e) {
      // ignore
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addStaff() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => const CreateUserScreen(role: 'staff'),
          ),
        )
        .then((created) {
          if (created == true) _loadStaff();
        });
  }

  Future<void> _editStaff(User member) async {
    if (member.id == null) return;
    final updated = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => UpdateUserScreen(userId: member.id!)),
    );
    if (updated == true) _loadStaff();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        title: const Text('Staff Create ID'),
      ),
      body: UserIdListContent(
        users: _staff,
        isLoading: _isLoading,
        emptyTitle: 'No Staff',
        emptyIcon: Icons.person_outline,
        onAddUser: _addStaff,
        onEditUser: _editStaff,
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
}
