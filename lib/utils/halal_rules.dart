class HalalRulesHelper {
  HalalRulesHelper._();

  static final List<({String label, RegExp regex})> _porkPatterns = [
    (
      label: 'pork gelatin',
      regex: RegExp(r'\bpork\s+gelatin(e)?\b', caseSensitive: false),
    ),
    (
      label: 'gélatine de porc',
      regex: RegExp(r'\bg[eé]latine\s+de\s+porc\b', caseSensitive: false),
    ),
    (
      label: 'viande de porc',
      regex: RegExp(r'\bviande\s+de\s+porc\b', caseSensitive: false),
    ),
    (
      label: 'couenne de porc',
      regex: RegExp(r'\bcouenne(\s+et\s+os)?\s+de\s+porc\b', caseSensitive: false),
    ),
    (
      label: 'graisse de porc',
      regex: RegExp(r'\bgraisse\s+de\s+porc\b', caseSensitive: false),
    ),
    (
      label: 'pork',
      regex: RegExp(r'\bpork\b', caseSensitive: false),
    ),
    (
      label: 'porc',
      regex: RegExp(r'\bporc(s|ine|ines)?\b', caseSensitive: false),
    ),
    (
      label: 'cochon',
      regex: RegExp(r'\bcochon(s|naille)?\b', caseSensitive: false),
    ),
    (
      label: 'lard',
      regex: RegExp(r'\blard(s|ons?)?\b', caseSensitive: false),
    ),
    (
      label: 'saindoux',
      regex: RegExp(r'\bsaindoux\b', caseSensitive: false),
    ),
    (
      label: 'jambon',
      regex: RegExp(r'\bjambons?\b', caseSensitive: false),
    ),
    (
      label: 'bacon',
      regex: RegExp(r'\bbacon\b', caseSensitive: false),
    ),
  ];

  static final RegExp _nonPorkJambonBaconRe = RegExp(
    r'\b(jambon\s+de\s+(dinde|poulet|volaille|boeuf|bœuf|veau|canard)|jambon\s+(halal|v[eé]g[eé]tal|vegan)|(turkey|chicken|beef|halal|vegan|plant[- ]based)\s+bacon|bacon\s+de\s+(dinde|poulet|volaille|boeuf|bœuf|veau))\b',
    caseSensitive: false,
  );

  static List<String> detectPorkKeywords(String? text) {
    if (text == null || text.trim().isEmpty) return const [];
    final sanitized = text.replaceAll(_nonPorkJambonBaconRe, ' ');
    final matched = <String>[];

    for (final entry in _porkPatterns) {
      final target =
          (entry.label == 'jambon' || entry.label == 'bacon') ? sanitized : text;
      if (entry.regex.hasMatch(target)) {
        matched.add(entry.label);
      }
    }
    return matched;
  }

  static bool containsPork(String? text) => detectPorkKeywords(text).isNotEmpty;

  static String porkHaramReason(String language, List<String> matchedKeywords) {
    final kw = matchedKeywords.join(', ');
    final lower = language.toLowerCase().trim();
    if (lower.startsWith('fr') || lower == 'french') {
      return 'Contient un dérivé de porc strictement Haram ($kw).';
    }
    if (lower.startsWith('ar') || lower == 'arabic') {
      return 'يحتوي على مشتقات الخنزير المحرمة شرعاً ($kw).';
    }
    if (lower.startsWith('es') || lower == 'spanish') {
      return 'Contiene derivados de cerdo estrictamente Haram ($kw).';
    }
    return 'Contains strictly Haram pork/swine derivative ($kw).';
  }

  static String doubtfulDefaultReason(String language) {
    final lower = language.toLowerCase().trim();
    if (lower.startsWith('fr') || lower == 'french') {
      return 'Ingrédient non vérifié — classé douteux par précaution.';
    }
    if (lower.startsWith('ar') || lower == 'arabic') {
      return 'مكون غير متحقق منه — مصنف كمشتبه به احتياطياً.';
    }
    if (lower.startsWith('es') || lower == 'spanish') {
      return 'Ingrediente no verificado — clasificado como dudoso por precaución.';
    }
    return 'Unverified ingredient — classified as doubtful by precaution.';
  }
}
