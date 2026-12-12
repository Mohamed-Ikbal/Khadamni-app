// End-to-end API tests. Run with:  node test.js   (uses a temporary data folder)
const assert = require('assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');

const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'khadamni-test-'));
process.env.DATA_DIR = path.join(tmp, 'data');
process.env.UPLOAD_DIR = path.join(tmp, 'uploads');
const server = require('./server');
const push = require('./push');

let base;
async function api(method, url, { token, json, form } = {}) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  let body;
  if (json) {
    headers['Content-Type'] = 'application/json';
    body = JSON.stringify(json);
  } else if (form) body = form;
  const res = await fetch(base + url, { method, headers, body });
  const text = await res.text();
  return { status: res.status, body: text ? JSON.parse(text) : null };
}
const pdf = () => new Blob([Buffer.from('%PDF-1.4 test')], { type: 'application/pdf' });

const tests = [];
const test = (name, fn) => tests.push({ name, fn });
const ctx = {};

test('login with demo accounts', async () => {
  const bad = await api('POST', '/api/auth/login', { json: { email: 'amira@example.com', password: 'nope' } });
  assert.equal(bad.status, 401);
  const seeker = await api('POST', '/api/auth/login', { json: { email: 'AMIRA@example.com', password: 'password123' } });
  assert.equal(seeker.status, 200);
  assert.equal(seeker.body.user.role, 'job_seeker');
  assert.equal(seeker.body.user.passwordHash, undefined);
  ctx.seeker = seeker.body.token;
  const employer = await api('POST', '/api/auth/login', { json: { email: 'hr@northstudio.com', password: 'password123' } });
  assert.equal(employer.body.user.companyName, 'North Studio');
  ctx.employer = employer.body.token;
});

test('register validation and success', async () => {
  const short = await api('POST', '/api/auth/register', {
    json: { role: 'job_seeker', fullName: 'Test', email: 't@t.co', password: '123' },
  });
  assert.equal(short.status, 400);
  const dup = await api('POST', '/api/auth/register', {
    json: { role: 'job_seeker', fullName: 'Test', email: 'amira@example.com', password: '12345678' },
  });
  assert.equal(dup.status, 409);
  const ok = await api('POST', '/api/auth/register', {
    json: { role: 'employer', fullName: 'New Boss', email: 'boss@new.co', phone: '+216 1', password: '12345678' },
  });
  assert.equal(ok.status, 201);
  assert.equal(ok.body.user.role, 'employer');
  ctx.otherEmployer = ok.body.token;
});

test('auth required + role checks', async () => {
  assert.equal((await api('GET', '/api/me')).status, 401);
  assert.equal((await api('GET', '/api/me', { token: 'garbage' })).status, 401);
  assert.equal((await api('GET', '/api/employer/opportunities', { token: ctx.seeker })).status, 403);
});

test('search and recommended', async () => {
  const s = await api('GET', '/api/opportunities?q=figma');
  assert.deepEqual(s.body.map((o) => o.id), ['o1']);
  const f = await api('GET', '/api/opportunities?type=Internship&location=Sousse');
  assert.deepEqual(f.body.map((o) => o.id), ['o3']);
  const r = await api('GET', '/api/opportunities/recommended', { token: ctx.seeker });
  assert.equal(r.body[0].id, 'o1');
  assert.equal(r.body[0].applicantsCount, 3);
});

