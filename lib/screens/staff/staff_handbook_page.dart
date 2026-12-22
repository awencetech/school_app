import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';

import '../../models/staff_handbook.dart';
import '../../services/staff_handbook_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/staff_footer.dart';
import '../../widgets/navigation/app_bottom_navigation.dart';

class StaffHandbookPage extends StatefulWidget {
  const StaffHandbookPage({super.key, this.service, this.studentView = false});

  final StaffHandbookService? service;
  final bool studentView;

  @override
  State<StaffHandbookPage> createState() => _StaffHandbookPageState();
}

class _StaffHandbookPageState extends State<StaffHandbookPage> {
  late final Future<StaffHandbook> _future;

  @override
  void initState() {
    super.initState();
    _future = (widget.service ?? StaffHandbookService()).getHandbook();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<StaffHandbook>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return _HandbookScaffold(
          title: 'Handbook & Info',
          studentView: widget.studentView,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (snapshot.hasError) {
        return _HandbookScaffold(
          title: 'Handbook & Info',
          studentView: widget.studentView,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Unable to load the Staff Handbook.'),
            ),
          ),
        );
      }
      final handbook = snapshot.data!;
      final cards = handbook.sections.isEmpty
          ? const <Widget>[
              _HandbookCard(
                title: 'Staff Handbook',
                summary: 'Important information and policies for staff.',
              ),
            ]
          : handbook.sections.asMap().entries.map((entry) {
              final section = entry.value;
              final summary = section.subSections.isEmpty
                  ? 'Important information and policies for staff.'
                  : section.subSections.first.content.trim().isNotEmpty
                  ? section.subSections.first.content
                  : 'Important information and policies for staff.';

              return _HandbookCard(
                title: section.heading.trim().isNotEmpty
                    ? section.heading
                    : 'Staff Handbook',
                summary: summary,
                imageUrl: section.imageUrl,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HandbookDetailPage(
                      handbook: handbook,
                      selectedSectionIndex: entry.key,
                      studentView: widget.studentView,
                    ),
                  ),
                ),
              );
            }).toList();

      return _HandbookScaffold(
        title: 'Handbook & Info',
        studentView: widget.studentView,
        child: LayoutBuilder(
          builder: (context, constraints) => GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 420,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: cards.length,
            itemBuilder: (context, index) => cards[index],
          ),
        ),
      );
    },
  );
}

class HandbookDetailPage extends StatelessWidget {
  const HandbookDetailPage({
    super.key,
    required this.handbook,
    this.selectedSectionIndex = 0,
    this.studentView = false,
  });

  final StaffHandbook handbook;
  final int selectedSectionIndex;
  final bool studentView;

