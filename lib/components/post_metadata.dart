import 'dart:convert';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../constants/links.dart';
import '../models/post.dart';

/// Injects SEO, Open Graph, Twitter Card, canonical URL, and JSON-LD
/// `BlogPosting` structured metadata into `<head>` for a [BlogPost].
class PostMetadata extends StatelessComponent {
  const PostMetadata({required this.post, super.key});

  final BlogPost post;

  @override
  Component build(BuildContext context) {
    final canonicalUrl = SiteLinks.absoluteBlogUrl(SiteLinks.postPath(post.id));
    final metaDescription = (post.description != null && post.description!.isNotEmpty)
        ? post.description!
        : post.excerpt;
    final imagePath = post.socialImage ?? post.headerImage;
    final imageUrl = imagePath != null ? SiteLinks.absoluteBlogUrl(imagePath) : null;
    final imageAlt = post.socialImageAlt ?? post.title;
    final imageMimeType = imagePath != null ? _mimeTypeForPath(imagePath) : null;
    final isDedicatedSocialCard = post.socialImage != null;
    final publishedIso = _formatIsoDate(post.publishedDate);

    final jsonLd = <String, Object?>{
      '@context': 'https://schema.org',
      '@type': 'BlogPosting',
      'headline': post.title,
      if (metaDescription.isNotEmpty) 'description': metaDescription,
      if (imageUrl != null) 'image': [imageUrl],
      if (publishedIso != null) 'datePublished': publishedIso,
      'url': canonicalUrl,
      'mainEntityOfPage': {
        '@type': 'WebPage',
        '@id': canonicalUrl,
      },
      'author': {
        '@type': 'Person',
        'name': SiteLinks.authorName,
        'url': SiteLinks.mainSite,
      },
      'publisher': {
        '@type': 'Organization',
        'name': SiteLinks.siteName,
        'url': SiteLinks.mainSite,
      },
    };

    return Document.head(
      title: '${post.title} | ${SiteLinks.siteName}',
      meta: {
        if (metaDescription.isNotEmpty) 'description': metaDescription,
        'author': SiteLinks.authorName,
        'twitter:card': imageUrl != null ? 'summary_large_image' : 'summary',
        'twitter:site': SiteLinks.xHandle,
        'twitter:creator': SiteLinks.xHandle,
        'twitter:url': canonicalUrl,
        'twitter:title': post.title,
        if (metaDescription.isNotEmpty) 'twitter:description': metaDescription,
        if (imageUrl != null) 'twitter:image': imageUrl,
        if (imageUrl != null) 'twitter:image:alt': imageAlt,
      },
      children: [
        link(rel: 'canonical', href: canonicalUrl),
        meta(attributes: const {'property': 'og:type', 'content': 'article'}),
        meta(attributes: const {'property': 'og:site_name', 'content': SiteLinks.siteName}),
        meta(attributes: {'property': 'og:url', 'content': canonicalUrl}),
        meta(attributes: {'property': 'og:title', 'content': post.title}),
        if (metaDescription.isNotEmpty)
          meta(attributes: {'property': 'og:description', 'content': metaDescription}),
        if (imageUrl != null) ...[
          meta(attributes: {'property': 'og:image', 'content': imageUrl}),
          if (imageMimeType != null)
            meta(attributes: {'property': 'og:image:type', 'content': imageMimeType}),
          if (isDedicatedSocialCard) ...[
            meta(attributes: const {'property': 'og:image:width', 'content': '1200'}),
            meta(attributes: const {'property': 'og:image:height', 'content': '630'}),
          ],
          meta(attributes: {'property': 'og:image:alt', 'content': imageAlt}),
        ],
        meta(attributes: const {'property': 'article:author', 'content': SiteLinks.authorName}),
        meta(attributes: const {'property': 'article:section', 'content': 'Product Design'}),
        if (publishedIso != null)
          meta(attributes: {'property': 'article:published_time', 'content': publishedIso}),
        script(
          attributes: const {'type': 'application/ld+json'},
          content: jsonEncode(jsonLd),
        ),
      ],
    );
  }
}

String? _mimeTypeForPath(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.webp')) return 'image/webp';
  return null;
}

String? _formatIsoDate(DateTime? date) {
  if (date == null) return null;
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