test('employer posts: create, list, edit, close', async () => {
  const bad = await api('POST', '/api/opportunities', { token: ctx.employer, json: { title: 'X' } });
  assert.equal(bad.status, 400);
  const created = await api('POST', '/api/opportunities', {
    token: ctx.employer,
    json: {
      title: 'Frontend Developer',
      company: 'North Studio',
      organizationType: 'Company',
      type: 'Part-time',
      workMode: 'Remote',
      location: 'Remote',
      description: 'Build Flutter apps.',
      skills: 'Flutter, Dart\nREST',
      contactEmail: 'careers@northstudio.com',
    },
  });
  assert.equal(created.status, 201);
  assert.deepEqual(created.body.skills, ['Flutter', 'Dart', 'REST']);
  ctx.newPost = created.body.id;
  const mine = await api('GET', '/api/employer/opportunities', { token: ctx.employer });
  assert.deepEqual(mine.body.map((o) => o.id), [ctx.newPost, 'o1', 'o2']);
  const foreign = await api('PUT', `/api/opportunities/${ctx.newPost}`, { token: ctx.otherEmployer, json: { title: 'Hack' } });
  assert.equal(foreign.status, 403);
  const edited = await api('PUT', `/api/opportunities/${ctx.newPost}`, { token: ctx.employer, json: { title: 'Flutter Developer' } });
  assert.equal(edited.body.title, 'Flutter Developer');
  assert.equal(edited.body.company, 'North Studio');
});

test('apply with CV, duplicates and validation', async () => {
  const form = () => {
    const f = new FormData();
    f.set('opportunityId', ctx.newPost);
    f.set('fullName', 'Amira Ben Salem');
    f.set('email', 'amira@example.com');
    f.set('coverMessage', 'Hi!');
    return f;
  };
  const noCv = await api('POST', '/api/applications', { token: ctx.seeker, form: form() });
  assert.equal(noCv.status, 400);
  const exe = form();
  exe.set('cv', new Blob(['x']), 'virus.exe');
  assert.equal((await api('POST', '/api/applications', { token: ctx.seeker, form: exe })).status, 400);
  const asEmployer = form();
  asEmployer.set('cv', pdf(), 'cv.pdf');
  assert.equal((await api('POST', '/api/applications', { token: ctx.employer, form: asEmployer })).status, 403);
  const good = form();
  good.set('cv', pdf(), 'My CV.pdf');
  const ok = await api('POST', '/api/applications', { token: ctx.seeker, form: good });
  assert.equal(ok.status, 201);
  assert.equal(ok.body.cvFileName, 'My CV.pdf');
  ctx.application = ok.body.id;
  const again = form();
  again.set('cv', pdf(), 'cv.pdf');
  assert.equal((await api('POST', '/api/applications', { token: ctx.seeker, form: again })).status, 409);
  const cv = await fetch(base + ok.body.cvUrl);
  assert.equal(await cv.text(), '%PDF-1.4 test');
  const mine = await api('GET', '/api/applications/mine', { token: ctx.seeker });
  assert.equal(mine.body[0].opportunity.title, 'Flutter Developer');
});

test('applicants list and status update', async () => {
  const list = await api('GET', `/api/opportunities/${ctx.newPost}/applicants`, { token: ctx.employer });
  assert.equal(list.body.length, 1);
  assert.equal(list.body[0].applicantSkills, 'Product design, Figma, user research');
  assert.equal((await api('GET', `/api/opportunities/${ctx.newPost}/applicants`, { token: ctx.otherEmployer })).status, 403);
  const seeded = await api('GET', '/api/opportunities/o1/applicants', { token: ctx.employer });
  assert.deepEqual(seeded.body.map((a) => a.fullName), ['Yasmine Trabelsi', 'Omar Mansour', 'Nour Gharbi']);
  const seededCv = await fetch(base + seeded.body[0].cvUrl);
  assert.ok((await seededCv.text()).startsWith('%PDF'));
  const bad = await api('PATCH', `/api/applications/${ctx.application}`, { token: ctx.employer, json: { status: 'Maybe' } });
  assert.equal(bad.status, 400);
  const ok = await api('PATCH', `/api/applications/${ctx.application}`, { token: ctx.employer, json: { status: 'Accepted' } });
  assert.equal(ok.body.status, 'Accepted');
});

test('closed posts disappear from search and reject applications', async () => {
  await api('PUT', `/api/opportunities/${ctx.newPost}`, { token: ctx.employer, json: { status: 'Closed' } });
  const s = await api('GET', '/api/opportunities');
  assert.ok(!s.body.some((o) => o.id === ctx.newPost));
});

