class MarketRateItem {
  const MarketRateItem({
    required this.id,
    required this.crop,
    required this.cropEn,
    required this.district,
    required this.taluka,
    required this.marketName,
    required this.unit,
    required this.minPrice,
    required this.maxPrice,
    required this.avgPrice,
    required this.changePct,
    required this.verified,
    required this.updatedAt,
  });

  factory MarketRateItem.fromJson(Map<String, dynamic> json) {
    return MarketRateItem(
      id: (json['id'] ?? '').toString(),
      crop: (json['crop'] ?? '').toString(),
      cropEn: (json['crop_en'] ?? json['cropEn'] ?? '').toString(),
      district: (json['district'] ?? '').toString(),
      taluka: (json['taluka'] ?? '').toString(),
      marketName: (json['market_name'] ?? json['marketName'] ?? '').toString(),
      unit: (json['unit'] ?? 'क्विंटल').toString(),
      minPrice: _toInt(json['min_price'] ?? json['minPrice']),
      maxPrice: _toInt(json['max_price'] ?? json['maxPrice']),
      avgPrice: _toInt(json['avg_price'] ?? json['avgPrice']),
      changePct: (json['change_pct'] ?? json['changePct'] ?? '0%').toString(),
      verified: json['verified'] == true,
      updatedAt: (json['updated_at'] ?? json['updatedAt'] ?? '').toString(),
    );
  }

  final String id;
  final String crop;
  final String cropEn;
  final String district;
  final String taluka;
  final String marketName;
  final String unit;
  final int minPrice;
  final int maxPrice;
  final int avgPrice;
  final String changePct;
  final bool verified;
  final String updatedAt;

  bool get isNegative => changePct.trim().startsWith('-');
  String displayCrop({required bool isMarathi}) =>
      isMarathi || cropEn.isEmpty ? crop : '$crop ($cropEn)';

  static int _toInt(dynamic v) =>
      v is int ? v : (v is num ? v.round() : int.tryParse('$v') ?? 0);
}

class PriceHistoryPoint {
  const PriceHistoryPoint({required this.label, required this.price});

  factory PriceHistoryPoint.fromJson(Map<String, dynamic> json) {
    final p = json['price'];
    return PriceHistoryPoint(
      label: (json['label'] ?? '').toString(),
      price: p is num ? p.toDouble() : double.tryParse('$p') ?? 0.0,
    );
  }

  final String label;
  final double price;
}
