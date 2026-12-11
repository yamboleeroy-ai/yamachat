const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const source = fs.readFileSync(path.resolve(__dirname, '../../../functions/install/[artifact].js'), 'utf8');

test('manual downloads use only the allowlist and fall back when the home snapshot is unavailable or stale', async () => {
  const { onRequestGet } = await import('data:text/javascript;base64,' + Buffer.from(source).toString('base64'));
  const originalFetch = global.fetch;
  try {
    const mutable = 'YamaSearch-Setup-latest.exe';
    const home = 'https://downloads-test.yamachat.eu/files/' + mutable;
    const r2 = 'https://updates.yamachat.eu/yamasearch/' + mutable;
    let etag = '"cfe820fe24f5264b2961314c45b4c67f"';
    let homeSize = '9407413';
    global.fetch = async (target, options) => {
      assert.equal(options.method, 'HEAD');
      assert.equal(options.redirect, 'manual');
      if (target === home) return new Response(null, { headers: { 'Content-Length': homeSize } });
      assert.equal(target, r2);
      return new Response(null, { headers: { ETag: etag } });
    };
    const download = () => onRequestGet({ params: { artifact: mutable } });
    const good = await download();
    assert.equal(good.status, 302);
    assert.equal(good.headers.get('Location'), home);
    assert.equal(good.headers.get('Cache-Control'), 'no-store');
    homeSize = '123';
    assert.equal((await download()).headers.get('Location'), r2);
    homeSize = '9407413';
    etag = '"new-release"';
    assert.equal((await download()).headers.get('Location'), r2);
    global.fetch = async () => { throw new Error('offline'); };
    assert.equal((await download()).headers.get('Location'), r2);
    const android = await onRequestGet({
      params: { artifact: 'Yamachat-Android.apk' },
      request: new Request('https://yamachat.eu/install/Yamachat-Android.apk?v=123'),
    });
    assert.equal(android.headers.get('Location'), 'https://updates.yamachat.eu/android/Yamachat-Android.apk?v=123');
    assert.equal((await onRequestGet({ params: { artifact: 'latest.json' } })).status, 404);
  } finally {
    global.fetch = originalFetch;
  }
});
