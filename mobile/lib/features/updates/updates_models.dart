import '../../core/config/farmer_catalog.dart';

class UpdateItem {
  const UpdateItem({
    required this.id,
    required this.category,
    required this.categoryEn,
    required this.tone,
    required this.title,
    required this.nameMr,
    required this.nameEn,
    required this.summary,
    required this.summaryEn,
    required this.location,
    required this.urgent,
    required this.publishedAt,
    this.imageUrl,
  });

  factory UpdateItem.fromJson(Map<String, dynamic> json) {
    final cat = (json['category'] ?? '').toString();
    final title = (json['title'] ?? '').toString();
    final summary = (json['summary'] ?? '').toString();
    return UpdateItem(
      id: (json['id'] ?? '').toString(),
      category: cat,
      categoryEn: (json['category_en'] ?? cat).toString(),
      tone: (json['tone'] ?? 'mint').toString(),
      title: title,
      nameMr: (json['name_mr'] ?? title).toString(),
      nameEn: (json['name_en'] ?? title).toString(),
      summary: summary,
      summaryEn: (json['summary_en'] ?? summary).toString(),
      location: (json['location'] ?? '').toString(),
      urgent: json['urgent'] == true,
      publishedAt: (json['published_at'] ?? json['publishedAt'] ?? '').toString(),
      imageUrl: json['image_url']?.toString() ?? json['imageUrl']?.toString(),
    );
  }

  final String id;
  final String category;
  final String categoryEn;
  final String tone;
  final String title;
  final String nameMr;
  final String nameEn;
  final String summary;
  final String summaryEn;
  final String location;
  final bool urgent;
  final String publishedAt;
  final String? imageUrl;

  String displayTitle({required bool isMarathi}) =>
      isMarathi ? (nameMr.isNotEmpty ? nameMr : title) : (nameEn.isNotEmpty ? nameEn : title);

  String displaySummary({required bool isMarathi}) =>
      isMarathi ? summary : (summaryEn.isNotEmpty ? summaryEn : summary);

  String displayCategory({required bool isMarathi}) => isMarathi
      ? category
      : (categoryEn.isNotEmpty && categoryEn != category
          ? categoryEn
          : FarmerCatalog.updateCategoryLabel(category, isMarathi: false));
}
