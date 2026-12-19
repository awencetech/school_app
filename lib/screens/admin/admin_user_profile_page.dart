import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../routes/app_routes.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/app_state.dart';
import '../../services/user_service.dart';
import '../../theme/app_colors.dart';

/// Model for user profile data
class UserProfileData {
  String? profilePhotoUrl;
  String fullName;
  String email;
  String phoneNumber;
  String username;
  String classRole;

  UserProfileData({
    this.profilePhotoUrl,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.username,
    required this.classRole,
  });

  UserProfileData copyWith({
    String? profilePhotoUrl,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? username,
    String? classRole,
  }) {
    return UserProfileData(
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      username: username ?? this.username,
      classRole: classRole ?? this.classRole,
    );
  }
}

class AdminUserProfilePage extends StatefulWidget {
  const AdminUserProfilePage({super.key});

  @override
  State<AdminUserProfilePage> createState() => _AdminUserProfilePageState();
}

class _AdminUserProfilePageState extends State<AdminUserProfilePage> {
  late UserProfileData _profileData;
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isLoading = false;

  // Form controllers for editing
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _usernameController;

  // Image selection fields
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _initializeProfileData();
    _fullNameController = TextEditingController(text: _profileData.fullName);
    _emailController = TextEditingController(text: _profileData.email);
    _phoneController = TextEditingController(text: _profileData.phoneNumber);
    _usernameController = TextEditingController(text: _profileData.username);
    _loadProfile();
  }

  void _initializeProfileData() {
    final appState = context.read<AppState>();
    final email = appState.currentUserEmail ?? appState.currentUserId ?? '';
    final role = appState.currentUserRole ?? 'Administrator';
    _selectedImageBytes = appState.profileImageBytes;
    _profileData = UserProfileData(
      profilePhotoUrl: appState.currentUserProfileImageUrl,
      fullName: role.isNotEmpty
          ? role[0].toUpperCase() + role.substring(1)
          : 'Administrator',
      email: email,
      phoneNumber: '',
      username: email.contains('@') ? email.split('@').first : email,
      classRole: role,
    );
  }

  Future<void> _loadProfile() async {
    final userId = context.read<AppState>().currentUserId;
    if (userId == null || userId.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final user = await _userService.getUserById(userId);
      if (!mounted) return;
      final appState = context.read<AppState>();
      final imageUrl = user.profileImageUrl.trim().isNotEmpty
          ? user.profileImageUrl.trim()
          : (appState.currentUserProfileImageUrl ?? '');
      setState(() {
        _profileData = _profileData.copyWith(
          profilePhotoUrl: imageUrl.isEmpty ? null : imageUrl,
          fullName: user.fullName.trim().isEmpty
              ? _profileData.fullName
              : user.fullName.trim(),
          email: user.email,
          phoneNumber: user.phoneNumber,
          username: user.email.contains('@')
              ? user.email.split('@').first
              : user.userId,
          classRole: user.role,
        );
        _fullNameController.text = _profileData.fullName;
        _emailController.text = _profileData.email;
        _phoneController.text = _profileData.phoneNumber;
        _usernameController.text = _profileData.username;
      });
      if (imageUrl.isNotEmpty &&
          imageUrl != appState.currentUserProfileImageUrl) {
        await appState.updateCurrentUserProfile(
          email: user.email,
          profileImageUrl: imageUrl,
        );
      }
    } catch (_) {
      // Keep the locally restored profile available when the API is offline.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _toggleEditMode() {
    if (_isEditing) {
      // Cancel editing - reset to original values
      _fullNameController.text = _profileData.fullName;
      _emailController.text = _profileData.email;
      _phoneController.text = _profileData.phoneNumber;
      _usernameController.text = _profileData.username;
      _selectedImageBytes = context.read<AppState>().profileImageBytes;
      _selectedImageName = null;
    }
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  Future<void> _saveChanges() async {
    if (_fullNameController.text.trim().isEmpty) {
      _showErrorDialog('Full Name cannot be empty');
      return;
    }
    if (_emailController.text.trim().isEmpty) {
      _showErrorDialog('Email cannot be empty');
      return;
    }
    if (_usernameController.text.trim().isEmpty) {
      _showErrorDialog('Username cannot be empty');
      return;
    }

    // Validate email format
    if (!_isValidEmail(_emailController.text.trim())) {
      _showErrorDialog('Please enter a valid email address');
      return;
    }

    final appState = context.read<AppState>();
    final userId = appState.currentUserId;
    if (userId == null || userId.isEmpty) {
      _showErrorDialog('Unable to identify the signed-in user.');
      return;
    }
    setState(() => _isSaving = true);
    try {
      var imageUrl = _profileData.profilePhotoUrl ?? '';
      if (_selectedImageBytes != null) {
        imageUrl = await _userService.uploadProfileImage(
          fileName: _selectedImageName ?? 'profile-image.jpg',
          bytes: _selectedImageBytes!,
        );
      }
      final updated = await _userService.updateUser(
        userId,
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        profileImageUrl: imageUrl,
      );
      await appState.updateCurrentUserProfile(
        email: updated.email,
        profileImageUrl: updated.profileImageUrl,
      );
      if (_selectedImageBytes != null) {
        appState.setProfileImageBytes(_selectedImageBytes);
      }
      if (!mounted) return;
      setState(() {
        _profileData = _profileData.copyWith(
          profilePhotoUrl: updated.profileImageUrl.isEmpty
              ? null
              : updated.profileImageUrl,
          fullName: updated.fullName,
          email: updated.email,
          phoneNumber: updated.phoneNumber,
          username: updated.email.contains('@')
              ? updated.email.split('@').first
              : updated.userId,
        );
        _fullNameController.text = _profileData.fullName;
        _emailController.text = _profileData.email;
        _phoneController.text = _profileData.phoneNumber;
        _usernameController.text = _profileData.username;
        _selectedImageBytes = null;
        _selectedImageName = null;
        _isEditing = false;
      });
      _showSuccessDialog('Profile updated successfully');
    } catch (error) {
      if (mounted) _showErrorDialog('Unable to save profile: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  void _showErrorDialog(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessDialog(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (file == null) return;

      // Read file bytes for display
      final bytes = await file.readAsBytes();

      // Validate file size (limit to 5MB)
      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        if (mounted) {
          _showErrorDialog('Image size must be less than 5MB');
        }
        return;
      }

      if (mounted) {
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = file.name;
        });
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error picking image: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopWeb = kIsWeb && MediaQuery.sizeOf(context).width >= 768;
    final profileContent = Column(
      crossAxisAlignment: isDesktopWeb
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: [
        // Profile Photo Section
        Center(
          child: Column(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  border: Border.all(color: AppColors.border, width: 2),
                  borderRadius: BorderRadius.circular(60),
                ),
                child: _selectedImageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.memory(
                          _selectedImageBytes!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : (_profileData.profilePhotoUrl?.trim().isNotEmpty ?? false)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.network(
                          _profileData.profilePhotoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 42,
                              ),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.person,
                          size: 60,
                          color: AppColors.hintText,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              if (_isEditing)
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.camera_alt, size: 16),
                  label: const Text('Change Photo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blueButton,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        const SizedBox(height: 24),

        // Profile Information Section
        if (!_isEditing)
          _buildViewMode(isDesktopWeb)
        else
          _buildEditMode(isDesktopWeb),

        const SizedBox(height: 24),

        // Action Buttons
        Center(
          child: Column(
            children: [
              SizedBox(
                width: isDesktopWeb ? 260 : double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _toggleEditMode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isEditing
                        ? AppColors.border
                        : AppColors.blueButton,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(
                    _isSaving
                        ? 'Saving…'
                        : _isEditing
                        ? 'Cancel'
                        : 'Edit Profile',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: isDesktopWeb ? 260 : double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      _isSaving ? 'Saving…' : 'Save Changes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: isDesktopWeb ? const Color(0xFFF2F5F9) : null,
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        title: const Text('User Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => navigateBack(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isDesktopWeb ? 28 : 16),
        child: isDesktopWeb
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE1E7EF)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x101C2B43),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: profileContent,
                  ),
                ),
              )
            : profileContent,
      ),
    );
  }

  Widget _buildViewMode(bool desktop) {
    return _profileFields(desktop, [
      _buildProfileField('Full Name', _profileData.fullName),
      _buildProfileField('Email', _profileData.email),
      _buildProfileField('Phone Number', _profileData.phoneNumber),
      _buildProfileField('Username', _profileData.username),
      _buildProfileField('Class / Role', _profileData.classRole),
    ]);
  }

  Widget _buildEditMode(bool desktop) {
    return _profileFields(desktop, [
      _buildEditField('Full Name', _fullNameController),
      _buildEditField('Email', _emailController),
      _buildEditField('Phone Number', _phoneController),
      _buildProfileField('Username', _profileData.username),
      _buildProfileField('Class / Role', _profileData.classRole),
    ]);
  }

  Widget _profileFields(bool desktop, List<Widget> fields) {
    if (!desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < fields.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            fields[i],
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final fieldWidth = (constraints.maxWidth - 16) / 2;
        return Wrap(
          spacing: 16,
          runSpacing: 14,
          children: [
            for (var i = 0; i < fields.length; i++)
              SizedBox(
                width: i == fields.length - 1 && fields.length.isOdd
                    ? constraints.maxWidth
                    : fieldWidth,
                child: fields[i],
              ),
          ],
        );
      },
    );
  }

  Widget _buildProfileField(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.hintText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.trim().isEmpty ? 'Not provided' : value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Enter $label',
            hintStyle: const TextStyle(fontSize: 12, color: AppColors.hintText),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(
                color: AppColors.blueButton,
                width: 2,
              ),
            ),
          ),
          style: const TextStyle(fontSize: 13),
        ),
      ],
    );
  }
}
