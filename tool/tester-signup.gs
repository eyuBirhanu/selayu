/** @OnlyCurrentDoc */
// Saves website sign-ups and feedback to the Google Sheet this script belongs to.
// Setup: in the sheet, Extensions > Apps Script, paste this file, then
// Deploy > New deployment > Web app, run as "Me", access "Anyone".
// Put the web app URL in docs/index.html (data-signup) and docs/feedback.html (data-send).
// After changing this file: Deploy > Manage deployments > Edit > New version keeps the same URL.

function doPost(e) {
  const clean = (value, max) => String(value || '').trim().slice(0, max);
  if (e.parameter.type === 'feedback') return saveFeedback(e.parameter, clean);
  const name = clean(e.parameter.name, 60);
  const email = clean(e.parameter.email, 120).toLowerCase();
  if (!name || !/^[^\s@,;]+@[^\s@,;]+\.[^\s@,;]{2,}$/.test(email)) return reply(false);

  const lock = LockService.getScriptLock();
  lock.waitLock(15000);
  try {
    const sheet = SpreadsheetApp.getActiveSpreadsheet().getSheets()[0];
    if (sheet.getLastRow() === 0) sheet.appendRow(['Date', 'Name', 'Email', 'Added to Play']);
    if (sheet.getLastRow() > 1000) return reply(false);
    const known = sheet.getRange(1, 3, sheet.getLastRow()).getValues().flat();
    // The leading quote keeps a name like "=1+1" from running as a formula.
    if (!known.includes(email)) sheet.appendRow([new Date(), "'" + name, "'" + email, '']);
    return reply(true);
  } finally {
    lock.releaseLock();
  }
}

function saveFeedback(sent, clean) {
  const liked = clean(sent.liked, 1000);
  const improve = clean(sent.improve, 1000);
  if (!liked && !improve) return reply(false);

  const lock = LockService.getScriptLock();
  lock.waitLock(15000);
  try {
    const book = SpreadsheetApp.getActiveSpreadsheet();
    // Added last, because sign-ups are saved to the first sheet.
    const sheet = book.getSheetByName('Feedback') || book.insertSheet('Feedback', book.getSheets().length);
    if (sheet.getLastRow() === 0) sheet.appendRow(['Date', 'Liked', 'Confusing or broken', 'Name', 'App version']);
    if (sheet.getLastRow() > 2000) return reply(false);
    const text = [liked, improve, clean(sent.name, 60), clean(sent.version, 20)];
    sheet.appendRow([new Date(), ...text.map((value) => value && "'" + value)]);
    return reply(true);
  } finally {
    lock.releaseLock();
  }
}

function reply(ok) {
  return ContentService.createTextOutput(JSON.stringify({ ok })).setMimeType(ContentService.MimeType.JSON);
}
