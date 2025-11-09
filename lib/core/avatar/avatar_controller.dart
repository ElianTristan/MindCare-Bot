import 'package:flutter/foundation.dart';

/// Controls which avatar image is currently active and exposes simple
/// APIs to update it from a mood or a section/context string.
class AvatarController extends ChangeNotifier {
  static const String assetsDir = 'assets/avatars/';
  static const String defaultAvatar = 'avatar_principal.png';

  String _currentAsset = assetsDir + defaultAvatar;
  String _currentKey = 'principal';

  /// Current avatar asset path (e.g., `assets/avatars/avatar_feliz.png`).
  String get currentAsset => _currentAsset;

  /// Current canonical key (e.g., `feliz`, `triste`, `dormir_mejor`).
  String get currentKey => _currentKey;

  /// Canonical avatar filenames by mood/context key.
  static const Map<String, String> _moodToFile = {
    'principal': 'avatar_principal.png',
    'feliz': 'avatar_feliz.png',
    'triste': 'avatar_triste.png',
    'pensativo': 'avatar_pensativo.png',
    'entusiasta': 'avatar_entusiasta.png', // energético / motivador general
    'dormir_mejor': 'avatar_dormir_mejor.png',
    'concentracion': 'avatar_concentracion.png',
    'falta_de_motivacion': 'avatar_falta_de_emocion.png',
    'estres': 'avatar_estres.png',
  };

  /// Synonyms and common variations mapped to canonical keys above.
  static const Map<String, String> _synonyms = {
    // principal / default
    'default': 'principal',
    'main': 'principal',
    'inicio': 'principal',
    'home': 'principal',
    'portada': 'principal',

    // feliz
    'contento': 'feliz',
    'alegre': 'feliz',
    'happy': 'feliz',

    // triste
    'tristeza': 'triste',
    'deprimido': 'triste',

    // pensativo
    'reflexivo': 'pensativo',
    'pensando': 'pensativo',
    'neutral': 'pensativo',
    'tranquilo': 'pensativo',

    // entusiasta (energético / motivador)
    'energetico': 'entusiasta',
    'energético': 'entusiasta',
    'motivado': 'entusiasta',
    'motivador': 'entusiasta',

    // dormir mejor
    'sueno': 'dormir_mejor',
    'sueño': 'dormir_mejor',
    'dormir': 'dormir_mejor',
    'descanso': 'dormir_mejor',

    // concentracion
    'concentración': 'concentracion',
    'focus': 'concentracion',
    'enfoque': 'concentracion',

    // falta de motivacion
    'sin_motivacion': 'falta_de_motivacion',
    'desmotivado': 'falta_de_motivacion',
    'falta_de_emocion': 'falta_de_motivacion',

    // estres
    'estresado': 'estres',
    'estrés': 'estres',
    'manejo_del_estres': 'estres',
    'manejo_del_estrés': 'estres',
    'ansioso': 'estres',
  };

  /// Updates the avatar using a mood or context name (e.g. "feliz", "triste",
  /// "dormir_mejor", "manejo_del_estres"). Synonyms are accepted.
  void updateAvatar(String moodOrContext) {
    final key = _normalize(moodOrContext);
    final canonical = _moodToFile.containsKey(key)
        ? key
        : (_synonyms[_normalize(key)] ?? key);

    final fileName = _moodToFile[canonical] ?? defaultAvatar;
    final nextAsset = assetsDir + fileName;
    if (nextAsset != _currentAsset || canonical != _currentKey) {
      _currentAsset = nextAsset;
      _currentKey = _moodToFile.containsKey(canonical) ? canonical : 'feliz';
      notifyListeners();
    }
  }

  /// Convenience helper if you have both a reported mood and a section/context
  /// (prefers [userReportedMood] when present).
  void selectAvatarFor({String? userReportedMood, String? section}) {
    final candidate =
        (userReportedMood != null && userReportedMood.trim().isNotEmpty)
            ? userReportedMood
            : (section ?? '');
    updateAvatar(candidate);
  }

  // --- helpers ---
  static String _normalize(String value) {
    var s = value.trim().toLowerCase();
    // spaces/dashes -> underscores
    s = s.replaceAll(RegExp(r'[\s\-]+'), '_');
    // remove common Spanish diacritics
    s = s
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
    return s;
  }
}
