import 'package:flutter/material.dart';

import '../../services/social_url_service.dart';
import '../../utils/app_notifications.dart';
import '../../widgets/know_your_school_editor_shell.dart';

class WhatsappEditPage extends StatefulWidget {
  const WhatsappEditPage({super.key});

  @override
  State<WhatsappEditPage> createState() => _WhatsappEditPageState();
}

class _WhatsappEditPageState extends State<WhatsappEditPage> {
  final _service = SocialUrlService();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final config = await _service.getWhatsappConfig();
      if (!mounted) return;
      setState(() {
        _phoneController.text = config['phoneNumber'] ?? '';
        _messageController.text = config['text'] ?? '';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load WhatsApp configuration.';
      });
    }
  }

  Future<void> _save() async {
    final phone = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final message = _messageController.text.trim();
    if (phone.length < 8 || phone.length > 15) {
      setState(() => _error = 'Enter a valid international WhatsApp number.');
      return;
    }
    if (message.isEmpty) {
      setState(() => _error = 'Default message text is required.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.saveWhatsappConfig(phoneNumber: phone, text: message);
      if (!mounted) return;
      _phoneController.text = phone;
      AppNotifications.showSaved(context);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = canEditKnowYourSchool(context);
    return KnowYourSchoolEditorShell(
      title: 'WhatsApp',
      icon: Icons.chat,
      description: 'Configure the contact number and starter message.',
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
                  if (_error != null && _phoneController.text.isEmpty) ...[
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _loadConfig,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ] else ...[
                    const Text(
                      'WhatsApp contact',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _phoneController,
                      readOnly: !canEdit,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'WhatsApp Number *',
                        hintText: '919876543210',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _messageController,
                      readOnly: !canEdit,
                      minLines: 4,
                      maxLines: 7,
                      decoration: const InputDecoration(
                        labelText: 'Default Message Text *',
                        hintText:
                            'Hello, I would like to know more about the school.',
                        alignLabelWithHint: true,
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
                              : const Text('Save WhatsApp'),
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}
