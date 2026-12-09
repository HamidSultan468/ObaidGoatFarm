// Live E2E for Customers & Suppliers Notifications + Delivery Tracking,
// and the "Top 3 Businesses" farming-tips CMS (2026-11-06).
// Usage (backend running): node scripts/e2e/contacts-notifications-tips.e2e.mjs http://localhost:3000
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

const owner = await login('owner@tangentsmart.test');
const workspaces = (await api('GET', '/workspaces', owner)).body;
const ws = (Array.isArray(workspaces) ? workspaces : workspaces.workspaces ?? []).map((w) => w.workspace ?? w).find((w) => w.name === 'Chawli Smart Farms');
const W = `/workspaces/${ws.id}`;

// --- Contact creation notification -----------------------------------------
const customer = await api('POST', `${W}/contacts`, owner, { type: 'CUSTOMER', name: `Customer ${run}` });
check('create customer 201', customer.status === 201, customer.body);
const supplier = await api('POST', `${W}/contacts`, owner, { type: 'SUPPLIER', name: `Supplier ${run}` });
check('create supplier 201', supplier.status === 201, supplier.body);

const notifs1 = (await api('GET', '/notifications?unread=true', owner)).body;
check('"New customer added" notification fired', notifs1.some((n) => n.category === 'CONTACT_ACTIVITY' && n.title.includes(`New customer added: Customer ${run}`)), notifs1.length);
check('"New supplier added" notification fired', notifs1.some((n) => n.category === 'CONTACT_ACTIVITY' && n.title.includes(`New supplier added: Supplier ${run}`)), notifs1.length);
await api('POST', '/notifications/read-all', owner);

// --- Payment received notification (income tagged to the customer) ---------
const accounts = (await api('GET', `${W}/accounts`, owner)).body;
const cash = accounts.find((a) => a.code === '1000');
const sales = accounts.find((a) => a.code === '4000');
const income = await api('POST', `${W}/transactions/income`, owner, {
  toAccountId: cash.id,
  incomeAccountId: sales.id,
  amount: '500.00',
  contactId: customer.body.id,
});
check('record income tagged to customer 201', income.status === 201, income.body);
const notifs2 = (await api('GET', '/notifications?unread=true', owner)).body;
check('"Payment received" notification fired for the customer, not the supplier', notifs2.some((n) => n.category === 'CONTACT_ACTIVITY' && n.title.includes(`Payment received from Customer ${run}`)), notifs2.length);

const expenseAcc = accounts.find((a) => a.code === '5000');
await api('POST', '/notifications/read-all', owner);
const expense = await api('POST', `${W}/transactions/expense`, owner, {
  fromAccountId: cash.id,
  expenseAccountId: expenseAcc.id,
  amount: '200.00',
  contactId: supplier.body.id,
});
check('record expense tagged to supplier 201', expense.status === 201, expense.body);
const notifs3 = (await api('GET', '/notifications?unread=true', owner)).body;
check('no "Payment received" notification for a SUPPLIER-tagged expense', !notifs3.some((n) => n.title.includes('Payment received')), notifs3.length);

// --- Delivery tracking -------------------------------------------------------
const orderDate = new Date().toISOString();
const futureDue = new Date(Date.now() + 3 * 24 * 60 * 60 * 1000).toISOString();
const delivery = await api('POST', `${W}/contacts/${supplier.body.id}/deliveries`, owner, { orderDate, expectedDeliveryDate: futureDue });
check('create delivery 201, defaults to PENDING', delivery.status === 201 && delivery.body.status === 'PENDING', delivery.body);

const list = await api('GET', `${W}/contacts/${supplier.body.id}/deliveries`, owner);
check('list deliveries for the supplier', list.status === 200 && list.body.length === 1, list.body);

const markDelivered = await api('PATCH', `${W}/contacts/${supplier.body.id}/deliveries/${delivery.body.id}`, owner, { status: 'DELIVERED' });
check('mark delivered sets deliveredAt', markDelivered.status === 200 && markDelivered.body.status === 'DELIVERED' && markDelivered.body.deliveredAt !== null, markDelivered.body);

// A second, already-overdue delivery for the cron "late" check.
const pastDue = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
const lateDelivery = await api('POST', `${W}/contacts/${supplier.body.id}/deliveries`, owner, { orderDate, expectedDeliveryDate: pastDue });
await api('POST', '/notifications/read-all', owner);
const runRules = await api('POST', `${W}/notification-rules/run`, owner);
check('rules run succeeds', runRules.status === 201 || runRules.status === 200, runRules.body);
const notifs4 = (await api('GET', '/notifications?unread=true', owner)).body;
check('"Delivery late" warning fired for the overdue delivery', notifs4.some((n) => n.category === 'CONTACT_ACTIVITY' && n.title.includes('Delivery late')), notifs4.length);

const intruder = await login('intruder@tangentsmart.test');
const intruderDeliveries = await api('GET', `${W}/contacts/${supplier.body.id}/deliveries`, intruder);
check('intruder (non-member) cannot list deliveries 403', intruderDeliveries.status === 403, intruderDeliveries.status);

// --- Farming tips CMS ---------------------------------------------------------
const createTip = await api('POST', `${W}/farming-tips`, owner, {
  category: 'GOAT_FARM',
  title: `Tip ${run}`,
  body: 'Rotate pasture every two weeks for healthier goats.',
  readMoreUrl: 'https://example.com/goat-tips',
});
check('owner creates a farming tip 201', createTip.status === 201 && createTip.body.isActive === true, createTip.body);

const staffEmail = `tip-staff-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: staffEmail, password: 'TangentTest12345', fullName: `Tip Staff ${run}` });
await api('POST', `${W}/members`, owner, { email: staffEmail, role: 'STAFF' });
const staffToken = await login(staffEmail);
const staffCreateTip = await api('POST', `${W}/farming-tips`, staffToken, { category: 'DAIRY_FARM', title: 'x', body: 'y' });
check('STAFF cannot create a tip 403', staffCreateTip.status === 403, staffCreateTip.body);

const topThree = await api('GET', `${W}/farming-tips/top-three`, staffToken);
check('any member can read the top-three (STAFF)', topThree.status === 200 && topThree.body.some((t) => t.title === `Tip ${run}`), topThree.body);

const createNewerTip = await api('POST', `${W}/farming-tips`, owner, { category: 'GOAT_FARM', title: `Tip ${run} v2`, body: 'A newer tip replaces the shown one.' });
const topThreeAfter = await api('GET', `${W}/farming-tips/top-three`, owner);
const goatTip = topThreeAfter.body.find((t) => t.category === 'GOAT_FARM');
check('top-three shows the newest tip per category', goatTip?.title === `Tip ${run} v2`, goatTip);

const update = await api('PATCH', `${W}/farming-tips/${createTip.body.id}`, owner, { isActive: false });
check('owner deactivates the older tip', update.status === 200 && update.body.isActive === false, update.body);

const del = await api('DELETE', `${W}/farming-tips/${createNewerTip.body.id}`, owner);
check('owner deletes a tip 200', del.status === 200, del.status);

console.log(`\n${passed} passed, ${failures.length} failed`);
if (failures.length) { console.log('Failures:', failures); process.exit(1); }
