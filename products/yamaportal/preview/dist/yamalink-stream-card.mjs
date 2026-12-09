import {downloadReleaseParts, validateReleaseManifest} from './yamalink-chunked.mjs';
import {privateReleaseClient} from './yamalink-private-client.mjs';

const EXPECTED_VERSION='0.2.58';
const EXPECTED_CHANNEL='public-beta';
const KEY_FINGERPRINT='146bda922452cfd1c69cae0cabab26e71281bee2a66fa3c1d449689d3d2465b1';
const KEY_SPKI='MCowBQYDK2VwAyEAL+39M/KhrZB0dDJgCmjTIcV9iyvF8o1KatLMX9XIBwM=';
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const hash=async b=>Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',b)),x=>x.toString(16).padStart(2,'0')).join('');

async function verifyBeta(r){
  if(!r||r.product!=='YamaLink'||r.version!==EXPECTED_VERSION||r.channel!==EXPECTED_CHANNEL||r.keyFingerprint!==KEY_FINGERPRINT||typeof r.signedManifest!=='string'||typeof r.signatureBase64!=='string'||!r.artifacts) throw new Error('Manifest vydání není platný.');
  const der=Uint8Array.from(atob(KEY_SPKI),c=>c.charCodeAt(0));
  const fp=await hash(der.buffer);
  if(fp!==KEY_FINGERPRINT) throw new Error('Otisk veřejného klíče nesouhlasí.');
  const key=await crypto.subtle.importKey('spki',der,{name:'Ed25519'},false,['verify']);
  const sig=Uint8Array.from(atob(r.signatureBase64),c=>c.charCodeAt(0));
  const bytes=new TextEncoder().encode(r.signedManifest);
  if(!await crypto.subtle.verify({name:'Ed25519'},key,sig,bytes)) throw new Error('Podpis vydání není platný.');
  const entries=new Map();
  for(const line of r.signedManifest.split(/\r?\n/).filter(Boolean)){
    const m=/^([a-f0-9]{64})  ([A-Za-z0-9][A-Za-z0-9._-]*)$/.exec(line);
    if(!m||entries.has(m[2])) throw new Error('Podepsaný manifest má neplatný formát.');
    entries.set(m[2],m[1]);
  }
  const names=['YamaLink-Setup-0.2.58.exe','YamaLink-Portable-0.2.58.zip'];
  let expectedCount=0;
  for(const name of names){
    const a=r.artifacts[name];
    if(!a||a.filename!==name||!Number.isSafeInteger(a.size)||a.size<1||!Array.isArray(a.parts)||a.parts.length<1||a.sha256!==entries.get(name)) throw new Error('Manifest balíčku nesouhlasí.');
    expectedCount++;
    let total=0;
    a.parts.forEach((p,i)=>{
      const partName=name+'.part-'+String(i).padStart(3,'0');
      if(!p||p.name!==partName||p.path!=='windows/'+r.version+'/'+partName||p.size<1||p.size>40*1024*1024||p.sha256!==entries.get(partName)) throw new Error('Manifest části balíčku nesouhlasí.');
      total+=p.size;expectedCount++;
    });
    if(total!==a.size) throw new Error('Velikost balíčku nesouhlasí.');
  }
  if(Object.keys(r.artifacts).length!==2||entries.size!==expectedCount) throw new Error('Manifest obsahuje neočekávané soubory.');
  return true;
}

