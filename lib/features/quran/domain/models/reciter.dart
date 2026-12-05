import 'package:equatable/equatable.dart';

/// Reciter catalog ported verbatim from `RECITERS` in `reference_web/app.js`.
class Reciter extends Equatable {
  const Reciter({
    required this.id,
    required this.name,
    required this.baseUrl,
  });

  factory Reciter.fromJson(Map<String, dynamic> json) {
    return Reciter(
      id: json['id'] as String,
      name: json['name'] as String,
      baseUrl: json['base'] as String,
    );
  }

  final String id;
  final String name;
  final String baseUrl;

  String surahAudioUrl(int surahNumber) {
    final padded = surahNumber.toString().padLeft(3, '0');
    return '$baseUrl$padded.mp3';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'base': baseUrl,
      };

  @override
  List<Object?> get props => [id, name, baseUrl];

  static const List<Reciter> all = [
    Reciter(
      id: 'afs',
      name: 'مشاري العفاسي',
      baseUrl: 'https://server8.mp3quran.net/afs/',
    ),
    Reciter(
      id: 'maher',
      name: 'ماهر المعيقلي',
      baseUrl: 'https://server12.mp3quran.net/maher/',
    ),
    Reciter(
      id: 'sudais',
      name: 'عبد الرحمن السديس',
      baseUrl: 'https://server11.mp3quran.net/sds/',
    ),
    Reciter(
      id: 'yasser',
      name: 'ياسر الدوسري',
      baseUrl: 'https://server11.mp3quran.net/yasser/',
    ),
    Reciter(
      id: 'abdulbasit',
      name: 'عبد الباسط عبد الصمد',
      baseUrl: 'https://server7.mp3quran.net/basit/',
    ),
    Reciter(
      id: 'husary',
      name: 'محمود خليل الحصري',
      baseUrl: 'https://server13.mp3quran.net/husr/',
    ),
    Reciter(
      id: 'saad',
      name: 'سعد الغامدي',
      baseUrl: 'https://server7.mp3quran.net/s_gmd/',
    ),
    Reciter(
      id: 'ajmy',
      name: 'أحمد العجمي',
      baseUrl: 'https://server10.mp3quran.net/ajm/',
    ),
    Reciter(
      id: 'minshawi',
      name: 'محمد صديق المنشاوي',
      baseUrl: 'https://server10.mp3quran.net/minsh/',
    ),
    Reciter(
      id: 'fares',
      name: 'فارس عباد',
      baseUrl: 'https://server8.mp3quran.net/frs_a/',
    ),
  ];

  static Reciter byId(String id) {
    return all.firstWhere(
      (r) => r.id == id,
      orElse: () => all.first,
    );
  }
}
