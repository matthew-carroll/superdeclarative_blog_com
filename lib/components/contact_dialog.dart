import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// On-page contact popover dialog modeled after superdeclarative.com, tailored
/// for blog readers reaching out about product roles or articles.
///
/// Any link with `href="#contact"` (or `data-open-contact`) opens this modal.
class ContactDialog extends StatelessComponent {
  const ContactDialog({super.key});

  static const _dialogMarkup = r'''
<dialog id="blogContactModal" class="blog-contact" aria-labelledby="blogContactHeading">
  <div class="blog-contact-stage">
    <div class="blog-contact-figure" aria-hidden="true">
      <img class="blog-contact-character" alt="" width="1024" height="338" src="/images/contact-character.webp" />
      <svg class="blog-contact-ring" viewBox="0 -80 1024 418" fill="none">
        <defs>
          <linearGradient id="blogContactRingGradient" x1="100" y1="0" x2="924" y2="0" gradientUnits="userSpaceOnUse">
            <stop offset="0" stop-color="#FF8A00" stop-opacity="0" />
            <stop offset="0.1" stop-color="#FFB800" />
            <stop offset="0.5" stop-color="#FFED4B" />
            <stop offset="0.9" stop-color="#FFB800" />
            <stop offset="1" stop-color="#FF8A00" stop-opacity="0" />
          </linearGradient>
          <linearGradient id="blogContactRingCore" x1="100" y1="0" x2="924" y2="0" gradientUnits="userSpaceOnUse">
            <stop offset="0.08" stop-color="#FFFDF2" stop-opacity="0" />
            <stop offset="0.35" stop-color="#FFFDF2" stop-opacity="0.8" />
            <stop offset="0.65" stop-color="#FFFDF2" stop-opacity="0.8" />
            <stop offset="0.92" stop-color="#FFFDF2" stop-opacity="0" />
          </linearGradient>
          <linearGradient id="blogContactRingTrack" x1="100" y1="0" x2="924" y2="0" gradientUnits="userSpaceOnUse">
            <stop offset="0" stop-color="#8E8E98" stop-opacity="0" />
            <stop offset="0.12" stop-color="#8E8E98" stop-opacity="0.45" />
            <stop offset="0.88" stop-color="#8E8E98" stop-opacity="0.45" />
            <stop offset="1" stop-color="#8E8E98" stop-opacity="0" />
          </linearGradient>
          <filter id="blogContactRingGlow" x="-40" y="-160" width="1104" height="320" filterUnits="userSpaceOnUse">
            <feGaussianBlur stdDeviation="11" />
          </filter>
        </defs>
        <path d="M100 48A412 100 0 0 1 924 48" stroke="url(#blogContactRingTrack)" stroke-width="2" />
        <g class="blog-contact-ring-lit">
          <path class="blog-contact-ring-charge" d="M100 48A412 100 0 0 1 924 48" pathLength="1" stroke="url(#blogContactRingGradient)" stroke-width="14" filter="url(#blogContactRingGlow)" />
          <path class="blog-contact-ring-charge" d="M100 48A412 100 0 0 1 924 48" pathLength="1" stroke="url(#blogContactRingGradient)" stroke-width="5" />
          <path class="blog-contact-ring-charge" d="M100 48A412 100 0 0 1 924 48" pathLength="1" stroke="url(#blogContactRingCore)" stroke-width="1.6" />
        </g>
      </svg>
    </div>
    <div class="blog-contact-card">
      <button id="blogContactClose" class="blog-contact-close" aria-label="Close" type="button">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 6 12 12M18 6 6 18" /></svg>
      </button>
      <form id="blogContactForm" class="blog-contact-form" novalidate>
        <h2 id="blogContactHeading" class="blog-contact-heading" tabindex="-1">Let's talk product</h2>
        <div class="blog-contact-fields">
          <div class="blog-contact-field">
            <label for="blogContactName">Name</label>
            <input id="blogContactName" autocomplete="name" aria-describedby="blogContactNameError" type="text" name="name" />
            <p id="blogContactNameError" class="blog-contact-error">Add your name.</p>
          </div>
          <div class="blog-contact-field">
            <label for="blogContactEmail">Email</label>
            <input id="blogContactEmail" autocomplete="email" inputmode="email" aria-describedby="blogContactEmailError" type="email" name="email" />
            <p id="blogContactEmailError" class="blog-contact-error">Enter an email address I can reply to.</p>
          </div>
          <div class="blog-contact-field">
            <label for="blogContactMessage">How can I help?</label>
            <textarea id="blogContactMessage" aria-describedby="blogContactMessageError" name="message" rows="4" placeholder="Your team, your product, or what caught your eye…"></textarea>
            <p id="blogContactMessageError" class="blog-contact-error">Add a quick note about what you'd like to discuss.</p>
          </div>
        </div>
        <p id="blogContactFailure" class="blog-contact-failure" role="alert" hidden>
          Your message didn't send, but it's still here. Try again, or message
          <a rel="noopener noreferrer" href="https://x.com/SuprDeclarative" target="_blank">@SuprDeclarative</a> on X.
        </p>
        <button id="blogContactSend" class="blog-contact-send" type="submit">Send message</button>
      </form>
      <div id="blogContactSent" class="blog-contact-sent" hidden>
        <h2 id="blogContactSentHeading" class="blog-contact-heading" tabindex="-1">Message sent</h2>
        <p class="blog-contact-intro">
          Thanks, <span id="blogContactSentName"></span>. I'll reply to
          <span id="blogContactSentEmail" class="blog-contact-sent-email"></span>.
        </p>
        <button id="blogContactDone" class="blog-contact-send" type="button">Done</button>
      </div>
    </div>
  </div>
</dialog>
''';

