import 'package:flutter/material.dart';

import '../../services/social_url_service.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/know_your_school_editor_shell.dart';

class InstagramEditPage extends StatefulWidget {
  const InstagramEditPage({super.key});

  @override
  State<InstagramEditPage> createState() => _InstagramEditPageState();
}

class _InstagramEditPageState extends State<InstagramEditPage> {
  final _service = SocialUrlService();
  final _controller = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUrl();
  }

  Future<void> _loadUrl() async {
    try {
      final url = await _service.getInstagramUrl();
      if (!mounted) return;
      setState(() {
        _controller.text = url;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Unable to load Instagram link.';
        });
      }
    }
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty) {
      setState(() => _error = 'Enter a valid Instagram URL.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.saveInstagramUrl(value);
      if (mounted) {
        AppNotifications.showSaved(context);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = canEditKnowYourSchool(context);
    return KnowYourSchoolEditorShell(
      title: 'Instagram',
      icon: Icons.camera_alt,
      description: 'Connect the official school Instagram account.',
      body: _loading
          ? const EditorSurface(
              child: SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          : EditorSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Instagram profile URL',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Use the full public link for the school account.',
                    style: TextStyle(color: Color(0xFF4A4A4A)),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _controller,
                    readOnly: !canEdit,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Instagram URL *',
                      hintText: 'https://www.instagram.com/your-account',
                      prefixIcon: Icon(Icons.link),
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 18),
                  if (canEdit)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save Instagram link'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
