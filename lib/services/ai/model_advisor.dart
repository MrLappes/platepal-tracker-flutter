/// Provider-agnostic advice about the model the user configured.
///
/// The app supports any OpenAI-compatible API, so this file deliberately has
/// no knowledge of a vendor: it reads the model IDs the endpoint lists and
/// compares them by family, generation and tier (nano/mini/base/pro).
///
/// The goal is not to pick the "best" model in the world, but to notice when
/// the configured one is no longer offered, or when the same API has a newer
/// or cheaper sibling, so a model never silently becomes deprecated.
library;

/// What the check concluded for the configured model.
enum ModelCheckStatus {
  /// The API lists the configured model and nothing better/cheaper.
  current,

  /// The API no longer lists the configured model. It was retired or renamed.
  retired,

  /// The API lists newer or cheaper models in the same family.
  updateAvailable,

  /// The configured id is too unusual to compare. Only listed/not-listed
  /// can be decided.
  unknown,
}

/// A candidate replacement listed by the same API.
class ModelSuggestion {
  final String modelId;

  /// A higher generation within the same family (gpt-4o -> gpt-5.1).
  final bool newerGeneration;

  /// A lower tier within the same generation (gpt-5 -> gpt-5-mini).
  final bool smallerTier;

  const ModelSuggestion({
    required this.modelId,
    required this.newerGeneration,
    required this.smallerTier,
  });
}

/// Result of comparing the configured model with what the API offers.
class ModelAdvice {
  final String configuredModel;
  final ModelCheckStatus status;
  final List<ModelSuggestion> suggestions;

  const ModelAdvice({
    required this.configuredModel,
    required this.status,
    this.suggestions = const [],
  });

  /// The suggestion the UI should offer first (best generation, then the
  /// smallest tier).
  ModelSuggestion? get best => suggestions.isEmpty ? null : suggestions.first;

  bool get hasUpdate => status == ModelCheckStatus.updateAvailable;
  bool get isRetired => status == ModelCheckStatus.retired;
}

/// Compares a configured model id against the ids an API lists.
class ModelAdvisor {
  const ModelAdvisor._();

  /// Models that are not chat models, so they must never be suggested.
  static const List<String> _nonChatMarkers = [
    'embed',
    'whisper',
    'tts',
    'dall-e',
    'sora',
    'moderation',
    'transcribe',
    'realtime',
    'audio',
    'image',
    'rerank',
    'search',
    'ocr',
  ];

  /// Stable ids are preferred over previews/experiments.
  static const List<String> _unstableMarkers = [
    'preview',
    '-exp',
    'experimental',
  ];

  static const Map<String, String> _vendors = {
    'gpt': 'openai',
    'chatgpt': 'openai',
    'o': 'openai',
    'claude': 'anthropic',
    'gemini': 'google',
    'gemma': 'google',
    'palm': 'google',
    'deepseek': 'deepseek',
    'llama': 'meta',
    'mistral': 'mistral',
    'mixtral': 'mistral',
    'codestral': 'mistral',
    'pixtral': 'mistral',
    'grok': 'xai',
    'command': 'cohere',
    'qwen': 'alibaba',
    'qwq': 'alibaba',
    'kimi': 'moonshot',
    'glm': 'zhipu',
    'chatglm': 'zhipu',
    'phi': 'microsoft',
    'yi': '01ai',
    'nemotron': 'nvidia',
    'nova': 'amazon',
    'titan': 'amazon',
    'jamba': 'ai21',
    'ernie': 'baidu',
    'minimax': 'minimax',
    'abab': 'minimax',
  };

  /// Tier rank: lower is smaller/cheaper. 2 is the normal "full" model.
  static const Map<String, int> _tiers = {
    'nano': 0,
    'tiny': 0,
    'lite': 0,
    'micro': 0,
    'mini': 1,
    'small': 1,
    'flash': 1,
    'haiku': 1,
    'air': 1,
    'base': 2,
    'chat': 2,
    'turbo': 2,
    'sonnet': 2,
    'medium': 2,
    'pro': 3,
    'plus': 3,
    'large': 3,
    'opus': 3,
    'max': 4,
    'ultra': 4,
  };