  static const _dialogScript = r'''
(function() {
  var emailJsReady = false;

  function ensureEmailJsInit() {
    if (emailJsReady) return true;
    if (typeof window.emailjs === 'undefined') return false;
    window.emailjs.init({
      publicKey: 'fOv5J8j1CnmUDzs_1',
      limitRate: {
        id: 'blog-contact',
        throttle: 10000
      }
    });
    emailJsReady = true;
    return true;
  }

  function initBlogContact() {
    var modal = document.getElementById('blogContactModal');
    if (!modal || modal.dataset.initialized === 'true') return;
    modal.dataset.initialized = 'true';

    var form = document.getElementById('blogContactForm');
    var card = modal.querySelector('.blog-contact-card');
    var sendBtn = document.getElementById('blogContactSend');
    var sentPanel = document.getElementById('blogContactSent');
    var failureMsg = document.getElementById('blogContactFailure');
    var fields = ['blogContactName', 'blogContactEmail', 'blogContactMessage']
      .map(function(id) { return document.getElementById(id); });

    function isFieldComplete(field) {
      return field.value.trim().length > 0 && field.validity.valid;
    }

    function setFieldError(field, hasError) {
      if (hasError) {
        field.setAttribute('aria-invalid', 'true');
      } else {
        field.removeAttribute('aria-invalid');
      }
    }

    function updateCharge() {
      var complete = fields.filter(isFieldComplete).length;
      modal.style.setProperty('--charge', complete / fields.length);
      card.classList.toggle('blog-contact-card--charged', complete === fields.length);
    }

    function openModal() {
      if (modal.open) return;

      if (!sentPanel.hidden) {
        sentPanel.hidden = true;
        form.hidden = false;
        form.reset();
      }
      failureMsg.hidden = true;
      fields.forEach(function(field) { setFieldError(field, false); });
      updateCharge();

      modal.showModal();

      if (window.matchMedia && window.matchMedia('(hover: hover)').matches) {
        fields[0].focus();
      } else {
        document.getElementById('blogContactHeading').focus();
      }
    }

    function closeModal() {
      if (modal.open) modal.close();
      if (window.location.hash === '#contact') {
        try {
          history.replaceState(null, '', window.location.pathname + window.location.search);
        } catch (err) {}
      }
    }

    async function submitForm() {
      if (sendBtn.disabled) return;

      fields.forEach(function(field) { setFieldError(field, !isFieldComplete(field)); });
      var firstIncomplete = fields.find(function(field) { return !isFieldComplete(field); });
      if (firstIncomplete) {
        firstIncomplete.focus();
        return;
      }

      var name = fields[0].value.trim();
      var email = fields[1].value.trim();
      var rawMessage = fields[2].value.trim();
      var formattedMessage =
        'Source: SuperDeclarative Blog (' + document.title + ' — ' + window.location.href + ')\n\n' +
        rawMessage;

      failureMsg.hidden = true;
      sendBtn.disabled = true;
      sendBtn.textContent = 'Sending…';

      try {
        if (!ensureEmailJsInit()) {
          throw new Error('EmailJS SDK not loaded');
        }
        await window.emailjs.send('service_vcpx8t4', 'template_t0cvywd', {
          reply_to: email,
          from_name: name,
          message: formattedMessage
        });

        document.getElementById('blogContactSentName').textContent = name;
        document.getElementById('blogContactSentEmail').textContent = email;
        form.hidden = true;
        sentPanel.hidden = false;
        document.getElementById('blogContactSentHeading').focus();
      } catch (err) {
        failureMsg.hidden = false;
      } finally {
        sendBtn.disabled = false;
        sendBtn.textContent = 'Send message';
      }
    }

    form.addEventListener('submit', function(e) {
      e.preventDefault();
      submitForm();
    });

    fields.forEach(function(field) {
      field.addEventListener('input', function() {
        if (isFieldComplete(field)) {
          setFieldError(field, false);
        }
        updateCharge();
      });
    });

    document.getElementById('blogContactClose').addEventListener('click', closeModal);
    document.getElementById('blogContactDone').addEventListener('click', closeModal);

    // Close on press outside card, but not on text selections dragged outside.
    modal.addEventListener('mousedown', function(e) {
      if (!card.contains(e.target) && e.offsetX < modal.clientWidth) {
        closeModal();
      }
    });

    // Open when clicking any #contact link or [data-open-contact] trigger on the page.
    document.addEventListener('click', function(e) {
      var trigger = e.target && e.target.closest ? e.target.closest('a[href="#contact"], [data-open-contact]') : null;
      if (!trigger) return;
      e.preventDefault();
      openModal();
    });

    if (window.location.hash === '#contact') {
      openModal();
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initBlogContact);
  } else {
    initBlogContact();
  }
})();
''';

