const home = 'https://downloads-test.yamachat.eu/files/YamaWrite-Setup-0.9.2-x64.exe';
const r2 = 'https://updates.yamachat.eu/yamawrite/YamaWrite-Setup-0.9.2-x64.exe';
const expectedBytes = 52672230;

export async function onRequestGet({ request } = {}) {
  let destination = r2;
  let diagnosis = 'pending';
  try {
    const response = await fetch(home, {
      method: 'HEAD',
      redirect: 'error',
      signal: AbortSignal.timeout(2500),
    });
    diagnosis = response.status + '/' + response.headers.get('content-length');
    if (response.status === 200 && Number(response.headers.get('content-length')) === expectedBytes) {
      destination = home;
    }
  } catch (error) {
    diagnosis = String(error).slice(0,120);
    // Keep the published installer available when the home origin is offline.
  }
  const headers = { Location: destination, 'Cache-Control': 'no-store' };
  if (request && new URL(request.url).hostname.endsWith('.pages.dev')) headers['X-Yama-Preview'] = diagnosis;
  return new Response(null, {
    status: 302,
    headers,
  });
}

export const onRequestHead = onRequestGet;
