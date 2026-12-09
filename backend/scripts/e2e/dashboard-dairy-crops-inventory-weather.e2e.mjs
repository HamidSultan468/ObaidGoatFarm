// Live E2E for: Dashboard customization (restored), Milk Records, Crops,
// Inventory, and Weather (2026-11-07).
// Usage (backend running): node scripts/e2e/dashboard-dairy-crops-inventory-weather.e2e.mjs http://localhost:3000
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
// Dedicated workspace — dashboard-layout's "set workspace default" is
// persistent, so a shared workspace across runs would make later runs'
// "reset falls back to the built-in default" assertion fail against an
// earlier run's leftover default (correct behavior, just not safe to
// assert against shared state — see DECISIONS.md D056).
const created = await api('POST', '/workspaces', owner, { name: `Combo Test ${run}` });
const ws = created.body;
const W = `/workspaces/${ws.id}`;

// === Dashboard layout (restored D056/D058) ==================================
const initial = await api('GET', `${W}/dashboard-layout`, owner);
check('dashboard-layout: built-in default for a new user', initial.status === 200 && initial.body.some((w) => w.widgetId === 'financial_report'), initial.body);

const staffEmail = `combo-staff-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: staffEmail, password: 'TangentTest12345', fullName: `Combo Staff ${run}` });
await api('POST', `${W}/members`, owner, { email: staffEmail, role: 'STAFF' });
const staffToken = await login(staffEmail);
const staffLayout = await api('GET', `${W}/dashboard-layout`, staffToken);
check('dashboard-layout: STAFF never sees financial_report', !staffLayout.body.some((w) => w.widgetId === 'financial_report'), staffLayout.body);

const save = await api('POST', `${W}/dashboard-layout`, staffToken, {
  items: [
    { widgetId: 'quick_actions', positionOrder: 0, column: 0, size: 'LARGE', isVisible: true },
    { widgetId: 'notifications', positionOrder: 1, column: 0, size: 'MEDIUM', isVisible: false },
  ],
});
check('dashboard-layout: STAFF saves a custom layout', (save.status === 200 || save.status === 201) && save.body.find((w) => w.widgetId === 'quick_actions')?.column === 0, save.body);

const reset = await api('POST', `${W}/dashboard-layout/reset`, staffToken);
check('dashboard-layout: reset restores the built-in default', reset.body.find((w) => w.widgetId === 'quick_actions')?.column === 0, reset.body);

const staffSetDefault = await api('PUT', `${W}/dashboard-layout/default`, staffToken, { items: [] });
check('dashboard-layout: STAFF cannot set the workspace default 403', staffSetDefault.status === 403, staffSetDefault.body);

// === Milk Records =============================================================
const animal = await api('POST', `${W}/animals`, owner, { tagNumber: `MILK-${run}`, sex: 'FEMALE' });
check('milk: create animal 201', animal.status === 201, animal.body);

const milk1 = await api('POST', `${W}/milk-records`, owner, { animalId: animal.body.id, recordDate: new Date(Date.now() - 86400000).toISOString(), quantityL: '3.50' });
check('milk: record created 201', milk1.status === 201 && milk1.body.quantityL === '3.50', milk1.body);
const milk2 = await api('POST', `${W}/milk-records`, owner, { animalId: animal.body.id, recordDate: new Date().toISOString(), quantityL: '2.25' });
check('milk: second record created 201', milk2.status === 201, milk2.body);

const milkList = await api('GET', `${W}/milk-records?animalId=${animal.body.id}`, owner);
check('milk: list filters by animal', milkList.status === 200 && milkList.body.length === 2, milkList.body.length);

const milkSummary = await api('GET', `${W}/milk-records/summary?days=7`, owner);
check('milk: summary totals 5.75L across 2 records', milkSummary.status === 200 && milkSummary.body.totalLiters === '5.75' && milkSummary.body.recordCount === 2, milkSummary.body);

const staffMilk = await api('DELETE', `${W}/milk-records/${milk1.body.id}`, staffToken);
check('milk: STAFF cannot delete a record (RECORD_MANAGERS only) 403', staffMilk.status === 403, staffMilk.body);
const delMilk = await api('DELETE', `${W}/milk-records/${milk1.body.id}`, owner);
check('milk: owner deletes a record 200', delMilk.status === 200, delMilk.status);

// === Crops =====================================================================
const parcel = await api('POST', `${W}/land`, owner, { name: `Field ${run}`, areaValue: '5', areaUnit: 'ACRE' });
const crop = await api('POST', `${W}/crops`, owner, { name: 'Wheat', landParcelId: parcel.body.id, areaValue: '2.5', areaUnit: 'ACRE', status: 'GROWING' });
check('crops: create tied to a parcel 201', crop.status === 201 && crop.body.landParcel.id === parcel.body.id, crop.body);

const badParcel = await api('POST', `${W}/crops`, owner, { name: 'Bad', landParcelId: 'not-a-real-id', areaValue: '1', areaUnit: 'ACRE' });
check('crops: invalid landParcelId rejected 400', badParcel.status === 400, badParcel.body);

const cropList = await api('GET', `${W}/crops?status=GROWING`, owner);
check('crops: filter by status', cropList.body.length === 1 && cropList.body[0].id === crop.body.id, cropList.body);

const cropSummary = await api('GET', `${W}/crops/summary`, owner);
check('crops: summary counts active crops', cropSummary.body.activeCount === 1, cropSummary.body);

const harvest = await api('PATCH', `${W}/crops/${crop.body.id}`, owner, { status: 'HARVESTED', harvestedDate: new Date().toISOString(), yieldQuantity: '1200', yieldUnit: 'kg' });
check('crops: mark harvested with yield', harvest.status === 200 && harvest.body.status === 'HARVESTED' && harvest.body.yieldQuantity === '1200.0000', harvest.body);

const cropSummaryAfter = await api('GET', `${W}/crops/summary`, owner);
check('crops: summary excludes harvested crops', cropSummaryAfter.body.activeCount === 0, cropSummaryAfter.body);

const staffDeleteCrop = await api('DELETE', `${W}/crops/${crop.body.id}`, staffToken);
check('crops: STAFF cannot delete (RECORD_MANAGERS only) 403', staffDeleteCrop.status === 403, staffDeleteCrop.body);

// === Inventory =================================================================
const item = await api('POST', `${W}/inventory`, owner, { name: 'Goat Feed', category: 'Feed', quantity: '5', unit: 'kg', lowStockThreshold: '10' });
check('inventory: create item 201', item.status === 201 && item.body.quantity === '5.000', item.body);

const lowStock = await api('GET', `${W}/inventory/low-stock`, owner);
check('inventory: low-stock includes the item (5 <= threshold 10)', lowStock.body.some((i) => i.id === item.body.id), lowStock.body);

const restock = await api('PATCH', `${W}/inventory/${item.body.id}`, owner, { quantity: '50' });
check('inventory: restocked above threshold', restock.status === 200 && restock.body.quantity === '50.000', restock.body);

const lowStockAfter = await api('GET', `${W}/inventory/low-stock`, owner);
check('inventory: no longer in low-stock after restocking', !lowStockAfter.body.some((i) => i.id === item.body.id), lowStockAfter.body);

const staffCreateItem = await api('POST', `${W}/inventory`, staffToken, { name: 'x', category: 'y', quantity: '1', unit: 'kg' });
check('inventory: STAFF can create (RECORD_WRITERS) 201', staffCreateItem.status === 201, staffCreateItem.body);

const delItem = await api('DELETE', `${W}/inventory/${item.body.id}`, owner);
check('inventory: owner deletes an item 200', delItem.status === 200, delItem.status);

// === Weather (Open-Meteo — real network call, genuinely live data) ===========
const noLocation = await api('GET', `${W}/weather`, owner);
check('weather: 404 before a location is set', noLocation.status === 404, noLocation.body);

const setLocation = await api('PUT', `${W}/weather/location`, owner, { location: 'Lahore, Pakistan' });
check('weather: set a real location 200', setLocation.status === 200 && typeof setLocation.body.current.temperatureC === 'number', setLocation.body);
check('weather: 4-day daily forecast returned', Array.isArray(setLocation.body.daily) && setLocation.body.daily.length === 4, setLocation.body.daily?.length);

const staffSetLocation = await api('PUT', `${W}/weather/location`, staffToken, { location: 'Karachi' });
check('weather: STAFF cannot set location (OWNER/ADMIN only) 403', staffSetLocation.status === 403, staffSetLocation.body);

const getForecast = await api('GET', `${W}/weather`, staffToken);
check('weather: any member can read the forecast', getForecast.status === 200 && getForecast.body.location.includes('Lahore'), getForecast.body);

const badLocation = await api('PUT', `${W}/weather/location`, owner, { location: 'Xyzzynotarealplace12345' });
check('weather: unrecognized location rejected 400', badLocation.status === 400, badLocation.body);

const clearLocation = await api('DELETE', `${W}/weather/location`, owner);
check('weather: clear location 200', clearLocation.status === 200, clearLocation.status);
const afterClear = await api('GET', `${W}/weather`, owner);
check('weather: 404 again after clearing', afterClear.status === 404, afterClear.status);

// === Cross-tenant isolation ====================================================
const intruder = await login('intruder@tangentsmart.test');
check('milk: intruder cannot list 403', (await api('GET', `${W}/milk-records`, intruder)).status === 403, null);
check('crops: intruder cannot list 403', (await api('GET', `${W}/crops`, intruder)).status === 403, null);
check('inventory: intruder cannot list 403', (await api('GET', `${W}/inventory`, intruder)).status === 403, null);

console.log(`\n${passed} passed, ${failures.length} failed`);
if (failures.length) { console.log('Failures:', failures); process.exit(1); }
