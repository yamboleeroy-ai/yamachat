import {downloadReleaseParts, validateReleaseManifest, verifySignedReleaseManifest} from './yamalink-chunked.mjs';
import {privateReleaseClient} from './yamalink-private-client.mjs';

const EXPECTED_VERSION = '0.2.58';
const EXPECTED_CHANNEL = 'public-beta';
const escapeHTML = value => String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));

export async function mountYamaLinkRelease(host, account=window.YamaAccountUI, portal=window.YamaPortalIntegration) {
  const card = document.createElement('section');
  card.className = 'yamalink-release';
  card.innerHTML = `
    <header class="yamalink-release-heading">
      <img src="./yamalink-icon.png" alt="">
      <div><p class="yamalink-release-kicker">YAMA LINK · WINDOWS</p>
      <h2>YamaLink <span>0.2.58</span></h2>
      <p class="yamalink-beta-badge">PUBLIC BETA · připravuje se</p></div>
    </header>
    <p class="yamalink-lead">Hraj na počítači vzdáleně z konzole PlayStation 4 nebo PlayStation 5 a uprav si obraz i ovládání podle svého.</p>
    <div class="yamalink-release-grid">
      <section><h3>Co YamaLink nabízí</h3><ul>
        <li>PS4 a PS5 Remote Play, průvodce prvním připojením a hledání konzole v místní síti.</li>
        <li>Ovládání klávesnicí, myší nebo gamepadem.</li>
        <li>YamaFrame pro generování mezisnímků a plynulejší obraz; v rychlých scénách se mohou objevit artefakty.</li>
        <li>Nastavení obrazu, škálování a ostření; volitelná NVIDIA RTX Super Resolution na podporovaném hardwaru.</li>
        <li>Herní překrytí a překlad titulků do češtiny v reálném čase.</li>
        <li>Rozlišení a obnovovací frekvence se nastavují podle možností počítače a displeje.</li>
      </ul></section>
      <section><h3>Vývojová a testovací sestava</h3><ul>
        <li>AMD Ryzen 7 9800X3D, 64 GB RAM</li>
        <li>NVIDIA GeForce RTX 5070 Ti · 16 GB VRAM</li>
        <li>PlayStation 5 Slim · 4K UHD · 60 Hz</li>
      </ul><p class="yamalink-note">Tohle je sestava použitá při vývoji a testování, nikoli minimální systémový požadavek. Konkrétní výkon závisí na PC, síti, hře a nastavení.</p></section>
    </div>
    <section class="yamalink-requirements-note"><h3>Základní požadavky</h3>
      <p>Windows 10 nebo 11 (64bit), konzole PS4 nebo PS5 a místní síť pro připojení. NVIDIA obrazové funkce vyžadují kompatibilní grafickou kartu. Minimální konfigurace zatím nebyla spolehlivě změřena; uvedená sestava je pouze vývojová a testovací.</p>
    </section>
    <section class="yamalink-dll-note"><h3>Volitelná knihovna NVIDIA</h3>
      <p><code>NvOFFRUC.dll</code> není součástí instalátoru. YamaLink obsahuje návod, jak ji získat z oficiálního NVIDIA Optical Flow SDK a přidat ručně přímo v aplikaci. Základní funkce zůstávají dostupné i bez ní.</p>
    </section>
    <section class="yamalink-beta-note"><h3>Aktivní vývoj</h3>
      <p>YamaLink je nezávislý projekt, na kterém autor intenzivně pokračuje. YamaFrame generuje mezisnímky pro plynulejší obraz, v náročných scénách se ale mohou objevit deformace nebo duchy objektů. Kvalita a výkon se liší podle hardwaru a nastavení.</p>
    </section>
    <section class="yamalink-source-note"><h3>Zdrojové kódy a licence</h3>
      <p>Zdrojový balíček pro vydání se připravuje. Současný pracovní archiv není úplný, proto ho zatím nenabízíme jako odpovídající zdrojový kód.</p>
      <button class="secondary" type="button" disabled>Zdrojové soubory · připravujeme</button>
    </section>
    <section class="yamalink-key-note"><h3>Ověření oficiálního vydání</h3>
      <p>Instalátor Public Beta ověřuj podpisem Ed25519 a kontrolním součtem SHA-256. Důvěřuj pouze klíči, jehož otisk odpovídá tomuto záznamu na oficiálním YamaPortalu.</p>
      <code class="yamalink-key-fingerprint">6d:cd:0d:a8:07:ef:4c:38:4c:fd:c1:ee:78:88:24:16:35:87:35:21:6f:8e:b8:70:15:ab:5d:ee:2d:af:ea:72</code>
      <p><a href="./yamalink/Yama-Release-Ed25519.pub" target="_blank" rel="noopener noreferrer">Stáhnout veřejný podpisový klíč</a></p>
    </section>
    <footer class="yamalink-release-footer">
      <div><strong>Autor a vývojář: Lukáš Hubáček – The Yambo</strong><p>Dobrovolná podpora pomáhá financovat další vývoj. Používání aplikace na ní nezávisí.</p></div>
    </footer>
    <div class="yamalink-donation-slot" data-yamalink-donation></div>
    <div class="yamalink-release-actions">
      <button class="primary" type="button" data-download disabled>Stažení Public Beta</button>
      <a class="secondary" href="https://developer.nvidia.com/opticalflow/download" target="_blank" rel="noopener noreferrer">Oficiální NVIDIA SDK</a>
    </div>
    <p class="yamalink-release-status" role="status" aria-live="polite">Veřejné stažení bude zapnuto po ověření vydání.</p>`;
  host.replaceChildren(card);

  const donationSlot = card.querySelector('[data-yamalink-donation]');
  if (window.YamaDonations?.homeMarkup && window.YamaDonations?.mountHome) {
    donationSlot.innerHTML = window.YamaDonations.homeMarkup()
      .replace('id="podpora"', 'id="yamalink-podpora"')
      .replace('id="donation-title"', 'id="yamalink-donation-title"')
      .replace('aria-labelledby="donation-title"', 'aria-labelledby="yamalink-donation-title"');
    const donationHome = donationSlot.querySelector('[data-donation-home]');
    if (donationHome) void window.YamaDonations.mountHome(donationHome);
  } else {
    donationSlot.innerHTML = '<section class="yamalink-source-note"><h3>Dobrovolná podpora</h3><p>Možnosti podpory najdeš na hlavní stránce YamaPortalu.</p><a href="#podpora">Otevřít podporu</a></section>';
  }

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
