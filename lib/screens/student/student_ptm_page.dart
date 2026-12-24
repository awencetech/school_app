import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../models/student_ptm.dart';
import '../../routes/app_routes.dart';
import '../../services/class_service.dart';
import '../../services/preferences_service.dart';
import '../../services/student_ptm_service.dart';
import '../../services/student_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';
import '../../widgets/quick_access_app_bar.dart';

class StudentPtmPage extends StatefulWidget {
  const StudentPtmPage({
    super.key,
    this.headerTitle = 'MMHS',
    this.quickAccessTitle,
    this.staffMode = false,
    this.ptmService,
  });

  final String headerTitle;
  final String? quickAccessTitle;
  final bool staffMode;
  final StudentPtmService? ptmService;

  @override
  State<StudentPtmPage> createState() => _StudentPtmPageState();
}

class _StudentPtmPageState extends State<StudentPtmPage> {
  late final StudentPtmService _service;
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final _venueController = TextEditingController();
  final _instructionsController = TextEditingController();
  List<StudentPtm> _ptms = [];
  List<_ClassOption> _classOptions = [];
  _ClassOption? _selectedClass;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  PlatformFile? _selectedImage;
  bool _loading = true;
  bool _publishing = false;
  bool _showCreateForm = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.ptmService ?? StudentPtmService();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _venueController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final token = await PreferencesService.getString('auth_user_token');
      if (token == null || token.isEmpty) {
        throw Exception('Authentication required.');
      }
      if (widget.staffMode) {
        final students = await StudentService().getStudents();
        _classOptions = _optionsFromStudents(students);
        if (_classOptions.isEmpty) {
          final classes = await ClassService().getClasses();
          _classOptions = classes
              .where((c) => c.name.trim().isNotEmpty)
              .map((c) => _ClassOption(c.id, c.name.trim()))
              .toList();
        }
      }
      _ptms = await _service.getPtms();
    } catch (error) {
      _error = error.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => _loading = false);
  }

  List<_ClassOption> _optionsFromStudents(List<StudentRecord> students) {
    final options = <_ClassOption>[];
    for (final student in students) {
      final className = student.className.trim();
      final section = student.section.trim();
      if (className.isEmpty || section.isEmpty) continue;
      final option = _ClassOption(className, section);
      if (!options.any((item) => item.value == option.value)) {
        options.add(option);
      }
    }
    options.sort((a, b) => a.value.compareTo(b.value));
    return options;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: _selectedDate ?? DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.pickFile(type: FileType.image);
    if (result != null) {
      setState(() => _selectedImage = result);
    }
  }

  Future<void> _publish() async {
    final title = _titleController.text.trim();
    final message = _messageController.text.trim();
    final venue = _venueController.text.trim();
    if (title.isEmpty ||
        message.isEmpty ||
        _selectedClass == null ||
        _selectedDate == null ||
        _selectedTime == null ||
        venue.isEmpty) {
      setState(
        () => _error =
            'Title, message, class, date, time, and venue are required.',
      );
      return;
    }
    setState(() {
      _publishing = true;
      _error = null;
    });
    try {
      final date = _selectedDate!;
      final time = _selectedTime!;
      await _service.createPtm(
        title: title,
        message: message,
        className: _selectedClass!.className,
        section: _selectedClass!.section,
        date:
            '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        time: time.format(context),
        venue: venue,
        instructions: _instructionsController.text.trim(),
        image: _selectedImage,
      );
      _titleController.clear();
      _messageController.clear();
      _venueController.clear();
      _instructionsController.clear();
      setState(() {
        _selectedClass = null;
        _selectedDate = null;
        _selectedTime = null;
        _selectedImage = null;
      });
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PTM published successfully')),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.quickAccessTitle != null
          ? QuickAccessAppBar(title: widget.quickAccessTitle!)
          : AppBar(
              backgroundColor: AppColors.topBar,
              foregroundColor: AppColors.white,
              elevation: 0,
              toolbarHeight: 58,
              automaticallyImplyLeading: false,
              leading: IconButton(
                onPressed: () => navigateBack(context),
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              centerTitle: true,
              title: Text(
                widget.headerTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
      body: _loading
          ? const Center(child: Text('Loading PTM...'))
          : RefreshIndicator(
              onRefresh: _load,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.sizeOf(context).width < 600
                          ? 16
                          : 28,
                      vertical: 20,
                    ),
                    children: [
                      Text(
                        widget.staffMode ? 'PTM' : 'PTM List',
                        style: const TextStyle(
                          fontSize: 19,
                          color: AppColors.primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_error != null)
                        _ErrorBanner(
                          message: _error!,
                          onRetry: _load,
                          retryLabel: widget.staffMode
                              ? 'Retry'
                              : l10n?.retryPtmStatus ?? 'Retry PTM status',
                        ),
                      if (widget.staffMode) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => setState(
                              () => _showCreateForm = !_showCreateForm,
                            ),
                            icon: Icon(
                              _showCreateForm
                                  ? Icons.close
                                  : Icons.add_circle_outline,
                              size: 18,
                            ),
                            label: Text(
                              _showCreateForm ? 'Close Form' : 'Create PTM',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        if (_showCreateForm) ...[
                          const SizedBox(height: 12),
                          _buildForm(),
                        ],
                        const SizedBox(height: 14),
                        const Text(
                          'Published PTMs',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (_ptms.isEmpty && _error == null)
                        Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              widget.staffMode
                                  ? 'No PTM meetings are available.'
                                  : l10n?.noPtmMeetingsAvailable ??
                                        'No PTM meetings are available.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ),
                      ..._ptms.map((ptm) => _PtmCard(ptm: ptm)),
                    ],
                  ),
                ),
              ),
            ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }

  Widget _buildForm() {
    return Column(
      children: [
        _field(_titleController, 'PTM Title'),
        _field(_messageController, 'Message', maxLines: 3),
        DropdownButtonFormField<_ClassOption>(
          initialValue: _selectedClass,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Class / Section',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
          items: _classOptions
              .map(
                (item) =>
                    DropdownMenuItem(value: item, child: Text(item.value)),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedClass = value),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(
                  _selectedDate == null
                      ? 'Select Date'
                      : _formatDate(_selectedDate!),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule, size: 16),
                label: Text(_selectedTime?.format(context) ?? 'Select Time'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _field(_venueController, 'Venue'),
        _field(_instructionsController, 'Additional Instructions', maxLines: 2),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.upload_file, size: 16),
            label: Text(_selectedImage?.name ?? 'Upload Image / Notice'),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _publishing ? null : _publish,
            child: Text(_publishing ? 'Publishing...' : 'Publish PTM'),
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    ),
  );

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _ClassOption {
  const _ClassOption(this.className, this.section);
  final String className;
  final String section;
  String get value => '$className-$section';
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Retry',
  });

  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xffffeeee),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.red.shade100),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: const TextStyle(color: Colors.red, fontSize: 12)),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh, size: 16),
          label: Text(retryLabel),
        ),
      ],
    ),
  );
}

