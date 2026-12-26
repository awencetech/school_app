import 'package:flutter/material.dart';

import '../../models/support_page_content.dart';
import '../../routes/app_routes.dart';
import '../../services/support_page_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/support_page_restore.dart';
import '../../widgets/admin_bottom_nav.dart';

String _supportErrorMessage(Object error) {
  if (error is SupportPageRequestException) return error.toString();
  final message = error.toString();
  if (message.startsWith('StateError: ')) {
    return message.substring('StateError: '.length);
  }
  if (error is FormatException) {
    return 'The support server returned invalid data.';
  }
  if (message.contains('SocketException') ||
      message.contains('ClientException')) {
    return 'Unable to reach the support server. Check the connection and try again.';
  }
  return message;
}

class SupportPageManagementPage extends StatefulWidget {
  const SupportPageManagementPage({super.key, this.service});

  final SupportPageService? service;

  @override
  State<SupportPageManagementPage> createState() =>
      _SupportPageManagementPageState();
}

class _SupportPageManagementPageState extends State<SupportPageManagementPage> {
  late final SupportPageService _service;
  bool _loading = true;
  bool _restoring = false;
  String? _error;
  List<SupportPageContent> _items = const [];

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? const SupportPageService();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.list();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error =
            'Unable to load support page content: ${_supportErrorMessage(error)}';
        _loading = false;
      });
    }
  }

  Future<void> _restoreExistingSupportContent() async {
    if (_restoring) return;
    setState(() => _restoring = true);
    try {
      var existing = await _service.list();
      final catalog = existingSupportPageRestoreCatalog();
      var created = 0;
      for (final restored in catalog) {
        final alreadyExists = existing.any(
          (item) => isExistingSupportRestoreItem(item, restored),
        );
        if (alreadyExists) continue;
        try {
          final createdItem = await _service.create(restored);
          existing = [...existing, createdItem];
          created++;
        } on SupportPageRequestException catch (error) {
          if (error.statusCode != 409) rethrow;
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            created == 0
                ? 'Existing support content is already restored.'
                : 'Restored $created missing support entry${created == 1 ? '' : 'ies'}.',
          ),
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to restore support content: ${_supportErrorMessage(error)}',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _openEditor(SupportPageContent? item) async {
    final result = await showDialog<SupportPageContent>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SupportPageEditorDialog(existing: item),
    );
    if (result == null) return;
    try {
      if (item == null) {
        await _service.create(result);
      } else {
        await _service.update(result.copyWith(id: item.id));
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            item == null
                ? 'Support content created.'
                : 'Support content updated.',
          ),
        ),
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to save support content: ${_supportErrorMessage(error)}',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(SupportPageContent item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete support content'),
        content: Text('Delete “${item.title}”? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.delete(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Support content deleted.')));
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to delete support content: ${_supportErrorMessage(error)}',
          ),
        ),
      );
    }
  }

  Future<void> _moveItem(SupportPageContent item, int delta) async {
    final index = _items.indexWhere((entry) => entry.id == item.id);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= _items.length) return;
    final reordered = [..._items];
    final moving = reordered.removeAt(index);
    reordered.insert(target, moving);
    setState(() {
      _items = reordered
          .asMap()
          .entries
          .map((entry) => entry.value.copyWith(order: entry.key))
          .toList(growable: false);
    });
    try {
      for (final entry in _items) {
        await _service.update(entry);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save order: ${_supportErrorMessage(error)}'),
        ),
      );
    }
  }

  Future<void> _renameCategory(String oldName) async {
    final controller = TextEditingController(text: oldName);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename category'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Category name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newName == null || newName.isEmpty || newName == oldName) return;
    try {
      for (final item in _items.where(
        (entry) => entry.category.toLowerCase() == oldName.toLowerCase(),
      )) {
        await _service.update(item.copyWith(category: newName));
      }
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to rename category: ${_supportErrorMessage(error)}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FAFC),
        foregroundColor: const Color(0xFF26344F),
        elevation: 0,
        title: const Text(
          'Support Page',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openEditor(null),
            icon: const Icon(Icons.add),
            label: const Text('Add category'),
          ),
          TextButton.icon(
            onPressed: _restoring ? null : _restoreExistingSupportContent,
            icon: _restoring
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.restore),
            label: const Text('Restore existing'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(null),
        icon: const Icon(Icons.add),
        label: const Text('Add support content'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _StateMessage(message: _error!, onRetry: _load)
            else if (_items.isEmpty)
              const _StateMessage(
                message: 'No support page content has been added yet.',
              )
            else
              for (final item in _items)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: () => _openEditor(item),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Move up',
                              onPressed: () => _moveItem(item, -1),
                              icon: const Icon(Icons.keyboard_arrow_up),
                            ),
                            IconButton(
                              tooltip: 'Move down',
                              onPressed: () => _moveItem(item, 1),
                              icon: const Icon(Icons.keyboard_arrow_down),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () => _confirmDelete(item),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.category,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Rename category',
                              onPressed: () => _renameCategory(item.category),
                              icon: const Icon(Icons.drive_file_rename_outline),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(item.description),
                        if (item.contactInfo.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Contact / help information',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(item.contactInfo),
                        ],
                        if (item.helpInfo.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Help details',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(item.helpInfo),
                        ],
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
      bottomNavigationBar: AdminBottomNavigationBar(
        currentIndex: 0,
        onItemSelected: (index) {
          if (index == 0) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.adminDashboard,
              (route) => false,
            );
          } else if (index == 3) {
            Navigator.of(context).pushNamed(AppRoutes.supportQuery);
          }
        },
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}

class _SupportPageEditorDialog extends StatefulWidget {
  const _SupportPageEditorDialog({this.existing});
  final SupportPageContent? existing;

  @override
  State<_SupportPageEditorDialog> createState() =>
      _SupportPageEditorDialogState();
}

class _SupportPageEditorDialogState extends State<_SupportPageEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _contact;
  late final TextEditingController _help;
  late String _iconKey;
  late String _categoryIconKey;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _description = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _category = TextEditingController(text: widget.existing?.category ?? '');
    _contact = TextEditingController(text: widget.existing?.contactInfo ?? '');
    _help = TextEditingController(text: widget.existing?.helpInfo ?? '');
    _iconKey = widget.existing?.iconKey ?? 'support';
    _categoryIconKey = widget.existing?.categoryIconKey ?? 'support';
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _category.dispose();
    _contact.dispose();
    _help.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      SupportPageContent(
        id: widget.existing?.id ?? '',
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category.text.trim(),
        contactInfo: _contact.text.trim(),
        helpInfo: _help.text.trim(),
        iconKey: _iconKey,
        categoryIconKey: _categoryIconKey,
        order: widget.existing?.order ?? 0,
      ),
    );
  }

  IconData _previewIcon(String key) {
    switch (key) {
      case 'home':
        return Icons.home_outlined;
      case 'school':
        return Icons.school_outlined;
      case 'person':
        return Icons.person_outline;
      case 'calendar':
        return Icons.calendar_month_outlined;
      case 'message':
        return Icons.mail_outline;
      case 'groups':
        return Icons.groups_outlined;
      case 'assignment':
        return Icons.assignment_outlined;
      case 'folder':
        return Icons.folder_outlined;
      case 'medical':
        return Icons.medical_services_outlined;
      default:
        return Icons.support_agent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? 'Add support content'
            : 'Edit support content',
      ),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _title,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'Support title'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Title is required.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  onChanged: (_) => setState(() {}),
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Description is required.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Category is required.'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _iconKey,
                  decoration: const InputDecoration(labelText: 'Topic icon'),
                  items: const [
                    DropdownMenuItem(value: 'support', child: Text('Support')),
                    DropdownMenuItem(value: 'home', child: Text('Home')),
                    DropdownMenuItem(value: 'school', child: Text('School')),
                    DropdownMenuItem(value: 'person', child: Text('Person')),
                    DropdownMenuItem(
                      value: 'calendar',
                      child: Text('Calendar'),
                    ),
                    DropdownMenuItem(value: 'message', child: Text('Message')),
                    DropdownMenuItem(value: 'groups', child: Text('Groups')),
                    DropdownMenuItem(
                      value: 'assignment',
                      child: Text('Assignment'),
                    ),
                    DropdownMenuItem(value: 'folder', child: Text('Folder')),
                    DropdownMenuItem(value: 'medical', child: Text('Medical')),
                  ],
                  onChanged: (value) =>
                      setState(() => _iconKey = value ?? 'support'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _categoryIconKey,
                  decoration: const InputDecoration(labelText: 'Category icon'),
                  items: const [
                    DropdownMenuItem(value: 'support', child: Text('Support')),
                    DropdownMenuItem(value: 'home', child: Text('Home')),
                    DropdownMenuItem(value: 'school', child: Text('School')),
                    DropdownMenuItem(value: 'person', child: Text('Person')),
                    DropdownMenuItem(value: 'groups', child: Text('Groups')),
                    DropdownMenuItem(
                      value: 'calendar',
                      child: Text('Calendar'),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _categoryIconKey = value ?? 'support'),
                ),
                const SizedBox(height: 12),
                Text('Preview', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xffd9d9d9)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        child: Icon(
                          _previewIcon(_iconKey),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _title.text.isEmpty
                                  ? 'Support topic'
                                  : _title.text,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _description.text.isEmpty
                                  ? 'Topic description'
                                  : _description.text,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contact,
                  decoration: const InputDecoration(
                    labelText: 'Contact / help information',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _help,
                  decoration: const InputDecoration(
                    labelText: 'Relevant help details / link',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
