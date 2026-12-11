import '../../../../shared/domain/social_profile_link.dart';

/// Identity details recognized in a resume; empty strings mean "not found".
class ResumeContact {
  const ResumeContact({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.phone = '',
    this.linkedinUrl = '',
    this.location = '',
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String linkedinUrl;
  final String location;
}

/// Extracts candidate contact details from raw resume text.
class ParseResumeContact {
  const ParseResumeContact();

  static const int _contactHeaderLines = 15;

  static final RegExp _emailPattern = RegExp(
    r'[A-Za-z0-9._%+\-]+\s?@\s?[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}',
  );
  static final RegExp _phoneLabel = RegExp(
    r'\b(?:tel(?:ephone|efono)?|cell(?:ulare)?|phone|mobile|whatsapp)\.?\b',
    caseSensitive: false,
  );
  static final RegExp _phonePattern = RegExp(
    r'(?<![\w+/@])(?:\+[ \t]*)?(?:\([ \t]*\d{2,4}[ \t]*\)|\d)'
    r'[\d \t\u00a0().–-]*\d(?![\w/@])',
  );
  static final RegExp _nonDigits = RegExp(r'\D');
  static final RegExp _linkedinPattern = RegExp(
    r'(?<![\w.@-])(?:https?[ \t]*:[ \t]*/[ \t]*/[ \t]*)?'
    r'(?:[a-z0-9-]+[ \t]*\.[ \t]*)?linkedin[ \t]*\.[ \t]*com'
    r'[ \t]*/[ \t]*(?:in|pub)[ \t]*/[ \t]*[a-z0-9_%~-]+'
    r'(?:/[a-z0-9_%~-]+)*',
    caseSensitive: false,
  );
  static final RegExp _locationLabel = RegExp(
    r'^(?:(?:location|city|residenza|domicilio|localit[àa]|citt[àa])'
    r'[ \t]*[:–-][ \t]*|based in[ \t]+)([^|;•]+)',
    caseSensitive: false,
  );
  static final RegExp _postalLocation = RegExp(
    r"(?:^|[,;])[ \t]*\d{5}[ \t-]+([\p{L}][\p{L} .’'()-]+)$",
    unicode: true,
  );
  static final RegExp _cityAndCountry = RegExp(
    r"^([\p{L}][\p{L} .’'()-]+,[ \t]*(?:Italia|Italy))$",
    caseSensitive: false,
    unicode: true,
  );
  static final RegExp _labelPattern = RegExp(
    r'^(?:full\s+name|nome\s+e\s+cognome|nome|name)\s*[:\-]\s*',
    caseSensitive: false,
  );
  static final RegExp _edgeNoisePattern = RegExp(
    r'^[^A-Za-zÀ-ÖØ-öø-ÿ]+|[^A-Za-zÀ-ÖØ-öø-ÿ]+$',
  );
  static final RegExp _wordPattern = RegExp(
    r"^[A-Za-zÀ-ÖØ-öø-ÿ][A-Za-zÀ-ÖØ-öø-ÿ'’\-]*\.?$",
  );

  static const Set<String> _excludedTerms = <String>{
    'address',
    'analyst',
    'architect',
    'cv',
    'consultant',
    'contact',
    'contacts',
    'contatti',
    'curriculum',
    'dati',
    'designer',
    'developer',
    'education',
    'email',
    'engineer',
    'esperienza',
    'europass',
    'experience',
    'formazione',
    'informazioni',
    'istruzione',
    'lingue',
    'linkedin',
    'location',
    'manager',
    'personali',
    'personal',
    'phone',
    'profile',
    'profilo',
    'resume',
    'skills',
    'competenze',
    'software',
    'sviluppatore',
    'summary',
    'telefono',
    'vitae',
  };

  ResumeContact call(String text) {
    final lines = text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    final header = lines.take(_contactHeaderLines);
    final location = _findLocation(header);
    final nameLine = header
        .where((line) => _locationLabel.firstMatch(line) == null)
        .map(_cleanNameLine)
        .firstWhere(_looksLikePersonName, orElse: () => '');
    final words = nameLine.split(RegExp(r'\s+'));
    return ResumeContact(
      firstName: nameLine.isEmpty ? '' : _normalizeCase(words.first),
      lastName: words.length > 1
          ? words.skip(1).map(_normalizeCase).join(' ')
          : '',
      email: _findEmail(text),
      phone: _findPhone(lines),
      linkedinUrl: _findLinkedIn(text),
      location: location,
    );
  }

  String _findEmail(String text) {
    final match = _emailPattern.firstMatch(text)?.group(0);
    if (match == null) return '';
    return match.replaceAll(RegExp(r'\s'), '').toLowerCase();
  }

  String _findPhone(List<String> lines) {
    for (final line in lines) {
      final label = _phoneLabel.firstMatch(line);
      if (label == null) continue;
      final phone = _phoneOnLine(line.substring(label.end), minimumDigits: 7);
      if (phone.isNotEmpty) return phone;
    }
    for (final line in lines.take(_contactHeaderLines)) {
      final phone = _phoneOnLine(line, minimumDigits: 9);
      if (phone.isNotEmpty) return phone;
    }
    return '';
  }

  String _phoneOnLine(String line, {required int minimumDigits}) {
    for (final match in _phonePattern.allMatches(line)) {
      final value = match.group(0)!;
      final digits = value.replaceAll(_nonDigits, '');
      if (digits.length < minimumDigits || digits.length > 15) continue;
      return value.startsWith('+') ? '+$digits' : digits;
    }
    return '';
  }

  String _findLinkedIn(String text) {
    for (final match in _linkedinPattern.allMatches(text)) {
      final link = SocialProfileLink.tryParse(
        match.group(0)!.replaceAll(RegExp(r'[ \t]'), ''),
        allowMissingScheme: true,
      );
      if (link != null && link.isLinkedInProfile) return link.url.toString();
    }
    return '';
  }

  String _findLocation(Iterable<String> header) {
    for (final pattern in [_locationLabel, _postalLocation, _cityAndCountry]) {
      for (final line in header) {
        final value = pattern.firstMatch(line)?.group(1)?.trim();
        if (value != null && value.isNotEmpty) return value;
      }
    }
    return '';
  }

  String _cleanNameLine(String line) => line
      .replaceFirst(_labelPattern, '')
      .replaceAll(_edgeNoisePattern, '')
      .replaceAll(RegExp(r'\s+'), ' ');

  bool _looksLikePersonName(String line) {
    if (line.length < 5 || line.length > 50) return false;
    final words = line.split(' ');
    if (words.length < 2 || words.length > 4) return false;
    if (!words.every(_wordPattern.hasMatch)) return false;
    return !words.any(
      (word) => _excludedTerms.contains(word.toLowerCase().replaceAll('.', '')),
    );
  }

  // Mixed-case names are kept as written; OCR often yields all-caps names.
  String _normalizeCase(String word) {
    final isUniform = word == word.toUpperCase() || word == word.toLowerCase();
    if (!isUniform) return word;
    return word.toLowerCase().splitMapJoin(
      RegExp(r"[\-'’]"),
      onMatch: (match) => match.group(0)!,
      onNonMatch: (part) =>
          part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1)}',
    );
  }
}
