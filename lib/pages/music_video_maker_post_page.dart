import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/post_metadata.dart';
import '../constants/links.dart';
import '../constants/theme.dart';
import '../models/post.dart';

/// Dedicated post layout copy for the "Music Video Maker" article so its
/// structure and styling can evolve independently of [PostPage].
///
/// All CSS class names and keyframes use the `mvm-` / `mvm` prefix so global
/// stylesheet entries never collide with [PostPage], [Home], or [About].
class MusicVideoMakerPostPage extends StatelessComponent {
  const MusicVideoMakerPostPage({required this.id, super.key});

  final String id;

  @override
  Component build(BuildContext context) {
    final post = mockPosts.firstWhere(
      (post) => post.id == id,
      orElse: () => const BlogPost(
        id: 'not-found',
        title: 'Product Design Not Found',
        date: '',
        excerpt: '',
        content: '<p>Sorry, the requested article could not be found.</p>',
        headings: [],
      ),
    );

    final readingMinutes = estimateReadingMinutes(post.content);

    return section(classes: 'mvm-post-page', [
      PostMetadata(post: post),
      // Dedicated Full-Bleed Modern Publishing × Dark AI Hero Section
      header(classes: 'mvm-post-hero', [
        div(classes: 'mvm-post-hero-aurora', []),
        div(classes: 'mvm-post-hero-inner', [
          span(classes: 'mvm-post-hero-category', [.text('PRODUCT DESIGN')]),
          h1(classes: 'mvm-post-hero-title', [.text(post.title)]),
          div(classes: 'mvm-post-byline', [
            div(classes: 'mvm-byline-text', [
              span(classes: 'mvm-byline-author', [.text('Matt Carroll')]),
              span(
                classes: 'mvm-byline-org',
                styles: const Styles(color: brandYellow),
                [.text('SuperDeclarative!')],
              ),
              div(classes: 'mvm-byline-meta', [
                span([.text('$readingMinutes min read')]),
                if (post.date.isNotEmpty) ...[
                  span(classes: 'mvm-byline-dot', [.text('·')]),
                  span([.text(post.date)]),
                ],
              ]),
            ]),
          ]),
          img(
            src: post.headerImage ?? '/images/music-video-maker-hero.webp',
            alt: 'Music Video Maker app window',
            width: 1640,
            height: 1025,
            classes: 'mvm-post-hero-image',
            attributes: const {
              'fetchpriority': 'high',
              'decoding': 'async',
            },
          ),
        ]),
      ]),

      // Centered Medium-Style Reading Canvas (+ Quiet Side TOC on Wide Screens)
      div(classes: 'mvm-post-layout', [
        div(classes: 'mvm-post-left-spacer', []),
        article(classes: 'mvm-post-body', [
          if (post.excerpt.isNotEmpty)
            p(classes: 'mvm-post-lead-callout', [.text(post.excerpt)]),
          div(classes: 'mvm-post-content', [
            RawText(post.content),
          ]),
          div(classes: 'mvm-post-end', [
            a(href: '/', classes: 'mvm-post-end-link', [.text('← Back to all product designs')]),
          ]),
        ]),
        div(classes: 'mvm-post-right-rail', [
          if (post.headings.isNotEmpty)
            aside(classes: 'mvm-post-toc', [
              div(classes: 'mvm-toc-title', [.text('CONTENTS')]),
              ul(classes: 'mvm-toc-list', [
                for (final heading in post.headings)
                  li(classes: 'mvm-toc-item level-${heading.level}', [
                    a(
                      href:
                          '${SiteLinks.postPath(post.id)}#${heading.text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), '').replaceAll(" ", "-")}',
                      [.text(heading.text)],
                    ),
                  ]),
              ]),
            ]),
        ]),
      ]),
      script(
        content: r'''
(function() {
  function alignFeatureSections() {
    var wide = window.matchMedia('(min-width: 900px)').matches;
    var sections = document.querySelectorAll('.mvm-post-content .feature-section');
    for (var i = 0; i < sections.length; i++) {
      var section = sections[i];
      var media = section.querySelector('.feature-media');
      var body = section.querySelector('.feature-body');
      if (!media || !body) continue;
      if (!wide) {
        body.style.setProperty('--feature-optical-offset', '0px');
        continue;
      }
      var mediaH = media.getBoundingClientRect().height;
      var bodyH = body.getBoundingClientRect().height;
      if (bodyH >= mediaH) {
        body.style.setProperty('--feature-optical-offset', '0px');
      } else {
        var spare = mediaH - bodyH;
        var lift = Math.min(44, Math.round(spare * 0.16));
        body.style.setProperty('--feature-optical-offset', (-lift) + 'px');
      }
    }
  }

  function init() {
    alignFeatureSections();
    var imgs = document.querySelectorAll('.mvm-post-content .feature-section .feature-media img');
    for (var i = 0; i < imgs.length; i++) {
      if (!imgs[i].complete) {
        imgs[i].addEventListener('load', alignFeatureSections, { once: true });
      }
    }
    if (typeof ResizeObserver !== 'undefined') {
      var ro = new ResizeObserver(alignFeatureSections);
      var sections = document.querySelectorAll('.mvm-post-content .feature-section');
      for (var j = 0; j < sections.length; j++) {
        ro.observe(sections[j]);
      }
    } else {
      window.addEventListener('resize', alignFeatureSections);
    }
    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(alignFeatureSections);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
''',
      ),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css.keyframes('mvmHeroFadeSlideUp', {
      'from': const Styles(
        opacity: 0,
        raw: {'transform': 'translateY(24px)'},
      ),
      'to': const Styles(
        opacity: 1,
        raw: {'transform': 'translateY(0)'},
      ),
    }),
    css.keyframes('mvmHeroFadeSlideDown', {
      'from': const Styles(
        opacity: 0,
        raw: {'transform': 'translateY(-20px)'},
      ),
      'to': const Styles(
        opacity: 1,
        raw: {'transform': 'translateY(0)'},
      ),
    }),
    css.keyframes('mvmHeroFadeIn', {
      'from': const Styles(opacity: 0),
      'to': const Styles(opacity: 1),
    }),
    css.keyframes('mvmHeroFadeSlideRight', {
      'from': const Styles(
        opacity: 0,
        raw: {'transform': 'translateX(-36px)'},
      ),
      'to': const Styles(
        opacity: 1,
        raw: {'transform': 'translateX(0)'},
      ),
    }),
    css('.mvm-post-page').styles(
      width: 100.percent,
      display: .flex,
      flexDirection: .column,
      alignItems: .center,
      backgroundColor: bgCanvas,
      raw: {
        'overflow-x': 'clip',
        '--post-content-width': '680px',
        '--post-wide-width': 'calc(var(--post-content-width) * 1.5)',
        '--post-feature-width': 'calc(var(--post-content-width) * 2)',
      },
    ),

    // ---------------- POST HERO ----------------
    css('.mvm-post-hero').styles(
      width: 100.percent,
      position: .relative(),
      display: .flex,
      justifyContent: .center,
      alignItems: .center,
      overflow: .hidden,
      raw: {
        'background': 'var(--hero-bg)',
      },
    ),
    css('.mvm-post-hero-aurora').styles(
      position: .absolute(top: (-120).px, left: 50.percent),
      width: 860.px,
      height: 380.px,
      raw: {
        'transform': 'translateX(-50%)',
        'pointer-events': 'none',
        'background': 'var(--hero-aurora)',
        'filter': 'blur(34px)',
      },
    ),
    css('.mvm-post-hero-inner').styles(
      position: .relative(),
      zIndex: ZIndex(2),
      maxWidth: 880.px,
      width: 100.percent,
      padding: Padding.fromLTRB(20.px, 100.px, 20.px, 16.px),
      display: .flex,
      flexDirection: .column,
      alignItems: .center,
      textAlign: .center,
    ),
    css('.mvm-post-hero-image').styles(
      width: 100.percent,
      maxWidth: 820.px,
      display: .block,
      margin: Margin.only(top: 44.px, bottom: 12.px),
      raw: {
        'height': 'auto',
        'filter': 'drop-shadow(0 24px 48px rgba(0, 0, 0, 0.45))',
        'animation': 'mvmHeroFadeSlideUp 950ms cubic-bezier(0.22, 1, 0.36, 1) 280ms both',
      },
    ),
    css('html[data-theme="light"] .mvm-post-hero-image').styles(
      raw: {
        'filter': 'drop-shadow(0 20px 44px rgba(20, 20, 22, 0.18))',
      },
    ),
    css('.mvm-post-hero-category').styles(
      fontFamily: fontSans,
      fontSize: 12.px,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.8.px,
      color: inkSecondary,
      margin: Margin.only(bottom: 12.px),
      raw: {
        'animation': 'mvmHeroFadeSlideUp 900ms cubic-bezier(0.22, 1, 0.36, 1) 0ms both',
      },
    ),
    css('.mvm-post-hero-title').styles(
      fontFamily: fontSans,
      fontSize: 32.px,
      fontWeight: FontWeight.w800,
      lineHeight: 1.12.em,
      letterSpacing: (-1.0).px,
      color: inkPrimary,
      maxWidth: 760.px,
      margin: Margin.only(bottom: 24.px),
      raw: {
        'text-wrap': 'balance',
        'animation': 'mvmHeroFadeSlideUp 900ms cubic-bezier(0.22, 1, 0.36, 1) 0ms both',
      },
    ),
    css('.mvm-post-byline').styles(
      display: .flex,
      flexDirection: .column,
      alignItems: .center,
      justifyContent: .center,
      textAlign: .center,
      raw: {
        'animation': 'mvmHeroFadeSlideUp 850ms cubic-bezier(0.22, 1, 0.36, 1) 140ms both',
      },
    ),
    css('.mvm-byline-text').styles(
      display: .flex,
      flexDirection: .column,
      alignItems: .center,
      textAlign: .center,
      raw: {
        'gap': '4px',
      },
    ),
    css('.mvm-byline-author').styles(
      fontSize: 15.px,
      fontWeight: FontWeight.w500,
      color: inkPrimary,
    ),
    css('.mvm-byline-org').styles(
      fontSize: 14.px,
      fontWeight: FontWeight.w600,
      color: brandYellow,
      margin: Margin.only(bottom: 2.px),
    ),
    css('.mvm-byline-meta').styles(
      display: .flex,
      alignItems: .center,
      justifyContent: .center,
      fontSize: 13.5.px,
      color: inkMuted,
      raw: {
        'gap': '6px',
      },
    ),
    css('.mvm-byline-dot').styles(
      color: inkMuted,
    ),

    // ---------------- READING LAYOUT ----------------
    css('.mvm-post-layout').styles(
      width: 100.percent,
      maxWidth: 680.px,
      padding: Padding.fromLTRB(24.px, 24.px, 24.px, 96.px),
      display: .flex,
      flexDirection: .column,
    ),
    css('.mvm-post-left-spacer, .mvm-post-right-rail').styles(
      display: .none,
    ),
    css('.mvm-post-toc').styles(
      raw: {
        'animation': 'mvmHeroFadeSlideRight 900ms cubic-bezier(0.22, 1, 0.36, 1) 700ms both',
      },
    ),
    css('.mvm-post-body').styles(
      width: 100.percent,
      display: .flex,
      flexDirection: .column,
      raw: {
        'animation': 'mvmHeroFadeIn 900ms cubic-bezier(0.22, 1, 0.36, 1) 520ms both',
      },
    ),

    // Editorial Lead Tagline at the top of the article
    css('.mvm-post-lead-callout').styles(
      fontFamily: fontSerif,
      fontSize: 24.px,
      fontWeight: FontWeight.w600,
      fontStyle: FontStyle.italic,
      lineHeight: 1.4.em,
      textAlign: .center,
      color: brandYellow,
      maxWidth: 580.px,
      padding: Padding.symmetric(vertical: 20.px),
      margin: Margin.fromLTRB(.auto, 8.px, .auto, 36.px),
      raw: {
        'letter-spacing': '-0.01em',
        'text-wrap': 'balance',
      },
    ),

    // Medium-Inspired Long-Form Serif Prose (Source Serif 4 @ 18px mobile, 20px >=640px) + Bold Sans Headings
    css('.mvm-post-content').styles(
      fontFamily: fontSerif,
      fontSize: 18.px,
      lineHeight: 1.66.em,
      color: inkProse,
      fontWeight: FontWeight.w400,
      raw: {
        'letter-spacing': '-0.003em',
      },
    ),
    css('.mvm-post-content p').styles(
      margin: Margin.only(bottom: 28.px),
      lineHeight: 1.68.em,
    ),
    css('.mvm-post-content strong').styles(
      color: inkPrimary,
      fontWeight: FontWeight.w600,
    ),
    css('.mvm-post-content em').styles(
      fontStyle: FontStyle.italic,
    ),
    css('.mvm-post-content a, .mvm-post-content a:visited').styles(
      raw: {
        'color': 'var(--link-blue, #60A5FA)',
        'text-decoration': 'underline',
        'text-decoration-color': 'var(--link-underline, rgba(96, 165, 250, 0.55))',
        'text-underline-offset': '3px',
      },
    ),
    css('.mvm-post-content a:hover').styles(
      raw: {
        'color': 'var(--link-blue-hover, #93C5FD)',
        'text-decoration-color': 'var(--link-underline-hover, rgba(147, 197, 253, 0.9))',
      },
    ),
    css('.mvm-post-content h2').styles(
      fontFamily: fontSans,
      fontSize: 26.px,
      fontWeight: FontWeight.w700,
      lineHeight: 1.25.em,
      color: inkPrimary,
      margin: Margin.only(top: 48.px, bottom: 14.px),
      letterSpacing: (-0.5).px,
      raw: {
        'scroll-margin-top': '90px',
      },
    ),
    css('.mvm-post-content h3').styles(
      fontFamily: fontSans,
      fontSize: 20.px,
      fontWeight: FontWeight.w700,
      lineHeight: 1.32.em,
      color: inkPrimary,
      margin: Margin.only(top: 36.px, bottom: 10.px),
      letterSpacing: (-0.3).px,
      raw: {
        'scroll-margin-top': '90px',
      },
    ),
    css('.mvm-post-content ul, .mvm-post-content ol').styles(
      margin: Margin.only(bottom: 28.px),
      padding: Padding.only(left: 26.px),
    ),
    css('.mvm-post-content li').styles(
      margin: Margin.only(bottom: 12.px),
      lineHeight: 1.65.em,
    ),
    css('.mvm-post-content blockquote').styles(
      margin: Margin.symmetric(vertical: 32.px),
      padding: Padding.fromLTRB(22.px, 4.px, 0.px, 4.px),
      border: Border.only(
        left: BorderSide(style: BorderStyle.solid, width: 3.px, color: accentIndigo),
      ),
      fontFamily: fontSerif,
      fontStyle: FontStyle.italic,
      fontSize: 21.px,
      lineHeight: 1.62.em,
      color: inkSecondary,
    ),
    css('.mvm-post-content code').styles(
      fontFamily: fontMono,
      fontSize: 15.px,
      color: accentIndigoBright,
      backgroundColor: bgSurface,
      padding: Padding.symmetric(horizontal: 6.px, vertical: 2.px),
      radius: .all(.circular(5.px)),
    ),
    css('.mvm-post-content pre').styles(
      backgroundColor: bgElevated,
      border: Border.all(color: borderSubtle, width: 1.px, style: BorderStyle.solid),
      radius: .all(.circular(10.px)),
      padding: Padding.all(20.px),
      margin: Margin.only(bottom: 28.px),
      overflow: .auto,
    ),
    css('.mvm-post-content pre code').styles(
      backgroundColor: Colors.transparent,
      padding: .zero,
      color: inkProse,
      fontSize: 14.px,
      lineHeight: 1.6.em,
    ),
    css('.mvm-post-content hr').styles(
      position: .relative(),
      border: Border.all(style: BorderStyle.none),
      height: 1.px,
      margin: Margin.symmetric(vertical: 64.px, horizontal: .auto),
      raw: {
        'width': 'min(360px, 72%)',
        'clear': 'both',
        'overflow': 'visible',
        'background':
            'linear-gradient(90deg, transparent 0%, var(--border-medium) 22%, var(--border-medium) 78%, transparent 100%)',
      },
    ),
    css('.mvm-post-content hr::after').styles(
      position: .absolute(top: 50.percent, left: 50.percent),
      width: 6.px,
      height: 6.px,
      backgroundColor: bgCanvas,
      border: Border.all(color: borderMedium, width: 1.px, style: BorderStyle.solid),
      raw: {
        'content': "''",
        'transform': 'translate(-50%, -50%) rotate(45deg)',
        'box-shadow': '0 0 0 8px var(--bg-canvas)',
      },
    ),
    css('.mvm-post-content .mvm-video-embed').styles(
      width: 100.percent,
      margin: Margin.symmetric(vertical: 36.px),
      radius: .all(.circular(12.px)),
      overflow: .hidden,
      border: Border.all(color: borderSubtle, width: 1.px, style: BorderStyle.solid),
      raw: {
        'aspect-ratio': '16 / 9',
        'box-shadow': '0 18px 40px rgba(0, 0, 0, 0.35)',
      },
    ),
    css('html[data-theme="light"] .mvm-post-content .mvm-video-embed').styles(
      raw: {
        'box-shadow': '0 14px 32px rgba(20, 20, 22, 0.14)',
      },
    ),
    css('.mvm-post-content .mvm-video-embed iframe').styles(
      width: 100.percent,
      height: 100.percent,
      display: .block,
      border: Border.all(style: BorderStyle.none),
    ),
    css('.mvm-post-content .mvm-figure, .mvm-post-content .post-figure').styles(
      margin: Margin.symmetric(vertical: 36.px),
      display: .flex,
      flexDirection: .column,
      alignItems: .center,
    ),
    css('.mvm-post-content .post-figure-wide').styles(
      width: 100.percent,
      margin: Margin.fromLTRB(0.px, 48.px, 0.px, 48.px),
    ),
    css('.mvm-post-content .mvm-figure img, .mvm-post-content .post-figure img').styles(
      width: 100.percent,
      display: .block,
      raw: {
        'height': 'auto',
        'filter': 'drop-shadow(0 18px 36px rgba(0, 0, 0, 0.4))',
      },
    ),
    css('html[data-theme="light"] .mvm-post-content .mvm-figure img, html[data-theme="light"] .mvm-post-content .post-figure img').styles(
      raw: {
        'filter': 'drop-shadow(0 14px 30px rgba(20, 20, 22, 0.16))',
      },
    ),
    css('.mvm-post-content .mvm-figure figcaption, .mvm-post-content .post-figure figcaption').styles(
      fontFamily: fontSans,
      fontSize: 13.5.px,
      lineHeight: 1.5.em,
      color: inkMuted,
      textAlign: .center,
      margin: Margin.only(top: 12.px),
    ),
    css('.mvm-post-content .feature-section').styles(
      display: .flex,
      flexDirection: .column,
      width: 100.percent,
      margin: Margin.fromLTRB(0.px, 64.px, 0.px, 64.px),
      raw: {
        'gap': '24px',
        'clear': 'both',
      },
    ),
    css('.mvm-post-content .feature-section .feature-media').styles(
      width: 100.percent,
      margin: .zero,
      raw: {
        'min-width': '0',
      },
    ),
    css('.mvm-post-content .feature-section .feature-media img').styles(
      display: .block,
      margin: Margin.symmetric(horizontal: .auto),
      raw: {
        'width': 'auto',
        'max-width': '100%',
        'max-height': '72vh',
        'height': 'auto',
        'filter': 'drop-shadow(0 14px 28px rgba(0, 0, 0, 0.42))',
      },
    ),
    css('html[data-theme="light"] .mvm-post-content .feature-section .feature-media img').styles(
      raw: {
        'filter': 'drop-shadow(0 12px 24px rgba(20, 20, 22, 0.16))',
      },
    ),
    css('.mvm-post-content .feature-section .feature-media figcaption').styles(
      fontFamily: fontSans,
      fontSize: 13.5.px,
      lineHeight: 1.5.em,
      color: inkMuted,
      textAlign: .center,
      margin: Margin.only(top: 10.px),
    ),
    css('.mvm-post-content .feature-section .feature-body').styles(
      raw: {
        'flex': '1 1 0%',
        'min-width': '0',
      },
    ),
    css('.mvm-post-content .feature-section .feature-body > h2:first-child, .mvm-post-content .feature-section .feature-body > h3:first-child').styles(
      margin: Margin.only(top: 0.px, bottom: 14.px),
    ),
    css('.mvm-post-content .feature-section .feature-body > :last-child').styles(
      margin: Margin.only(bottom: 0.px),
    ),
    css('.mvm-post-content a.mvm-yt-channel-card, .mvm-post-content a.mvm-yt-channel-card:visited').styles(
      display: .block,
      overflow: .hidden,
      radius: .all(.circular(14.px)),
      margin: Margin.fromLTRB(0.px, 28.px, 0.px, 44.px),
      backgroundColor: bgSurface,
      border: Border.all(color: borderSubtle, width: 1.px, style: BorderStyle.solid),
      textDecoration: .none,
      raw: {
        'color': 'inherit',
        'box-shadow': '0 14px 32px rgba(0, 0, 0, 0.28)',
        'transition':
            'transform 220ms cubic-bezier(0.22, 1, 0.36, 1), border-color 220ms ease, box-shadow 220ms ease',
      },
    ),
    css('html[data-theme="light"] .mvm-post-content a.mvm-yt-channel-card').styles(
      raw: {
        'box-shadow': '0 10px 26px rgba(20, 20, 22, 0.10)',
      },
    ),
    css('.mvm-post-content a.mvm-yt-channel-card:hover').styles(
      border: Border.all(color: borderMedium, width: 1.px, style: BorderStyle.solid),
      textDecoration: .none,
      raw: {
        'color': 'inherit',
        'transform': 'translateY(-2px)',
        'box-shadow': '0 20px 42px rgba(0, 0, 0, 0.38)',
      },
    ),
    css('html[data-theme="light"] .mvm-post-content a.mvm-yt-channel-card:hover').styles(
      raw: {
        'box-shadow': '0 14px 32px rgba(20, 20, 22, 0.15)',
      },
    ),
    css('.mvm-post-content .mvm-yt-banner').styles(
      width: 100.percent,
      height: 112.px,
      overflow: .hidden,
    ),
    css('.mvm-post-content .mvm-yt-banner img').styles(
      width: 100.percent,
      height: 100.percent,
      display: .block,
      raw: {
        'object-fit': 'cover',
        'object-position': 'center',
      },
    ),
    css('.mvm-post-content .mvm-yt-body').styles(
      display: .flex,
      alignItems: .center,
      justifyContent: .spaceBetween,
      padding: Padding.symmetric(horizontal: 16.px, vertical: 16.px),
      raw: {
        'gap': '14px',
        'flex-wrap': 'wrap',
      },
    ),
    css('.mvm-post-content .mvm-yt-identity').styles(
      display: .flex,
      alignItems: .center,
      raw: {
        'gap': '14px',
        'min-width': '0',
      },
    ),
    css('.mvm-post-content .mvm-yt-avatar').styles(
      width: 52.px,
      height: 52.px,
      radius: .all(.circular(999.px)),
      border: Border.all(color: borderMedium, width: 1.px, style: BorderStyle.solid),
      raw: {
        'object-fit': 'cover',
        'flex-shrink': '0',
      },
    ),
    css('.mvm-post-content .mvm-yt-meta').styles(
      display: .flex,
      flexDirection: .column,
      raw: {
        'gap': '2px',
        'min-width': '0',
      },
    ),
    css('.mvm-post-content .mvm-yt-name').styles(
      fontFamily: fontSans,
      fontSize: 17.px,
      fontWeight: FontWeight.w700,
      lineHeight: 1.25.em,
      color: inkPrimary,
    ),
    css('.mvm-post-content .mvm-yt-handle').styles(
      fontFamily: fontSans,
      fontSize: 13.5.px,
      lineHeight: 1.3.em,
      color: inkMuted,
    ),
    css('.mvm-post-content .mvm-yt-cta').styles(
      display: .inlineFlex,
      alignItems: .center,
      padding: Padding.symmetric(horizontal: 16.px, vertical: 9.px),
      radius: .all(.circular(999.px)),
      backgroundColor: bgElevated,
      border: Border.all(color: borderMedium, width: 1.px, style: BorderStyle.solid),
      fontFamily: fontSans,
      fontSize: 13.5.px,
      fontWeight: FontWeight.w600,
      color: inkPrimary,
      raw: {
        'gap': '8px',
        'white-space': 'nowrap',
        'flex-shrink': '0',
      },
    ),
    css('.mvm-post-end').styles(
      margin: Margin.only(top: 52.px),
      padding: Padding.only(top: 28.px),
      border: Border.only(
        top: BorderSide(style: BorderStyle.solid, width: 1.px, color: borderSubtle),
      ),
    ),
    css('.mvm-post-end-link').styles(
      fontFamily: fontSans,
      fontSize: 14.px,
      fontWeight: FontWeight.w400,
      color: inkMuted,
      textDecoration: .none,
    ),
    css('.mvm-post-end-link:hover').styles(
      color: inkPrimary,
    ),

    // ---------------- RESPONSIVE ----------------
    css.media(MediaQuery.screen(minWidth: 480.px), [
      css('.mvm-post-hero-title').styles(
        fontSize: 40.px,
      ),
      css('.mvm-post-lead-callout').styles(
        fontSize: 28.px,
      ),
      css('.mvm-post-content .mvm-yt-banner').styles(
        height: 136.px,
      ),
      css('.mvm-post-content .mvm-yt-body').styles(
        padding: Padding.symmetric(horizontal: 20.px, vertical: 18.px),
      ),
    ]),

    css.media(MediaQuery.screen(minWidth: 640.px), [
      css('.mvm-post-content .mvm-yt-banner').styles(
        height: 164.px,
      ),
      css('.mvm-post-hero-inner').styles(
        padding: Padding.fromLTRB(24.px, 156.px, 24.px, 24.px),
      ),
      css('.mvm-post-hero-image').styles(
        margin: Margin.only(top: 80.px, bottom: 32.px),
      ),
      css('.mvm-post-hero-title').styles(
        fontSize: 50.px,
        letterSpacing: (-1.2).px,
        margin: Margin.only(bottom: 32.px),
      ),
      css('.mvm-post-lead-callout').styles(
        fontSize: 32.px,
        padding: Padding.symmetric(vertical: 28.px),
        margin: Margin.fromLTRB(.auto, 12.px, .auto, 52.px),
      ),
      css('.mvm-post-content').styles(
        fontSize: 20.px,
        lineHeight: 1.68.em,
      ),
      css('.mvm-post-content hr').styles(
        margin: Margin.symmetric(vertical: 92.px, horizontal: .auto),
      ),
      css('.mvm-post-content .post-figure-wide').styles(
        margin: Margin.fromLTRB(0.px, 72.px, 0.px, 72.px),
        raw: {
          'width': 'min(var(--post-wide-width), calc(100vw - 48px))',
          'max-width': 'none',
          'margin-left': '50%',
          'transform': 'translateX(-50%)',
        },
      ),
      css('.mvm-post-content .feature-section').styles(
        margin: Margin.fromLTRB(0.px, 88.px, 0.px, 88.px),
        raw: {
          'gap': '28px',
        },
      ),
    ]),

    // Side-by-side 200% feature sections kick in once there is enough width (>=900px)
    // for comfortable prose lines alongside the 48% feature image.
    css.media(MediaQuery.screen(minWidth: 900.px), [
      css('.mvm-post-content hr').styles(
        margin: Margin.symmetric(vertical: 112.px, horizontal: .auto),
      ),
      css('.mvm-post-content .post-figure-wide').styles(
        margin: Margin.fromLTRB(0.px, 88.px, 0.px, 88.px),
        raw: {
          'width': 'min(var(--post-wide-width), calc(100vw - 64px))',
          'margin-left': '50%',
        },
      ),
      css('.mvm-post-content .feature-section').styles(
        flexDirection: .row,
        alignItems: .center,
        margin: Margin.fromLTRB(0.px, 128.px, 0.px, 128.px),
        raw: {
          'gap': 'clamp(32px, 4vw, 56px)',
          'width': 'min(var(--post-feature-width), calc(100vw - 64px))',
          'max-width': 'none',
          'margin-left': '50%',
          'transform': 'translateX(-50%)',
        },
      ),
      css('.mvm-post-content .feature-section.feature-right').styles(
        flexDirection: .rowReverse,
      ),
      css('.mvm-post-content .feature-section .feature-media').styles(
        raw: {
          'flex': '0 0 48%',
        },
      ),
      css('.mvm-post-content .feature-section .feature-media img').styles(
        width: 100.percent,
        margin: .zero,
        raw: {
          'max-height': 'none',
        },
      ),
      // Optical vertical centering when the image is taller than the text;
      // exact geometric vertical centering (0px) when text is as tall or taller.
      css('.mvm-post-content .feature-section .feature-body').styles(
        raw: {
          'transform': 'translateY(var(--feature-optical-offset, 0px))',
        },
      ),
    ]),

    // Keep the 680px reading column mathematically dead-center on wide viewports,
    // revealing the sticky TOC only at >=1480px so laptops (1240px–1440px) keep full
    // 150%/200% wide media without getting squeezed by the side rails.
    css.media(MediaQuery.screen(minWidth: 1480.px), [
      css('.mvm-post-layout').styles(
        maxWidth: 100.percent,
        flexDirection: .row,
        justifyContent: .center,
        alignItems: .start,
        raw: {
          'gap': 'clamp(32px, calc((100vw - 1128px) / 2), 364px)',
        },
      ),
      css('.mvm-post-left-spacer').styles(
        display: .block,
        width: 200.px,
        raw: {
          'flex-shrink': '0',
        },
      ),
      css('.mvm-post-body').styles(
        maxWidth: 680.px,
        width: 680.px,
        raw: {
          'flex-shrink': '0',
        },
      ),
      css('.mvm-post-content .post-figure-wide').styles(
        raw: {
          'width':
              'min(var(--post-wide-width), calc(var(--post-content-width) + 2 * clamp(32px, calc((100vw - 1128px) / 2), 364px) - 48px))',
        },
      ),
      css('.mvm-post-content .feature-section').styles(
        raw: {
          'width':
              'min(var(--post-feature-width), calc(var(--post-content-width) + 2 * clamp(32px, calc((100vw - 1128px) / 2), 364px) - 48px))',
        },
      ),
      css('.mvm-post-right-rail').styles(
        display: .block,
        width: 200.px,
        position: .sticky(top: 96.px),
        raw: {
          'flex-shrink': '0',
        },
      ),
      css('.mvm-post-toc', [
        css('&').styles(
          padding: Padding.only(left: 28.px),
          border: Border.only(
            left: BorderSide(style: BorderStyle.solid, width: 1.px, color: borderSubtle),
          ),
        ),
        css('.mvm-toc-title').styles(
          fontFamily: fontSans,
          fontSize: 10.5.px,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4.px,
          color: inkSecondary,
          margin: Margin.only(bottom: 18.px),
        ),
        css('.mvm-toc-list').styles(
          listStyle: .none,
          padding: .zero,
          margin: .zero,
        ),
        css('.mvm-toc-item', [
          css('&').styles(
            margin: Margin.only(bottom: 15.px),
          ),
          css('a').styles(
            color: inkMuted,
            textDecoration: .none,
            fontFamily: fontSans,
            fontSize: 15.px,
            lineHeight: 1.45.em,
            display: .block,
          ),
          css('a:hover').styles(
            color: inkPrimary,
          ),
        ]),
        css('.mvm-toc-item.level-3', [
          css('&').styles(
            padding: Padding.only(left: 12.px),
            margin: Margin.only(bottom: 12.px),
          ),
          css('a').styles(
            fontSize: 14.px,
            raw: {
              'opacity': '0.8',
            },
          ),
        ]),
      ]),
    ]),
  ];
}
