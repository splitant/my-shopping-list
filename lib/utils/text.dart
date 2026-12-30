const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'ç': 'c', 'ñ': 'n', 'œ': 'oe', 'æ': 'ae', 'ÿ': 'y',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
};

final _spaces = RegExp(r'\s+');
final _combiningMarks = RegExp('[\u0300-\u036f]');
final _nonAlphanumeric = RegExp('[^a-z0-9]+');

/// Supprime les espaces superflus sans toucher à la casse ni aux accents.
String cleanText(String value) => value.trim().replaceAll(_spaces, ' ');

/// Clé de comparaison : « Crème  Fraîche » et « creme fraiche » sont égaux.
String normalize(String value) =>
    cleanText(value)
        .toLowerCase()
        .replaceAll(_combiningMarks, '')
        .split('')
        .map((c) => _accents[c] ?? c)
        .join();

/// « La Vie Claire » → « la-vie-claire ».
String slugify(String value) =>
    normalize(value)
        .replaceAll(_nonAlphanumeric, '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
