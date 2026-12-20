import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

/// Names shared by the cubit and list-view tests.
const sampleNames = [
  NameOfAllahModel(
    id: 1,
    name: 'الأول',
    nameArabic: 'الأوَّلُ',
    meaning: 'الذي ليس قبله شيء',
    explanation: 'شرح الأول',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
  NameOfAllahModel(
    id: 2,
    name: 'الرحمن',
    nameArabic: 'الرَّحْمَٰنُ',
    meaning: 'ذو الرحمة الواسعة',
    explanation: 'شرح الرحمن',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
];

/// Names with every optional detail section filled, for detail-view tests.
const sampleDetailNames = [
  NameOfAllahModel(
    id: 1,
    name: 'الأول',
    nameArabic: 'الأوَّلُ',
    meaning: 'الذي ليس قبله شيء',
    explanation: 'شرح الاسم الأول',
    quranEvidence: [
      NameEvidenceModel(
        text: 'هُوَ الْأَوَّلُ وَالْآخِرُ',
        source: 'سورة الحديد، الآية: ٣',
      ),
    ],
    hadithEvidence: [
      NameEvidenceModel(
        text: 'اللَّهم أنت الأول فليس قبلك شيء',
        source: 'أخرجه مسلم',
      ),
    ],
    scholarlyStatements: ['قول ابن القيم'],
    relatedNames: ['الآخر'],
  ),
  NameOfAllahModel(
    id: 2,
    name: 'الآخر',
    nameArabic: 'الآخِرُ',
    meaning: 'الذي ليس بعده شيء',
    explanation: 'شرح الاسم الآخر',
    quranEvidence: [],
    hadithEvidence: [],
    scholarlyStatements: [],
    relatedNames: [],
  ),
];
