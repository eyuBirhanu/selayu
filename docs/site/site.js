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
setLanguage(store.get('lang') ?? (navigator.language.startsWith('am') ? 'am' : 'en'));

// The mascot says a secret word, then admits to being the spy.
const spy = document.getElementById('spy');
const say = document.getElementById('say');
const lines = [
  ['The word is injera', 'ቃሉ እንጀራ ነው'],
  ['Me? I’m not the spy!', 'እኔ? ሰላይ አይደለሁም!'],
  ['The word is jebena', 'ቃሉ ጀበና ነው'],
  ['OK, I’m the spy', 'እሺ፣ ሰላዩ እኔ ነኝ'],
];
let line = 0;
spy.addEventListener('click', () => {
  [say.dataset.en, say.dataset.am] = lines[line++ % lines.length];
  say.textContent = say.dataset[document.documentElement.lang];
  say.classList.remove('pop');
  spy.classList.remove('hop');
  void spy.offsetWidth; // restart the animations
  say.classList.add('pop');
  spy.classList.add('hop');
});
spy.addEventListener('animationend', (e) => { if (e.animationName === 'hop') spy.classList.remove('hop'); });

// Tester sign-up. SIGNUP_URL receives { name, email } and must answer with { ok: true }.
const SIGNUP_URL = document.documentElement.dataset.signup ?? '';
const form = document.getElementById('signup');
const thanks = document.getElementById('thanks');
const sendError = document.getElementById('send-error');
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

function check(field) {
  const value = field.value.trim();
  const valid = field.name === 'email' ? EMAIL.test(value) : value !== '';
  field.setAttribute('aria-invalid', String(!valid));
  document.getElementById(`${field.name}-error`).hidden = valid;
  return valid;
}
const fields = [form.elements.name, form.elements.email];
fields.forEach((f) => f.addEventListener('input', () => {
  if (f.getAttribute('aria-invalid') === 'true') check(f);
}));

function showThanks() {
  form.hidden = true;
  thanks.hidden = false;
}

form.addEventListener('submit', async (e) => {
  e.preventDefault();
  sendError.hidden = true;
  const wrong = fields.filter((f) => !check(f));
  if (wrong.length) { wrong[0].focus(); return; }
  if (form.elements.website.value) return; // filled in by a bot
  const button = form.querySelector('button');
  button.disabled = true;
  try {
    if (!SIGNUP_URL) throw new Error('sign-up is not connected');
    const body = new URLSearchParams(fields.map((f) => [f.name, f.value.trim()]));
    const response = await fetch(SIGNUP_URL, { method: 'POST', body, signal: AbortSignal.timeout(20000) });
    if ((await response.json()).ok !== true) throw new Error('not saved');
    store.set('signed-up', 'yes');
    showThanks();
    thanks.focus();
  } catch {
    sendError.hidden = false;
  }
  button.disabled = false;
});
if (store.get('signed-up')) showThanks();

// Tick each step once its link has been opened.
const steps = [...document.querySelectorAll('ol li')];
const opened = new Set((store.get('opened') ?? '').split(',').filter(Boolean));
function paintSteps() {
  steps.forEach((s, i) => s.classList.toggle('ok', opened.has(String(i))));
  document.getElementById('done').hidden = opened.size < steps.length;
}
steps.forEach((s, i) => s.querySelector('a').addEventListener('click', () => {
  opened.add(String(i));
  store.set('opened', [...opened].join(','));
  paintSteps();
}));
paintSteps();
