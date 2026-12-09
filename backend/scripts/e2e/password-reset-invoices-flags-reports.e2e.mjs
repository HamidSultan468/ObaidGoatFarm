// Live E2E for Password Reset/Change Email+Password, Invoices, Feature Flags, Saved Reports (2026-12-02).
// Usage (backend running): node scripts/e2e/password-reset-invoices-flags-reports.e2e.mjs http://localhost:3000
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const { OTP } = require('otplib');

const BASE = process.argv[2] ?? 'http://localhost:3000';
const run = Date.now().toString(36);
let passed = 0;
const failures = [];

async function api(method, path, token, body) {
  const res = await fetch(BASE + path, {
    method,
    headers: { ...(body ? { 'content-type': 'application/json' } : {}), ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  let json;
  try { json = await res.json(); } catch { json = null; }
  return { status: res.status, body: json };
}
function check(name, condition, detail) {
  if (condition) { passed++; console.log('PASS', name); }
  else { failures.push(name); console.log('FAIL', name, JSON.stringify(detail)?.slice(0, 500)); }
}
async function login(email, password = 'TangentTest12345') {
  const r = await api('POST', '/auth/login', null, { email, password });
  return r.body?.accessToken ?? r.body?.tokens?.accessToken;
}

// === Setup: a fresh workspace + owner for this run ============================
const ownerEmail = `p2-owner-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: ownerEmail, password: 'TangentTest12345', fullName: `P2 Owner ${run}` });
let owner = await login(ownerEmail);
const ws = await api('POST', '/workspaces', owner, { name: `P2 Test ${run}` });
const W = `/workspaces/${ws.body.id}`;

// === Item 2: Forgot/Reset password, Change email/password =====================
const forgot = await api('POST', '/auth/forgot-password', null, { email: ownerEmail });
check('password: forgot-password always 204 (no enumeration)', forgot.status === 204, forgot.body);
const forgotUnknown = await api('POST', '/auth/forgot-password', null, { email: `nobody-${run}@tangentsmart.test` });
check('password: forgot-password 204 even for an unknown email', forgotUnknown.status === 204, forgotUnknown.body);

// No SMTP on this dev instance, so the self-service code isn't retrievable —
// exercise the admin-generated path instead (the real path for this deployment).
const superToken = await login('superadmin@tangentsmart.test');
let mfaToken = null;
const totp = new OTP({ strategy: 'totp' });
let totpSecret = null;
if (superToken) {
  const setup = await api('POST', '/auth/mfa/setup', superToken);
  totpSecret = setup.body.secret;
  const code1 = await totp.generate({ secret: totpSecret });
  await api('POST', '/auth/mfa/verify-setup', superToken, { code: code1 });
  const challenge = await api('POST', '/auth/login', null, { email: 'superadmin@tangentsmart.test', password: 'TangentTest12345' });
  const code2 = await totp.generate({ secret: totpSecret });
  const mfaLogin = await api('POST', '/auth/mfa/login', null, { mfaToken: challenge.body.mfaToken, code: code2 });
  mfaToken = mfaLogin.body.accessToken ?? mfaLogin.body.tokens?.accessToken;
}

const meResp = await api('GET', '/auth/me', owner);
const ownerUserId = meResp.body.id;

let resetCode = null;
if (mfaToken) {
  const gen = await api('POST', `/admin/users/${ownerUserId}/password-reset-code`, mfaToken);
  check('password: admin generates a reset code 201', gen.status === 201 && /^\d{6}$/.test(gen.body.code), gen.body);
  resetCode = gen.body.code;

  const noMfaGen = await api('POST', `/admin/users/${ownerUserId}/password-reset-code`, owner);
  check('password: a regular user cannot generate a reset code 403', noMfaGen.status === 403, noMfaGen.body);
} else {
  console.log('SKIP admin-generated reset code checks: superadmin@tangentsmart.test does not exist');
}

if (resetCode) {
  const badCode = await api('POST', '/auth/reset-password', null, { email: ownerEmail, code: '000000', newPassword: 'WrongCodeShouldFail12345' });
  check('password: wrong code is rejected 401', badCode.status === 401, badCode.body);

  const newPassword = 'ResetThroughAdminCode12345';
  const doReset = await api('POST', '/auth/reset-password', null, { email: ownerEmail, code: resetCode, newPassword });
  check('password: reset with the admin-generated code succeeds 204', doReset.status === 204, doReset.body);

  const oldLoginFails = await login(ownerEmail, 'TangentTest12345');
  check('password: old password no longer works', !oldLoginFails, oldLoginFails);

  owner = await login(ownerEmail, newPassword);
  check('password: new password logs in', !!owner, owner);

  const reuseCode = await api('POST', '/auth/reset-password', null, { email: ownerEmail, code: resetCode, newPassword: 'AnotherOne1234567' });
  check('password: a used code cannot be reused 401', reuseCode.status === 401, reuseCode.body);
}

// Change password (authenticated, needs current password)
const wrongCurrent = await api('POST', '/auth/change-password', owner, { currentPassword: 'NotTheRealPassword123', newPassword: 'SomeNewPassword12345' });
check('password: change-password rejects wrong current password 401', wrongCurrent.status === 401, wrongCurrent.body);

const currentPw = resetCode ? 'ResetThroughAdminCode12345' : 'TangentTest12345';
const changedPw = 'ChangedFromSettings123456';
const changeOk = await api('POST', '/auth/change-password', owner, { currentPassword: currentPw, newPassword: changedPw });
check('password: change-password with correct current password succeeds 204', changeOk.status === 204, changeOk.body);
owner = await login(ownerEmail, changedPw);
check('password: can log in with the changed password', !!owner, owner);

// Change email
const newEmail = `p2-owner-renamed-${run}@tangentsmart.test`;
const wrongPwEmailChange = await api('POST', '/auth/change-email', owner, { newEmail, currentPassword: 'wrong-password-here' });
check('email: change-email rejects wrong current password 401', wrongPwEmailChange.status === 401, wrongPwEmailChange.body);

const changeEmailOk = await api('POST', '/auth/change-email', owner, { newEmail, currentPassword: changedPw });
check('email: change-email succeeds with correct password 201/200', changeEmailOk.status === 200 || changeEmailOk.status === 201, changeEmailOk.body);
owner = await login(newEmail, changedPw);
check('email: can log in with the new email', !!owner, owner);

const dupeEmail = await api('POST', '/auth/change-email', owner, { newEmail: 'superadmin@tangentsmart.test', currentPassword: changedPw });
check('email: cannot change to an email already in use 400', dupeEmail.status === 400, dupeEmail.body);

// === Item 5: Feature Flags =====================================================
const flags = await api('GET', `/admin/workspaces/${ws.body.id}/feature-flags`, mfaToken ?? owner);
check('flags: lists auto-seeded flags', Array.isArray(flags.body) && flags.body.length === 6, flags.body);

const memberFlags = await api('GET', `${W}/feature-flags`, owner);
check('flags: a workspace member can read their own flags', memberFlags.status === 200 && memberFlags.body.length === 6, memberFlags.body);

if (mfaToken) {
  const toggleOff = await api('PATCH', `/admin/workspaces/${ws.body.id}/feature-flags/crops`, mfaToken, { enabled: false });
  check('flags: super admin turns a flag off 200', toggleOff.status === 200 && toggleOff.body.enabled === false, toggleOff.body);

  const memberSeesOff = await api('GET', `${W}/feature-flags`, owner);
  const cropsFlag = memberSeesOff.body.find((f) => f.key === 'crops');
  check('flags: the member-facing read reflects the change', cropsFlag?.enabled === false, cropsFlag);

  const nonAdminToggle = await api('PATCH', `/admin/workspaces/${ws.body.id}/feature-flags/crops`, owner, { enabled: true });
  check('flags: a regular member cannot toggle a flag 403', nonAdminToggle.status === 403, nonAdminToggle.body);

  const badKey = await api('PATCH', `/admin/workspaces/${ws.body.id}/feature-flags/not-a-real-flag`, mfaToken, { enabled: false });
  check('flags: an unknown flag key is rejected 400', badKey.status === 400, badKey.body);

  // Leave the test account as it was: disable MFA again.
  const code3 = await totp.generate({ secret: totpSecret });
  await api('POST', '/auth/mfa/disable', mfaToken, { code: code3 });
} else {
  console.log('SKIP feature-flag toggle checks (need Super Admin MFA)');
}

// === Item 3: Invoices ==========================================================
const accounts = await api('GET', `${W}/accounts`, owner);
const salesIncome = accounts.body.find((a) => a.name === 'Sales Income');
const cashAccount = accounts.body.find((a) => a.kind === 'CASH');

const contact = await api('POST', `${W}/contacts`, owner, { type: 'CUSTOMER', name: `Invoice Customer ${run}` });

const draft = await api('POST', `${W}/invoices`, owner, {
  contactId: contact.body.id,
  issueDate: new Date().toISOString(),
  items: [
    { description: 'Goat milk — 20L', quantity: '20', unitPrice: '150.00' },
    { description: 'Delivery fee', quantity: '1', unitPrice: '200.00' },
  ],
});
check('invoice: create draft 201, total computed correctly', draft.status === 201 && draft.body.status === 'DRAFT' && draft.body.total === '3200.0000', draft.body);

const invoiceList = await api('GET', `${W}/invoices`, owner);
check('invoice: list shows the draft', invoiceList.status === 200 && invoiceList.body.length === 1, invoiceList.body.length);

const issued = await api('POST', `${W}/invoices/${draft.body.id}/issue`, owner, { incomeAccountId: salesIncome.id });
check('invoice: issuing posts a real ledger entry 201', issued.status === 201 && issued.body.status === 'ISSUED' && !!issued.body.journalEntryId, issued.body);

const doubleIssue = await api('POST', `${W}/invoices/${draft.body.id}/issue`, owner, { incomeAccountId: salesIncome.id });
check('invoice: cannot issue an already-issued invoice 400', doubleIssue.status === 400, doubleIssue.body);

const pdf = await fetch(`${BASE}${W}/invoices/${draft.body.id}/pdf`, { headers: { authorization: `Bearer ${owner}` } });
const pdfBuffer = Buffer.from(await pdf.arrayBuffer());
check('invoice: PDF downloads and is a real PDF', pdf.status === 200 && pdfBuffer.slice(0, 4).toString() === '%PDF' && pdfBuffer.length > 500, { status: pdf.status, len: pdfBuffer.length });

const paid = await api('POST', `${W}/invoices/${draft.body.id}/mark-paid`, owner, { toAccountId: cashAccount.id });
check('invoice: mark paid 201', paid.status === 201 && paid.body.status === 'PAID', paid.body);

const balance = await api('GET', `${W}/accounts/${cashAccount.id}/statement`, owner);
check('invoice: cash account statement reflects the payment', balance.body.closingBalance === '3200.0000', balance.body);

// A second draft, left as a draft, to prove delete only works on drafts.
const draft2 = await api('POST', `${W}/invoices`, owner, { issueDate: new Date().toISOString(), items: [{ description: 'Test item', quantity: '1', unitPrice: '10' }] });
const deletedDraft = await api('DELETE', `${W}/invoices/${draft2.body.id}`, owner);
check('invoice: a draft can be deleted 204', deletedDraft.status === 204, deletedDraft.status);
const deleteIssued = await api('DELETE', `${W}/invoices/${draft.body.id}`, owner);
check('invoice: an issued invoice cannot be deleted 400', deleteIssued.status === 400, deleteIssued.body);

// Cross-tenant
const intruderEmail = `p2-intruder-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: intruderEmail, password: 'TangentTest12345', fullName: `Intruder ${run}` });
const intruderToken = await login(intruderEmail);
const intruderList = await api('GET', `${W}/invoices`, intruderToken);
check('invoice: intruder cannot list 403', intruderList.status === 403, intruderList.body);

// === Item 6: Saved Reports ======================================================
const savedReport = await api('POST', `${W}/saved-reports`, owner, { name: 'Monthly P&L', reportType: 'financial-summary', params: { period: 'thisMonth' } });
check('savedReports: create 201', savedReport.status === 201 && savedReport.body.name === 'Monthly P&L', savedReport.body);

const savedList = await api('GET', `${W}/saved-reports`, owner);
check('savedReports: list shows it', savedList.status === 200 && savedList.body.length === 1, savedList.body);

// Opening it just re-runs the real, already-guarded report endpoint.
const reopened = await api('GET', `${W}/analytics/${savedList.body[0].reportType}?${new URLSearchParams(savedList.body[0].params).toString()}`, owner);
check('savedReports: opening it re-runs the real report 200', reopened.status === 200, reopened.status);

const deletedSaved = await api('DELETE', `${W}/saved-reports/${savedReport.body.id}`, owner);
check('savedReports: delete 204', deletedSaved.status === 204, deletedSaved.status);

console.log(`\n${passed} passed, ${failures.length} failed`);
if (failures.length) {
  console.log('Failures:', failures);
  process.exit(1);
}
