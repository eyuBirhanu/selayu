// The script behind data-send saves the feedback and must answer with { ok: true }.
const form = document.getElementById('feedback');
const thanks = document.getElementById('thanks');
const emptyError = document.getElementById('empty-error');
const sendError = document.getElementById('send-error');
const answers = [form.elements.liked, form.elements.improve];
const answered = () => answers.some((a) => a.value.trim() !== '');

answers.forEach((a) => a.addEventListener('input', () => {
  if (answered()) emptyError.hidden = true;
}));

form.addEventListener('submit', async (e) => {
  e.preventDefault();
  sendError.hidden = true;
  emptyError.hidden = answered();
  if (!answered()) { answers[0].focus(); return; }
  if (form.elements.website.value) return; // filled in by a bot
  const button = form.querySelector('button');
  button.disabled = true;
  try {
    const body = new URLSearchParams({
      type: 'feedback',
      liked: form.elements.liked.value.trim(),
      improve: form.elements.improve.value.trim(),
      name: form.elements.name.value.trim(),
      version: new URLSearchParams(location.search).get('v') ?? '',
    });
    const response = await fetch(document.documentElement.dataset.send, { method: 'POST', body, signal: AbortSignal.timeout(20000) });
    if ((await response.json()).ok !== true) throw new Error('not saved');
    form.hidden = true;
    thanks.hidden = false;
    thanks.focus();
  } catch {
    sendError.hidden = false;
  }
  button.disabled = false;
});
