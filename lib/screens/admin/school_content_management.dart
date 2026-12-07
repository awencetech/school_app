import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../theme/app_colors.dart';
import '../../models/management_member.dart';
import '../../services/school_config_service.dart';
import '../../utils/safe_image_helper.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../routes/app_routes.dart';

enum _FixedLeader { founder, secretary, headmaster }

class SchoolContentManagementScreen extends StatefulWidget {
  const SchoolContentManagementScreen({super.key});

  @override
  State<SchoolContentManagementScreen> createState() =>
      _SchoolContentManagementScreenState();
}

class _SchoolContentManagementScreenState
    extends State<SchoolContentManagementScreen> {
  final TextEditingController _founderNameController = TextEditingController();
  final TextEditingController _founderDesignationController =
      TextEditingController();
  final TextEditingController _founderVisionTitleController =
      TextEditingController();
  final TextEditingController _founderVisionDescriptionController =
      TextEditingController();
  final TextEditingController _secretaryNameController =
      TextEditingController();
  final TextEditingController _secretaryDesignationController =
      TextEditingController();
  final TextEditingController _secretaryWelcomeTitleController =
      TextEditingController();
  final TextEditingController _secretaryWelcomeMessageController =
      TextEditingController();
  final TextEditingController _headmasterNameController =
      TextEditingController();
  final TextEditingController _headmasterDesignationController =
      TextEditingController();
  final TextEditingController _headmasterMessageTitleController =
      TextEditingController();
  final TextEditingController _headmasterMessageController =
      TextEditingController();

  late final SchoolConfigService _config;
  String? _founderPhotoBase64;
  String? _secretaryPhotoBase64;
  String? _headmasterPhotoBase64;
  List<ManagementMember> _managementMembers = [];
  bool _hasUserEdited = false;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _config = context.read<SchoolConfigService>();
    _syncControllersFromConfig();
    _config.addListener(_syncControllersFromConfig);
    _addUserEditListeners();
  }

  @override
  void dispose() {
    _config.removeListener(_syncControllersFromConfig);
    _founderNameController.dispose();
    _founderDesignationController.dispose();
    _founderVisionTitleController.dispose();
    _founderVisionDescriptionController.dispose();
    _secretaryNameController.dispose();
    _secretaryDesignationController.dispose();
    _secretaryWelcomeTitleController.dispose();
    _secretaryWelcomeMessageController.dispose();
    _headmasterNameController.dispose();
    _headmasterDesignationController.dispose();
    _headmasterMessageTitleController.dispose();
    _headmasterMessageController.dispose();
    super.dispose();
  }

  void _addUserEditListeners() {
    for (final controller in [
      _founderNameController,
      _founderDesignationController,
      _founderVisionTitleController,
      _founderVisionDescriptionController,
      _secretaryNameController,
      _secretaryDesignationController,
      _secretaryWelcomeTitleController,
      _secretaryWelcomeMessageController,
      _headmasterNameController,
      _headmasterDesignationController,
      _headmasterMessageTitleController,
      _headmasterMessageController,
    ]) {
      controller.addListener(() {
        if (!_isSyncing) {
          _hasUserEdited = true;
        }
      });
    }
  }

  void _syncControllersFromConfig() {
    if (!mounted || _hasUserEdited) return;
    _isSyncing = true;
    _founderNameController.text = _config.founderName;
    _founderDesignationController.text = _config.founderDesignation;
    _founderVisionTitleController.text = _config.founderVisionTitle;
    _founderVisionDescriptionController.text = _config.founderVisionDescription;
    _secretaryNameController.text = _config.secretaryName;
    _secretaryDesignationController.text = _config.secretaryDesignation;
    _secretaryWelcomeTitleController.text = _config.secretaryWelcomeTitle;
    _secretaryWelcomeMessageController.text = _config.secretaryWelcomeMessage;
    _headmasterNameController.text = _config.headmasterName;
    _headmasterDesignationController.text = _config.headmasterDesignation;
    _headmasterMessageTitleController.text = _config.headmasterMessageTitle;
    _headmasterMessageController.text = _config.headmasterMessage;
    _founderPhotoBase64 = _config.founderPhotoBase64;
    _secretaryPhotoBase64 = _config.secretaryPhotoBase64;
    _headmasterPhotoBase64 = _config.headmasterPhotoBase64;
    _managementMembers = List<ManagementMember>.from(_config.managementMembers);
    _isSyncing = false;
    setState(() {});
  }

  Future<void> _pickImage(void Function(String?) updater) async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result.isEmpty) return;
    final file = result.first;
    final bytes = await file.readAsBytes();
    updater(base64Encode(bytes));
  }

  ManagementMember _fixedLeaderMember(_FixedLeader leader) {
    switch (leader) {
      case _FixedLeader.founder:
        return ManagementMember(
          id: 'founder',
          photoBase64: _founderPhotoBase64 ?? '',
          name: _founderNameController.text,
          designation: _founderDesignationController.text,
          title: _founderVisionTitleController.text,
          description: _founderVisionDescriptionController.text,
        );
      case _FixedLeader.secretary:
        return ManagementMember(
          id: 'secretary',
          photoBase64: _secretaryPhotoBase64 ?? '',
          name: _secretaryNameController.text,
          designation: _secretaryDesignationController.text,
          title: _secretaryWelcomeTitleController.text,
          description: _secretaryWelcomeMessageController.text,
        );
      case _FixedLeader.headmaster:
        return ManagementMember(
          id: 'headmaster',
          photoBase64: _headmasterPhotoBase64 ?? '',
          name: _headmasterNameController.text,
          designation: _headmasterDesignationController.text,
          title: _headmasterMessageTitleController.text,
          description: _headmasterMessageController.text,
        );
    }
  }

  String _fixedLeaderTitle(_FixedLeader leader) {
    switch (leader) {
      case _FixedLeader.founder:
        return 'Founder Details';
      case _FixedLeader.secretary:
        return 'Secretary Details';
      case _FixedLeader.headmaster:
        return 'Headmaster Details';
    }
  }

  void _applyFixedLeader(_FixedLeader leader, ManagementMember member) {
    switch (leader) {
      case _FixedLeader.founder:
        _founderPhotoBase64 = member.photoBase64;
        _founderNameController.text = member.name;
        _founderDesignationController.text = member.designation;
        _founderVisionTitleController.text = member.title;
        _founderVisionDescriptionController.text = member.description;
      case _FixedLeader.secretary:
        _secretaryPhotoBase64 = member.photoBase64;
        _secretaryNameController.text = member.name;
        _secretaryDesignationController.text = member.designation;
        _secretaryWelcomeTitleController.text = member.title;
        _secretaryWelcomeMessageController.text = member.description;
      case _FixedLeader.headmaster:
        _headmasterPhotoBase64 = member.photoBase64;
        _headmasterNameController.text = member.name;
        _headmasterDesignationController.text = member.designation;
        _headmasterMessageTitleController.text = member.title;
        _headmasterMessageController.text = member.description;
    }
    _hasUserEdited = true;
  }

  Future<void> _editFixedLeader(_FixedLeader leader) async {
    await _showMemberDialog(
      member: _fixedLeaderMember(leader),
      dialogTitle: 'Edit ${_fixedLeaderTitle(leader)}',
      onSaved: (member) => _applyFixedLeader(leader, member),
    );
  }

  Future<bool> _confirmDelete(String title) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text('Delete $title?'),
            content: const Text(
              'This information will be removed when you save school content.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _deleteFixedLeader(_FixedLeader leader) async {
    if (!await _confirmDelete(_fixedLeaderTitle(leader)) || !mounted) return;
    _applyFixedLeader(
      leader,
      ManagementMember(
        id: leader.name,
        photoBase64: '',
        name: '',
        designation: '',
        title: '',
        description: '',
      ),
    );
    setState(() {});
  }

  Future<void> _deleteManagementMember(int index) async {
    if (index < 0 || index >= _managementMembers.length) return;
    final member = _managementMembers[index];
    final title = member.name.trim().isEmpty ? 'this member' : member.name;
    if (!await _confirmDelete(title) || !mounted) return;
    setState(() {
      _managementMembers.removeAt(index);
      _hasUserEdited = true;
    });
  }

  void _moveManagementMember(int sourceIndex, int targetIndex) {
    if (sourceIndex == targetIndex ||
        sourceIndex < 0 ||
        targetIndex < 0 ||
        sourceIndex >= _managementMembers.length ||
        targetIndex >= _managementMembers.length) {
      return;
    }

    setState(() {
      final member = _managementMembers.removeAt(sourceIndex);
      _managementMembers.insert(targetIndex, member);
      _hasUserEdited = true;
    });
  }

  Future<void> _showMemberDetails(
    ManagementMember member, {
    required String profileTitle,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        profileTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close details',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: _buildProfileImage(
                    member.photoBase64,
                    width: 160,
                    height: 220,
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetail('Name', member.name),
                _buildDetail('Designation', member.designation),
                _buildDetail('Title', member.title),
                _buildDetail('Description', member.description),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.hintText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value.trim().isEmpty ? 'Not provided' : value,
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ],
      ),
    );
  }

  Future<void> _showMemberDialog({
    ManagementMember? member,
    int? index,
    String? dialogTitle,
    ValueChanged<ManagementMember>? onSaved,
  }) async {
    final nameController = TextEditingController(text: member?.name ?? '');
    final designationController = TextEditingController(
      text: member?.designation ?? '',
    );
    final titleController = TextEditingController(text: member?.title ?? '');
    final descriptionController = TextEditingController(
      text: member?.description ?? '',
    );
    String? memberPhotoBase64 = member?.photoBase64;
    ManagementMember? updatedMember;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            final hasPhoto = memberPhotoBase64?.isNotEmpty == true;
            final fieldBorder = OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade400),
            );

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        dialogTitle ??
                            (index == null && member == null
                                ? 'Add Member'
                                : 'Edit Member'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Member Photo',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await _pickImage((base64) {
                            setState(() {
                              memberPhotoBase64 = base64;
                            });
                          });
                        },
                        icon: const Icon(Icons.upload_file),
                        label: Text(
                          hasPhoto ? 'Replace Image' : 'Upload Image',
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: _buildProfileImage(
                          memberPhotoBase64,
                          width: 110,
                          height: 148,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Name',
                          border: fieldBorder,
                          enabledBorder: fieldBorder,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: designationController,
                        decoration: InputDecoration(
                          labelText: 'Designation',
                          border: fieldBorder,
                          enabledBorder: fieldBorder,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: 'Vision Title',
                          border: fieldBorder,
                          enabledBorder: fieldBorder,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Vision Description',
                          border: fieldBorder,
                          enabledBorder: fieldBorder,
                        ),
                        maxLines: 4,
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              updatedMember = ManagementMember(
                                id:
                                    member?.id ??
                                    DateTime.now().millisecondsSinceEpoch
                                        .toString(),
                                photoBase64: memberPhotoBase64 ?? '',
                                name: nameController.text.trim(),
                                designation: designationController.text.trim(),
                                title: titleController.text.trim(),
                                description: descriptionController.text.trim(),
                              );
                              Navigator.of(dialogContext).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(88, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('Save'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    designationController.dispose();
    titleController.dispose();
    descriptionController.dispose();

    final savedMember = updatedMember;
    if (savedMember != null) {
      if (onSaved != null) {
        onSaved(savedMember);
      } else if (index == null) {
        _managementMembers.add(savedMember);
      } else if (index >= 0 && index < _managementMembers.length) {
        _managementMembers[index] = savedMember;
      }
      _hasUserEdited = true;
      setState(() {});
    }
  }

  Future<void> _saveContent() async {
    final founderVisionText = _founderVisionDescriptionController.text.trim();
    final secretaryVisionText = _secretaryWelcomeMessageController.text.trim();
    final headmasterVisionText = _headmasterMessageController.text.trim();

    final config = context.read<SchoolConfigService>();
    final saved = await config.save(
      founderPhotoBase64: _founderPhotoBase64,
      clearFounderPhoto: _founderPhotoBase64?.isEmpty == true,
      founderName: _founderNameController.text.trim(),
      founderDesignation: _founderDesignationController.text.trim(),
      founderVisionTitle: _founderVisionTitleController.text.trim(),
      founderVisionDescription: founderVisionText,
      secretaryPhotoBase64: _secretaryPhotoBase64,
      clearSecretaryPhoto: _secretaryPhotoBase64?.isEmpty == true,
      secretaryName: _secretaryNameController.text.trim(),
      secretaryDesignation: _secretaryDesignationController.text.trim(),
      secretaryWelcomeTitle: _secretaryWelcomeTitleController.text.trim(),
      secretaryWelcomeMessage: secretaryVisionText,
      headmasterPhotoBase64: _headmasterPhotoBase64,
      clearHeadmasterPhoto: _headmasterPhotoBase64?.isEmpty == true,
      headmasterName: _headmasterNameController.text.trim(),
      headmasterDesignation: _headmasterDesignationController.text.trim(),
      headmasterMessageTitle: _headmasterMessageTitleController.text.trim(),
      headmasterMessage: headmasterVisionText,
      managementMembers: _managementMembers,
    );

    if (!mounted) return;
    if (saved) {
      setState(() {
        _hasUserEdited = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('School content saved successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save school content. Please try again.'),
        ),
      );
    }
  }

  Widget _buildSectionHeading(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _profileImagePlaceholder({bool loading = false}) {
    return Container(
      color: AppColors.divider,
      child: Center(
        child: loading
            ? const CircularProgressIndicator(strokeWidth: 2)
            : const Icon(
                Icons.person_outline,
                size: 44,
                color: AppColors.hintText,
              ),
      ),
    );
  }

  Widget _buildProfileImage(
    String? source, {
    double width = 110,
    required double height,
    Key? key,
  }) {
    final imageSource = source?.trim();
    Widget image;

    if (SafeImageHelper.isValidHttpUrl(imageSource)) {
      image = Image.network(
        imageSource!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _profileImagePlaceholder(loading: true);
        },
        errorBuilder: (context, error, stackTrace) =>
            _profileImagePlaceholder(),
      );
    } else {
      final bytes = SafeImageHelper.safeBase64Decode(imageSource);
      image = bytes == null
          ? _profileImagePlaceholder()
          : Image.memory(
              bytes,
              width: width,
              height: height,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (context, error, stackTrace) =>
                  _profileImagePlaceholder(),
            );
    }

    return ClipRRect(
      key: key,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(width: width, height: height, child: image),
    );
  }

  Widget _buildProfileAction({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: IconButton(
        tooltip: tooltip,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
      ),
    );
  }

  Widget _buildProfileCard({
    required String profileTitle,
    required String role,
    required ManagementMember member,
    required VoidCallback onView,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    String? actionLabel,
  }) {
    final label = actionLabel ?? profileTitle;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: _buildProfileImage(
                member.photoBase64,
                width: 110,
                height: 125,
                key: const ValueKey('school-leadership-photo-preview'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              member.name.trim().isEmpty
                  ? 'Name not provided'
                  : member.name.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (member.designation.trim().isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                member.designation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else ...[
              const SizedBox(height: 2),
              Text(
                role,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.hintText,
                ),
              ),
            ],
            const SizedBox(height: 4),
            const Divider(height: 1),
            Row(
              children: [
                _buildProfileAction(
                  tooltip: 'View $label',
                  icon: Icons.visibility_outlined,
                  onPressed: onView,
                ),
                _buildProfileAction(
                  tooltip: 'Edit $label',
                  icon: Icons.edit_outlined,
                  onPressed: onEdit,
                ),
                _buildProfileAction(
                  tooltip: 'Delete $label',
                  icon: Icons.delete_outline,
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveProfileGrid(
    List<Widget> Function(double cardWidth) buildCards,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = constraints.maxWidth >= 600 ? 3 : 2;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - (columnCount - 1) * spacing) / columnCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: buildCards(cardWidth),
        );
      },
    );
  }

  Widget _buildFixedLeaderGrid() {
    return _buildResponsiveProfileGrid(
      (cardWidth) => [
        for (final leader in _FixedLeader.values)
          SizedBox(
            width: cardWidth,
            child: Builder(
              builder: (context) {
                final member = _fixedLeaderMember(leader);
                final title = _fixedLeaderTitle(leader);
                return _buildProfileCard(
                  profileTitle: title,
                  role: switch (leader) {
                    _FixedLeader.founder => 'Founder',
                    _FixedLeader.secretary => 'Secretary',
                    _FixedLeader.headmaster => 'Headmaster',
                  },
                  member: member,
                  onView: () => _showMemberDetails(member, profileTitle: title),
                  onEdit: () => _editFixedLeader(leader),
                  onDelete: () => _deleteFixedLeader(leader),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildManagementMemberCard(
    ManagementMember member,
    int index,
    double cardWidth,
  ) {
    final title = member.name.trim().isEmpty
        ? 'Management Member'
        : member.name;
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) =>
          details.data != index &&
          details.data >= 0 &&
          details.data < _managementMembers.length,
      onAcceptWithDetails: (details) =>
          _moveManagementMember(details.data, index),
      builder: (context, candidates, rejected) => LongPressDraggable<int>(
        data: index,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: cardWidth,
            child: _buildProfileCard(
              profileTitle: 'Management Member',
              role: 'Management Member',
              actionLabel: title,
              member: member,
              onView: () {},
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.35,
          child: _buildProfileCard(
            profileTitle: 'Management Member',
            role: 'Management Member',
            actionLabel: title,
            member: member,
            onView: () {},
            onEdit: () {},
            onDelete: () {},
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: candidates.isNotEmpty
                ? Border.all(color: AppColors.topBar, width: 2)
                : null,
            borderRadius: BorderRadius.circular(16),
          ),
          child: _buildProfileCard(
            profileTitle: 'Management Member',
            role: 'Management Member',
            actionLabel: title,
            member: member,
            onView: () => _showMemberDetails(member, profileTitle: title),
            onEdit: () => _showMemberDialog(member: member, index: index),
            onDelete: () => _deleteManagementMember(index),
          ),
        ),
      ),
    );
  }

  Widget _buildAddMemberCard() {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showMemberDialog(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_circle_outline,
                size: 36,
                color: AppColors.hintText,
              ),
              const SizedBox(height: 8),
              Text(
                'Add Member',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.hintText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'Add a leadership profile',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.hintText,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManagementMembersGrid() {
    return _buildResponsiveProfileGrid(
      (cardWidth) => [
        for (var index = 0; index < _managementMembers.length; index++)
          SizedBox(
            width: cardWidth,
            child: _buildManagementMemberCard(
              _managementMembers[index],
              index,
              cardWidth,
            ),
          ),
        SizedBox(width: cardWidth, child: _buildAddMemberCard()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'School Content Management',
            maxLines: 1,
            softWrap: false,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
            } else {
              navigator.pushReplacementNamed(AppRoutes.adminMainEdit);
            }
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSectionHeading('School Leadership'),
            _buildFixedLeaderGrid(),
            _buildSectionHeading('Management Members'),
            _buildManagementMembersGrid(),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveContent,
              icon: const Icon(Icons.save),
              label: const Text('Save Content'),
            ),
          ],
        ),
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