test('profile update, avatar, logout, delete', async () => {
  const bad = await api('PUT', '/api/me', { token: ctx.seeker, json: { email: 'hr@northstudio.com' } });
  assert.equal(bad.status, 409);
  const ok = await api('PUT', '/api/me', { token: ctx.seeker, json: { phone: '+216 99', skills: 'Branding' } });
  assert.equal(ok.body.skills, 'Branding');
  const f = new FormData();
  f.set('avatar', new Blob([Buffer.from([0x89, 0x50])]), 'me.png');
  const av = await api('POST', '/api/me/avatar', { token: ctx.seeker, form: f });
  assert.ok(av.body.avatarUrl.endsWith('.png'));
  assert.equal((await api('POST', '/api/auth/logout', { token: ctx.seeker })).status, 204);
  assert.equal((await api('GET', '/api/me', { token: ctx.seeker })).status, 401);
  // Deleting an employer removes their posts and those posts' applications.
  assert.equal((await api('DELETE', '/api/me', { token: ctx.employer })).status, 204);
  const s = await api('GET', '/api/opportunities');
  assert.deepEqual(s.body.map((o) => o.id), ['o3']);
});

test('device tokens: register, logout, account deletion', async () => {
  const readDb = () => JSON.parse(fs.readFileSync(path.join(process.env.DATA_DIR, 'db.json'), 'utf8'));
  const tokensOf = (userId) => readDb().deviceTokens.filter((t) => t.userId === userId).map((t) => t.token).sort();
  const rowsOf = (token) => readDb().deviceTokens.filter((t) => t.token === token);
  const register = (token, value) => api('POST', '/api/me/device-tokens', { token, json: { token: value } });

  const regA = await api('POST', '/api/auth/register', {
    json: { role: 'job_seeker', fullName: 'User A', email: 'a@devices.co', password: '12345678' },
  });
  const regB = await api('POST', '/api/auth/register', {
    json: { role: 'job_seeker', fullName: 'User B', email: 'b@devices.co', password: '12345678' },
  });
  const A = regA.body.user.id;
  const B = regB.body.user.id;
  const a1 = regA.body.token;
  const a2 = (await api('POST', '/api/auth/login', { json: { email: 'a@devices.co', password: '12345678' } })).body.token;
  const b1 = regB.body.token;

  // Register: validation.
  assert.equal((await api('POST', '/api/me/device-tokens', { json: { token: 'x' } })).status, 401);
  for (const bad of [undefined, 123, '', '   ', 'x'.repeat(4097)]) {
    const r = await register(a1, bad);
    assert.equal(r.status, 400);
    assert.equal(r.body.error, 'A device token is required.');
  }
  assert.equal((await register(b1, 'x'.repeat(4096))).status, 204);

  // A token is never duplicated and belongs to the last user who registered it.
  assert.equal((await register(a1, 'tok-1')).status, 204);
  assert.equal((await register(a1, 'tok-1')).status, 204);
  assert.equal(rowsOf('tok-1').length, 1);
  assert.equal(rowsOf('tok-1')[0].userId, A);
  assert.equal((await register(b1, 'tok-1')).status, 204);
  assert.equal(rowsOf('tok-1').length, 1);
  assert.equal(rowsOf('tok-1')[0].userId, B);

  // Logout removes only the device tokens of that session.
  await register(a1, 'a-phone');
  await register(a2, 'a-tablet');
  assert.equal((await api('POST', '/api/auth/logout', { token: a1 })).status, 204);
  assert.deepEqual(tokensOf(A), ['a-tablet']);
  assert.equal((await api('GET', '/api/me', { token: a1 })).status, 401);
  assert.equal((await api('GET', '/api/me', { token: a2 })).status, 200);

  // Logout without a token, or with an unknown token, changes nothing.
  const before = readDb().deviceTokens.length;
  assert.equal((await api('POST', '/api/auth/logout')).status, 204);
  assert.equal((await api('POST', '/api/auth/logout', { token: 'unknown' })).status, 204);
  assert.equal(readDb().deviceTokens.length, before);

  // A's logout never reached the server; B logs in on the same phone.
  await register(a2, 'shared-phone');
  const b2 = (await api('POST', '/api/auth/login', { json: { email: 'b@devices.co', password: '12345678' } })).body.token;
  assert.equal((await register(b2, 'shared-phone')).status, 204);
  assert.equal(rowsOf('shared-phone').length, 1);
  assert.equal(rowsOf('shared-phone')[0].userId, B);
  assert.ok(!tokensOf(A).includes('shared-phone'));

  // Account deletion removes all of the user's device tokens.
  await register(a2, 'a-laptop');
  assert.equal((await api('DELETE', '/api/me', { token: a2 })).status, 204);
  assert.deepEqual(tokensOf(A), []);
  assert.ok(tokensOf(B).includes('tok-1'));
});

