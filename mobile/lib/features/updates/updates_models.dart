class UpdateItem {
  const UpdateItem({
    required this.id,
    required this.category,
    required this.tone,
    required this.title,
    required this.summary,
    required this.location,
    required this.urgent,
    required this.publishedAt,
    this.imageUrl,
  });

  factory UpdateItem.fromJson(Map<String, dynamic> json) {
    return UpdateItem(
      id: (json['id'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      tone: (json['tone'] ?? 'mint').toString(),
      title: (json['title'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      urgent: json['urgent'] == true,
      publishedAt: (json['published_at'] ?? json['publishedAt'] ?? '').toString(),
      imageUrl: json['image_url']?.toString() ?? json['imageUrl']?.toString(),
    );
  }

  final String id;
  final String category;
  final String tone;
  final String title;
  final String summary;
  final String location;
  final bool urgent;
  final String publishedAt;
  final String? imageUrl;
}