  @override
  Widget build(BuildContext context) {
    final section = handbook.sections.isEmpty
        ? null
        : handbook.sections[selectedSectionIndex.clamp(
            0,
            handbook.sections.length - 1,
          )];

    return _HandbookScaffold(
      title: 'Handbook & Info',
      studentView: studentView,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.all(constraints.maxWidth < 600 ? 16 : 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D182331),
                      blurRadius: 16,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (section != null && section.imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 440),
                          child: Image.network(
                            section.imageUrl,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                    else
                      const _HandbookIllustration(height: 220),
                    const SizedBox(height: 18),
                    Text(
                      section == null || section.subSections.isEmpty
                          ? 'Handbook & Info'
                          : section.heading,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Important information and policies for staff.',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      section == null || section.subSections.isEmpty
                          ? 'Create handbook sections from the admin page.'
                          : section.subSections.first.content,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 15,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HandbookReadingPage extends StatelessWidget {
  const HandbookReadingPage({
    super.key,
    required this.handbook,
    this.selectedSectionIndex = 0,
    this.studentView = false,
  });

  final StaffHandbook handbook;
  final int selectedSectionIndex;
  final bool studentView;

  @override
  Widget build(BuildContext context) {
    final selectedSection = handbook.sections.isEmpty
        ? null
        : handbook.sections[selectedSectionIndex.clamp(
            0,
            handbook.sections.length - 1,
          )];

    return _HandbookScaffold(
      title: selectedSection?.heading ?? 'Staff Handbook',
      studentView: studentView,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Text(
            selectedSection?.heading ?? 'Staff Handbook',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          const Text(
            'Important information and policies for staff.',
            style: TextStyle(fontSize: 12),
          ),
          const Divider(height: 24),
          const Text(
            'Overview',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 7),
          Text(
            selectedSection == null || selectedSection.subSections.isEmpty
                ? 'Create handbook sections from the admin page.'
                : selectedSection.subSections.first.content,
            style: const TextStyle(fontSize: 12, height: 1.45),
          ),
          const SizedBox(height: 18),
          ...handbook.sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section.imageUrl.isNotEmpty)
                    Image.network(
                      section.imageUrl,
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  Text(
                    section.heading,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    section.subSections
                        .map((sub) => '${sub.subHeading}\n${sub.content}')
                        .join('\n\n'),
                    style: const TextStyle(fontSize: 12, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HandbookDocumentPage(
                  handbook: handbook,
                  studentView: studentView,
                ),
              ),
            ),
            icon: const Icon(Icons.description_outlined, size: 16),
            label: const Text('Open document'),
          ),
        ],
      ),
    );
  }
}

class HandbookDocumentPage extends StatelessWidget {
  const HandbookDocumentPage({
    super.key,
    required this.handbook,
    this.studentView = false,
  });
  final StaffHandbook handbook;
  final bool studentView;
  @override
  Widget build(BuildContext context) => _HandbookScaffold(
    title: 'Document Preview',
    studentView: studentView,
    child: Column(
      children: [
        Container(
          height: 43,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xffdddddd))),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Staff Handbook',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const Icon(Icons.download_outlined, size: 17),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(18),
            color: const Color(0xfff7f7f7),
            child: ListView(
              children: [
                const Text(
                  'MMHS',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 22),
                Text(
                  handbook.sections.isEmpty
                      ? 'Staff Handbook'
                      : handbook.sections.first.heading,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Divider(height: 32),
                Text(
                  'Important information and policies for staff.',
                  style: const TextStyle(fontSize: 12, height: 1.5),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Contents',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ...handbook.sections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '• ${section.heading}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const Divider(height: 24),
                ...handbook.sections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.heading,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          section.subSections
                              .map((sub) => '${sub.subHeading}\n${sub.content}')
                              .join('\n\n'),
                          style: const TextStyle(fontSize: 12, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _HandbookCard extends StatelessWidget {
  const _HandbookCard({
    required this.title,
    required this.summary,
    this.imageUrl = '',
    this.onTap,
  });

  final String title;
  final String summary;
  final String imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: AppColors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 42,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: imageUrl.trim().isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      errorBuilder: (_, _, _) => const _HandbookIllustration(),
                    ),
                  )
                : const _HandbookIllustration(),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              summary,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Read more...'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HandbookIllustration extends StatelessWidget {
  const _HandbookIllustration({this.height});
  final double? height;
  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xffeef2f5),
      borderRadius: BorderRadius.circular(6),
    ),
    child: const Center(
      child: Icon(Icons.menu_book_outlined, size: 48, color: AppColors.primary),
    ),
  );
}

class _HandbookScaffold extends StatelessWidget {
  const _HandbookScaffold({
    required this.title,
    required this.child,
    this.studentView = false,
  });
  final String title;
  final Widget child;
  final bool studentView;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.topBar,
      foregroundColor: AppColors.white,
      toolbarHeight: 56,
      elevation: 0,
      leading: IconButton(
        onPressed: () => navigateBack(context),
        icon: const Icon(Icons.arrow_back, size: 20),
      ),
      title: const Text(
        'Handbook',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(child: child),
      ],
    ),
    bottomNavigationBar: studentView
        ? const AppBottomNavigation()
        : const StaffFooter(),
  );
}
