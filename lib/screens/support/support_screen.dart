import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/support_page_content.dart';
import '../../routes/app_routes.dart';
import '../../services/app_state.dart';
import '../../services/support_page_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/official_support_contact.dart';
import '../../widgets/help_menu_screen.dart';

/// Support tab screen with help/contact details and clickable links.
class SupportScreen extends StatefulWidget {
  const SupportScreen({
    super.key,
    this.service,
    this.embedded = false,
    this.onBack,
  });

  final SupportPageService? service;
  final bool embedded;
  final VoidCallback? onBack;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  late final SupportPageService _service;
  List<SupportPageContent> _managedItems = const [];
  List<SupportPageContent> _items = const [];
  bool _loading = true;
  String? _error;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? const SupportPageService();
    _loadManagedContent();
  }

  Future<void> _loadManagedContent() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.list();
      final unique = <String, SupportPageContent>{};
      for (final item in items) {
        final id = item.id.trim();
        final key = id.isNotEmpty
            ? 'id:${id.toLowerCase()}'
            : 'content:${item.title.trim().toLowerCase()}\u001f${item.category.trim().toLowerCase()}';
        unique.putIfAbsent(key, () => item);
      }
      if (!mounted) return;
      final categories = _categories(unique.values);
      setState(() {
        _items = unique.values.toList(growable: false);
        _managedItems = _items;
        _loading = false;
        if (_selectedCategory == null ||
            !categories.any(
              (category) =>
                  category.toLowerCase() == _selectedCategory?.toLowerCase(),
            )) {
          _selectedCategory = categories.cast<String?>().firstWhere(
            (category) => category?.toLowerCase() == 'home menu',
            orElse: () => categories.isEmpty ? null : categories.first,
          );
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  List<String> _categories(Iterable<SupportPageContent> items) {
    final categories = <String>[];
    final keys = <String>{};
    for (final item in items) {
      final category = item.category.trim();
      if (category.isEmpty || !keys.add(category.toLowerCase())) continue;
      categories.add(category);
    }
    return categories;
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    try {
      context.read<AppState>().setBottomNavIndex(0);
    } catch (_) {}
  }

  String _categoryIconKey(String category) {
    for (final item in _items) {
      if (item.category.trim().toLowerCase() == category.toLowerCase() &&
          item.categoryIconKey.isNotEmpty) {
        return item.categoryIconKey;
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final categories = _categories(_items);
    final orderedItems = [..._items]
      ..sort((a, b) {
        final byOrder = a.order.compareTo(b.order);
        return byOrder != 0 ? byOrder : a.title.compareTo(b.title);
      });
    final selectedCategory =
        _selectedCategory ?? (categories.isEmpty ? null : categories.first);
    final topics = selectedCategory == null
        ? const <SupportPageContent>[]
        : orderedItems
              .where(
                (item) =>
                    item.category.toLowerCase() ==
                    selectedCategory.toLowerCase(),
              )
              .toList(growable: false);

    return Material(
      color: const Color(0xfff7f7f7),
      child: ColoredBox(
        color: const Color(0xfff7f7f7),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.embedded ? 8 : 12,
                  8,
                  12,
                  8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: _handleBack,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Help and Contact Support',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xff333333),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadManagedContent,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final horizontalPadding = constraints.maxWidth < 600
                          ? 12.0
                          : 20.0;
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1200),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                horizontalPadding,
                                12,
                                horizontalPadding,
                                24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  InkWell(
                                    onTap: () => _openHelpGuide(context),
                                    child: const Text(
                                      'Click here for the help guide for application related information.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xff2457a7),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  const Text(
                                    'School contact information is currently unavailable.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xff555555),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'For feedback, support or queries',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xff555555),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'For account deletion requests or password assistance, contact $officialSupportEmail. School records may be subject to separate retention requirements.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xff555555),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => openOfficialSupportRequest(
                                          context,
                                          subject:
                                              'MMHS account deletion request',
                                          body:
                                              'I am requesting review of deletion of my MMHS app account. I will identify the account using a school-approved identifier. I understand that school records may be retained separately under school requirements. I will not include passwords or sign-in tokens.',
                                        ),
                                        icon: const Icon(
                                          Icons.person_remove_outlined,
                                        ),
                                        label: const Text(
                                          'Request account deletion',
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => openOfficialSupportRequest(
                                          context,
                                          subject:
                                              'MMHS password assistance request',
                                          body:
                                              'Please contact me about resetting my MMHS account password. I will identify my account using a school-approved identifier. I will not include passwords or sign-in tokens.',
                                        ),
                                        icon: const Icon(Icons.lock_reset),
                                        label: const Text(
                                          'Password assistance',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      const Text('or '),
                                      InkWell(
                                        onTap: () => Navigator.of(
                                          context,
                                        ).pushNamed(AppRoutes.supportQuery),
                                        child: const Text(
                                          'Click here to send query',
                                          style: TextStyle(
                                            color: Color(0xff2457a7),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  const Divider(height: 16),
                                  const Text(
                                    'Learn more about our data practices',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 13),
                                  ),
                                  InkWell(
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.privacyPolicy),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        'Read our Privacy Policy',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xff2457a7),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  const Divider(height: 16),
                                  if (_loading)
                                    const Padding(
                                      padding: EdgeInsets.all(24),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  else if (_error != null)
                                    _SupportStateMessage(
                                      message:
                                          'Unable to load support content: $_error',
                                      onRetry: _loadManagedContent,
                                    )
                                  else if (_items.isEmpty)
                                    const _SupportStateMessage(
                                      message:
                                          'No support content is available.',
                                    )
                                  else ...[
                                    const Text(
                                      'Support Menu',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xff333333),
                                      ),
                                    ),
                                    const Divider(height: 16),
                                    LayoutBuilder(
                                      builder: (context, categoryConstraints) {
                                        final columns =
                                            categoryConstraints.maxWidth >= 900
                                            ? 4
                                            : categoryConstraints.maxWidth >=
                                                  600
                                            ? 3
                                            : 2;
                                        return GridView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: columns,
                                                crossAxisSpacing: 12,
                                                mainAxisSpacing: 12,
                                                mainAxisExtent: 128,
                                              ),
                                          itemCount: categories.length,
                                          itemBuilder: (context, index) {
                                            final category = categories[index];
                                            final selected =
                                                category.toLowerCase() ==
                                                selectedCategory?.toLowerCase();
                                            final style =
                                                supportCategoryIconStyle(
                                                  category,
                                                  _categoryIconKey(category),
                                                );
                                            return InkWell(
                                              onTap: () => setState(
                                                () => _selectedCategory =
                                                    category,
                                              ),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 12,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: selected
                                                        ? const Color(
                                                            0xff2457a7,
                                                          )
                                                        : const Color(
                                                            0xffd9d9d9,
                                                          ),
                                                    width: selected ? 1.5 : 1,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(3),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 22,
                                                      backgroundColor:
                                                          style.color,
                                                      child: Icon(
                                                        style.icon,
                                                        color: Colors.white,
                                                        size: 24,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      category,
                                                      textAlign:
                                                          TextAlign.center,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        height: 1.15,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Color(
                                                          0xff333333,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      selectedCategory ?? 'Support',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xff333333),
                                      ),
                                    ),
                                    const Divider(height: 16),
                                    if (topics.isEmpty)
                                      const _SupportStateMessage(
                                        message:
                                            'No support content is available in this category.',
                                      )
                                    else
                                      LayoutBuilder(
                                        builder: (context, topicConstraints) {
                                          final columns =
                                              topicConstraints.maxWidth >= 1100
                                              ? 3
                                              : topicConstraints.maxWidth >= 600
                                              ? 2
                                              : 1;
                                          final mainAxisExtent =
                                              topicConstraints.maxWidth < 600
                                              ? 380.0
                                              : topicConstraints.maxWidth < 900
                                              ? 330.0
                                              : 300.0;
                                          return GridView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            gridDelegate:
                                                SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount: columns,
                                                  crossAxisSpacing: 12,
                                                  mainAxisSpacing: 12,
                                                  mainAxisExtent:
                                                      mainAxisExtent,
                                                ),
                                            itemCount: topics.length,
                                            itemBuilder: (context, index) {
                                              final item = topics[index];
                                              final style = supportIconStyleFor(
                                                item.title,
                                                item.category,
                                                item.iconKey,
                                              );
                                              return Container(
                                                padding: const EdgeInsets.all(
                                                  16,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xffd9d9d9,
                                                    ),
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(3),
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CircleAvatar(
                                                      radius: 19,
                                                      backgroundColor:
                                                          style.color,
                                                      child: Icon(
                                                        style.icon,
                                                        color: Colors.white,
                                                        size: 21,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            item.title,
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 14,
                                                                  height: 1.25,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: Color(
                                                                    0xff333333,
                                                                  ),
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Text(
                                                            item.description,
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 12,
                                                                  height: 1.35,
                                                                  color: Color(
                                                                    0xff555555,
                                                                  ),
                                                                ),
                                                          ),
                                                          if (item
                                                              .contactInfo
                                                              .isNotEmpty) ...[
                                                            const SizedBox(
                                                              height: 8,
                                                            ),
                                                            Text(
                                                              item.contactInfo,
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                  ),
                                                            ),
                                                          ],
                                                          if (item
                                                              .helpInfo
                                                              .isNotEmpty) ...[
                                                            const SizedBox(
                                                              height: 8,
                                                            ),
                                                            Text(
                                                              item.helpInfo,
                                                              style:
                                                                  const TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                    color: Color(
                                                                      0xff2457a7,
                                                                    ),
                                                                  ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildLegacy(BuildContext context) {
    final categories = _categories(_items);
    final filtered = _selectedCategory == null
        ? const <SupportPageContent>[]
        : _items
              .where(
                (item) =>
                    item.category.trim().toLowerCase() ==
                    _selectedCategory!.toLowerCase(),
              )
              .toList(growable: false);

    return Material(
      color: AppColors.background,
      child: ColoredBox(
        color: AppColors.background,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.embedded ? 8 : 12,
                  8,
                  12,
                  8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: _handleBack,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Support Page',
                      style: AppTextStyles.sectionTitle.copyWith(fontSize: 18),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadManagedContent,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final horizontalPadding = constraints.maxWidth < 600
                          ? 12.0
                          : 20.0;
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1200),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                horizontalPadding,
                                12,
                                horizontalPadding,
                                24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Help and Contact Support',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.sectionTitle.copyWith(
                                      fontSize: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  InkWell(
                                    onTap: () => _openHelpGuide(context),
                                    child: Text(
                                      'Click here for the help guide for application related information.',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.blueButton,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    'School contact information is currently unavailable.',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'For feedback, support or queries',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'For account deletion requests or password assistance, contact $officialSupportEmail. School records may be subject to separate retention requirements.',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => openOfficialSupportRequest(
                                          context,
                                          subject:
                                              'MMHS account deletion request',
                                          body:
                                              'I am requesting review of deletion of my MMHS app account. I will identify the account using a school-approved identifier. I understand that school records may be retained separately under school requirements. I will not include passwords or sign-in tokens.',
                                        ),
                                        icon: const Icon(
                                          Icons.person_remove_outlined,
                                        ),
                                        label: const Text(
                                          'Request account deletion',
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => openOfficialSupportRequest(
                                          context,
                                          subject:
                                              'MMHS password assistance request',
                                          body:
                                              'Please contact me about resetting my MMHS account password. I will identify my account using a school-approved identifier. I will not include passwords or sign-in tokens.',
                                        ),
                                        icon: const Icon(Icons.lock_reset),
                                        label: const Text(
                                          'Password assistance',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      const Text('or '),
                                      InkWell(
                                        onTap: () => Navigator.of(
                                          context,
                                        ).pushNamed(AppRoutes.supportQuery),
                                        child: Text(
                                          'Click here to send query',
                                          style: AppTextStyles.body.copyWith(
                                            color: AppColors.blueButton,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Divider(color: AppColors.divider),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Learn more about our data practices',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body,
                                  ),
                                  InkWell(
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.privacyPolicy),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Text(
                                        'Read our Privacy Policy',
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.body.copyWith(
                                          color: AppColors.blueButton,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Divider(color: AppColors.divider),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Managed Support Content',
                                    style: AppTextStyles.sectionTitle.copyWith(
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  if (_loading)
                                    const Padding(
                                      padding: EdgeInsets.all(24),
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    )
                                  else if (_error != null)
                                    _SupportStateMessage(
                                      message:
                                          'Unable to load support content: $_error',
                                      onRetry: _loadManagedContent,
                                    )
                                  else if (_items.isEmpty)
                                    const _SupportStateMessage(
                                      message:
                                          'No support content is available.',
                                    )
                                  else ...[
                                    SizedBox(
                                      height: 44,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: categories.length,
                                        separatorBuilder: (context, index) =>
                                            const SizedBox(width: 8),
                                        itemBuilder: (context, index) {
                                          final category = categories[index];
                                          final selected =
                                              category.toLowerCase() ==
                                              _selectedCategory?.toLowerCase();
                                          return ChoiceChip(
                                            label: Text(category),
                                            selected: selected,
                                            onSelected: (_) => setState(
                                              () =>
                                                  _selectedCategory = category,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    if (filtered.isEmpty)
                                      const _SupportStateMessage(
                                        message:
                                            'No support content is available in this category.',
                                      )
                                    else
                                      for (final item in filtered)
                                        Card(
                                          margin: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.title,
                                                  style: AppTextStyles.body
                                                      .copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  item.category,
                                                  style: AppTextStyles.body
                                                      .copyWith(
                                                        color: AppColors
                                                            .blueButton,
                                                        fontSize: 12,
                                                      ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  item.description,
                                                  style: AppTextStyles.body,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _buildLegacy(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Align(
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Help and Contact Support',
                textAlign: TextAlign.center,
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => _openHelpGuide(context),
                child: Text(
                  'Click here for the help guide for application related information.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.blueButton,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'School contact information is currently unavailable.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 12),
              Text(
                'For feedback, support or queries',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 12),
              Text(
                'For account deletion requests or password assistance, contact '
                '$officialSupportEmail. School records may be subject to '
                'separate retention requirements.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => openOfficialSupportRequest(
                      context,
                      subject: 'MMHS account deletion request',
                      body:
                          'I am requesting review of deletion of my MMHS app account. '
                          'I will identify the account using a school-approved identifier. '
                          'I understand that school records may be retained separately '
                          'under school requirements. I will not include passwords or '
                          'sign-in tokens.',
                    ),
                    icon: const Icon(Icons.person_remove_outlined),
                    label: const Text('Request account deletion'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => openOfficialSupportRequest(
                      context,
                      subject: 'MMHS password assistance request',
                      body:
                          'Please contact me about resetting my MMHS account password. '
                          'I will identify my account using a school-approved identifier. '
                          'I will not include passwords or sign-in tokens.',
                    ),
                    icon: const Icon(Icons.lock_reset),
                    label: const Text('Password assistance'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  Text(
                    'or ',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body,
                  ),
                  InkWell(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.supportQuery),
                    child: Text(
                      'Click here to send query',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.blueButton,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Divider(color: AppColors.divider, thickness: 1),
              const SizedBox(height: 20),
              Text(
                'Learn more about our data practices',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.privacyPolicy),
                child: Text(
                  'Read our Privacy Policy',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.blueButton,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(color: AppColors.divider, thickness: 1),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: const SupportHelpContent(),
              ),
              if (_managedItems.isNotEmpty) ...[
                const SizedBox(height: 24),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Managed Support Content',
                        style: AppTextStyles.sectionTitle.copyWith(
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final item in _managedItems)
                        Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(item.category),
                                const SizedBox(height: 8),
                                Text(item.description),
                                if (item.contactInfo.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(item.contactInfo),
                                ],
                                if (item.helpInfo.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(item.helpInfo),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportStateMessage extends StatelessWidget {
  const _SupportStateMessage({required this.message, this.onRetry});

  final String message;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => onRetry!(),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> _openHelpGuide(BuildContext context) async {
  final opened = await launchUrl(
    Uri.parse('http://help.stppeify.com'),
    mode: LaunchMode.externalApplication,
  );
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to open the help guide.')),
    );
  }
}
