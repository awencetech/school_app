import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';

import '../../models/student_request.dart';
import '../../services/student_request_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';
import '../../widgets/quick_access_app_bar.dart';

class StudentCheckApprovePage extends StatefulWidget {
  const StudentCheckApprovePage({
    super.key,
    this.headerTitle = 'MMHS',
    this.quickAccessTitle,
    this.approvalMode = false,
  });

  final String headerTitle;
  final String? quickAccessTitle;
  final bool approvalMode;

  @override
  State<StudentCheckApprovePage> createState() =>
      _StudentCheckApprovePageState();
}

class _StudentCheckApprovePageState extends State<StudentCheckApprovePage> {
  bool _showMyMessages = false;
  final _requestService = StudentRequestService();
  List<StudentRequest> _requests = [];
  bool _loadingRequests = false;
  String? _requestError;

  static const List<_ApprovalMessage> _pendingMessages = [];

  @override
  void initState() {
    super.initState();
    if (widget.approvalMode) _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _loadingRequests = true;
      _requestError = null;
    });
    try {
      final requests = await _requestService.getPendingRequests();
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _loadingRequests = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingRequests = false;
        _requestError = 'Unable to load student requests.';
      });
    }
  }

  Future<void> _updateRequest(StudentRequest request, String status) async {
    try {
      await _requestService.updateStatus(id: request.id, status: status);
      if (!mounted) return;
      await _loadRequests();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Request $status successfully.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update request status.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.quickAccessTitle != null
          ? QuickAccessAppBar(title: widget.quickAccessTitle!)
          : AppBar(
              backgroundColor: const Color(0xff34395f),
              elevation: 0,
              toolbarHeight: 44,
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
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text(
              'Messages to Approve',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
          ),
          const Divider(height: 1),
          Row(
            children: [
              Expanded(
                child: _Tab(
                  label: 'Super Approver',
                  selected: !_showMyMessages,
                  onTap: () => setState(() => _showMyMessages = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Tab(
                  label: 'My Message',
                  selected: _showMyMessages,
                  onTap: () => setState(() => _showMyMessages = true),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              _showMyMessages
                  ? 'No Messages Pending Approval'
                  : 'Messages to approve as Super Approver',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          Expanded(
            child: widget.approvalMode
                ? _buildRequestApprovalList()
                : _showMyMessages
                ? const Center(child: Text('No messages available.'))
                : _pendingMessages.isEmpty
                ? const Center(child: Text('No notices available.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    itemCount: _pendingMessages.length,
                    itemBuilder: (context, index) =>
                        _ApprovalCard(message: _pendingMessages[index]),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }

  Widget _buildRequestApprovalList() {
    if (_loadingRequests) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_requestError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_requestError!),
            const SizedBox(height: 8),
            TextButton(onPressed: _loadRequests, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_requests.isEmpty) {
      return const Center(child: Text('No student requests pending approval.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      itemCount: _requests.length,
      itemBuilder: (context, index) {
        final request = _requests[index];
        return _StudentRequestApprovalCard(
          request: request,
          onApprove: () => _updateRequest(request, 'Approved'),
          onReject: () => _updateRequest(request, 'Rejected'),
        );
      },
    );
  }
}

class _StudentRequestApprovalCard extends StatelessWidget {
  const _StudentRequestApprovalCard({
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  final StudentRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final date = request.createdAt;
    final dateText = date == null
        ? ''
        : '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: const Color(0xffdddddd)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xffeef1f6),
                child: Icon(
                  Icons.person_outline,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Student: ${request.studentName.isEmpty ? request.studentUsername : request.studentName}\nUsername: ${request.studentUsername}\nRequest Type: ${request.requestType}\nDate: $dateText',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            request.title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            request.description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Pending',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF9A5700),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.end,
            runAlignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onReject,
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Reject'),
              ),
              FilledButton.icon(
                onPressed: onApprove,
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Approve'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.white : AppColors.background,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.primary : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({required this.message});

  final _ApprovalMessage message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.fromLTRB(4, 5, 4, 4),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffdddddd)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xffeeeeee),
                child: Icon(
                  Icons.person_outline,
                  size: 25,
                  color: Color(0xffcccccc),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.title,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xff087ff5),
                      ),
                    ),
                    Text(
                      message.details,
                      style: const TextStyle(
                        fontSize: 7,
                        height: 1.2,
                        color: Color(0xff355c8a),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            message.body,
            style: const TextStyle(
              fontSize: 10,
              height: 1.25,
              color: Color(0xff333333),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                ),
                child: const Text('Edit', style: TextStyle(fontSize: 7)),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                ),
                child: const Text(
                  'Approve as Super Approver',
                  style: TextStyle(fontSize: 7, color: Color(0xff087ff5)),
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                ),
                child: const Text(
                  'Not Approve',
                  style: TextStyle(fontSize: 7, color: Color(0xff087ff5)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ApprovalMessage {
  const _ApprovalMessage(this.title, this.details, this.body);

  final String title;
  final String details;
  final String body;
}
