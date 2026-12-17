import test from 'node:test';
import assert from 'node:assert/strict';
import worker from './worker.js';
import manifest from './elara-worker-manifest.json' with { type: 'json' };

const request = (path, method = 'GET') =>
  worker.fetch(new Request('https://worker.test' + path, { method }));

test('advertised routes and role match the manifest', async () => {
  const status = await (await request('/status')).json();
  assert.deepEqual(status.routes, manifest.required_endpoints);
  assert.equal(status.role, manifest.role);
  assert.equal(status.relay_enabled, false);
  for (const route of status.routes.filter(path => path !== '/federation/relay')) {
    assert.equal((await request(route)).status, 200);
  }
  assert.equal((await (await request('/federation/routes')).json()).live_forwarding, false);
});

test('unrecognized routes fail', async () => {
  const response = await request('/heath');
  assert.equal(response.status, 404);
  assert.equal((await response.json()).ok, false);
});

test('relay rejects requests without accepting work', async () => {
  for (const method of ['GET', 'POST']) {
    const response = await request('/federation/relay', method);
    assert.equal(response.status, 403);
    const body = await response.json();
    assert.equal(body.ok, false);
    assert.equal(body.accepted, false);
  }
});
