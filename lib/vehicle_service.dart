import 'package:shared_preferences/shared_preferences.dart';

class VehicleService {
  static const String _vehicleBrandKey = 'vehicle_brand';

  static String? _selectedBrand;

  static String? get selectedBrand => _selectedBrand;

  static Future<void> loadBrand() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedBrand = prefs.getString(_vehicleBrandKey);
  }

  static Future<void> setBrand(String brand) async {
    _selectedBrand = brand;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_vehicleBrandKey, brand);
  }

  static Future<void> clearBrand() async {
    _selectedBrand = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_vehicleBrandKey);
  }

  static const Map<String, String> _brandSlugOverrides = {
    'Agama': 'agama-n1',
    'HB Racing': 'hb-racing',
    'Hong Nor': 'xb5',
    'Infinity': 'infinity-ifb8',
    'Intech': 'br-6-2-0',
    'Mayako': 'mayako-mx8',
    'Team Associated': 'team-associated-all',
    'WIRC': 'wrc',
    'X-RAY': 'xray',
    'Yokomo': 'yz-2',
  };

  static String getHomeUrl() {
    final brand = _selectedBrand;
    if (brand == null || brand.isEmpty) {
      return 'https://carbon-cavalieri.com';
    }
    final slug = _brandSlugOverrides[brand] ?? brand.toLowerCase();
    return 'https://carbon-cavalieri.com/collections/$slug';
  }

  static const List<String> brands = [
    'Agama',
    'BMT',
    'HB Racing',
    'HOBAO',
    'Hong Nor',
    'Infinity',
    'Intech',
    'JQ',
    'Kyosho',
    'Mayako',
    'Mugen',
    'PR',
    'Schumacher',
    'Serpent',
    'Sworkz',
    'Tekno',
    'Team Associated',
    'TLR',
    'WIRC',
    'X-RAY',
    'Yokomo',
  ];
}
