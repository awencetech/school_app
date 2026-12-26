class SupportPageContent {
  const SupportPageContent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.contactInfo,
    required this.helpInfo,
    this.iconKey = '',
    this.categoryIconKey = '',
    this.order = 0,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String contactInfo;
  final String helpInfo;
  final String iconKey;
  final String categoryIconKey;
  final int order;

  factory SupportPageContent.fromJson(Map<String, dynamic> json) {
    return SupportPageContent(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      contactInfo: json['contactInfo']?.toString() ?? '',
      helpInfo: json['helpInfo']?.toString() ?? '',
      iconKey: json['iconKey']?.toString() ?? '',
      categoryIconKey: json['categoryIconKey']?.toString() ?? '',
      order: json['order'] is num
          ? (json['order'] as num).toInt()
          : int.tryParse(json['order']?.toString() ?? '') ?? 0,
    );
  }

  SupportPageContent copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? contactInfo,
    String? helpInfo,
    String? iconKey,
    String? categoryIconKey,
    int? order,
  }) {
    return SupportPageContent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      contactInfo: contactInfo ?? this.contactInfo,
      helpInfo: helpInfo ?? this.helpInfo,
      iconKey: iconKey ?? this.iconKey,
      categoryIconKey: categoryIconKey ?? this.categoryIconKey,
      order: order ?? this.order,
    );
  }
}
