// A local candidate. Enforce the matching private bucket policy on the server.
// Parts are individually hashed and streamed to a user-selected file.
const maxPartBytes = 40 * 1024 * 1024;
const maxTotalBytes = 500 * 1024 * 1024;
export function validateReleaseManifest(m) {
  if (!m || m.product !== 'YamaLink' || m.channel !== 'development' ||
      typeof m.version !== 'string' || !/^(0|[1-9]\d{0,5})\.(0|[1-9]\d{0,5})\.(0|[1-9]\d{0,5})$/.test(m.version) ||
      !['YamaLink-Setup-' + m.version + '-preview.exe', 'YamaLink-Setup-' + m.version + '-alfa.exe'].includes(m.filename) ||
      !Array.isArray(m.parts) || m.parts.length < 1 || m.parts.length > 16)
    throw new Error('Údaje o vydání nejsou platné.');
  let total=0;
  m.parts.forEach((part,index)=>{
    const expected=`windows/${m.version}/part-${String(index).padStart(3,'0')}`;
    if (!part || part.path !== expected || !Number.isSafeInteger(part.size) || part.size < 1 || part.size > maxPartBytes ||
        typeof part.sha256 !== 'string' || !/^[a-f0-9]{64}$/.test(part.sha256))
      throw new Error('Údaje o části instalátoru nejsou platné.');
    total += part.size;
  });
  if (total > maxTotalBytes || m.totalBytes !== total) throw new Error('Velikost instalátoru nesouhlasí.');
  return m;
}
export async function downloadReleaseParts(client, release, writer, progress=()=>{}) {
  let closed=false;
  try {
    validateReleaseManifest(release);
    const {data: auth,error: authError}=await client.auth.getUser();
    if(authError || !auth?.user || auth.user.is_anonymous !== false)
      throw new Error('Pro stažení se přihlas registrovaným Yama účtem.');
    let completed=0;
    for (const part of release.parts) {
      const {data,error}=await client.storage.from('yamalink-releases').download(part.path);
      if(error) throw error;
      if(!data || data.size !== part.size) throw new Error('Velikost části instalátoru nesouhlasí.');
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
