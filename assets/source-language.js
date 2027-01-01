// Both versions are indexed. Keep the chosen language and entry together.
(() => {
  const page = document.querySelector('[data-se-sources]');
  const versions = document.querySelectorAll('.se-toc .languages a');
  const language = new URLSearchParams(location.search).get('lang') === 'de' ? 'de' : 'en';
  page.dataset.language = language;
  for (const link of versions) {
    if (link.hreflang === language) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  function pointTo(hash) {
    for (const link of versions) link.hash = hash;
  }
  page.addEventListener('toggle', event => {
    if (event.target.matches('.source[open]')) pointTo(event.target.id);
  }, true);
  window.addEventListener('hashchange', () => pointTo(location.hash));
  pointTo(location.hash);
})();
