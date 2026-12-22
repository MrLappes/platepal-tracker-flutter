import '../services/chat/openai_service.dart' show OpenAIService;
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

/// A finite, non-negative number or 0.
double _amount(Object? value) {
  final number = _finite(value, 0);
  return number < 0 ? 0 : number;
}

/// A positive whole number within [max], else [fallback].
int _count(Object? value, {required int fallback, int max = 1 << 30}) {
  if (value is num && value.isFinite && value >= 0 && value <= max) {
    return value.toInt();
  }
  return fallback;
}

int _dimension(Object? value) {
  final n = _count(value, fallback: 1, max: 100000);
  return n < 1 ? 1 : n;
}

/// The only host the app loads showcase images from: the PlatePal backend.
String get showcaseImageHost => Uri.parse(OpenAIService.managedBaseUrl).host;

/// [url] when it is an https URL on [host], else null.
String? trustedImageUrl(Object? url, [String? host]) {
  if (url is! String) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
    return null;
  }
  if (uri.host.isEmpty || uri.host != (host ?? showcaseImageHost)) return null;
  return url;
}

/// The avatar ids the backend accepts.
const Set<String> showcaseAvatarIds = {
  'tilli-1',
  'tilli-2',
  'tilli-3',
  'tilli-4',
};

Map<String, dynamic> _object(Object? value, String what) {
  if (value is Map<String, dynamic>) return value;
  throw ShowcaseFormatException('$what is not an object');
}

NutritionInfo? _nutrition(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  double read(String key) => _amount(value[key]);
  return NutritionInfo(
    calories: read('calories'),
    protein: read('protein'),
    carbs: read('carbs'),
    fat: read('fat'),
    fiber: read('fiber'),
    sugar: read('sugar'),
    sodium: read('sodium'),
  );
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

  /// One of [showcaseAvatarIds], or null for an unknown id (shown as default).
  final String? avatar;

  /// `user` or `operator`; anything else the server may add later is kept.
  final String kind;

  factory ShowcaseAuthor.fromJson(Object? value) {
    final json = _object(value, 'author');
    return ShowcaseAuthor(
      publicId: _string(json, 'public_id'),
      name: _string(json, 'name'),
      avatar:
          showcaseAvatarIds.contains(json['avatar'])
              ? json['avatar'] as String
              : null,
      kind: _optString(json, 'kind') ?? 'user',
    );
  }

  Map<String, dynamic> toJson() => {
    'public_id': publicId,
    'name': name,
    'avatar': avatar,
    'kind': kind,
  };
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

  /// An image whose URLs are not https on the backend host is no image: null,
  /// never a parse failure of the whole post.
  static ShowcaseImage? tryParse(Object? value, {String? trustedHost}) {
    if (value is! Map<String, dynamic>) return null;
    final card = trustedImageUrl(value['card'], trustedHost);
    final full = trustedImageUrl(value['full'], trustedHost);
    if (card == null || full == null) return null;
    final colour = value['colour'];
    return ShowcaseImage(
      card: card,
      full: full,
      width: _dimension(value['width']),
      height: _dimension(value['height']),
      colour:
          colour is String && RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(colour)
              ? colour
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'card': card,
    'full': full,
    'width': width,
    'height': height,
    'colour': colour,
  };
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
    this.image,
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

  /// Null when the post has no usable image.
  final ShowcaseImage? image;
  final DateTime publishedAt;
  final int imports;

  /// Unknown keys in the object and in `stats`, and unknown values in `can`,
  /// are ignored so a newer server does not break an older app.
  factory ShowcasePost.fromJson(Object? value, {String? trustedHost}) {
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
            amount: _amount(row['amount']),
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
      image: ShowcaseImage.tryParse(json['image'], trustedHost: trustedHost),
      publishedAt:
          DateTime.tryParse(_optString(json, 'published_at') ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      imports: _count(imports, fallback: 0),
    );
  }

  /// The shape [ShowcasePost.fromJson] reads, used by the local feed cache.
  Map<String, dynamic> toJson() => {
    'id': id,
    'origin': origin,
    'lang': lang,
    'title': title,
    'caption': caption,
    'servings': servings,
    'category': category,
    'ingredients': [
      for (final ingredient in ingredients)
        {
          'name': ingredient.name,
          'amount': ingredient.amount,
          'unit': ingredient.unit,
          'nutrition': ingredient.nutrition?.toJson(),
          'barcode': ingredient.barcode,
        },
    ],
    'nutrition': nutrition?.toJson(),
    'author': author.toJson(),
    'image': image?.toJson(),
    'published_at': publishedAt.toUtc().toIso8601String(),
    'stats': {'imports': imports},
  };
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
      count: _count(count, fallback: page.posts.length),
      posts: page.posts,
      nextCursor: page.nextCursor,
    );
  }
}

