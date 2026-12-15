import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../models/student_attendance.dart';
import '../../routes/app_routes.dart';
import '../../services/app_state.dart';
import '../../services/student_attendance_service.dart';
import '../../services/student_request_service.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';

class StudentAttendancePage extends StatefulWidget {
  const StudentAttendancePage({
    super.key,
    this.attendanceService,
    this.requestService,
  });

  final StudentAttendanceService? attendanceService;
  final StudentRequestService? requestService;

  @override
  State<StudentAttendancePage> createState() => _StudentAttendancePageState();
}

class _StudentAttendancePageState extends State<StudentAttendancePage> {
  late final StudentAttendanceService _attendanceService;
  late final StudentRequestService _requestService;
  final _reasonController = TextEditingController();
  List<StudentAttendance> _records = const [];
  DateTime? _startDate;
  DateTime? _endDate;
  bool _loading = true;
  bool _submitting = false;
  String? _loadError;
  String? _requestError;

  @override
  void initState() {
    super.initState();
    _attendanceService = widget.attendanceService ?? StudentAttendanceService();
    _requestService = widget.requestService ?? StudentRequestService();
    _loadAttendance();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadAttendance() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final records = await _attendanceService.getReport();
      if (!mounted) return;
      setState(() {
        _records = records;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _selectDate({required bool start}) async {
    final now = DateTime.now();
    final initial = start ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = picked;
        }
      } else {
        _endDate = picked;
      }
      _requestError = null;
    });
  }

  Future<void> _submitLeaveRequest() async {
    final state = context.read<AppState>();
    if (!state.isLoggedIn ||
        state.currentUserRole?.trim().toLowerCase() != 'student') {
      setState(
        () => _requestError = 'Sign in with a student account to apply.',
      );
      return;
    }
    if (_startDate == null || _endDate == null) {
      setState(() => _requestError = 'Choose the start and end dates.');
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      setState(
        () => _requestError = 'The end date must not be before the start date.',
      );
      return;
    }
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      setState(() => _requestError = 'Enter a reason for the leave request.');
      return;
    }
    if (_submitting) return;

    setState(() {
      _submitting = true;
      _requestError = null;
    });
    try {
      await _requestService.createRequest(
        requestType: 'Leave Request',
        title:
            'Leave request ${_dateOnly(_startDate!)} to ${_dateOnly(_endDate!)}',
        description:
            'From: ${_dateOnly(_startDate!)}\n'
            'To: ${_dateOnly(_endDate!)}\n'
            'Reason: $reason',
      );
      if (!mounted) return;
      _reasonController.clear();
      setState(() {
        _startDate = null;
        _endDate = null;
        _submitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Leave request submitted for review.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _requestError = error.toString().replaceFirst('Exception: ', '');
        _submitting = false;
      });
    }
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _displayDate(DateTime? date) =>
      date == null ? 'Select date' : _dateOnly(date);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Attendance'),
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => navigateBack(
              context,
              fallbackRoute: AppRoutes.studentDashboard,
            ),
            icon: const Icon(Icons.arrow_back),
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Attendance'),
              Tab(text: 'Apply Leave'),
              Tab(text: 'Summary'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildAttendanceTab(),
            _buildLeaveTab(),
            _buildSummaryTab(),
          ],
        ),
        bottomNavigationBar: const AppBottomNavigation(),
      ),
    );
  }

  Widget _buildAttendanceTab() {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 36, color: Colors.red),
              const SizedBox(height: 12),
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _loadAttendance,
                icon: const Icon(Icons.refresh),
                label: Text(l10n?.retryAttendance ?? 'Retry attendance'),
              ),
            ],
          ),
        ),
      );
    }
    if (_records.isEmpty) {
      return Center(
        child: Text(
          l10n?.noAttendanceRecordsAvailable ??
              'No attendance records are available.',
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadAttendance,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _records.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final record = _records[index];
          final status = record.present
              ? 'Present'
              : record.status.trim().isEmpty
              ? 'Absent'
              : record.status.trim();
          return Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(
                record.present ? Icons.check_circle : Icons.event_busy,
                color: record.present ? Colors.green : Colors.deepOrange,
              ),
              title: Text(status),
              subtitle: Text(
                [
                  record.attendanceDate,
                  record.className,
                  record.reason,
                ].where((value) => value.trim().isNotEmpty).join(' • '),
              ),
              isThreeLine: record.reason.trim().isNotEmpty,
            ),
          );
        },
      ),
    );
  }

  Widget _buildLeaveTab() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text('Apply for leave', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      const Text(
        'Requests are sent to the school for review. The request is only '
        'confirmed after the school service accepts it.',
      ),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: _submitting ? null : () => _selectDate(start: true),
        icon: const Icon(Icons.calendar_today),
        label: Text('From: ${_displayDate(_startDate)}'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _submitting ? null : () => _selectDate(start: false),
        icon: const Icon(Icons.event),
        label: Text('To: ${_displayDate(_endDate)}'),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _reasonController,
        enabled: !_submitting,
        minLines: 3,
        maxLines: 5,
        decoration: const InputDecoration(
          labelText: 'Reason',
          border: OutlineInputBorder(),
          alignLabelWithHint: true,
        ),
      ),
      if (_requestError != null) ...[
        const SizedBox(height: 12),
        Text(
          _requestError!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ],
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _submitting ? null : _submitLeaveRequest,
        icon: _submitting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.send),
        label: Text(_submitting ? 'Submitting…' : 'Submit request'),
      ),
    ],
  );

  Widget _buildSummaryTab() {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadAttendance,
              icon: const Icon(Icons.refresh),
              label: Text(l10n?.retryAttendance ?? 'Retry attendance'),
            ),
          ],
        ),
      );
    }
    final presentCount = _records.where((record) => record.present).length;
    final absentCount = _records.length - presentCount;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SummaryCard(label: 'Recorded days', value: '${_records.length}'),
        const SizedBox(height: 12),
        _SummaryCard(label: 'Present', value: '$presentCount'),
        const SizedBox(height: 12),
        _SummaryCard(label: 'Not marked present', value: '$absentCount'),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}