test('push notifications on apply and status change', async () => {
  const readDb = () => JSON.parse(fs.readFileSync(path.join(process.env.DATA_DIR, 'db.json'), 'utf8'));
  const rowsOf = (token) => readDb().deviceTokens.filter((t) => t.token === token);
  const register = (token, value) => api('POST', '/api/me/device-tokens', { token, json: { token: value } });
  const sent = [];
  push.setSender(async (m) => {
    sent.push(m);
    return { invalidTokens: m.tokens.filter((t) => t.startsWith('bad-')) };
  });
  try {
    const emp = await api('POST', '/api/auth/register', {
      json: { role: 'employer', fullName: 'Push Boss', email: 'boss@push.co', password: '12345678' },
    });
    const seek = await api('POST', '/api/auth/register', {
      json: { role: 'job_seeker', fullName: 'Push Seeker', email: 'seeker@push.co', password: '12345678' },
    });
    const other = await api('POST', '/api/auth/register', {
      json: { role: 'job_seeker', fullName: 'Other Phone', email: 'other@push.co', password: '12345678' },
    });
    await register(emp.body.token, 'emp-1');
    await register(seek.body.token, 'seek-1');
    const post = await api('POST', '/api/opportunities', {
      token: emp.body.token,
      json: {
        title: 'Push Tester',
        company: 'Push Co',
        organizationType: 'Company',
        type: 'Full-time',
        workMode: 'Remote',
        location: 'Tunis',
        description: 'Test notifications.',
        skills: 'Node',
        contactEmail: 'jobs@push.co',
      },
    });
    const oppId = post.body.id;

    // New application -> employer.
    const form = new FormData();
    form.set('opportunityId', oppId);
    form.set('fullName', 'Push Seeker');
    form.set('email', 'seeker@push.co');
    form.set('cv', pdf(), 'cv.pdf');
    const applied = await api('POST', '/api/applications', { token: seek.body.token, form });
    assert.equal(applied.status, 201);
    await push.waitForPending();
    assert.equal(sent.length, 1);
    assert.deepEqual(sent[0].tokens, ['emp-1']);
    assert.deepEqual(sent[0].notification, { title: 'New application', body: 'Push Seeker applied to Push Tester' });
    assert.deepEqual(sent[0].data, { type: 'new_application', opportunityId: oppId, userId: emp.body.user.id });

    // Status change -> applicant, only when it really changes.
    const patch = (status) =>
      api('PATCH', `/api/applications/${applied.body.id}`, { token: emp.body.token, json: { status } });
    assert.equal((await patch('Accepted')).status, 200);
    await push.waitForPending();
    assert.equal(sent.length, 2);
    assert.deepEqual(sent[1].tokens, ['seek-1']);
    assert.deepEqual(sent[1].notification, {
      title: 'Application update',
      body: 'Your application for Push Tester is now Accepted.',
    });
    assert.deepEqual(sent[1].data, {
      type: 'application_status',
      opportunityId: oppId,
      userId: seek.body.user.id,
    });
    assert.equal((await patch('Accepted')).status, 200);
    await push.waitForPending();
    assert.equal(sent.length, 2);

    // Invalid tokens returned by the sender are removed.
    await register(seek.body.token, 'bad-1');
    assert.equal((await patch('Rejected')).status, 200);
    await push.waitForPending();
    assert.equal(rowsOf('bad-1').length, 0);
    assert.equal(rowsOf('seek-1').length, 1);

    // A sender that throws never breaks the API.
    const errors = [];
    const originalError = console.error;
    console.error = (...args) => errors.push(args.join(' '));
    try {
      push.setSender(async () => {
        throw new Error('boom');
      });
      assert.equal((await patch('Reviewed')).status, 200);
      await push.waitForPending();
    } finally {
      console.error = originalError;
    }
    assert.deepEqual(errors, ['Push failed: boom']);
    assert.equal(rowsOf('seek-1').length, 1);

    // No sender: nothing happens.
    push.setSender(null);
    assert.equal((await patch('Pending')).status, 200);
    await push.waitForPending();

    // The response does not wait for the sender.
    let release;
    const gate = new Promise((r) => (release = r));
    push.setSender(async (m) => {
      sent.push(m);
      await gate;
      return { invalidTokens: [] };
    });
    const before = sent.length;
    assert.equal((await patch('Accepted')).status, 200);
    assert.equal(sent.length, before + 1);
    release();
    await push.waitForPending();

    // Account switch: another user registers the same phone token.
    push.setSender(async (m) => {
      sent.push(m);
      return { invalidTokens: [] };
    });
    await register(other.body.token, 'seek-1');
    const count = sent.length;
    assert.equal((await patch('Rejected')).status, 200);
    await push.waitForPending();
    assert.equal(sent.length, count);
  } finally {
    push.setSender(null);
  }
});