/// The signed-in account's community profile (the answer of the "me" call).
class SocialProfile {
  const SocialProfile({
    required this.handle,
    required this.displayName,
    this.avatar,
    required this.publicId,
  });

  final String handle;
  final String displayName;

  /// One of [showcaseAvatarIds], or null for an unknown id.
  final String? avatar;
  final String publicId;

  factory SocialProfile.fromJson(Object? value) {
    final json = _object(value, 'profile');
    return SocialProfile(
      handle: _string(json, 'handle'),
      displayName: _string(json, 'display_name'),
      avatar:
          showcaseAvatarIds.contains(json['avatar'])
              ? json['avatar'] as String
              : null,
      publicId: _string(json, 'public_id'),
    );
  }
}

/// What the server says about the account's community state.
class SocialMe {
  const SocialMe({
    required this.joined,
    this.canJoin = true,
    required this.canSubmit,
    required this.submissions,
    required this.rulesVersion,
    this.profile,
    this.showcasePreview = false,
    this.canViewShowcase = true,
  });

  final bool joined;

  /// The server only shows the showcase to admins for now. Older servers do
  /// not send it: then the showcase is public.
  final bool showcasePreview;

  /// Whether this account may see the showcase while the preview is on.
  final bool canViewShowcase;

  /// Whether the submission policy lets this account create a profile. Older
  /// servers do not send it; then joining is tried and the server decides.
  final bool canJoin;
  final bool canSubmit;

  /// `admin` while only the operator may post, `all` once everyone may.
  final String submissions;
  final String rulesVersion;
  final SocialProfile? profile;

  factory SocialMe.fromJson(Object? value) {
    final json = _object(value, 'me');
    final profile = json['profile'];
    return SocialMe(
      joined: json['joined'] == true,
      canJoin: json['can_join'] != false,
      canSubmit: json['can_submit'] == true,
      submissions: _optString(json, 'submissions') ?? 'admin',
      rulesVersion: _optString(json, 'rules_version') ?? '',
      profile: profile == null ? null : SocialProfile.fromJson(profile),
      showcasePreview: json['showcase_preview'] == true,
      canViewShowcase: json['can_view_showcase'] != false,
    );
  }
}

/// The statement of reasons the author gets when a post was restricted
/// (DSA Art. 17).
class PostStatement {
  const PostStatement({
    required this.restriction,
    required this.ground,
    required this.clause,
    required this.facts,
    this.redressUntil,
    this.sentAt,
    this.seenAt,
    this.automatedDetection = false,
    this.automatedDecision = false,
  });

  final String restriction;
  final String ground;
  final String clause;
  final String facts;
  final DateTime? redressUntil;
  final DateTime? sentAt;
  final DateTime? seenAt;

  /// An automated check flagged the post.
  final bool automatedDetection;

  /// The decision itself was automated (never the case today: a person
  /// decides).
  final bool automatedDecision;

  factory PostStatement.fromJson(Object? value) {
    final json = _object(value, 'statement');
    DateTime? date(String key) =>
        DateTime.tryParse(_optString(json, key) ?? '');
    return PostStatement(
      restriction: _optString(json, 'restriction') ?? '',
      ground: _optString(json, 'ground') ?? '',
      clause: _optString(json, 'clause') ?? '',
      facts: _optString(json, 'facts') ?? '',
      redressUntil: date('redress_until'),
      sentAt: date('sent_at'),
      seenAt: date('seen_at'),
      automatedDetection: json['automated_detection'] == true,
      automatedDecision: json['automated_decision'] == true,
    );
  }
}

/// One of the author's own posts, in any state.
class MyPost {
  const MyPost({
    required this.id,
    required this.status,
    required this.scan,
    this.title,
    this.createdAt,
    this.publishedAt,
    this.statement,
  });

  final String id;

  /// `in_review`, `published`, `rejected`, `removed` ...; unknown values are
  /// kept as sent.
  final String status;
  final String scan;
  final String? title;
  final DateTime? createdAt;
  final DateTime? publishedAt;
  final PostStatement? statement;

  factory MyPost.fromJson(Object? value, {String? fallbackTitle}) {
    final json = _object(value, 'post');
    final statement = json['statement'];
    return MyPost(
      id: _string(json, 'id'),
      status: _string(json, 'status'),
      scan: _optString(json, 'scan') ?? '',
      title: _optString(json, 'title') ?? fallbackTitle,
      createdAt: DateTime.tryParse(_optString(json, 'created_at') ?? ''),
      publishedAt: DateTime.tryParse(_optString(json, 'published_at') ?? ''),
      statement:
          statement is Map<String, dynamic>
              ? PostStatement.fromJson(statement)
              : null,
    );
  }
}
