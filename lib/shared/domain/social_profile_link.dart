class SocialProfileLink {
  const SocialProfileLink._(this.url);

  final Uri url;

  String get hostLabel =>
      url.host.startsWith('www.') ? url.host.substring(4) : url.host;

  bool get isLinkedIn =>
      hostLabel == 'linkedin.com' || hostLabel.endsWith('.linkedin.com');

  bool get isLinkedInProfile =>
      isLinkedIn &&
      url.pathSegments.length >= 2 &&
      const {'in', 'pub'}.contains(url.pathSegments.first.toLowerCase()) &&
      url.pathSegments[1].isNotEmpty;

  static SocialProfileLink? tryParse(
    Object? value, {
    bool allowMissingScheme = false,
  }) {
    if (value is! String) return null;
    final trimmed = value.trim();
    var url = Uri.tryParse(trimmed);
    if (allowMissingScheme && url != null && !url.hasScheme) {
      url = Uri.tryParse(
        url.hasAuthority ? 'https:$trimmed' : 'https://$trimmed',
      );
    }
    if (url == null ||
        (url.scheme != 'https' && url.scheme != 'http') ||
        url.host.isEmpty ||
        url.userInfo.isNotEmpty) {
      return null;
    }
    return SocialProfileLink._(url);
  }
}
