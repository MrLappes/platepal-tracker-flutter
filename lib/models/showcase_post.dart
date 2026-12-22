import 'dish.dart';

/// Thrown by the parsers below when a server answer does not have the shape
/// the app relies on.
class ShowcaseFormatException implements FormatException {
  const ShowcaseFormatException(this.message);

  @override
  final String message;

  @override
  int? get offset => null;

  @override
  dynamic get source => null;

  @override
  String toString() => 'ShowcaseFormatException: $message';
}

String _string(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw ShowcaseFormatException('missing $key');
}

String? _optString(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is String ? value : null;
}

double _finite(Object? value, double fallback) {
  if (value is num && value.isFinite) return value.toDouble();
  return fallback;
}

Map<String, dynamic> _object(Object? value, String what) {
  if (value is Map<String, dynamic>) return value;
  throw ShowcaseFormatException('$what is not an object');
}

NutritionInfo? _nutrition(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  return NutritionInfo.fromJson(value);
}

class ShowcaseAuthor {
  const ShowcaseAuthor({
    required this.publicId,
    required this.name,
    this.avatar,
    required this.kind,
  });

  final String publicId;
  final String name;
  final String? avatar;

  /// `user` or `operator`; anything else the server may add later is kept.
  final String kind;

  factory ShowcaseAuthor.fromJson(Object? value) {
    final json = _object(value, 'author');
    return ShowcaseAuthor(
      publicId: _string(json, 'public_id'),
      name: _string(json, 'name'),
      avatar: _optString(json, 'avatar'),
      kind: _optString(json, 'kind') ?? 'user',
    );
  }
}

/// The three image URLs the app uses. The server also sends an `og` variant
/// for link previews; the app ignores it.
class ShowcaseImage {
  const ShowcaseImage({
    required this.card,
    required this.full,
    required this.width,
    required this.height,
    this.colour,
  });

  final String card;
  final String full;
  final int width;
  final int height;

  /// Dominant colour as a `#rrggbb` string, shown while the image loads.
  final String? colour;

  factory ShowcaseImage.fromJson(Object? value) {
    final json = _object(value, 'image');
    final width = json['width'];
    final height = json['height'];
    return ShowcaseImage(
      card: _string(json, 'card'),
      full: _string(json, 'full'),
      width: width is num && width > 0 ? width.toInt() : 1,
      height: height is num && height > 0 ? height.toInt() : 1,
      colour: _optString(json, 'colour'),
    );
  }
}

class ShowcasePost {
  const ShowcasePost({
    required this.id,
    required this.origin,
    required this.lang,
    required this.title,
    this.caption,
    required this.servings,
    this.category,
    required this.ingredients,
    this.nutrition,
    required this.author,
    required this.image,
    required this.publishedAt,
    required this.imports,
  });

  final String id;
  final String origin;
  final String lang;
  final String title;
  final String? caption;
  final double servings;
  final String? category;
  final List<Ingredient> ingredients;

  /// Nutrition of the whole recipe; null when the author did not share it.
  final NutritionInfo? nutrition;
  final ShowcaseAuthor author;
  final ShowcaseImage image;
  final DateTime publishedAt;
  final int imports;

  /// Unknown keys in the object and in `stats`, and unknown values in `can`,
  /// are ignored so a newer server does not break an older app.
  factory ShowcasePost.fromJson(Object? value) {
    final json = _object(value, 'post');
    final id = _string(json, 'id');
    final rawIngredients = json['ingredients'];
    final ingredients = <Ingredient>[];
    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        final row = _object(item, 'ingredient');
        ingredients.add(
          Ingredient(
            id: '${id}_${ingredients.length}',
            name: _string(row, 'name'),
            amount: _finite(row['amount'], 0),
            unit: _optString(row, 'unit') ?? '',
            nutrition: _nutrition(row['nutrition']),
            barcode: _optString(row, 'barcode'),
          ),
        );
      }
    }
    final stats = json['stats'];
    final imports = stats is Map<String, dynamic> ? stats['imports'] : null;
    return ShowcasePost(
      id: id,
      origin: _optString(json, 'origin') ?? 'tracker',
      lang: _optString(json, 'lang') ?? 'en',
      title: _string(json, 'title'),
      caption: _optString(json, 'caption'),
      servings: Dish.normalizeServings(json['servings']),
      category: _optString(json, 'category'),
      ingredients: ingredients,
      nutrition: _nutrition(json['nutrition']),
      author: ShowcaseAuthor.fromJson(json['author']),
      image: ShowcaseImage.fromJson(json['image']),
      publishedAt:
          DateTime.tryParse(_optString(json, 'published_at') ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      imports: imports is num && imports >= 0 ? imports.toInt() : 0,
    );
  }
}

class ShowcasePage {
  const ShowcasePage({required this.posts, this.nextCursor});

  final List<ShowcasePost> posts;
  final String? nextCursor;

  factory ShowcasePage.fromJson(Object? value) {
    final json = _object(value, 'page');
    final posts = json['posts'];
    if (posts is! List) throw const ShowcaseFormatException('missing posts');
    final cursor = json['next_cursor'];
    return ShowcasePage(
      posts: posts.map(ShowcasePost.fromJson).toList(growable: false),
      nextCursor: cursor is String && cursor.isNotEmpty ? cursor : null,
    );
  }
}

/// the author endpoint: the author, the number of public posts
/// and one page of them.
class ShowcaseAuthorPage extends ShowcasePage {
  const ShowcaseAuthorPage({
    required this.author,
    required this.count,
    required super.posts,
    super.nextCursor,
  });

  final ShowcaseAuthor author;
  final int count;

  factory ShowcaseAuthorPage.fromJson(Object? value) {
    final json = _object(value, 'author page');
    final page = ShowcasePage.fromJson(json);
    final count = json['count'];
    return ShowcaseAuthorPage(
      author: ShowcaseAuthor.fromJson(json['author']),
      count: count is num && count >= 0 ? count.toInt() : page.posts.length,
      posts: page.posts,
      nextCursor: page.nextCursor,
    );
  }
}
