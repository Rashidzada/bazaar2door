class StorageService {
  Future<String> normalizeImageUrl(String value) async {
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.isAbsolute) {
      return trimmed;
    }

    if (uri.host == 'images.unsplash.com') {
      final queryParameters = Map<String, String>.from(uri.queryParameters);
      queryParameters.putIfAbsent('auto', () => 'format');
      queryParameters.putIfAbsent('fit', () => 'crop');
      queryParameters.putIfAbsent('q', () => '80');
      queryParameters.putIfAbsent('w', () => '1200');
      return uri.replace(queryParameters: queryParameters).toString();
    }

    return trimmed;
  }

  Future<void> deleteFile(String url) async {}
}
