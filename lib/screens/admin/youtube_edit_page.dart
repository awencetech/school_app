import 'package:flutter/material.dart';

import '../../services/social_url_service.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/know_your_school_editor_shell.dart';

class YoutubeEditPage extends StatefulWidget {
  const YoutubeEditPage({super.key});

  @override
  State<YoutubeEditPage> createState() => _YoutubeEditPageState();
}

class _YoutubeEditPageState extends State<YoutubeEditPage> {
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
      final url = await _service.getYoutubeUrl();
      if (!mounted) return;
      setState(() {
        _controller.text = url;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Unable to load YouTube link.';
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
      setState(() => _error = 'Enter a valid YouTube URL.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.saveYoutubeUrl(value);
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
      title: 'YouTube',
      icon: Icons.ondemand_video,
      description: 'Publish the official school channel link.',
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
                    'YouTube channel URL',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Use the full public link for the school channel.',
                    style: TextStyle(color: Color(0xFF4A4A4A)),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _controller,
                    readOnly: !canEdit,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'YouTube URL *',
                      hintText: 'https://www.youtube.com/your-channel',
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
                            : const Text('Save YouTube link'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
