import 'package:get/get.dart';

import 'en.dart';
import 'vi.dart';

class LanguageKey {
}

class Language extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en': EnglishLanguage().generateLanguage(),
        'vi': ViLanguage().generateLanguage(),
      };
}
