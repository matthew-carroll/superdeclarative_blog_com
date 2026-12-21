import 'dart:io';
import 'package:markdown/markdown.dart' as md;
import 'post.dart';

void compilePosts() {
  final contentDir = Directory('content');
  if (!contentDir.existsSync()) {
    return;
  }

  final files = contentDir.listSync().whereType<File>().where((f) => f.path.endsWith('.md')).toList();
  final parsedPosts = <_CompiledPost>[];

  for (final file in files) {
    final id = file.uri.pathSegments.last.replaceAll('.md', '');
    final content = file.readAsStringSync();
    
    // Parse Frontmatter
    final lines = content.split('\n');
    String title = '';
    String date = '';
    String excerpt = '';
    String? description;
    String? headerImage;
    String? socialImage;
    String? socialImageAlt;
    bool draft = false;
    final bodyLines = <String>[];
    
    bool inFrontmatter = false;
    int delimiterCount = 0;
    
    for (final line in lines) {
      if (delimiterCount < 2 && line.trim() == '---') {
        inFrontmatter = delimiterCount == 0;
        delimiterCount++;
        continue;
      }
      
      if (inFrontmatter) {
        if (line.startsWith('title:')) {
          title = line.substring(6).trim();
        } else if (line.startsWith('date:')) {
          date = line.substring(5).trim();
        } else if (line.startsWith('excerpt:')) {
          excerpt = line.substring(8).trim();
        } else if (line.startsWith('description:')) {
          final val = line.substring(12).trim();
          if (val.isNotEmpty) description = val;
        } else if (line.startsWith('image:')) {
          final val = line.substring(6).trim();
          if (val.isNotEmpty) headerImage = val;
        } else if (line.startsWith('headerImage:')) {
          final val = line.substring(12).trim();
          if (val.isNotEmpty) headerImage = val;
        } else if (line.startsWith('socialImage:')) {
          final val = line.substring(12).trim();
          if (val.isNotEmpty) socialImage = val;
        } else if (line.startsWith('socialImageAlt:')) {
          final val = line.substring(15).trim();
          if (val.isNotEmpty) socialImageAlt = val;
        } else if (line.startsWith('draft:')) {
          draft = line.substring(6).trim().toLowerCase() == 'true';
        }
      } else {
        bodyLines.add(line);
      }
    }
    
    final markdownBody = bodyLines.join('\n');
    final htmlBody = _compileMarkdownBody(markdownBody);

    // Inject IDs into H2 and H3 headings and extract them in order
    final headingRegex = RegExp(r'<(h2|h3)>(.*?)</\1>');
    final headings = <_ParsedHeading>[];
    
    final htmlBodyWithIds = htmlBody.replaceAllMapped(headingRegex, (match) {
      final tag = match.group(1)!; // 'h2' or 'h3'
      final text = match.group(2)!;
      final level = tag == 'h2' ? 2 : 3;
      
      final slug = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').replaceAll(' ', '-');
      
      headings.add(_ParsedHeading(text, level));
      
      return '<$tag id="$slug">$text</$tag>';
    });

    parsedPosts.add(_CompiledPost(
      id: id,
      title: title,
      date: date,
      publishedDate: parsePublicationDate(date),
      excerpt: excerpt,
      description: description,
      headerImage: headerImage,
      socialImage: socialImage,
      socialImageAlt: socialImageAlt,
      draft: draft,
      htmlBodyWithIds: htmlBodyWithIds,
      headings: headings,
    ));
  }

  parsedPosts.sort((a, b) {
    final dateA = a.publishedDate;
    final dateB = b.publishedDate;
    if (dateA != null && dateB != null) {
      final cmp = dateB.compareTo(dateA);
      if (cmp != 0) return cmp;
    } else if (dateA != null) {
      return -1;
    } else if (dateB != null) {
      return 1;
    }
    return a.id.compareTo(b.id);
  });

  final buffer = StringBuffer();

  buffer.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND');
  buffer.writeln('import \'post.dart\';');
  buffer.writeln();
  buffer.writeln('List<BlogPost> get mockPosts => [');

  for (final post in parsedPosts) {
    // Escape single quotes for Dart string literal
    final escapedTitle = post.title.replaceAll("'", "\\'");
    final escapedDate = post.date.replaceAll("'", "\\'");
    final escapedExcerpt = post.excerpt.replaceAll("'", "\\'");
    final escapedDescription = post.description?.replaceAll("'", "\\'");
    final escapedHeaderImage = post.headerImage?.replaceAll("'", "\\'");
    final escapedSocialImage = post.socialImage?.replaceAll("'", "\\'");
    final escapedSocialImageAlt = post.socialImageAlt?.replaceAll("'", "\\'");
    final escapedHtmlBody = post.htmlBodyWithIds.replaceAll("'", "\\'").replaceAll(r'$', '\\\$');

    buffer.writeln('  BlogPost(');
    buffer.writeln('    id: \'${post.id}\',');
    buffer.writeln('    title: \'$escapedTitle\',');
    buffer.writeln('    date: \'$escapedDate\',');
    buffer.writeln('    excerpt: \'$escapedExcerpt\',');
    if (escapedDescription != null) {
      buffer.writeln('    description: \'$escapedDescription\',');
    }
    if (escapedHeaderImage != null) {
      buffer.writeln('    headerImage: \'$escapedHeaderImage\',');
    }
    if (escapedSocialImage != null) {
      buffer.writeln('    socialImage: \'$escapedSocialImage\',');
    }
    if (escapedSocialImageAlt != null) {
      buffer.writeln('    socialImageAlt: \'$escapedSocialImageAlt\',');
    }
    if (post.draft) {
      buffer.writeln('    draft: true,');
    }
    buffer.writeln('    content: \'\'\'$escapedHtmlBody\'\'\',');
    buffer.writeln('    headings: const [');
    for (final h in post.headings) {
      final escapedH = h.text.replaceAll("'", "\\'");
      buffer.writeln('      BlogPostHeading(text: \'$escapedH\', level: ${h.level}),');
    }
    buffer.writeln('    ],');
    buffer.writeln('  ),');
  }

  buffer.writeln('];');

  final outputFile = File('lib/models/posts_generated.dart');
  final newContent = buffer.toString();

  // Compare content before writing to avoid triggering endless build daemon loops!
  if (outputFile.existsSync()) {
    final existingContent = outputFile.readAsStringSync();
    if (existingContent == newContent) {
      return; // Skip writing since content is identical
    }
  }

  outputFile.writeAsStringSync(newContent);
}

