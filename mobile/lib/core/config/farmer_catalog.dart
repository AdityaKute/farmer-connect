/// Bilingual lookups for districts, talukas, crops, and irrigation types so UI
/// never mixes Marathi and English scripts on the same label.
class BilingualItem {
  const BilingualItem({
    required this.apiValue,
    required this.mr,
    required this.en,
  });

  final String apiValue;
  final String mr;
  final String en;

  String label({required bool isMarathi}) => isMarathi ? mr : en;
}

class LocationOption {
  const LocationOption({required this.district, required this.taluka});

  final String district;
  final String taluka;
}

abstract final class FarmerCatalog {
  static const List<LocationOption> fallbackLocations = [
    LocationOption(district: 'Ahmednagar', taluka: 'Rahuri'),
    LocationOption(district: 'Ahmednagar', taluka: 'Sangamner'),
    LocationOption(district: 'Ahmednagar', taluka: 'Nevasa'),
    LocationOption(district: 'Ahmednagar', taluka: 'Shrirampur'),
    LocationOption(district: 'Nashik', taluka: 'Niphad'),
    LocationOption(district: 'Pune', taluka: 'Baramati'),
    LocationOption(district: 'Latur', taluka: 'Ausa'),
  ];

  static const Map<String, String> _districtMr = {
    'Ahmednagar': 'अहमदनगर',
    'Nashik': 'नाशिक',
    'Pune': 'पुणे',
    'Latur': 'लातूर',
  };

  static const Map<String, String> _talukaMr = {
    'Rahuri': 'राहुरी',
    'Sangamner': 'संगमनेर',
    'Nevasa': 'नेवासा',
    'Shrirampur': 'श्रीरामपूर',
    'Niphad': 'निफाड',
    'Baramati': 'बारामती',
    'Ausa': 'औसा',
    'Lasalgaon': 'लासलगाव',
    'Sinnar': 'सिन्नर',
    'Junnar': 'जुन्नर',
    'Latur': 'लातूर',
  };

  static const Map<String, String> _updateCategoryEn = {
    'बाजारभाव': 'Market Prices',
    'हवामान': 'Weather',
    'योजना': 'Government Schemes',
    'पीक सल्ला': 'Crop Advisory',
    'पाणी / सिंचन': 'Water & Irrigation',
    'निविष्ठा / बियाणे': 'Inputs & Seeds',
  };

  static const List<BilingualItem> crops = [
    BilingualItem(apiValue: 'सोयाबीन', mr: 'सोयाबीन', en: 'Soybean'),
    BilingualItem(apiValue: 'कांदा', mr: 'कांदा', en: 'Onion'),
    BilingualItem(apiValue: 'कापूस', mr: 'कापूस', en: 'Cotton'),
    BilingualItem(apiValue: 'ऊस', mr: 'ऊस', en: 'Sugarcane'),
    BilingualItem(apiValue: 'तूर', mr: 'तूर', en: 'Tur (Pigeon Pea)'),
    BilingualItem(apiValue: 'गहू', mr: 'गहू', en: 'Wheat'),
    BilingualItem(apiValue: 'बाजरी', mr: 'बाजरी', en: 'Bajra'),
    BilingualItem(apiValue: 'टोमॅटो', mr: 'टोमॅटो', en: 'Tomato'),
  ];

  static const List<BilingualItem> irrigations = [
    BilingualItem(apiValue: 'विहीर', mr: 'विहीर', en: 'Well'),
    BilingualItem(
      apiValue: 'ठिबक सिंचन',
      mr: 'ठिबक सिंचन',
      en: 'Drip irrigation',
    ),
    BilingualItem(apiValue: 'कालवा', mr: 'कालवा', en: 'Canal'),
    BilingualItem(
      apiValue: 'पावसावर आधारित',
      mr: 'पावसावर आधारित',
      en: 'Rainfed',
    ),
    BilingualItem(apiValue: 'तुषार', mr: 'तुषार', en: 'Sprinkler'),
    BilingualItem(apiValue: 'शेततळे', mr: 'शेततळे', en: 'Farm pond'),
  ];

  static String districtLabel(String raw, {required bool isMarathi}) {
    final trimmed = raw.trim();
    if (!isMarathi) return trimmed;
    return _districtMr[trimmed] ?? trimmed;
  }

  static String talukaLabel(String raw, {required bool isMarathi}) {
    final trimmed = raw.trim();
    if (!isMarathi) return trimmed;
    return _talukaMr[trimmed] ?? trimmed;
  }

  static String updateCategoryLabel(String raw, {required bool isMarathi}) {
    final trimmed = raw.trim();
    if (isMarathi) return trimmed;
    return _updateCategoryEn[trimmed] ?? trimmed;
  }

  static String irrigationLabel(String raw, {required bool isMarathi}) {
    final trimmed = raw.trim();
    for (final item in irrigations) {
      if (item.apiValue == trimmed || item.mr == trimmed || item.en == trimmed) {
        return item.label(isMarathi: isMarathi);
      }
    }
    if (trimmed == 'ठिबक') return isMarathi ? 'ठिबक सिंचन' : 'Drip irrigation';
    if (trimmed == 'पाऊस (कोरडवाहू)') {
      return isMarathi ? 'पावसावर आधारित' : 'Rainfed';
    }
    return trimmed;
  }

  static String cropsDisplay(String rawCommaSeparated, {required bool isMarathi}) {
    final parts = rawCommaSeparated
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    return parts.map((p) {
      for (final c in crops) {
        if (c.apiValue == p || c.mr == p || c.en.toLowerCase() == p.toLowerCase()) {
          return c.label(isMarathi: isMarathi);
        }
      }
      return p;
    }).join(', ');
  }
}
