import 'dart:io';

import 'package:flutter/foundation.dart';

class AppConfig {
  static const _fromEnv = String.fromEnvironment('API_URL');

  static String get defaultApiUrl {
    final fromEnv = _fromEnv.replaceAll(RegExp(r'/$'), '');
    if (fromEnv.isNotEmpty && !_androidOnlyHost(fromEnv)) return fromEnv;
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:4000';
    return 'http://127.0.0.1:4000';
  }

  static bool _androidOnlyHost(String url) {
    return !Platform.isAndroid && url.contains('10.0.2.2');
  }

  static const storeName = 'Hasan Trade Electronics';
  static const phone = '+8801711166522';
  static const customerCare = '+8801611166522';
  static const whatsapp = '8801711166522';
  static const address = 'Ali Tower, Tamabil Road, Mirabazar, Sylhet Sadar-3100';
  static const hours = 'Saturday to Thursday: 9.00am to 10.00pm';
  static const mapsHref =
      'https://www.google.com/maps/place/HASAN+TRADE+ELECTRONICS/@24.8951079,91.8801194,17z';
  static const emails = [
    'hasantradeelectronics2014@gmail.com',
    'htesyl2014@gmail.com',
    'mdkamrulhasan145@gmail.com',
  ];
  static const about = [
    'Hasan Trade Electronics is one of the best electronics, electrical, and home appliance brands, with one of the largest and most trusted online and offline shops in Bangladesh.',
    'We provide air conditioners, spare parts, refrigerators, CCTV cameras, generators, televisions, kitchen appliances, and gadgets.',
    'The showroom team helps you choose the right brand within your budget.',
  ];
  static const social = [
    ('Facebook', 'https://www.facebook.com/mdkamrulhasan145'),
    ('LinkedIn', 'http://www.linkedin.com/in/md-kamrul-hasan-b7a665102'),
    ('Instagram', 'http://instagram.com/mdkamrulhasan8456'),
    ('YouTube', 'https://www.youtube.com/@htesyl'),
  ];
  static const stats = [
    ('10+', 'Years in Sylhet'),
    ('13', 'Product categories'),
    ('20+', 'Partner brands'),
    ('8+', 'Institutional clients'),
  ];
  static const clients = [
    ('Sylhet Imperial Hospital', 'Healthcare'),
    ('HGS', 'Hospitality'),
    ('Sylhet Women’s Medical College', 'Education'),
    ('Ibn Sina', 'Healthcare'),
    ('North East Medical College Hospital', 'Healthcare'),
    ('Sylhet Agricultural University', 'Education'),
    ('Grand Mostafa Hotel Ababil', 'Hospitality'),
    ('The Grand Mafi Hotel & Suites', 'Hospitality'),
  ];
  static const serviceTeasers = [
    ('AC installation', 'Split, cassette, ceiling and floor-standing units fitted to manufacturer spec.', 'services'),
    ('Servicing & gas top-up', 'Jet wash, gas charging and diagnosis for Gree, Haier, Midea and General.', 'services'),
    ('Genuine spare parts', 'Copper pipe, gauges, capacitors and HVAC tools from the showroom.', 'parts'),
  ];
}
