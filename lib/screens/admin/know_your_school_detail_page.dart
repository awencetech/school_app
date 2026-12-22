import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../services/school_config_service.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/know_your_school_editor_shell.dart';

class KnowYourSchoolDetailPage extends StatefulWidget {
  const KnowYourSchoolDetailPage({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  static String normalizeWebsiteUrl(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return '';

    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasScheme) {
      return uri.toString();
    }

    final withScheme =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
        ? trimmed
        : 'https://$trimmed';
    final directUri = Uri.tryParse(withScheme);
    return directUri != null &&
            (directUri.hasScheme || directUri.host.isNotEmpty)
        ? directUri.toString()
        : trimmed;
  }

  @override
  State<KnowYourSchoolDetailPage> createState() =>
      _KnowYourSchoolDetailPageState();
}

class _KnowYourSchoolDetailPageState extends State<KnowYourSchoolDetailPage> {
  late final TextEditingController _websiteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final config = context.read<SchoolConfigService>();
    _websiteController = TextEditingController(text: config.websiteUrl);
  }

  @override
  void dispose() {
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _saveWebsite() async {
    final url = KnowYourSchoolDetailPage.normalizeWebsiteUrl(
      _websiteController.text,
    );
    final config = context.read<SchoolConfigService>();

    setState(() => _isSaving = true);
    final saved = await config.save(website: url);
    if (!mounted) return;

    setState(() => _isSaving = false);
    if (saved) {
      AppNotifications.showSaved(
        context,
        message: url.isEmpty ? 'Website link cleared.' : 'Saved successfully!',
      );
    } else {
      AppNotifications.showError(
        context,
        'Unable to save the website link. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWebsitePage = widget.title.toLowerCase() == 'website';
    final canEdit = canEditKnowYourSchool(context);

    return KnowYourSchoolEditorShell(
      title: widget.title,
      icon: widget.icon,
      description: isWebsitePage
          ? 'Add the official school website link used across the app.'
          : 'Manage the selected Know Your School content.',
      body: isWebsitePage
          ? EditorSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Website link',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter the complete public address for your school website.',
                    style: TextStyle(color: Color(0xFF4A4A4A)),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _websiteController,
                    readOnly: !canEdit,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Website URL',
                      hintText: 'https://',
                      prefixIcon: Icon(Icons.link),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (canEdit)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _saveWebsite,
                        icon: Icon(
                          _isSaving ? Icons.hourglass_top : Icons.save_outlined,
                        ),
                        label: Text(
                          _isSaving ? 'Saving...' : 'Save website link',
                        ),
                      ),
                    ),
                ],
              ),
            )
          : EditorSurface(
              child: Text(
                'No content added yet for ${widget.title}.',
                style: const TextStyle(color: Color(0xFF4A4A4A)),
              ),
            ),
    );
  }
}
