class ApiConstants {
  //192.168.1.40
  //10.0.2.2
  //http://localhost:3000
  static const String baseUrl = 'http://10.0.2.2:3000/api';
}

class AppAssets {
  static const String logoBackground =
      'assets/images/greeny_logo_white_background.png';
  static const String logoWithoutBackground =
      'assets/images/greeny_logo_without_background.png';
  static const String logoLogin = 'assets/images/login_logo_with_border.png';
  static const String splashscreenLogo = 'assets/images/splashscreen_logo.png';
  static const String leaves = 'assets/images/green_leafs.png';
  static const String lastUpdated = 'assets/images/last_updated.png';
  static const String water = 'assets/icons/actions/water.png';
  static const String nutrientA = 'assets/icons/actions/nutrient-a.svg';
  static const String nutrientB = 'assets/icons/actions/nutrient-b.png';
  static const String ph = 'assets/icons/actions/ph.png';
  static const String tomato = 'assets/images/tomato.webp';
  static const String lettuce = 'assets/images/lettuce.webp';
  static const String basil = 'assets/images/basil.webp';
  static const String strawberry = 'assets/images/strawberry.png';
}

// receiveTimeout
const int receiveTimeout = 14000;

// connectTimeout
const int connectionTimeout = 9000;

const Map<String, String> icons = {
  'nutrientA': AppAssets.nutrientA,
  'nutrientB': AppAssets.nutrientB,
  'ph': AppAssets.ph,
  'water': AppAssets.water,
};