class _CompiledPost {
  final String id;
  final String title;
  final String date;
  final DateTime? publishedDate;
  final String excerpt;
  final String? description;
  final String? headerImage;
  final String? socialImage;
  final String? socialImageAlt;
  final bool draft;
  final String htmlBodyWithIds;
  final List<_ParsedHeading> headings;

  _CompiledPost({
    required this.id,
    required this.title,
    required this.date,
    required this.publishedDate,
    required this.excerpt,
    required this.description,
    required this.headerImage,
    required this.socialImage,
    required this.socialImageAlt,
    required this.draft,
    required this.htmlBodyWithIds,
    required this.headings,
  });
}

class _ParsedHeading {
  final String text;
  final int level;

  _ParsedHeading(this.text, this.level);
}

final _featureOpenRegex = RegExp(
  r'^:::\s*feature-(left|right)(?:\s+(\S+)(?:\s+"([^"]*)")?)?\s*$',
);
final _featureCloseRegex = RegExp(r'^:::\s*$');
final _firstPostFigureRegex = RegExp(
  r'<figure class="post-figure[^"]*">(.*?)</figure>',
  dotAll: true,
);
final _standaloneImageParagraphRegex = RegExp(
  r'<p>\s*(<img\s+[^>]+?/?>)\s*(?:\{\s*([^}]+?)\s*\})?\s*</p>',
);
final _imgTitleAttrRegex = RegExp(r'\s+title="([^"]*)"');

