import 'dart:ui';

/// Picks the app language from the phone's language list: the first one we support
/// (matched by language code, so fr_FR gives fr). Anything else falls back to English.
Locale resolveAppLocale(List<Locale>? deviceLocales, Iterable<Locale> supported) {
  for (final device in deviceLocales ?? const <Locale>[]) {
    for (final locale in supported) {
      if (locale.languageCode == device.languageCode) return Locale(locale.languageCode);
    }
  }
  return const Locale('en');
}
