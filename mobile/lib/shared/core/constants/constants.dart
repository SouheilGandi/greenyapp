import 'package:flutter/foundation.dart';

class ApiConstants {
  //10.0.2.2 for emulator
  //wifi ipv4 for real device
  //http://localhost:3000
  static const String _mobileUrl = 'http://10.0.2.2:3000/api';
  //only localhost for web
  //http://localhost:3000
  static const String _webUrl = '/api';
  static String get baseUrl => kIsWeb ? _webUrl : _mobileUrl;
}

class AppAssets {
  static const String logoBackground =
      'assets/images/greeny_logo_white_background.png';
  static const String logoWithoutBackground =
      'assets/images/greeny_logo_without_background.png';
  static const String logoLogin = 'assets/images/login_logo_with_border.png';
  static const String logowWithBorder = 'assets/images/logo_with_border_hd.png';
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
  static const String userCard = 'assets/images/user_card_bg.png';
  static const String wallBg = 'assets/images/wall_bg.jpg';
  static const String wallBg1 = 'assets/images/user_card4.jpg';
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
