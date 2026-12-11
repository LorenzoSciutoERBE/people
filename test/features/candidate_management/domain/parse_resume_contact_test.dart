import 'package:flutter_test/flutter_test.dart';
import 'package:people/features/candidate_management/domain/usecases/parse_resume_contact.dart';

void main() {
  const parse = ParseResumeContact();

  test(
    'extracts contact details, normalizing all-caps names and OCR spacing',
    () {
      final contact = parse('''
CURRICULUM VITAE
MARTA CAMPOLATTANO
Via Roma 1, 20100 Milano (MI)
+39 338 885 2670
martacamp @ Live.it
https : / / it . linkedin . com / in / marta-campolattano
Software Engineer
''');
      expect(contact.firstName, 'Marta');
      expect(contact.lastName, 'Campolattano');
      expect(contact.email, 'martacamp@live.it');
      expect(contact.phone, '+393388852670');
      expect(
        contact.linkedinUrl,
        'https://it.linkedin.com/in/marta-campolattano',
      );
      expect(contact.location, 'Milano (MI)');
    },
  );

  test('reads a labelled location and prefers a labelled phone number', () {
    final contact = parse('''
Luca De-Rossi
Residenza: Roma, Italia | lu@ca.dev
Work reference 123456789
Tel. (06) 1234-5678
linkedin.com/company/example
www.linkedin.com/in/luca-de-rossi
''');
    expect(contact.location, 'Roma, Italia');
    expect(contact.phone, '0612345678');
    expect(contact.linkedinUrl, 'https://www.linkedin.com/in/luca-de-rossi');
  });

  test('understands labelled names and ignores section headings', () {
    final contact = parse('Profilo Personale\nNome: Luca De-Rossi\nlu@ca.dev');
    expect(contact.firstName, 'Luca');
    expect(contact.lastName, 'De-Rossi');
    expect(contact.email, 'lu@ca.dev');
  });

  test('returns empty values when nothing is recognized', () {
    final contact = parse(
      '12345\nexperience 2020 - 2024\nlinkedin.com/company/example',
    );
    expect(contact.firstName, isEmpty);
    expect(contact.lastName, isEmpty);
    expect(contact.email, isEmpty);
    expect(contact.phone, isEmpty);
    expect(contact.linkedinUrl, isEmpty);
    expect(contact.location, isEmpty);
  });
}
