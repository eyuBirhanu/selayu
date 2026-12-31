const store = {
  get(key) { try { return localStorage.getItem(key); } catch { return null; } },
  set(key, value) { try { localStorage.setItem(key, value); } catch { /* private mode */ } },
};

// Language
const nodes = [...document.querySelectorAll('[data-am]')];
nodes.forEach((n) => { n.dataset.en = n.textContent; });
const switches = [...document.querySelectorAll('[data-lang]')];

function setLanguage(lang) {
  document.documentElement.lang = lang;
  nodes.forEach((n) => { n.textContent = n.dataset[lang]; });
  switches.forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.lang === lang)));
}
switches.forEach((b) => b.addEventListener('click', () => {
  setLanguage(b.dataset.lang);
  store.set('lang', b.dataset.lang);
}));
const asked = new URLSearchParams(location.search).get('lang'); // the app passes its language
setLanguage((['am', 'en'].includes(asked) ? asked : null) ?? store.get('lang') ?? (navigator.language.startsWith('am') ? 'am' : 'en'));
