// Live E2E for Household Accounts (2026-12-02).
// Usage (backend running): node scripts/e2e/household.e2e.mjs http://localhost:3000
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

// Fresh workspace for this run so we never collide with other test data.
const ownerEmail = `household-owner-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: ownerEmail, password: 'TangentTest12345', fullName: `Household Owner ${run}` });
const owner = await login(ownerEmail);
const ws = await api('POST', '/workspaces', owner, { name: `Household Test ${run}` });
const W = `/workspaces/${ws.body.id}`;

const staffEmail = `household-staff-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: staffEmail, password: 'TangentTest12345', fullName: `Household Staff ${run}` });
await api('POST', `${W}/members`, owner, { email: staffEmail, role: 'STAFF' });
const staffToken = await login(staffEmail);

const intruderEmail = `household-intruder-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: intruderEmail, password: 'TangentTest12345', fullName: `Intruder ${run}` });
const intruderToken = await login(intruderEmail);

const accounts = await api('GET', `${W}/household/accounts`, owner);
check('household: accounts auto-seeded', accounts.status === 200 && accounts.body.length === 10, accounts.body);
const cash = accounts.body.find((a) => a.name === 'Household Cash');
const salary = accounts.body.find((a) => a.name === 'Salary');
const groceries = accounts.body.find((a) => a.name === 'Groceries');
check('household: seeded accounts are isHousehold', cash?.isHousehold === true, cash);

const staffAccounts = await api('GET', `${W}/household/accounts`, staffToken);
check('household: STAFF cannot view accounts (OWNER/ADMIN only) 403', staffAccounts.status === 403, staffAccounts.body);

const income = await api('POST', `${W}/household/income`, owner, { toAccountId: cash.id, incomeAccountId: salary.id, amount: '50000.00', memo: 'Monthly salary' });
check('household: record income 201', income.status === 201 && income.body.isHousehold === true, income.body);

const expense = await api('POST', `${W}/household/expense`, owner, { fromAccountId: cash.id, expenseAccountId: groceries.id, amount: '4500.50', memo: 'Weekly groceries' });
check('household: record expense 201', expense.status === 201, expense.body);

const staffIncome = await api('POST', `${W}/household/income`, staffToken, { toAccountId: cash.id, incomeAccountId: salary.id, amount: '100.00' });
check('household: STAFF cannot record income (OWNER/ADMIN only) 403', staffIncome.status === 403, staffIncome.body);

// Using a farm account (not a household one) must be rejected — keeps the books separate.
const farmAccounts = await api('GET', `${W}/accounts`, owner);
const farmCash = farmAccounts.body.find((a) => a.kind === 'CASH' && a.isHousehold !== true);
const mixedBooks = await api('POST', `${W}/household/income`, owner, { toAccountId: farmCash.id, incomeAccountId: salary.id, amount: '10.00' });
check('household: posting against a farm account is rejected 400', mixedBooks.status === 400, mixedBooks.body);

const list = await api('GET', `${W}/household`, owner);
check('household: list shows both entries', list.status === 200 && list.body.length === 2, list.body.length);

const summary = await api('GET', `${W}/household/summary?days=30`, owner);
check('household: summary totals', summary.status === 200 && summary.body.totalIncome === '50000.00' && summary.body.totalExpense === '4500.50' && summary.body.net === '45499.50', summary.body);

const reversed = await api('POST', `${W}/household/${expense.body.id}/reverse`, owner);
check('household: reverse the expense 201', reversed.status === 201 && reversed.body.isHousehold === true, reversed.body);

const summaryAfterReverse = await api('GET', `${W}/household/summary?days=30`, owner);
check('household: summary reflects the reversal', summaryAfterReverse.body.totalExpense === '0.00', summaryAfterReverse.body);

const intruderList = await api('GET', `${W}/household`, intruderToken);
check('household: intruder (non-member) cannot list 403', intruderList.status === 403, intruderList.body);

console.log(`\n${passed} passed, ${failures.length} failed`);
if (failures.length) {
  console.log('Failures:', failures);
  process.exit(1);
}
