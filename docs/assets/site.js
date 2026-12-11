// Shows one language at a time: ?lang=tr|en, then the browser language.
// Without JavaScript both languages stay visible.
(function () {
  var sections = document.querySelectorAll('section[lang]');
  var buttons = document.querySelectorAll('nav.lang button');

  function show(lang) {
    sections.forEach(function (s) { s.hidden = s.lang !== lang; });
    buttons.forEach(function (b) {
      b.setAttribute('aria-pressed', String(b.dataset.lang === lang));
    });
    document.documentElement.lang = lang;
  }

  buttons.forEach(function (b) {
    b.addEventListener('click', function () { show(b.dataset.lang); });
  });

  var asked = new URLSearchParams(location.search).get('lang');
  var browser = (navigator.language || 'en').toLowerCase();
  show(asked === 'tr' || asked === 'en' ? asked : browser.startsWith('tr') ? 'tr' : 'en');
})();