/// Compiles Markdown body while supporting fenced feature sections:
///
/// ```markdown
/// ::: feature-left
/// ![Alt text](/images/shot.png)
///
/// ## Feature Heading
///
/// Body copy that wraps around the image and flows back to full width below it.
/// :::
/// ```
///
/// Use `feature-right` to float the image on the right. Alternatively, pass the
/// image path directly on the opening fence:
/// `::: feature-left /images/shot.png "Optional caption"`
String _compileMarkdownBody(String markdownBody) {
  final lines = markdownBody.split('\n');
  final output = StringBuffer();
  final normalBuffer = <String>[];

  void flushNormal() {
    if (normalBuffer.isEmpty) return;
    final chunk = normalBuffer.join('\n');
    normalBuffer.clear();
    if (chunk.trim().isEmpty) return;
    output.writeln(_transformImageFigures(md.markdownToHtml(chunk)));
  }

  bool inCodeFence = false;
  int i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final trimmed = line.trim();

    if (trimmed.startsWith('```') || trimmed.startsWith('~~~')) {
      inCodeFence = !inCodeFence;
      normalBuffer.add(line);
      i++;
      continue;
    }

    if (!inCodeFence) {
      final openMatch = _featureOpenRegex.firstMatch(trimmed);
      if (openMatch != null) {
        flushNormal();
        final side = openMatch.group(1)!; // 'left' or 'right'
        final inlineImgSrc = openMatch.group(2);
        final inlineCaption = openMatch.group(3);

        final innerLines = <String>[];
        bool innerCodeFence = false;
        i++;
        while (i < lines.length) {
          final innerLine = lines[i];
          final innerTrimmed = innerLine.trim();
          if (innerTrimmed.startsWith('```') || innerTrimmed.startsWith('~~~')) {
            innerCodeFence = !innerCodeFence;
            innerLines.add(innerLine);
            i++;
            continue;
          }
          if (!innerCodeFence && _featureCloseRegex.hasMatch(innerTrimmed)) {
            i++;
            break;
          }
          innerLines.add(innerLine);
          i++;
        }

        var innerHtml = _transformImageFigures(md.markdownToHtml(innerLines.join('\n')));
        String mediaHtml = '';

        if (inlineImgSrc != null && inlineImgSrc.isNotEmpty) {
          final captionHtml = (inlineCaption != null && inlineCaption.trim().isNotEmpty)
              ? '<figcaption>${inlineCaption.trim()}</figcaption>'
              : '';
          mediaHtml = '<figure class="feature-media"><img src="$inlineImgSrc" alt="" />$captionHtml</figure>';
        } else {
          final figureMatch = _firstPostFigureRegex.firstMatch(innerHtml);
          if (figureMatch != null) {
            mediaHtml = '<figure class="feature-media">${figureMatch.group(1)!}</figure>';
            innerHtml = innerHtml.replaceFirst(_firstPostFigureRegex, '').trim();
          }
        }

        output.writeln('<div class="feature-section feature-$side">');
        if (mediaHtml.isNotEmpty) {
          output.writeln(mediaHtml);
        }
        output.writeln('<div class="feature-body">');
        output.writeln(innerHtml);
        output.writeln('</div>');
        output.writeln('</div>');
        continue;
      }
    }

    normalBuffer.add(line);
    i++;
  }

  flushNormal();
  return output.toString();
}

/// Converts standalone Markdown image paragraphs into `<figure>` blocks.
///
/// Supports optional attribute modifiers right after the image, e.g.:
///   `![Alt text](/images/shot.png){.wide}`
///   `![Alt text](/images/shot.png "Caption text"){.wide}`
String _transformImageFigures(String html) {
  return html.replaceAllMapped(_standaloneImageParagraphRegex, (match) {
    var imgTag = match.group(1)!;
    final rawAttrs = match.group(2);

    final classes = <String>['post-figure'];
    if (rawAttrs != null && rawAttrs.trim().isNotEmpty) {
      for (final rawToken in rawAttrs.trim().split(RegExp(r'\s+'))) {
        final token = rawToken.startsWith('.') ? rawToken.substring(1) : rawToken;
        if (token == 'wide') {
          classes.add('post-figure-wide');
        }
      }
    }

    String? caption;
    final titleMatch = _imgTitleAttrRegex.firstMatch(imgTag);
    if (titleMatch != null) {
      final rawTitle = titleMatch.group(1)!.trim();
      if (rawTitle.isNotEmpty) {
        caption = rawTitle;
      }
      imgTag = imgTag.replaceFirst(_imgTitleAttrRegex, '');
    }

    if (!imgTag.contains('loading=')) {
      imgTag = imgTag.replaceFirst(RegExp(r'\s*/?>$'), ' loading="lazy" decoding="async" />');
    }

    final captionHtml = caption != null ? '<figcaption>$caption</figcaption>' : '';
    return '<figure class="${classes.join(' ')}">$imgTag$captionHtml</figure>';
  });
}

