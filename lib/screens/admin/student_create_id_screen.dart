import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../routes/app_routes.dart';
import 'create_user_screen.dart';
import '../../services/user_service.dart';
import '../../models/user.dart';
import 'update_user_screen.dart';
import 'user_id_list_content.dart';

class StudentCreateIdScreen extends StatefulWidget {
  const StudentCreateIdScreen({super.key});

  @override
  State<StudentCreateIdScreen> createState() => _StudentCreateIdScreenState();
}

class _StudentCreateIdScreenState extends State<StudentCreateIdScreen> {
  final List<User> _students = [];
  final UserService _userService = UserService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    try {
      final users = await _userService.getUsers(role: 'student');
      setState(() {
        _students.clear();
        _students.addAll(users);
      });
    } catch (e) {
      // ignore - show empty state
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addStudent() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => const CreateUserScreen(role: 'student'),
          ),
        )
        .then((created) {
          if (created == true) {
            _loadStudents();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            } else {
              navigator.pushReplacementNamed(AppRoutes.adminDashboard);
            }
          },
        ),
        title: const Text('Student Create ID'),
      ),
      body: UserIdListContent(
        users: _students,
        isLoading: _isLoading,
        emptyTitle: 'No Students',
        emptyIcon: Icons.school_outlined,
        onAddUser: _addStudent,
        onEditUser: (student) async {
          if (student.id == null) return;
          final updated = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => UpdateUserScreen(userId: student.id!),
            ),
          );
          if (updated == true) _loadStudents();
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
}