  @override
  Component build(BuildContext context) {
    return Component.fragment([
      const RawText(_dialogMarkup),
      script(content: _dialogScript),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css.keyframes('blogContactRise', {
      '0%': const Styles(
        opacity: 0,
        raw: {'transform': 'translateY(16px)'},
      ),
    }),
    css.keyframes('blogContactConjure', {
      '0%': const Styles(
        opacity: 0,
        raw: {'transform': 'translate(-50%, 48px)'},
      ),
    }),
    css('html:has(.blog-contact[open])').styles(
      overflow: .hidden,
      raw: {
        'scrollbar-gutter': 'stable',
      },
    ),
    css('.blog-contact').styles(
      border: Border.all(style: BorderStyle.none),
      height: 100.percent,
      width: 100.percent,
      margin: .zero,
      padding: .zero,
      backgroundColor: Colors.transparent,
      raw: {
        '--charge': '0',
        '--figure': 'min(580px, 100vw)',
        'color-scheme': 'dark',
        'max-height': 'none',
        'max-width': 'none',
        'overflow': 'hidden auto',
      },
    ),
    css('.blog-contact[open]').styles(
      display: .grid,
    ),
    css('.blog-contact::backdrop').styles(
      raw: {
        '-webkit-backdrop-filter': 'blur(8px)',
        'backdrop-filter': 'blur(8px)',
        'background': 'rgba(10, 10, 12, 0.78)',
      },
    ),
    css('.blog-contact-stage').styles(
      position: .relative(),
      margin: Margin.symmetric(horizontal: .auto, vertical: .auto),
      raw: {
        'padding': 'calc(var(--figure) * 0.334) 0 24px',
        'width': 'min(100% - 32px, 500px)',
      },
    ),
    css('.blog-contact-figure').styles(
      position: .absolute(top: 0.px, left: 50.percent),
      raw: {
        'aspect-ratio': '1024 / 418',
        'pointer-events': 'none',
        'transform': 'translateX(-50%)',
        '-webkit-user-select': 'none',
        'user-select': 'none',
        'width': 'var(--figure)',
      },
    ),
    css('.blog-contact-character').styles(
      position: .absolute(bottom: 0.px),
      width: 100.percent,
      raw: {
        'height': 'auto',
      },
    ),
    css('.blog-contact-ring').styles(
      position: .absolute(),
      width: 100.percent,
      height: 100.percent,
      raw: {
        'inset': '0',
        'overflow': 'visible',
      },
    ),
    css('.blog-contact-ring-lit').styles(
      raw: {
        'opacity': 'min(1, var(--charge) * 3)',
        'transition': 'opacity 0.4s ease',
      },
    ),
    css('.blog-contact-ring-charge').styles(
      raw: {
        'stroke-dasharray': 'var(--charge) 2',
        'stroke-dashoffset': 'calc((var(--charge) - 1) / 2)',
        'transition':
            'stroke-dasharray 0.6s cubic-bezier(0.2, 0.8, 0.2, 1), stroke-dashoffset 0.6s cubic-bezier(0.2, 0.8, 0.2, 1)',
      },
    ),
    css('.blog-contact-card').styles(
      position: .relative(),
      padding: Padding.fromLTRB(32.px, 36.px, 32.px, 32.px),
      radius: .all(.circular(20.px)),
      raw: {
        'background': '#1C1C21',
        'box-shadow': '0 0 0 1px rgba(255, 255, 255, 0.08), 0 24px 64px rgba(0, 0, 0, 0.6)',
        'font-family': 'var(--font-sans)',
      },
    ),
    css('.blog-contact-close').styles(
      position: .absolute(top: 14.px, right: 14.px),
      width: 44.px,
      height: 44.px,
      padding: Padding.all(12.px),
      backgroundColor: Colors.transparent,
      border: Border.all(style: BorderStyle.none),
      radius: .all(.circular(999.px)),
      cursor: .pointer,
    ),
    css('.blog-contact-close svg').styles(
      display: .block,
      raw: {
        'fill': 'none',
        'stroke': '#A1A1AA',
        'stroke-width': '2',
        'stroke-linecap': 'round',
        'transition': 'stroke 0.15s ease',
      },
    ),
    css('.blog-contact-close:hover svg').styles(
      raw: {
        'stroke': '#F7F8FC',
      },
    ),
    css('.blog-contact-heading').styles(
      margin: .zero,
      fontWeight: FontWeight.w700,
      raw: {
        'color': '#F7F8FC',
        'font-size': '1.75rem',
        'letter-spacing': '-0.02em',
        'line-height': '1.2',
      },
    ),
    css('.blog-contact-heading:focus').styles(
      raw: {'outline': 'none'},
    ),
    css('.blog-contact-intro').styles(
      margin: Margin.only(top: 8.px),
      raw: {
        'color': '#A1A1AA',
        'font-size': '0.97rem',
        'line-height': '1.5',
        'text-wrap': 'pretty',
      },
    ),
    css('.blog-contact-fields').styles(
      display: .grid,
      margin: Margin.only(top: 24.px),
      raw: {
        'gap': '18px 14px',
      },
    ),
    css('.blog-contact-field label').styles(
      display: .block,
      fontWeight: FontWeight.w500,
      margin: Margin.only(bottom: 6.px),
      raw: {
        'color': '#D4D4D8',
        'font-size': '0.875rem',
      },
    ),
    css('.blog-contact-field input, .blog-contact-field textarea').styles(
      display: .block,
      width: 100.percent,
      radius: .all(.circular(10.px)),
      padding: Padding.symmetric(horizontal: 14.px, vertical: 11.px),
      raw: {
        'background': '#141417',
        'border': '1px solid #3F3F49',
        'caret-color': '#FFED4B',
        'color': '#F7F8FC',
        'font-family': 'var(--font-sans)',
        'font-size': '0.98rem',
        'line-height': '1.5',
        'transition': 'border-color 0.15s ease, box-shadow 0.15s ease',
      },
    ),
    css('.blog-contact-field textarea').styles(
      raw: {
        'min-height': '96px',
        'resize': 'vertical',
      },
    ),
    css('.blog-contact-field textarea::placeholder').styles(
      raw: {
        'color': '#71717A',
      },
    ),
    css('.blog-contact-field input:hover, .blog-contact-field textarea:hover').styles(
      raw: {
        'border-color': '#5A5A64',
      },
    ),
    css('.blog-contact-field input:focus, .blog-contact-field textarea:focus').styles(
      raw: {
        'border-color': '#FFED4B',
        'box-shadow': '0 0 0 3px rgba(255, 237, 75, 0.16)',
        'outline': 'none',
      },
    ),
    css('.blog-contact-field input[aria-invalid], .blog-contact-field textarea[aria-invalid]').styles(
      raw: {
        'border-color': '#FF8A80',
      },
    ),
    css('.blog-contact-error').styles(
      display: .none,
      margin: Margin.only(top: 6.px),
      raw: {
        'color': '#FF8A80',
        'font-size': '0.8125rem',
        'line-height': '1.4',
      },
    ),
    css('.blog-contact-field [aria-invalid] + .blog-contact-error').styles(
      display: .block,
    ),
    css('.blog-contact-failure').styles(
      margin: Margin.only(top: 18.px),
      raw: {
        'color': '#FF8A80',
        'font-size': '0.875rem',
        'line-height': '1.5',
      },
    ),
    css('.blog-contact-failure a').styles(
      raw: {
        'color': 'inherit',
        'text-decoration': 'underline',
      },
    ),
    css('.blog-contact-send').styles(
      display: .block,
      width: 100.percent,
      border: Border.all(style: BorderStyle.none),
      radius: .all(.circular(12.px)),
      margin: Margin.only(top: 24.px),
      fontWeight: FontWeight.w700,
      cursor: .pointer,
      raw: {
        'background': '#FFED4B',
        'color': '#141417',
        'font-family': 'var(--font-sans)',
        'font-size': '1.05rem',
        'min-height': '50px',
        'transition': 'background-color 0.15s ease, box-shadow 0.6s ease',
      },
    ),
    css('.blog-contact-send:hover').styles(
      raw: {
        'background': '#FFF380',
      },
    ),
    css('.blog-contact-send:disabled').styles(
      cursor: .defaultCursor,
      raw: {
        'background': '#A89D3F',
      },
    ),
    css('.blog-contact-card--charged .blog-contact-send:not(:disabled)').styles(
      raw: {
        'box-shadow': '0 0 32px rgba(255, 237, 75, 0.35)',
      },
    ),
    css('.blog-contact-send:focus-visible, .blog-contact-close:focus-visible').styles(
      raw: {
        'outline': '2px solid #FFED4B',
        'outline-offset': '3px',
      },
    ),
    css('.blog-contact-sent-email').styles(
      raw: {
        'color': '#F7F8FC',
        'overflow-wrap': 'anywhere',
      },
    ),
    css.media(MediaQuery.screen(maxWidth: 479.px), [
      css('.blog-contact-card').styles(
        padding: Padding.fromLTRB(20.px, 28.px, 20.px, 20.px),
      ),
      css('.blog-contact-close').styles(
        position: .absolute(top: 8.px, right: 6.px),
      ),
    ]),
    css.media(MediaQuery.screen(maxHeight: 780.px), [
      css('.blog-contact').styles(
        raw: {
          '--figure': 'min(440px, 100vw)',
        },
      ),
    ]),
    css.media(MediaQuery.screen(maxHeight: 560.px), [
      css('.blog-contact-stage').styles(
        padding: Padding.only(top: 32.px),
      ),
      css('.blog-contact-figure').styles(
        display: .none,
      ),
    ]),
    css.media(MediaQuery.raw('(prefers-reduced-motion: no-preference)'), [
      css('.blog-contact[open] .blog-contact-card').styles(
        raw: {
          'animation': 'blogContactRise 0.36s cubic-bezier(0.2, 0.8, 0.2, 1) both',
        },
      ),
      css('.blog-contact[open] .blog-contact-figure').styles(
        raw: {
          'animation': 'blogContactConjure 0.56s cubic-bezier(0.2, 0.8, 0.2, 1) both',
        },
      ),
      css('.blog-contact-sent:not([hidden])').styles(
        raw: {
          'animation': 'blogContactRise 0.36s cubic-bezier(0.2, 0.8, 0.2, 1) both',
        },
      ),
    ]),
  ];
}
