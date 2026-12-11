const home = 'https://downloads-test.yamachat.eu/files/YamaWrite-Setup-0.9.2-x64.exe';
const r2 = 'https://updates.yamachat.eu/yamawrite/YamaWrite-Setup-0.9.2-x64.exe';
const expectedBytes = 52672230;

export async function onRequestGet() {
  let destination = r2;
  try {
    const response = await fetch(home, {
      method: 'HEAD',
      redirect: 'manual',
      signal: AbortSignal.timeout(2500),
    });
    if (response.status === 200 && Number(response.headers.get('content-length')) === expectedBytes) {
      destination = home;
    }
  } catch {
    // Keep the published installer available when the home origin is offline.
  }
  return new Response(null, {
    status: 302,
    headers: { Location: destination, 'Cache-Control': 'no-store' },
  });
}

export const onRequestHead = onRequestGet;
