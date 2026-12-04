import {downloadReleaseParts,validateReleaseManifest} from './yamalink-chunked.mjs';
import {privateReleaseClient} from './yamalink-private-client.mjs';
// Proposed portal component: backend policy and storage must be deployed separately.
export async function mountYamaLinkRelease(host, account=window.YamaAccountUI, portal=window.YamaPortalIntegration) {
  const card=document.createElement('section');card.className='yamalink-release';
  card.innerHTML='<div class="yamalink-release-heading"><img src="./yamalink-icon.png" alt=""><div><p class="yamalink-release-kicker">YAMA EKOSYSTÉM</p><h2>YamaLink pro Windows</h2><p>Vývojář: Lukáš Hubáček</p></div></div><p>Alfa verze pro připojení ke konzoli PlayStation. Stažení je dostupné pro registrované a přihlášené uživatele. Instalační soubor není digitálně podepsaný a Windows může zobrazit varování.</p><div class="yamalink-release-actions"><button class="primary" type="button" data-download disabled>Stáhnout YamaLink</button><a class="secondary" href="/#profil" data-portal-route="profil">Přihlásit se</a></div><p class="yamalink-release-status" role="status" aria-live="polite">Ověřuji dostupnost…</p>';
  host.replaceChildren(card);
  const button=card.querySelector('[data-download]'),status=card.querySelector('[role=status]');
  let release;
  try {
    const response=await fetch('/yamalink/release.json',{cache:'no-store',credentials:'same-origin'});
    if(!response.ok)throw new Error();
    release=validateReleaseManifest(await response.json());
    button.disabled=false;status.textContent='Verze '+release.version+(release.filename.endsWith('-alfa.exe')?' · alfa':' · vývojářská sestava');
  } catch { status.textContent='Stažení nyní není dostupné.';return card; }
  button.addEventListener('click',async()=>{
    if(!account?.isSignedIn()) {status.textContent='Pro stažení se nejdřív přihlas registrovaným Yama účtem.';return;}
    if(typeof window.showSaveFilePicker!=='function') {status.textContent='Pro uložení otevři YamaPortal v aktuálním prohlížeči Chrome nebo Edge.';return;}
    button.disabled=true;
    try {
      const client=privateReleaseClient(portal.sharedClient(location.origin));
      // Called directly from the click handler so the browser retains user activation.
      const handle=await window.showSaveFilePicker({suggestedName:release.filename,types:[{description:'Instalátor YamaLink',accept:{'application/vnd.microsoft.portable-executable':['.exe']}}]});
      const writer=await handle.createWritable();
      await downloadReleaseParts(client,release,writer,(done,total)=>{status.textContent='Stahuji a ověřuji '+Math.floor(100*done/total)+' %';});
      status.textContent='Staženo a zkontrolováno. Instalátor otevři ze své složky se soubory.';
    } catch(e) {status.textContent=e?.name==='AbortError'?'Stažení zrušeno.':(e?.message||'Stažení se nepodařilo.');}
    finally {button.disabled=false;}
  });
  return card;
}