class _PtmCard extends StatelessWidget {
  const _PtmCard({required this.ptm});
  final StudentPtm ptm;

  void _showDetails(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: _PtmDetails(ptm: ptm),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 12),
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: AppColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _showDetails(context),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    ptm.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.primaryText,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Status: ${ptm.status}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PtmInfoChip(label: 'Class', value: ptm.classSection),
                _PtmInfoChip(label: 'Date', value: ptm.date),
                _PtmInfoChip(label: 'Time', value: ptm.time),
                _PtmInfoChip(label: 'Venue', value: ptm.venue),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              ptm.message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, height: 1.45),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _showDetails(context),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PtmDetails extends StatelessWidget {
  const _PtmDetails({required this.ptm});
  final StudentPtm ptm;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: 420,
      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ptm.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(ptm.message, style: const TextStyle(fontSize: 14, height: 1.5)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PtmInfoChip(label: 'Class', value: ptm.classSection),
              _PtmInfoChip(label: 'Date', value: ptm.date),
              _PtmInfoChip(label: 'Time', value: ptm.time),
              _PtmInfoChip(label: 'Venue', value: ptm.venue),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Status: ${ptm.status}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (ptm.instructions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Instructions: ${ptm.instructions}'),
          ],
          if (ptm.imageUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  ptm.imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _PtmInfoChip extends StatelessWidget {
  const _PtmInfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
        children: [
          TextSpan(
            text: '$label  ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    ),
  );
}
