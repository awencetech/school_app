import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../models/staff_info.dart';
import '../../routes/app_routes.dart';
import '../../services/staff_service.dart';
import '../../services/user_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/adaptive_role_shell.dart';

class StaffManagementPage extends StatefulWidget {
  const StaffManagementPage({super.key});

  @override
  State<StaffManagementPage> createState() => _StaffManagementPageState();
}

class _StaffManagementPageState extends State<StaffManagementPage> {
  final StaffService _service = StaffService();
  List<StaffInfo> _staff = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final staff = await _service.getStaff();
      if (!mounted) return;
      setState(() => _staff = staff);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([StaffInfo? staff]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => StaffFormPage(staff: staff)),
    );
    if (saved == true) _loadStaff();
  }

  Future<void> _deleteStaff(StaffInfo staff) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Staff'),
        content: const Text(
          'Are you sure you want to delete this staff member?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || staff.id == null) return;
    try {
      await _service.deleteStaff(staff.id!);
      if (mounted) {
        AppNotifications.showDeleted(context);
        _loadStaff();
      }
    } catch (error) {
      if (mounted) AppNotifications.showError(context, 'Delete failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final webLayout = kIsWeb && RoleDesktopMode.isEnabled(context);
    final desktopWeb = kIsWeb && RoleDesktopMode.isDesktop(context);
    return Scaffold(
      appBar: desktopWeb
          ? null
          : AppBar(
              backgroundColor: AppColors.topBar,
              title: const Text('Staff'),
            ),
      body: desktopWeb
          ? _buildDesktopBody()
          : RefreshIndicator(
              onRefresh: _loadStaff,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: EdgeInsets.all(webLayout ? 20 : 16),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton.icon(
                            onPressed: () => _openForm(),
                            icon: const Icon(Icons.person_add_outlined),
                            label: const Text('Add Staff'),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_error != null)
                          Text(
                            _error!,
                            style: const TextStyle(color: Colors.red),
                          )
                        else if (_staff.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 100),
                            child: Center(
                              child: Text('No Staff information available.'),
                            ),
                          )
                        else
                          ..._staff.map(
                            (staff) => Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: _StaffThumbnail(url: staff.imageUrl),
                                title: Text(staff.name),
                                subtitle: Text(
                                  '${staff.designation}\n${staff.employeeId}',
                                ),
                                isThreeLine: true,
                                trailing: Wrap(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined),
                                      tooltip: 'Edit',
                                      onPressed: () => _openForm(staff),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: 'Delete',
                                      onPressed: () => _deleteStaff(staff),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
      bottomNavigationBar: _AdminStaffNav(),
    );
  }

  Widget _buildDesktopBody() => RefreshIndicator(
    onRefresh: _loadStaff,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(28),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Staff Management',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Add Staff'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_loading)
          const SizedBox(
            height: 240,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading staff...'),
                ],
              ),
            ),
          )
        else if (_error != null)
          _desktopStateMessage(_error!, icon: Icons.error_outline)
        else if (_staff.isEmpty)
          _desktopStateMessage(
            'No Staff information available.',
            icon: Icons.people_outline,
          )
        else
          _buildDesktopStaffTable(),
      ],
    ),
  );

  Widget _desktopStateMessage(String message, {required IconData icon}) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.secondaryText),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15),
          ),
        ],
      ),
    ),
  );

  Widget _buildDesktopStaffTable() => Card(
    clipBehavior: Clip.antiAlias,
    child: Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          horizontalMargin: 20,
          columnSpacing: 24,
          headingRowHeight: 52,
          dataRowMinHeight: 56,
          dataRowMaxHeight: 72,
          columns: const [
            DataColumn(label: Text('Staff member')),
            DataColumn(label: Text('Employee ID')),
            DataColumn(label: Text('Designation')),
            DataColumn(label: Text('Category')),
            DataColumn(label: Text('Role')),
            DataColumn(label: Text('Actions')),
          ],
          rows: _staff
              .map(
                (staff) => DataRow(
                  cells: [
                    DataCell(
                      SizedBox(
                        width: 220,
                        child: Text(
                          staff.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(Text(staff.employeeId)),
                    DataCell(Text(staff.designation)),
                    DataCell(Text(staff.employeeCategory)),
                    DataCell(Text(staff.role)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit staff member',
                            onPressed: () => _openForm(staff),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Delete staff member',
                            onPressed: () => _deleteStaff(staff),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    ),
  );
}

class StaffFormPage extends StatefulWidget {
  const StaffFormPage({super.key, this.staff});

  final StaffInfo? staff;

  @override
  State<StaffFormPage> createState() => _StaffFormPageState();
}

class _StaffFormPageState extends State<StaffFormPage> {
  final _formKey = GlobalKey<FormState>();
  final StaffService _service = StaffService();
  final UserService _userService = UserService();
  late final Map<String, TextEditingController> _controllers;
  Uint8List? _imageBytes;
  String _imageName = '';
  String _imageUrl = '';
  List<String> _availableEmployeeIds = [];
  bool _loadingEmployeeIds = true;
  String? _employeeIdLoadError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final staff = widget.staff;
    _controllers = {
      'Name': TextEditingController(text: staff?.name ?? ''),
      'Designation': TextEditingController(text: staff?.designation ?? ''),
      'Employee Category': TextEditingController(
        text: staff?.employeeCategory ?? '',
      ),
      'Employee ID': TextEditingController(text: staff?.employeeId ?? ''),
      'Teaches': TextEditingController(text: staff?.teaches ?? ''),
      'About': TextEditingController(text: staff?.about ?? ''),
      'Hobbies & Interest': TextEditingController(
        text: staff?.hobbiesAndInterest ?? '',
      ),
      'Role': TextEditingController(text: staff?.role ?? ''),
    };
    _imageUrl = staff?.imageUrl ?? '';
    _loadAvailableEmployeeIds();
  }

  Future<void> _loadAvailableEmployeeIds() async {
    try {
      final users = await _userService.getUsers(role: 'staff');
      final staff = await _service.getStaff();
      final usedIds = staff
          .where((item) => item.id != widget.staff?.id)
          .map((item) => item.employeeId.trim())
          .where((id) => id.isNotEmpty)
          .toSet();
      final ids = users
          .map((user) => user.userId.trim())
          .where((id) => id.isNotEmpty && !usedIds.contains(id))
          .toSet()
          .toList();
      final currentId = widget.staff?.employeeId.trim();
      if (currentId != null &&
          currentId.isNotEmpty &&
          !ids.contains(currentId)) {
        ids.insert(0, currentId);
      }
      if (!mounted) return;
      setState(() {
        _availableEmployeeIds = ids;
        _loadingEmployeeIds = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingEmployeeIds = false;
        _employeeIdLoadError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result.isEmpty) return;
    final file = result.first;
    final bytes = await file.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _imageName = file.name;
    });
  }

  void _removeImage() => setState(() {
    _imageBytes = null;
    _imageUrl = '';
    _imageName = '';
  });

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      var imageUrl = _imageUrl;
      if (_imageBytes != null) {
        imageUrl = await _service.uploadImage(
          fileName: _imageName,
          bytes: _imageBytes!,
        );
      }
      final staff = StaffInfo(
        id: widget.staff?.id,
        name: _value('Name'),
        designation: _value('Designation'),
        employeeCategory: _value('Employee Category'),
        employeeId: _value('Employee ID'),
        teaches: _value('Teaches'),
        about: _value('About'),
        hobbiesAndInterest: _value('Hobbies & Interest'),
        role: _value('Role'),
        imageUrl: imageUrl,
      );
      if (widget.staff == null) {
        await _service.createStaff(staff);
      } else {
        await _service.updateStaff(staff);
      }
      if (!mounted) return;
      AppNotifications.showSaved(context);
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) AppNotifications.showError(context, 'Save failed: $error');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String _value(String key) => _controllers[key]!.text.trim();

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  @override
  Widget build(BuildContext context) {
    final desktopWeb = kIsWeb && RoleDesktopMode.isDesktop(context);
    return Scaffold(
      appBar: desktopWeb
          ? null
          : AppBar(
              backgroundColor: AppColors.topBar,
              title: Text(widget.staff == null ? 'Add Staff' : 'Edit Staff'),
            ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: desktopWeb ? 960 : MediaQuery.sizeOf(context).width,
            ),
            child: ListView(
              padding: EdgeInsets.all(desktopWeb ? 28 : 16),
              children: [
                if (desktopWeb)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      widget.staff == null
                          ? 'Add Staff Member'
                          : 'Edit Staff Member',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoColumns =
                        desktopWeb && constraints.maxWidth >= 700;
                    final fieldWidth = twoColumns
                        ? (constraints.maxWidth - 12) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final entry in _controllers.entries)
                          SizedBox(
                            width: fieldWidth,
                            child: entry.key == 'Employee ID'
                                ? DropdownButtonFormField<String>(
                                    key: ValueKey(_loadingEmployeeIds),
                                    initialValue:
                                        _controllers['Employee ID']!
                                                .text
                                                .isEmpty ||
                                            !_availableEmployeeIds.contains(
                                              _controllers['Employee ID']!.text,
                                            )
                                        ? null
                                        : _controllers['Employee ID']!.text,
                                    items: _availableEmployeeIds
                                        .map(
                                          (id) => DropdownMenuItem(
                                            value: id,
                                            child: Text(id),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: _loadingEmployeeIds
                                        ? null
                                        : (value) => setState(
                                            () =>
                                                _controllers['Employee ID']!
                                                        .text =
                                                    value ?? '',
                                          ),
                                    validator: _required,
                                    decoration: InputDecoration(
                                      labelText: 'Employee ID',
                                      border: const OutlineInputBorder(),
                                      helperText:
                                          desktopWeb && _loadingEmployeeIds
                                          ? 'Loading employee IDs...'
                                          : _employeeIdLoadError,
                                      helperStyle: TextStyle(
                                        color: _employeeIdLoadError == null
                                            ? AppColors.secondaryText
                                            : Colors.red,
                                      ),
                                    ),
                                  )
                                : TextFormField(
                                    controller: entry.value,
                                    validator:
                                        [
                                          'About',
                                          'Hobbies & Interest',
                                        ].contains(entry.key)
                                        ? null
                                        : _required,
                                    maxLines:
                                        [
                                          'About',
                                          'Hobbies & Interest',
                                        ].contains(entry.key)
                                        ? 4
                                        : 1,
                                    decoration: InputDecoration(
                                      labelText: entry.key,
                                      border: const OutlineInputBorder(),
                                    ),
                                  ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : _pickImage,
                        icon: const Icon(Icons.upload_file),
                        label: Text(
                          _imageBytes != null || _imageUrl.isNotEmpty
                              ? 'Replace Image'
                              : 'Upload Image',
                        ),
                      ),
                    ),
                    if (_imageBytes != null || _imageUrl.isNotEmpty)
                      IconButton(
                        onPressed: _removeImage,
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Remove image',
                      ),
                  ],
                ),
                if (_imageBytes != null || _imageUrl.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: _imageBytes != null
                        ? Image.memory(_imageBytes!, fit: BoxFit.contain)
                        : Image.network(
                            _imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.broken_image),
                          ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Staff'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StaffThumbnail extends StatelessWidget {
  const _StaffThumbnail({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const CircleAvatar(child: Icon(Icons.person_outline));
    }
    return CircleAvatar(backgroundImage: NetworkImage(url));
  }
}

class _AdminStaffNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AdminBottomNavigationBar(
    currentIndex: 0,
    onItemSelected: (index) {
      if (index == 4) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      } else if (index == 3) {
        Navigator.of(context).pushNamed(AppRoutes.supportQuery);
      } else {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.adminDashboard, (route) => false);
      }
    },
  );
}