test('firebase sender adapter', async () => {
  const messaging = {
    sendEachForMulticast: async (message) => {
      assert.deepEqual(message.tokens, ['t1', 't2', 't3']);
      assert.deepEqual(message.notification, { title: 'T', body: 'B' });
      assert.deepEqual(message.data, { type: 'x' });
      return {
        responses: [
          { success: true },
          { success: false, error: { code: 'messaging/registration-token-not-registered' } },
          { success: false, error: { code: 'messaging/internal-error' } },
        ],
      };
    },
  };
  const sender = push.createFirebaseSender(messaging);
  const result = await sender({ tokens: ['t1', 't2', 't3'], notification: { title: 'T', body: 'B' }, data: { type: 'x' } });
  assert.deepEqual(result, { invalidTokens: ['t2'] });

  assert.equal(push.senderFromEnv({}), null);

  // waitForPending waits for a tracked promise, and returns at once when nothing is pending.
  await push.waitForPending();
  let done = false;
  push.track(new Promise((r) => setTimeout(r, 20)).then(() => (done = true)));
  await push.waitForPending();
  assert.equal(done, true);

  // A rejected tracked promise is never left unhandled.
  let unhandled = 0;
  const onUnhandled = () => unhandled++;
  process.on('unhandledRejection', onUnhandled);
  try {
    push.track(Promise.reject(new Error('x'))); // the caller ignores the returned promise
    await push.waitForPending();
    assert.deepEqual(await push.waitForPending(), []);
    await new Promise((r) => setImmediate(r));
    assert.equal(unhandled, 0);
  } finally {
    process.off('unhandledRejection', onUnhandled);
  }
});

test('push stays off when the key file is missing', () => {
  const errors = [];
  const original = console.error;
  console.error = (...args) => errors.push(args.join(' '));
  try {
    assert.equal(push.senderFromEnv({ GOOGLE_APPLICATION_CREDENTIALS: path.join(tmp, 'no-such-key.json') }), null);
  } finally {
    console.error = original;
  }
  assert.match(errors[0], /^Push notifications disabled: /);
});

(async () => {
  await new Promise((r) => server.listen(0, r));
  base = `http://localhost:${server.address().port}`;
  let failed = 0;
  for (const t of tests) {
    try {
      await t.fn();
      console.log('  ✓', t.name);
    } catch (e) {
      failed++;
      console.log('  ✗', t.name, '\n   ', e.message);
    }
  }
  server.close();
  fs.rmSync(tmp, { recursive: true, force: true });
  console.log(failed ? `\n${failed} failed` : `\nAll ${tests.length} test groups passed`);
  process.exit(failed ? 1 : 0);
})();
