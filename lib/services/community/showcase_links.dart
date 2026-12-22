// Parsing of showcase post links. Pure functions: nothing here touches the
// network, and a link only ever names a route; the post screen decides what
// to do (and asks first while the community is off).

const String showcaseLinkScheme = 'platepaltracker';
const String showcaseLinkHost = 'post';

const Set<String> _webHosts = {'plate-pal.de', 'www.plate-pal.de'};

/// A post id as the backend issues them, bounded so a hostile link cannot
/// carry anything else into the route.
final RegExp _postId = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

/// The post id inside a showcase link, or null for anything else.
///
/// Accepts `https://plate-pal.de/go/track/<id>`,
/// `https://plate-pal.de/recipes/p/<id>` (also on `www.`) and
/// `platepaltracker://post/<id>`.
String? showcasePostIdFromLink(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  final segments = List<String>.of(uri.pathSegments);
  // One trailing slash is harmless.
  if (segments.length > 1 && segments.last.isEmpty) segments.removeLast();

  final List<String> idSegment;
  if (scheme == showcaseLinkScheme) {
    if (uri.host.toLowerCase() != showcaseLinkHost || uri.hasPort) return null;
    idSegment = segments;
  } else if (scheme == 'https') {
    if (!_webHosts.contains(uri.host.toLowerCase()) ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort) {
      return null;
    }
    if (segments.length != 3) return null;
    final prefix = '${segments[0]}/${segments[1]}';
    if (prefix != 'go/track' && prefix != 'recipes/p') return null;
    idSegment = [segments[2]];
  } else {
    return null;
  }

  if (idSegment.length != 1) return null;
  final id = idSegment.single;
  return _postId.hasMatch(id) ? id : null;
}

/// The in-app route for a showcase link, or null.
String? showcaseRedirect(Uri uri) {
  final id = showcasePostIdFromLink(uri);
  return id == null ? null : '/community/post/$id?link=1';
}
