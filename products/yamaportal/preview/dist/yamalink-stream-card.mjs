import {downloadReleaseParts, validateReleaseManifest, verifySignedReleaseManifest} from './yamalink-chunked.mjs';
import {privateReleaseClient} from './yamalink-private-client.mjs';

const EXPECTED_VERSION = '0.2.58';
const EXPECTED_CHANNEL = 'public-beta';
const escapeHTML = value => String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));

export async function mountYamaLinkRelease(host, account=window.YamaAccountUI, portal=window.YamaPortalIntegration, info={}) {
  const app = info.app || {name:'YamaLink',platform:'Windows 10 / 11 · x64'};
  const body = `
    <p class="app-download-card__intro">Ověřené soubory a jejich stav jsou uvedené níže. Funkce a požadavky YamaLinku najdeš v záložce Přehled.</p>
    <div class="yamalink-release-grid">
      <section class="yamalink-release-info">
        <h3>Dostupné vydání</h3>
        <p>Stav stažení ověřuje Portál podle distribučního manifestu. Public Beta 0.2.58 se připravuje.</p>
        <p>Instalátor stahuj pouze z oficiálního YamaPortalu.</p>
      </section>
      <section class="yamalink-key-note">
        <h3>Ověření oficiálního vydání</h3>
        <p>Instalátor ověř podpisem Ed25519 a kontrolním součtem SHA-256. Důvěřuj pouze klíči, jehož otisk odpovídá tomuto záznamu.</p>
        <code class="yamalink-key-fingerprint">6d:cd:0d:a8:07:ef:4c:38:4c:fd:c1:ee:78:88:24:16:35:87:35:21:6f:8e:b8:70:15:ab:5d:ee:2d:af:ea:72</code>
        <p><a href="./yamalink/Yama-Release-Ed25519.pub" target="_blank" rel="noopener noreferrer">Stáhnout veřejný podpisový klíč</a></p>
      </section>
    </div>
    <footer class="yamalink-release-footer">
      <div><strong>Autor a vývojář: Lukáš Hubáček – The Yambo</strong><p>YamaLink i ostatní aplikace zůstávají zdarma. Podpora vývoje je dobrovolná.</p></div>
    </footer>
    <div class="app-actions app-download-card__actions">
      <button class="primary" type="button" data-download disabled>Stáhnout Public Beta</button>
      <a class="secondary" href="https://developer.nvidia.com/opticalflow/download" target="_blank" rel="noopener noreferrer">Oficiální NVIDIA SDK ↗</a>
    </div>
    <p class="yamalink-release-status" role="status" aria-live="polite">Veřejné stažení bude zapnuto po ověření vydání.</p>`;
  const html = window.YamaAppLinks.cardShell({
    app,
    version: info.version || app.status || 'Public Beta 0.2.58 se připravuje',
    iconHTML: info.iconHTML || '<img class="app-icon" src="./yamalink-icon.png" alt="">',
    contentHTML: body,
    className: 'yamalink-release'
  });
  const template = document.createElement('template');
  template.innerHTML = html;
  const card = template.content.firstElementChild;
  host.replaceChildren(card);

  const button = card.querySelector('[data-download]');
  const status = card.querySelector('.yamalink-release-status');
  let release;
  try {
    const response = await fetch('/yamalink/release.json', {cache:'no-store', credentials:'same-origin'});
    if (!response.ok) throw new Error('Manifest není dostupný.');
    release = validateReleaseManifest(await response.json());
    if (release.version !== EXPECTED_VERSION || release.channel !== EXPECTED_CHANNEL) {
      if (release.version === '0.2.34' && release.channel === 'development') {
        button.textContent = 'Stáhnout vývojovou alfu 0.2.34';
        button.disabled = false;
        status.textContent = 'Veřejně je dostupná vývojová alfa 0.2.34. Public Beta 0.2.58 se připravuje; alfa není beta vydání.';
      } else {
        status.textContent = 'Kandidát 0.2.58 se ještě nevydává. Portál nyní odkazuje na '+escapeHTML(release.version)+' ('+escapeHTML(release.channel)+').';
        return card;
      }
    } else {
      await verifySignedReleaseManifest(release);
      button.textContent = 'Stáhnout Public Beta 0.2.58';
      button.disabled = false;
      status.textContent = 'Podpis Ed25519 i metadata instalátoru ověřeny.';
    }
  } catch {
    status.textContent = 'Vydání se připravuje. Veřejné stažení zatím není aktivní.';
    return card;
  }

  button.addEventListener('click', async () => {
    if (!account?.isSignedIn()) { status.textContent = 'Pro stažení se přihlas registrovaným Yama účtem.'; return; }
    if (typeof window.showSaveFilePicker !== 'function') { status.textContent = 'Pro uložení otevři YamaPortal v Chrome nebo Edge.'; return; }
    button.disabled = true;
    try {
      const client = privateReleaseClient(portal.sharedClient(location.origin));
      const handle = await window.showSaveFilePicker({suggestedName:release.filename, types:[{description:'Instalátor YamaLink',accept:{'application/vnd.microsoft.portable-executable':['.exe']}}]});
      const writer = await handle.createWritable();
      await downloadReleaseParts(client, release, writer, (done,total) => { status.textContent = 'Stahuji a ověřuji '+Math.floor(100*done/total)+' %'; });
      status.textContent = 'Staženo a zkontrolováno. Instalátor otevři ze složky se soubory.';
    } catch (error) {
      status.textContent = error?.name === 'AbortError' ? 'Stažení zrušeno.' : (error?.message || 'Stažení se nepodařilo.');
    } finally { button.disabled = false; }
  });
  return card;
}
