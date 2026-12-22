import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/event_celebration.dart';
import '../../routes/app_routes.dart';
import '../../services/event_celebration_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/know_your_school_editor_shell.dart';

class EventsCelebrationEditPage extends StatefulWidget {
  const EventsCelebrationEditPage({super.key});

  @override
  State<EventsCelebrationEditPage> createState() =>
      _EventsCelebrationEditPageState();
}

class _EventsCelebrationEditPageState extends State<EventsCelebrationEditPage> {
  final _service = EventCelebrationService();
  List<EventCelebration> _events = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _loading = true;
    });

    try {
      final items = await _service.getEvents();
      if (!mounted) return;
      setState(() {
        _events = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _events = [];
        _loading = false;
      });
    }
  }

  Future<void> _openEventForm({EventCelebration? event}) async {
    final saved = await Navigator.of(context).pushNamed(
      event == null
          ? AppRoutes.adminKnowYourSchoolEventsCelebrationEditAddEvent
          : AppRoutes.adminKnowYourSchoolEventsCelebrationEditEditEvent,
      arguments: KnowYourSchoolEditContext(payload: event),
    );
    if (!mounted) return;
    await _loadEvents();
    if (saved == true && mounted) {
      AppNotifications.showSaved(
        context,
        message: event == null
            ? 'Event added successfully!'
            : 'Event updated successfully!',
      );
    }
  }

  Future<void> _deleteEvent(EventCelebration event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event?'),
        content: const Text('Are you sure you want to delete this event?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || event.id == null) return;

    try {
      await _service.delete(event.id!);
      if (!mounted) return;
      setState(() => _events.removeWhere((item) => item.id == event.id));
      AppNotifications.showDeleted(
        context,
        message: 'Event deleted successfully!',
      );
    } catch (_) {
      if (!mounted) return;
      AppNotifications.showError(context, 'Unable to delete the event.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return KnowYourSchoolEditorShell(
      title: 'Events & Celebrations',
      icon: Icons.event_available_outlined,
      description: 'Manage school events and celebrations.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openEventForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add Event'),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _events.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'No events available.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Create your first school event or celebration.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _openEventForm(),
                              icon: const Icon(Icons.add),
                              label: const Text('Add Event'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _events.length,
                    itemBuilder: (context, index) {
                      final item = _events[index];
                      final dateText = item.eventDate == null
                          ? ''
                          : DateFormat('d MMMM yyyy').format(item.eventDate!);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.imageUrl.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    item.imageUrl,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              width: 90,
                                              height: 90,
                                              color: const Color(0xffe5e7eb),
                                              child: const Icon(
                                                Icons.broken_image_outlined,
                                              ),
                                            ),
                                  ),
                                )
                              else
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: const Color(0xffe5e7eb),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.event,
                                    size: 40,
                                    color: Color(0xff6b7280),
                                  ),
                                ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.heading,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.subHeading,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    if (dateText.isNotEmpty)
                                      Text(
                                        dateText,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xff4b5563),
                                        ),
                                      ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () =>
                                                _openEventForm(event: item),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 16,
                                            ),
                                            label: const Text('Edit'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: AppColors.topBar,
                                              side: BorderSide(
                                                color: AppColors.topBar,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => _deleteEvent(item),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 16,
                                            ),
                                            label: const Text('Delete'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  Colors.red.shade700,
                                              side: BorderSide(
                                                color: Colors.red.shade300,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class EventCelebrationFormPage extends StatefulWidget {
  const EventCelebrationFormPage({super.key, this.event});

  final EventCelebration? event;

  @override
  State<EventCelebrationFormPage> createState() =>
      _EventCelebrationFormPageState();
}

class _EventCelebrationFormPageState extends State<EventCelebrationFormPage> {
  final _service = EventCelebrationService();
  final _headingController = TextEditingController();
  final _subHeadingController = TextEditingController();
  final _contentController = TextEditingController();
  final _dateController = TextEditingController();
  String _imageUrl = '';
  String _tag = 'Event';
  bool _saving = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    if (event != null) {
      _headingController.text = event.heading;
      _subHeadingController.text = event.subHeading;
      _contentController.text = event.content;
      _imageUrl = event.imageUrl;
      _tag = event.category;
      if (event.eventDate != null) {
        _dateController.text = DateFormat(
          'yyyy-MM-dd',
        ).format(event.eventDate!);
      }
    }
  }

  @override
  void dispose() {
    _headingController.dispose();
    _subHeadingController.dispose();
    _contentController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateController.text.isNotEmpty
          ? DateTime.tryParse(_dateController.text) ?? now
          : now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
  }

  Future<void> _pickImage() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;

    final file = files.first;

    try {
      setState(() => _uploading = true);

      List<int> bytes = const [];
      final path = file.path;
      if (path != null && path.isNotEmpty) {
        bytes = await File(path).readAsBytes();
      } else {
        bytes = await file.readAsBytes();
      }

      if (bytes.isEmpty) {
        throw Exception('Uploaded file data is not available.');
      }

      final url = await _service.uploadImage(bytes, file.name);
      setState(() => _imageUrl = url);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to upload the image.')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _save() async {
    final heading = _headingController.text.trim();
    final subHeading = _subHeadingController.text.trim();
    final content = _contentController.text.trim();
    if (heading.isEmpty || subHeading.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Heading, Sub Heading, and Content are required.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final model = EventCelebration(
      id: widget.event?.id,
      schoolId: EventCelebrationService.schoolId,
      heading: heading,
      imageUrl: _imageUrl,
      subHeading: subHeading,
      content: content,
      eventDate: _dateController.text.isNotEmpty
          ? DateTime.tryParse(_dateController.text)
          : null,
      category: _tag,
    );

    try {
      if (widget.event == null) {
        await _service.create(model);
      } else {
        await _service.update(widget.event!.id!, model);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      AppNotifications.showError(context, 'Unable to save the event.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = canEditKnowYourSchool(context);
    final isEditing = widget.event != null;
    final title = canEdit
        ? isEditing
              ? 'Edit Event'
              : 'Add Event'
        : 'Event Details';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'admin / other-options / know-your-school / events-celebration-edit / add-event',
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _headingController,
                readOnly: !canEdit,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Heading *'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Event Image',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Container(
                height: 180,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD1D5DB)),
                ),
                child: _imageUrl.isEmpty
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 40,
                            color: Color(0xFF6B7280),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Add an event image',
                            style: TextStyle(color: Color(0xFF6B7280)),
                          ),
                        ],
                      )
                    : Image.network(
                        _imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              if (canEdit)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _uploading ? null : _pickImage,
                      icon: _uploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        _uploading
                            ? 'Uploading...'
                            : _imageUrl.isEmpty
                            ? 'Add Image'
                            : 'Change Image',
                      ),
                    ),
                    if (_imageUrl.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => setState(() => _imageUrl = ''),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Remove'),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              TextField(
                controller: _subHeadingController,
                readOnly: !canEdit,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Sub Heading *'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contentController,
                readOnly: !canEdit,
                maxLines: 6,
                decoration: const InputDecoration(labelText: 'Event Content *'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _dateController,
                readOnly: true,
                onTap: canEdit ? _pickDate : null,
                decoration: const InputDecoration(
                  labelText: 'Event Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _tag,
                decoration: const InputDecoration(labelText: 'Event Category'),
                items:
                    const [
                          'Event',
                          'Celebration',
                          'Competition',
                          'Cultural Program',
                          'Sports',
                          'National Day',
                          'School Activity',
                          'Other',
                        ]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                onChanged: canEdit
                    ? (value) => setState(() => _tag = value ?? 'Event')
                    : null,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (canEdit) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _saving
                              ? 'Saving...'
                              : isEditing
                              ? 'Save Changes'
                              : 'Save Event',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AdminBottomNavigationBar(
        currentIndex: 0,
        onItemSelected: (_) {},
      ),
    );
  }
}
