class MarketRateItem {
  const MarketRateItem({
    required this.id,
    required this.crop,
    required this.cropEn,
    required this.nameMr,
    required this.nameEn,
    required this.district,
    required this.taluka,
    required this.marketName,
    required this.marketNameMr,
    required this.marketNameEn,
    required this.unit,
    required this.minPrice,
    required this.maxPrice,
    required this.avgPrice,
    required this.changePct,
    required this.verified,
    required this.updatedAt,
  });

  factory MarketRateItem.fromJson(Map<String, dynamic> json) {
    final crop = (json['crop'] ?? '').toString();
    final cropEn = (json['crop_en'] ?? json['cropEn'] ?? '').toString();
    final market = (json['market_name'] ?? json['marketName'] ?? '').toString();
    return MarketRateItem(
      id: (json['id'] ?? '').toString(),
      crop: crop,
      cropEn: cropEn,
      nameMr: (json['name_mr'] ?? crop).toString(),
      nameEn: (json['name_en'] ?? (cropEn.isNotEmpty ? cropEn : crop)).toString(),
      district: (json['district'] ?? '').toString(),
      taluka: (json['taluka'] ?? '').toString(),
      marketName: market,
      marketNameMr: (json['market_name_mr'] ?? market).toString(),
      marketNameEn: (json['market_name_en'] ?? market).toString(),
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
  final String nameMr;
  final String nameEn;
  final String district;
  final String taluka;
  final String marketName;
  final String marketNameMr;
  final String marketNameEn;
  final String unit;
  final int minPrice;
  final int maxPrice;
  final int avgPrice;
  final String changePct;
  final bool verified;
  final String updatedAt;

  bool get isNegative => changePct.trim().startsWith('-');

  String displayCrop({required bool isMarathi}) {
    if (isMarathi) return nameMr.isNotEmpty ? nameMr : crop;
    return nameEn.isNotEmpty ? nameEn : (cropEn.isNotEmpty ? cropEn : crop);
  }

  String displayMarket({required bool isMarathi}) {
    if (isMarathi) return marketNameMr.isNotEmpty ? marketNameMr : marketName;
    return marketNameEn.isNotEmpty ? marketNameEn : marketName;
  }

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
