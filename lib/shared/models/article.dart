/// News article models (NewsAPI.org `v2/top-headlines` + `v2/everything`).
///
/// Every field is nullable: the API may omit or null any of them, so parsing
/// never throws on missing data. [Article.publishedAt] is parsed with
/// [DateTime.tryParse] and stays `null` for absent or malformed values.
library;

class Source {
  const Source({this.id, this.name});

  factory Source.fromJson(Map<String, dynamic> json) {
    return Source(
      id: json['id'] as String?,
      name: json['name'] as String?,
    );
  }

  final String? id;
  final String? name;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
    };
  }
}

/// Another outlet that published the same story (corroboration).
class CorroboratingSource {
  const CorroboratingSource({
    required this.name,
    required this.title,
    this.url,
    this.publishedAt,
  });

  factory CorroboratingSource.fromJson(Map<String, dynamic> json) {
    return CorroboratingSource(
      name: json['name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      url: json['url'] as String?,
      publishedAt: json['publishedAt'] is String
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
    );
  }

  final String name;
  final String title;
  final String? url;
  final DateTime? publishedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'title': title,
        'url': url,
        'publishedAt': publishedAt?.toIso8601String(),
      };
}

class Article {
  const Article({
    this.source,
    this.author,
    this.title,
    this.description,
    this.url,
    this.urlToImage,
    this.publishedAt,
    this.content,
    this.corroborationCount = 1,
    this.corroboratingSources = const [],
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final sourceJson = json['source'];
    return Article(
      source: sourceJson is Map<String, dynamic>
          ? Source.fromJson(sourceJson)
          : sourceJson is Map
              ? Source.fromJson(Map<String, dynamic>.from(sourceJson))
              : null,
      author: json['author'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      url: json['url'] as String?,
      urlToImage: json['urlToImage'] as String?,
      publishedAt: json['publishedAt'] is String
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
      content: json['content'] as String?,
      corroborationCount: (json['corroborationCount'] as num?)?.toInt() ?? 1,
      corroboratingSources: (json['corroboratingSources'] as List?)
              ?.whereType<Map>()
              .map(
                (entry) => CorroboratingSource.fromJson(
                  Map<String, dynamic>.from(entry),
                ),
              )
              .toList() ??
          const [],
    );
  }

  final Source? source;
  final String? author;
  final String? title;
  final String? description;
  final String? url;
  final String? urlToImage;
  final DateTime? publishedAt;
  final String? content;

  /// How many distinct outlets published this story (1 = single
  /// source, still unconfirmed). Computed on-device from loaded
  /// feeds; see Corroboration.annotate.
  final int corroborationCount;
  final List<CorroboratingSource> corroboratingSources;

  bool get isCorroborated => corroborationCount >= 2;

  Article copyWith({
    int? corroborationCount,
    List<CorroboratingSource>? corroboratingSources,
  }) {
    return Article(
      source: source,
      author: author,
      title: title,
      description: description,
      url: url,
      urlToImage: urlToImage,
      publishedAt: publishedAt,
      content: content,
      corroborationCount: corroborationCount ?? this.corroborationCount,
      corroboratingSources: corroboratingSources ?? this.corroboratingSources,
    );
  }

  /// `true` only when [urlToImage] holds a value a network image widget can
  /// actually load. The API sometimes returns `null` or an empty string.
  bool get hasImage => urlToImage != null && urlToImage!.isNotEmpty;

  /// Stable identifier used for local bookmark deduplication and lookup.
  String get bookmarkKey {
    final trimmedUrl = url?.trim();
    if (trimmedUrl != null && trimmedUrl.isNotEmpty) {
      return trimmedUrl;
    }
    return '${title?.trim() ?? ''}|${publishedAt?.toIso8601String() ?? ''}';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'source': source?.toJson(),
      'author': author,
      'title': title,
      'description': description,
      'url': url,
      'urlToImage': urlToImage,
      'publishedAt': publishedAt?.toIso8601String(),
      'content': content,
      'corroborationCount': corroborationCount,
      'corroboratingSources':
          corroboratingSources.map((s) => s.toJson()).toList(),
    };
  }
}
