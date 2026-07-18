class ApiClient {
  const ApiClient({required this.baseUri});

  final Uri baseUri;

  Uri endpoint(String path) {
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    // Uri.resolve follows RFC 3986: without a trailing slash, the base
    // path's last segment (e.g. "v1") is treated as a filename and dropped
    // during resolution, not preserved as a directory. Force it to be
    // treated as a directory so `.../api/v1` + `auth/login` stays
    // `.../api/v1/auth/login` instead of becoming `.../api/auth/login`.
    final basePath = baseUri.path.endsWith('/') ? baseUri.path : '${baseUri.path}/';
    return baseUri.replace(path: basePath).resolve(normalizedPath);
  }
}