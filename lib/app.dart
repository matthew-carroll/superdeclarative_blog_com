import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'components/contact_dialog.dart';
import 'components/footer.dart';
import 'components/header.dart';
import 'pages/about.dart';
import 'pages/home.dart';
import 'pages/music_video_maker_post_page.dart';
import 'pages/post_page.dart';
import 'models/post.dart';

// The main component of your application.
//
// By using multi-page routing, this component will only be built on the server during pre-rendering and
// **not** executed on the client. Instead only the nested [Home] and [About] components will be mounted on the client.
class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    // This method is rerun every time the component is rebuilt.
    
    // Renders a <div class="main"> html element with children.
    return div(classes: 'main', [
      const Header(),
      Router(routes: [
        Route(path: '/', title: 'Home', builder: (context, state) => const Home()),
        Route(path: '/about', title: 'About', builder: (context, state) => const About()),
        // Dynamically register routes for all compiled Markdown blog posts (excluding 'about')!
        // Drafts are viewable by URL while serving locally, but are left out of production builds.
        for (final post in mockPosts.where((p) => p.id != 'about' && (kDebugMode || !p.draft)))
          Route(
            path: '/post/${post.id}',
            title: post.title,
            builder: (context, state) => post.id == 'music-video-maker-create-youtube-music-videos'
                ? MusicVideoMakerPostPage(id: post.id)
                : PostPage(id: post.id),
          ),
      ]),
      Footer(),
      const ContactDialog(),
    ]);
  }

  // Defines the CSS styles for this component.
  //
  // By using the @css annotation, these will be rendered automatically to CSS and included in your page.
  // Must be a variable or getter of type [List<StyleRule>].
  @css
  static List<StyleRule> get styles => [
    css('.main', [
      // The '&' refers to the parent selector of a nested style rules.
      css('&').styles(
        position: .relative(),
        display: .flex,
        minHeight: 100.vh,
        flexDirection: .column,
      ),
      css('section').styles(
        display: .flex,
        flexDirection: .column,
        alignItems: .center,
        flex: Flex(grow: 1),
      ),
    ]),
  ];
}
