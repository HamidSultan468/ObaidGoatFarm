// Live E2E for Staff Task Assignment (2026-11-06).
// Usage (backend running): node scripts/e2e/staff-tasks.e2e.mjs http://localhost:3000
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

// --- Register a staff member + an accountant for this run ------------------
const staffEmail = `task-staff-${run}@tangentsmart.test`;
const accountantEmail = `task-accountant-${run}@tangentsmart.test`;
await api('POST', '/auth/register', null, { email: staffEmail, password: 'TangentTest12345', fullName: `Task Staff ${run}` });
await api('POST', '/auth/register', null, { email: accountantEmail, password: 'TangentTest12345', fullName: `Task Accountant ${run}` });
const staffToken = await login(staffEmail);
const accountantToken = await login(accountantEmail);
const members = (await api('GET', `${W}/members`, owner)).body;
const staffInvite = await api('POST', `${W}/members`, owner, { email: staffEmail, role: 'STAFF' });
const accountantInvite = await api('POST', `${W}/members`, owner, { email: accountantEmail, role: 'ACCOUNTANT' });
check('invite STAFF 201', staffInvite.status === 201, staffInvite.body);
check('invite ACCOUNTANT 201', accountantInvite.status === 201, accountantInvite.body);

const staffMe = (await api('GET', '/auth/me', staffToken)).body;
const staffUserId = staffMe.id;

// --- Create a task -----------------------------------------------------------
const dueAt = new Date(Date.now() + 2 * 24 * 60 * 60 * 1000).toISOString();
const create = await api('POST', `${W}/staff-tasks`, owner, {
  title: `Feed goats ${run}`,
  description: 'Morning feed round',
  assignedToUserId: staffUserId,
  priority: 'HIGH',
  module: 'GOAT_FARM',
  dueAt,
});
check('owner creates a task 201', create.status === 201 && create.body.status === 'PENDING', create.body);
const taskId = create.body.id;

// Staff got an in-app notification for the assignment.
const staffNotifs = (await api('GET', '/notifications?unread=true', staffToken)).body;
check('assignee notified of the new task', staffNotifs.some((n) => n.category === 'STAFF_TASK' && n.title.includes('New task assigned')), staffNotifs);

// --- Visibility ---------------------------------------------------------------
const staffList = (await api('GET', `${W}/staff-tasks`, staffToken)).body;
check('staff sees only their own tasks', staffList.length === 1 && staffList[0].id === taskId, staffList);

const accountantList = (await api('GET', `${W}/staff-tasks`, accountantToken)).body;
check('accountant sees every task (view-only)', accountantList.some((t) => t.id === taskId), accountantList.length);

const accountantAssign = await api('POST', `${W}/staff-tasks`, accountantToken, {
  title: 'Should be rejected',
  assignedToUserId: staffUserId,
  dueAt,
});
check('accountant cannot assign a task 403', accountantAssign.status === 403, accountantAssign.body);

const accountantStatus = await api('PATCH', `${W}/staff-tasks/${taskId}/status`, accountantToken, { status: 'IN_PROGRESS' });
check('accountant cannot update status (view-only) 403', accountantStatus.status === 403, accountantStatus.body);

// Cross-tenant/other-workspace staff cannot see or touch this task.
const intruder = await login('intruder@tangentsmart.test');
const intruderPeek = await api('GET', `${W}/staff-tasks/${taskId}`, intruder);
check('intruder (non-member) cannot view the task 403', intruderPeek.status === 403, intruderPeek.status);

// --- Status transitions (forward-only) ----------------------------------------
const skipToDone = await api('PATCH', `${W}/staff-tasks/${taskId}/status`, staffToken, { status: 'DONE' });
check('staff can skip PENDING -> DONE directly (allowed transition)', skipToDone.status === 200 && skipToDone.body.status === 'DONE', skipToDone.body);

const backwards = await api('PATCH', `${W}/staff-tasks/${taskId}/status`, staffToken, { status: 'IN_PROGRESS' });
check('DONE -> IN_PROGRESS (backwards) rejected 400', backwards.status === 400, backwards.body);

// Admin got notified the task was completed.
const ownerNotifs = (await api('GET', '/notifications?unread=true', owner)).body;
check('owner notified the task was completed', ownerNotifs.some((n) => n.category === 'STAFF_TASK' && n.title.includes('Task done by')), ownerNotifs);

// A second task to exercise normal forward-only progression and "other member's task" rejection.
const create2 = await api('POST', `${W}/staff-tasks`, owner, { title: `Second task ${run}`, assignedToUserId: staffUserId, dueAt });
const task2 = create2.body.id;
const toInProgress = await api('PATCH', `${W}/staff-tasks/${task2}/status`, staffToken, { status: 'IN_PROGRESS' });
check('PENDING -> IN_PROGRESS allowed', toInProgress.status === 200 && toInProgress.body.status === 'IN_PROGRESS', toInProgress.body);

const ownerAsAssignee = await api('PATCH', `${W}/staff-tasks/${task2}/status`, owner, { status: 'DONE' });
check('owner cannot update status of someone else\'s task via the self-service endpoint 403', ownerAsAssignee.status === 403, ownerAsAssignee.body);

// Owner/Admin CAN set any status via the full edit endpoint.
const ownerEdit = await api('PATCH', `${W}/staff-tasks/${task2}`, owner, { status: 'DONE', priority: 'LOW' });
check('owner edits status + priority via PATCH', ownerEdit.status === 200 && ownerEdit.body.status === 'DONE' && ownerEdit.body.priority === 'LOW', ownerEdit.body);

// --- Reassign + filters + search ----------------------------------------------
const ownerMember = members.find((m) => m.user.email === 'owner@tangentsmart.test');
const reassign = await api('PATCH', `${W}/staff-tasks/${task2}`, owner, { assignedToUserId: ownerMember.user.id });
check('owner reassigns a task', reassign.status === 200 && reassign.body.assignedTo.id === ownerMember.user.id, reassign.body);

const filterDone = await api('GET', `${W}/staff-tasks?status=DONE`, owner);
check('filter by status=DONE', filterDone.body.every((t) => t.status === 'DONE') && filterDone.body.length >= 2, filterDone.body.length);

const search = await api('GET', `${W}/staff-tasks?search=${encodeURIComponent(run)}`, owner);
check('search by title matches both seeded tasks', search.body.length === 2, search.body.length);

const invalidAssignee = await api('POST', `${W}/staff-tasks`, owner, { title: 'Bad assignee', assignedToUserId: 'not-a-real-id', dueAt });
check('assigning to a non-existent user rejected (400/404)', [400, 404].includes(invalidAssignee.status), invalidAssignee.body);

// --- Delete --------------------------------------------------------------------
const del = await api('DELETE', `${W}/staff-tasks/${taskId}`, owner);
check('owner deletes a task 200', del.status === 200, del.status);
const afterDelete = await api('GET', `${W}/staff-tasks/${taskId}`, owner);
check('deleted task 404 afterward', afterDelete.status === 404, afterDelete.status);

console.log(`\n${passed} passed, ${failures.length} failed`);
if (failures.length) { console.log('Failures:', failures); process.exit(1); }
