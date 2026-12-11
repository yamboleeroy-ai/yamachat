const homeOrigin = 'https://downloads-test.yamachat.eu/files/';
const r2Origin = 'https://updates.yamachat.eu/';

// Only published manual downloads. Updater manifests and feeds retain their R2 URLs.
const releases = new Map([
  ["Yamaportal-Setup-latest.exe",["yamaportal/Yamaportal-Setup-latest.exe",128171128,"\"cb901b305c3f464e7b0a5f2c57dff456\""]],
  ["Yamaportal-Portable-latest.exe",["yamaportal/Yamaportal-Portable-latest.exe",127770108,"\"4688484cb42ce716df58f4437b1f7a6c\""]],
  ["YamaSearch-Setup-latest.exe",["yamasearch/YamaSearch-Setup-latest.exe",9407413,"\"cfe820fe24f5264b2961314c45b4c67f\""]],
  ["YamaSearch-Portable-latest.zip",["yamasearch/YamaSearch-Portable-latest.zip",12924846,"\"4c69f9053b1e72de8c195573b2fe4cb5\""]],
  ["YamaSearch-Android-latest.apk",["yamasearch/YamaSearch-Android-latest.apk",8033734,"\"fd81eda65c9f7382e04edc0e91c34614\""]],
  ["YamaHelp-Setup-latest.exe",["yamahelp/YamaHelp-Setup-latest.exe",52775005,"\"ff016f401c196da7a943bbdef857774c\""]],
  ["YamaHelp-Portable-latest.zip",["yamahelp/YamaHelp-Portable-latest.zip",72118930,"\"51f1acb0fb5ae9edcc9b3da401615d78\""]],
  ["YamaView-Setup-1.6.8.exe",["yamaview/YamaView-Setup-1.6.8.exe",200748104,null]],
  ["YamaView-Portable-1.6.8.zip",["yamaview/YamaView-Portable-1.6.8.zip",35645539,null]],
  ["YamaView-Android-1.6.9.apk",["yamaview/YamaView-Android-1.6.9.apk",68510003,null]],
  ["YamaConvert-Setup-latest.exe",["yamaconvert/YamaConvert-Setup-latest.exe",155262640,"\"5bdcb3ee358c2ad381ed4843aed31bc1\""]],
  ["YamaConvert-Portable-latest.zip",["yamaconvert/YamaConvert-Portable-latest.zip",214962848,"\"a18ad5b1414e6c1e6351384ef460e605\""]],
  ["YamaConvert-Android-latest.apk",["yamaconvert/YamaConvert-Android-latest.apk",29360958,"\"4a58592b06822143e52bbf4a1703a637\""]],
  ["YamaTranslate-Setup-0.24.1-x64.exe",["yamatranslate/YamaTranslate-Setup-0.24.1-x64.exe",40015512,null]],
  ["Yamachat-Setup-1.0.130.exe",["windows/Yamachat-Setup-1.0.130.exe",294188923,null]],
  ["Yamachat-Android.apk",["android/Yamachat-Android.apk",12464997,"\"fab21374ea3e648410a566d21588121d\""]],
]);

export async function onRequestGet({ params, request }) {
  const name = params.artifact;
  const release = releases.get(name);
  if (!release) return new Response(null, { status: 404 });

  const [path, size, etag] = release;
  const home = homeOrigin + name;
  const fallback = r2Origin + path;
  const version = request && new URL(request.url).searchParams.get('v');
  const fallbackLink = name === 'Yamachat-Android.apk' && /^\d{1,20}$/.test(version ?? '')
    ? fallback + '?v=' + version
    : fallback;
  let destination = fallbackLink;
  try {
    const options = { method: 'HEAD', redirect: 'manual', signal: AbortSignal.timeout(2500) };
    const [available, current] = await Promise.all([
      fetch(home, options),
      etag ? fetch(fallback, { ...options, headers: { 'Cache-Control': 'no-cache' }, cf: { cacheTtl: 0 } }) : null,
    ]);
    if (
      available.status === 200 &&
      Number(available.headers.get('Content-Length')) === size &&
      (!etag || (current.status === 200 && current.headers.get('ETag') === etag))
    ) {
      destination = home;
    }
  } catch {
    // Existing release URLs remain available independently of home hosting.
  }
  return new Response(null, {
    status: 302,
    headers: { Location: destination, 'Cache-Control': 'no-store' },
  });
}

export const onRequestHead = onRequestGet;
