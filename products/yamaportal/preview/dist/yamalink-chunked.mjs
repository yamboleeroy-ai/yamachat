// A local candidate. Enforce the matching private bucket policy on the server.
// Parts are individually hashed and streamed to a user-selected file.
const maxPartBytes = 40 * 1024 * 1024;
const maxTotalBytes = 500 * 1024 * 1024;
const releaseKeyFingerprint = '6dcd0da807ef4c384cfdc1ee78882416358735216f8eb87015ab5dee2dafea72';
const releaseKeySpki = 'MCowBQYDK2VwAyEAOT/l7nZQ8FUtxAIyoP21UnFas7FFIrcEc4l4sHs9GLI=';

export async function verifySignedReleaseManifest(manifest) {
  if (!manifest || manifest.channel !== 'public-beta' || typeof manifest.signedManifest !== 'string' ||
      typeof manifest.signatureBase64 !== 'string' || manifest.keyFingerprint !== releaseKeyFingerprint)
    throw new Error('Podepsaný manifest beta vydání chybí nebo používá neověřený klíč.');
  const der = Uint8Array.from(atob(releaseKeySpki), c => c.charCodeAt(0));
  const fingerprint = Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', der)), n => n.toString(16).padStart(2,'0')).join('');
  if (fingerprint !== releaseKeyFingerprint) throw new Error('Otisk veřejného podpisového klíče nesouhlasí.');
  const publicKey = await crypto.subtle.importKey('spki', der, {name:'Ed25519'}, false, ['verify']);
  const signature = Uint8Array.from(atob(manifest.signatureBase64), c => c.charCodeAt(0));
  const signedBytes = new TextEncoder().encode(manifest.signedManifest);
  if (!await crypto.subtle.verify({name:'Ed25519'}, publicKey, signature, signedBytes))
    throw new Error('Podpis manifestu Public Beta není platný.');

  const entries = new Map();
  for (const line of manifest.signedManifest.split(/\r?\n/).filter(Boolean)) {
    const match = /^([a-f0-9]{64})  ([A-Za-z0-9][A-Za-z0-9._-]*)$/.exec(line);
    if (!match || entries.has(match[2])) throw new Error('Podepsaný manifest má neplatný formát.');
    entries.set(match[2], match[1]);
  }
  if (entries.get(manifest.filename) !== manifest.sha256)
    throw new Error('Podepsaný manifest neodpovídá instalátoru.');
  manifest.parts.forEach((part, index) => {
    const expectedName = `${manifest.filename}.part-${String(index).padStart(3,'0')}`;
    if (part.manifestName !== expectedName || entries.get(expectedName) !== part.sha256)
      throw new Error('Podepsaný manifest neodpovídá části instalátoru.');
  });
  if (entries.size !== manifest.parts.length + 1)
    throw new Error('Podepsaný manifest obsahuje neočekávané soubory.');
  return true;
}

export function validateReleaseManifest(m) {
  if (!m || m.product !== 'YamaLink' || !['development','public-beta'].includes(m.channel) ||
      typeof m.version !== 'string' || !/^(0|[1-9]\d{0,5})\.(0|[1-9]\d{0,5})\.(0|[1-9]\d{0,5})$/.test(m.version) ||
      !['YamaLink-Setup-' + m.version + '-preview.exe', 'YamaLink-Setup-' + m.version + '-alfa.exe', 'YamaLink-Setup-' + m.version + '.exe'].includes(m.filename) ||
      !Array.isArray(m.parts) || m.parts.length < 1 || m.parts.length > 16)
    throw new Error('Údaje o vydání nejsou platné.');
  if (m.channel === 'public-beta' && m.filename !== 'YamaLink-Setup-' + m.version + '.exe')
    throw new Error('Veřejná beta musí odkazovat na instalační soubor určený pro beta vydání.');
  let total=0;
  m.parts.forEach((part,index)=>{
    const expected=`windows/${m.version}/part-${String(index).padStart(3,'0')}`;
    if (!part || part.path !== expected || !Number.isSafeInteger(part.size) || part.size < 1 || part.size > maxPartBytes ||
        typeof part.sha256 !== 'string' || !/^[a-f0-9]{64}$/.test(part.sha256))
      throw new Error('Údaje o části instalátoru nejsou platné.');
    if (m.channel === 'public-beta' && part.manifestName !== `${m.filename}.part-${String(index).padStart(3,'0')}`)
      throw new Error('Veřejná beta nemá platný podepsaný název části.');
    total += part.size;
  });
  if (total > maxTotalBytes || m.totalBytes !== total) throw new Error('Velikost instalátoru nesouhlasí.');
  return m;
}
export async function downloadReleaseParts(client, release, writer, progress=()=>{}) {
  let closed=false;
  try {
    validateReleaseManifest(release);
    if (release.channel === 'public-beta') await verifySignedReleaseManifest(release);
    const {data: auth,error: authError}=await client.auth.getUser();
    if(authError || !auth?.user || auth.user.is_anonymous !== false)
      throw new Error('Pro stažení se přihlas registrovaným Yama účtem.');
    let completed=0;
    for (const part of release.parts) {
      const {data,error}=await client.storage.from('yamalink-releases').download(part.path);
      if(error || !data || data.size !== part.size) throw new Error('Část instalátoru se nepodařilo stáhnout.');
      const bytes=await data.arrayBuffer();
      const digest=await crypto.subtle.digest('SHA-256',bytes);
      const hash=Array.from(new Uint8Array(digest),n=>n.toString(16).padStart(2,'0')).join('');
      if(hash!==part.sha256) throw new Error('Kontrola staženého souboru selhala.');
      await writer.write(new Uint8Array(bytes));
      completed+=part.size;progress(completed,release.totalBytes);
    }
    await writer.close();closed=true;
  } finally {
    if(!closed) await writer.abort().catch(()=>{});
  }
}