export async function mountYamaLinkRelease(host,account=window.YamaAccountUI,portal=window.YamaPortalIntegration,info={}){
  const app=info.app||{name:'YamaLink',platform:'Windows 10 / 11 · x64'};
  const body=`
    <p class="app-download-card__intro">Public Beta 0.2.58 pro Windows. Vyber instalační EXE nebo přenosný ZIP; oba balíčky se ověřují podpisem Ed25519 a kontrolními součty SHA-256.</p>
    <div class="yamalink-release-grid">
      <section class="yamalink-release-info"><h3>Public Beta 0.2.58</h3><p>Beta je aktivně vyvíjena a může obsahovat chyby, potíže s kompatibilitou nebo nestabilitu. Výsledek YamaFrame se může v rychlých scénách lišit.</p><p>Balíčky obsahují NvOFFRUC.dll. NVIDIA jsme kontaktovali k vyjasnění licenčních podmínek; na oficiální vyjádření čekáme.</p></section>
      <section class="yamalink-key-note"><h3>Ověření vydání</h3><p>Portál ověřuje podpis Ed25519 a SHA-256. Důvěřuj pouze klíči s tímto otiskem.</p><code class="yamalink-key-fingerprint">14:6b:da:92:24:52:cf:d1:c6:9c:ae:0c:ab:ab:26:e7:12:81:be:e2:a6:6f:a3:c1:d4:49:68:9d:3d:24:65:b1</code><p><a href="./yamalink/Yama-Release-Ed25519.pub" target="_blank" rel="noopener noreferrer">Veřejný podpisový klíč</a></p></section>
    </div>
    <footer class="yamalink-release-footer"><div><strong>Autor a vývojář: Lukáš Hubáček – The Yambo</strong><p>Aplikace je zdarma. Finanční podpora vývoje je dobrovolná.</p></div></footer>
    <div class="app-actions app-download-card__actions"><button class="primary" type="button" data-download="YamaLink-Setup-0.2.58.exe" disabled>Instalační EXE</button><button class="secondary" type="button" data-download="YamaLink-Portable-0.2.58.zip" disabled>Portable ZIP</button><a class="secondary" href="https://developer.nvidia.com/opticalflow/download" target="_blank" rel="noopener noreferrer">Oficiální NVIDIA SDK ↗</a></div>
    <p class="yamalink-release-status" role="status" aria-live="polite">Ověřuji vydání…</p>`;
  const html=window.YamaAppLinks.cardShell({app,version:info.version||'Public Beta 0.2.58',iconHTML:info.iconHTML||'<img class="app-icon" src="./yamalink-icon.png" alt="">',contentHTML:body,className:'yamalink-release'});
  const t=document.createElement('template');t.innerHTML=html;const card=t.content.firstElementChild;host.replaceChildren(card);
  const buttons=[...card.querySelectorAll('[data-download]')],status=card.querySelector('.yamalink-release-status');
  try{
    const response=await fetch('/yamalink/release.json',{cache:'no-store',credentials:'same-origin'});
    if(!response.ok) throw new Error('Manifest vydání není dostupný.');
    const release=await response.json();
    if(release.version==='0.2.34'&&release.channel==='development'){
      const legacy=validateReleaseManifest(release),install=buttons[0];install.disabled=false;install.textContent='Stáhnout vývojovou alfu 0.2.34';buttons[1].hidden=true;status.textContent='K dispozici je vývojová alfa 0.2.34; Public Beta 0.2.58 zatím není aktivní.';
      install.addEventListener('click',async()=>{if(!account?.isSignedIn()){status.textContent='Pro stažení se přihlas registrovaným Yama účtem.';return;}if(typeof window.showSaveFilePicker!=='function'){status.textContent='Otevři YamaPortal v Chrome nebo Edge.';return;}install.disabled=true;try{const client=privateReleaseClient(portal.sharedClient(location.origin));const h=await window.showSaveFilePicker({suggestedName:legacy.filename,types:[{description:'Instalátor YamaLink',accept:{'application/vnd.microsoft.portable-executable':['.exe']}}]});const w=await h.createWritable();await downloadReleaseParts(client,legacy,w,(d,n)=>status.textContent='Stahuji a ověřuji '+Math.floor(100*d/n)+' %');status.textContent='Staženo a zkontrolováno.';}catch(e){status.textContent=e?.message||'Stažení se nepodařilo.';}finally{install.disabled=false;}});
      return card;
    }
    await verifyBeta(release);
    for(const button of buttons){const a=release.artifacts[button.dataset.download];button.disabled=false;button.addEventListener('click',async()=>{if(!account?.isSignedIn()){status.textContent='Pro stažení se přihlas registrovaným Yama účtem.';return;}if(typeof window.showSaveFilePicker!=='function'){status.textContent='Otevři YamaPortal v Chrome nebo Edge.';return;}buttons.forEach(b=>b.disabled=true);let writer;try{const client=privateReleaseClient(portal.sharedClient(location.origin));const zip=a.filename.endsWith('.zip');const handle=await window.showSaveFilePicker({suggestedName:a.filename,types:[{description:zip?'YamaLink portable ZIP':'Instalátor YamaLink',accept:{[zip?'application/zip':'application/vnd.microsoft.portable-executable']:[zip?'.zip':'.exe']}}]});writer=await handle.createWritable();let done=0;for(const part of a.parts){const{data,error}=await client.storage.from('yamalink-releases').download(part.path);if(error||!data||data.size!==part.size)throw new Error('Část souboru se nepodařilo stáhnout.');const bytes=await data.arrayBuffer();if(await hash(bytes)!==part.sha256)throw new Error('Kontrola části SHA-256 selhala.');await writer.write(new Uint8Array(bytes));done+=part.size;status.textContent='Stahuji a ověřuji '+Math.floor(100*done/a.size)+' %';}await writer.close();writer=null;status.textContent='Soubor byl stažen a ověřen.';}catch(e){if(writer)await writer.abort().catch(()=>{});status.textContent=e?.name==='AbortError'?'Stažení zrušeno.':(e?.message||'Stažení se nepodařilo.');}finally{buttons.forEach(b=>b.disabled=false);}});}
    status.textContent='Podpis Ed25519 i metadata obou balíčků jsou ověřené.';
  }catch(e){status.textContent=e?.message||'Veřejné stažení zatím není aktivní.';}
  return card;
}
