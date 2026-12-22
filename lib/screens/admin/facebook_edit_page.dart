import 'package:flutter/material.dart';

import '../../services/social_url_service.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/know_your_school_editor_shell.dart';

class FacebookEditPage extends StatefulWidget {
  const FacebookEditPage({super.key});

  @override
  State<FacebookEditPage> createState() => _FacebookEditPageState();
}

class _FacebookEditPageState extends State<FacebookEditPage> {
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
      final url = await _service.getFacebookUrl();
      if (!mounted) return;
      setState(() {
        _controller.text = url;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load Facebook link.';
      });
    }
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty) {
      setState(() => _error = 'Enter a valid Facebook URL.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.saveFacebookUrl(value);
      if (!mounted) return;
      AppNotifications.showSaved(context);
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
      title: 'Facebook',
      icon: Icons.facebook,
      description: 'Keep the school Facebook page link current.',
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
                    'Facebook page URL',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Use the full public link for the school page.',
                    style: TextStyle(color: Color(0xFF4A4A4A)),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _controller,
                    readOnly: !canEdit,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Facebook URL *',
                      hintText: 'https://www.facebook.com/your-page',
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
                            : const Text('Save Facebook link'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
