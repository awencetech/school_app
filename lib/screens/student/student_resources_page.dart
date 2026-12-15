import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../models/school_resource.dart';
import '../../routes/app_routes.dart';
import '../../services/school_resource_service.dart';
import '../../config/api_config.dart';
import '../../theme/app_colors.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';

class StudentResourcesPage extends StatefulWidget {
  const StudentResourcesPage({super.key, this.resourceService});

  final SchoolResourceService? resourceService;

  @override
  State<StudentResourcesPage> createState() => _StudentResourcesPageState();
}

class _StudentResourcesPageState extends State<StudentResourcesPage> {
  late final SchoolResourceService _service;
  List<SchoolResource> _resources = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = widget.resourceService ?? SchoolResourceService();
    _loadResources();
  }

  Future<void> _loadResources() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.getResources();
      if (!mounted) return;
      setState(() {
        _resources = items;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _openResource(SchoolResource resource) async {
    final uri = _validAttachmentUri(resource.imageUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No valid attachment is available.')),
      );
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open this resource.')),
        );
      }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open this resource: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.topBar,
        foregroundColor: AppColors.white,
        title: const Text('Student Resources'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () =>
              navigateBack(context, fallbackRoute: AppRoutes.studentDashboard),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _LoadError(
              message: _error!,
              onRetry: _loadResources,
              retryLabel:
                  l10n?.retryStudentResources ?? 'Retry student resources',
            )
          : _resources.isEmpty
          ? Center(
              child: Text(
                l10n?.noPublishedResourcesAvailable ??
                    'No published resources are available.',
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadResources,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _resources.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) => _ResourceCard(
                  resource: _resources[index],
                  onOpen: () => _openResource(_resources[index]),
                ),
              ),
            ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({
    required this.message,
    required this.onRetry,
    required this.retryLabel,
  });

  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 38, color: Colors.red),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(retryLabel),
          ),
        ],
      ),
    ),
  );
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.resource, required this.onOpen});

  final SchoolResource resource;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final title = resource.heading.isNotEmpty
        ? resource.heading
        : resource.resourceName;
    final hasValidAttachment = _validAttachmentUri(resource.imageUrl) != null;
    return Card(
      color: AppColors.white,
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.isEmpty ? 'School resource' : title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (resource.resourceName.isNotEmpty &&
                resource.resourceName != title) ...[
              const SizedBox(height: 6),
              Text(resource.resourceName),
            ],
            if (resource.date.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                resource.date,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.hintText),
              ),
            ],
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: !hasValidAttachment
                  ? const Text('No attachment')
                  : OutlinedButton.icon(
                      onPressed: onOpen,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open attachment'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

Uri? _validAttachmentUri(String source) {
  final normalized = ApiConfig.normalizeResourceUrl(source);
  final uri = Uri.tryParse(normalized);
  if (uri == null ||
      !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}
