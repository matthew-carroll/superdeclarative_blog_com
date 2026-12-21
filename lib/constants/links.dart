/// External social and website links used across the blog (header, footer, metadata, etc.).
abstract final class SiteLinks {
  static const String mainSite = 'https://superdeclarative.com';
  static const String blogSite = 'https://blog.superdeclarative.com';
  static const String siteName = 'SuperDeclarative!';
  static const String authorName = 'Matt Carroll';
  static const String xAccount = 'https://x.com/suprdeclarative';
  static const String xHandle = '@SuprDeclarative';

  static const String linkedIn = 'https://www.linkedin.com/in/matt-carroll-product-engineer/';

  static String absoluteBlogUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalized = path.startsWith('/') ? path : '/$path';
    return '$blogSite$normalized';
  }
}

/// Estimates reading time in minutes from compiled HTML content.
int estimateReadingMinutes(String htmlContent) {
  final plainText = htmlContent.replaceAll(RegExp(r'<[^>]*>'), ' ');
  final words = plainText.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  final minutes = (words / 220).ceil();
  return minutes < 1 ? 1 : minutes;
}