  /// Evaluates [configuredModel] against the ids the API returned.
  ///
  /// Only same-vendor, same-family models that are at least as new and not a
  /// larger tier are suggested. At most three suggestions are returned.
  static ModelAdvice evaluate({
    required String configuredModel,
    required List<String> availableModels,
  }) {
    final configured = configuredModel.trim();
    final ids = availableModels
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    final configuredIdentity = _identity(configured);
    final listed = ids.any((id) => _identity(id) == configuredIdentity);

    final signature = _Signature.parse(configured);
    if (signature == null) {
      return ModelAdvice(
        configuredModel: configured,
        status:
            listed ? ModelCheckStatus.unknown : ModelCheckStatus.retired,
      );
    }

    final candidates = <_Candidate>[];
    for (final id in ids) {
      if (id.toLowerCase() == configured.toLowerCase()) continue;
      if (_isNonChat(id) || _isUnstable(id)) continue;
      final other = _Signature.parse(id);
      if (other == null) continue;
      if (other.vendor != signature.vendor) continue;
      if (other.family != signature.family) continue;

      final versionOrder = _compareVersions(other.version, signature.version);
      if (versionOrder < 0) continue; // older generation
      if (other.tier > signature.tier) continue; // bigger/more expensive

      final newer = versionOrder > 0;
      final cheaper = other.tier < signature.tier;
      if (!newer && !cheaper) continue;
      candidates.add(_Candidate(id, other, newer: newer, cheaper: cheaper));
    }

    candidates.sort((a, b) {
      final version = _compareVersions(b.signature.version, a.signature.version);
      if (version != 0) return version;
      // Prefer the tier closest to what the user already runs: a replacement
      // should not silently downgrade the model, but a smaller sibling is
      // still offered after an equal-tier one.
      final distanceA = (a.signature.tier - signature.tier).abs();
      final distanceB = (b.signature.tier - signature.tier).abs();
      if (distanceA != distanceB) return distanceA.compareTo(distanceB);
      final tier = a.signature.tier.compareTo(b.signature.tier);
      if (tier != 0) return tier;
      return a.id.toLowerCase().compareTo(b.id.toLowerCase());
    });

    final suggestions = candidates
        .take(3)
        .map(
          (c) => ModelSuggestion(
            modelId: c.id,
            newerGeneration: c.newer,
            smallerTier: c.cheaper,
          ),
        )
        .toList(growable: false);

    if (!listed) {
      return ModelAdvice(
        configuredModel: configured,
        status: ModelCheckStatus.retired,
        suggestions: suggestions,
      );
    }
    if (suggestions.isEmpty) {
      return ModelAdvice(
        configuredModel: configured,
        status: ModelCheckStatus.current,
      );
    }
    return ModelAdvice(
      configuredModel: configured,
      status: ModelCheckStatus.updateAvailable,
      suggestions: suggestions,
    );
  }

  /// Exposed for tests and for a readable "why" line in the UI.
  static bool isNonChat(String modelId) => _isNonChat(modelId);
  static bool isUnstable(String modelId) => _isUnstable(modelId);

  /// Identity ignores provider prefixes, Ollama tags and release dates, so
  /// `openai/gpt-4o`, `gpt-4o:latest` and `gpt-4o-2024-08-06` are the same
  /// model. It never merges size variants (`70b` vs `8b`).
  static String _identity(String id) {
    var value = id.toLowerCase().trim();
    value = value.split('/').last;
    value = value.split(':').first;
    value = value.replaceAll(RegExp(r'\d{4}-\d{2}-\d{2}'), '');
    value = value.replaceAll(RegExp(r'(?<!\d)\d{8}(?!\d)'), '');
    value = value.replaceAll(RegExp(r'[-_]?latest$'), '');
    return value.replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  static bool _isNonChat(String id) {
    final lower = id.toLowerCase();
    return _nonChatMarkers.any(lower.contains);
  }

  static bool _isUnstable(String id) {
    final lower = id.toLowerCase();
    return _unstableMarkers.any(lower.contains);
  }

  /// Compares [a] with [b]; missing components count as zero (5 == 5.0).
  static int _compareVersions(List<int> a, List<int> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final length = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < length; i++) {
      final left = i < a.length ? a[i] : 0;
      final right = i < b.length ? b[i] : 0;
      if (left != right) return left.compareTo(right);
    }
    return 0;
  }
}

class _Candidate {
  final String id;
  final _Signature signature;
  final bool newer;
  final bool cheaper;

  const _Candidate(
    this.id,
    this.signature, {
    required this.newer,
    required this.cheaper,
  });
}

/// Normalized view of a model id, e.g. `gpt-5.1-mini` ->
/// vendor openai, family gpt, version [5, 1], tier 1.
class _Signature {
  final String vendor;
  final String family;
  final List<int> version;
  final int tier;

  const _Signature({
    required this.vendor,
    required this.family,
    required this.version,
    this.tier = 2,
  });

  static _Signature? parse(String rawId) {
    final words = _words(rawId);
    if (words.isEmpty) return null;

    final family = words.firstWhere(
      (w) => RegExp(r'^[a-z]+$').hasMatch(w),
      orElse: () => '',
    );
    if (family.isEmpty) return null;

    final version = <int>[];
    var tier = 2;
    for (final word in words) {
      if (RegExp(r'^\d+(\.\d+)*$').hasMatch(word)) {
        version.addAll(word.split('.').map(int.parse));
        continue;
      }
      final rank = ModelAdvisor._tiers[word];
      if (rank != null) {
        tier = rank;
      }
    }

    return _Signature(
      vendor: ModelAdvisor._vendors[family] ?? family,
      family: family,
      version: version,
      tier: tier,
    );
  }

  /// Lowercases, strips provider prefixes and dates, and splits letter/number
  /// boundaries so `qwen2.5` and `gpt-4o` become comparable word lists.
  static List<String> _words(String rawId) {
    var id = rawId.toLowerCase().trim();
    id = id.split('/').last; // openai/gpt-4o
    id = id.split(':').first; // ollama tags
    id = id.split('@').first; // pinned revisions

    // Release dates: 2024-08-06 and 20240601.
    id = id.replaceAll(RegExp(r'\d{4}-\d{2}-\d{2}'), ' ');
    id = id.replaceAll(RegExp(r'(?<!\d)\d{8}(?!\d)'), ' ');
    // Parameter sizes and context windows: 70b, 8b, 128k.
    id = id.replaceAll(RegExp(r'(?<![a-z0-9])\d+(\.\d+)?[bk](?![a-z0-9])'), ' ');

    id = id.replaceAllMapped(RegExp(r'([a-z])(\d)'), (m) => '${m[1]} ${m[2]}');
    id = id.replaceAllMapped(RegExp(r'(\d)([a-z])'), (m) => '${m[1]} ${m[2]}');

    return id
        .split(RegExp(r'[^a-z0-9.]+'))
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
  }
}
