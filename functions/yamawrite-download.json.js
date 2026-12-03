// Public release availability only; no auth, credentials, or user input.
const url = 'https://updates.yamachat.eu/yamawrite/YamaWrite-Setup-0.9.2-x64.exe';
const expectedBytes = 52672230;
export async function onRequestGet() {
  let available = false;
  try {
    const response = await fetch(url, {method:'HEAD', redirect:'error', signal:AbortSignal.timeout(6000), headers:{'Cache-Control':'no-cache'}});
    available = response.status === 200 && Number(response.headers.get('content-length')) === expectedBytes;
  } catch {}
  return new Response(JSON.stringify({id:'write-installer', url, version:'0.9.2', available, status:available?200:503}), {
    status:200, headers:{'Content-Type':'application/json; charset=utf-8','Cache-Control':'no-store','Access-Control-Allow-Origin':'*','X-Content-Type-Options':'nosniff'}
  });
}
