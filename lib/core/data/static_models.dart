import 'package:equatable/equatable.dart';

class DailyVerse extends Equatable {
  const DailyVerse({
    required this.text,
    required this.ref,
  });

  factory DailyVerse.fromJson(Map<String, dynamic> json) {
    return DailyVerse(
      text: json['text'] as String,
      ref: json['ref'] as String,
    );
  }

  final String text;
  final String ref;

  Map<String, dynamic> toJson() => {'text': text, 'ref': ref};

  @override
  List<Object?> get props => [text, ref];
}

class DhikrItem extends Equatable {
  const DhikrItem({
    required this.id,
    required this.text,
    required this.count,
    required this.source,
    required this.url,
    this.full,
    this.note,
  });

  factory DhikrItem.fromJson(Map<String, dynamic> json) {
    return DhikrItem(
      id: json['id'] as String,
      text: json['text'] as String,
      full: json['full'] as String?,
      count: (json['count'] as num).toInt(),
      source: json['source'] as String,
      url: json['url'] as String,
      note: json['note'] as String?,
    );
  }

  final String id;
  final String text;
  final String? full;
  final int count;
  final String source;
  final String url;
  final String? note;

  String get displayText => full ?? text;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        if (full != null) 'full': full,
        'count': count,
        'source': source,
        'url': url,
        if (note != null) 'note': note,
      };

  @override
  List<Object?> get props => [id, text, full, count, source, url, note];
}

class DuaItem extends Equatable {
  const DuaItem({
    required this.cat,
    required this.title,
    required this.text,
    required this.source,
    required this.url,
  });

  factory DuaItem.fromJson(Map<String, dynamic> json) {
    return DuaItem(
      cat: json['cat'] as String,
      title: json['title'] as String,
      text: json['text'] as String,
      source: json['source'] as String,
      url: json['url'] as String,
    );
  }

  final String cat;
  final String title;
  final String text;
  final String source;
  final String url;

  Map<String, dynamic> toJson() => {
        'cat': cat,
        'title': title,
        'text': text,
        'source': source,
        'url': url,
      };

  @override
  List<Object?> get props => [cat, title, text, source, url];
}

class DuasCatalog extends Equatable {
  const DuasCatalog({
    required this.categories,
    required this.items,
  });

  factory DuasCatalog.fromJson(Map<String, dynamic> json) {
    final cats = (json['categories'] as Map<String, dynamic>?) ?? const {};
    final items = (json['items'] as List<dynamic>?) ?? const [];
    return DuasCatalog(
      categories: cats.map((k, v) => MapEntry(k, v.toString())),
      items: items
          .map((e) => DuaItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final Map<String, String> categories;
  final List<DuaItem> items;

  @override
  List<Object?> get props => [categories, items];
}

class SeerahEvent extends Equatable {
  const SeerahEvent({
    required this.id,
    required this.era,
    required this.date,
    required this.title,
    required this.summary,
    required this.lessons,
  });

  factory SeerahEvent.fromJson(Map<String, dynamic> json) {
    final rawLessons = (json['lessons'] as List<dynamic>?) ?? const [];
    return SeerahEvent(
      id: json['id'] as String,
      era: json['era'] as String,
      date: json['date'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      lessons: rawLessons.map((e) => e.toString()).toList(growable: false),
    );
  }

  final String id;
  final String era;
  final String date;
  final String title;
  final String summary;
  final List<String> lessons;

  @override
  List<Object?> get props => [id, era, date, title, summary, lessons];
}

class SeerahCatalog extends Equatable {
  const SeerahCatalog({
    required this.eras,
    required this.events,
  });

  factory SeerahCatalog.fromJson(Map<String, dynamic> json) {
    final eras = (json['eras'] as Map<String, dynamic>?) ?? const {};
    final events = (json['events'] as List<dynamic>?) ?? const [];
    return SeerahCatalog(
      eras: eras.map((k, v) => MapEntry(k, v.toString())),
      events: events
          .map((e) => SeerahEvent.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final Map<String, String> eras;
  final List<SeerahEvent> events;

  @override
  List<Object?> get props => [eras, events];
}

class PodcastLink extends Equatable {
  const PodcastLink({
    required this.label,
    required this.url,
  });

  factory PodcastLink.fromJson(Map<String, dynamic> json) {
    return PodcastLink(
      label: json['label'] as String,
      url: json['url'] as String,
    );
  }

  final String label;
  final String url;

  @override
  List<Object?> get props => [label, url];
}

class PodcastItem extends Equatable {
  const PodcastItem({
    required this.title,
    required this.tag,
    required this.desc,
    required this.links,
  });

  factory PodcastItem.fromJson(Map<String, dynamic> json) {
    final rawLinks = (json['links'] as List<dynamic>?) ?? const [];
    return PodcastItem(
      title: json['title'] as String,
      tag: json['tag'] as String,
      desc: json['desc'] as String,
      links: rawLinks
          .map((e) => PodcastLink.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final String title;
  final String tag;
  final String desc;
  final List<PodcastLink> links;

  @override
  List<Object?> get props => [title, tag, desc, links];
}
