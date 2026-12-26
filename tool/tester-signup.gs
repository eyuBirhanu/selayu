/** @OnlyCurrentDoc */
// Saves website sign-ups to the Google Sheet this script belongs to.
// Setup: in the sheet, Extensions > Apps Script, paste this file, then
// Deploy > New deployment > Web app, run as "Me", access "Anyone".
// Put the web app URL in docs/index.html: <html lang="en" data-signup="URL">.

function doPost(e) {
  const clean = (value, max) => String(value || '').trim().slice(0, max);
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

function reply(ok) {
  return ContentService.createTextOutput(JSON.stringify({ ok })).setMimeType(ContentService.MimeType.JSON);
}
