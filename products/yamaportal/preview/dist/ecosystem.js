/* Public editorial content. Product availability is supplied by the existing catalogue. */
const YamaPresentation = (() => {
  const modules = [
    ['YamaFrame','Funkční prototyp','Mezisnímky','Syntéza obrazu mezi dvěma skutečnými snímky. Cílem je plynulejší pohyb při přehrávání i vzdáleném hraní.','#73dec8'],
    ['YamaFlow','Experiment','Analýza pohybu','Zkoumá pohyb mezi snímky a možnosti adaptivního řízení interpolace v proměnlivých scénách.','#7ebaff'],
    ['YamaScale','Experiment','Rozlišení','Zkoumá zvětšení obrazu pro zobrazení na panelu s vyšším rozlišením.','#beabff'],
    ['YamaSharp','Experiment','Ostrost a detail','Zkoumá zvýraznění detailů a čitelnosti hran při zpracování videa.','#ffaa84'],
    ['YamaTiming','Funkční prototyp','Synchronizace','Řídí časování snímků. Přesné doručení obrazu je důležité pro stabilní pohyb a nízkou latenci.','#f2ca78'],
    ['YamaQuality','Experiment','Adaptivní kvalita','Zkoumá volbu kvality zpracování podle dostupného výkonu GPU.','#e69bc8'],
    ['YamaMemory','Experiment','Obrazové prostředky','Sleduje využití obrazových a GPU prostředků jako základ pro jejich efektivní správu.','#96d197']
  ];
  const entries = [
    ['yamarender','Vlastní technologie'],['vyvoj','Vývojové projekty'],['stazeni','Stažení'],['infrastruktura','YamaServer'],['autor','O autorovi']
  ];
  const menu = () => '<div class="studio-menu" aria-label="Sekce portálu">'+entries.map(([key,title])=>'<a href="#'+key+'">'+title+'</a>').join('')+'</div>';
  const hero = () => '<div class="studio-hero"><div class="studio-copy"><p class="eyebrow">YamaPortal · Softwarový ekosystém</p><h1>Aplikace a technologie</h1><p>Komunikace, vzdálené hraní a nástroje pro každodenní práci.</p><a class="studio-action" href="#aplikace">Procházet aplikace →</a><a class="engine-feature" href="#yamarender"><strong>YamaRender Engine™</strong><span>Advanced Visual Engine ↗</span></a></div></div>';
  const engine = () => '<p class="eyebrow">Advanced Visual Engine · In Development</p><h1>YamaRender Engine™</h1><p class="motto">Precision. Performance. Fluidity.</p><p>Nezávisle vyvíjený obrazový engine v C++23 a HLSL používá DirectX 12. Pohyb, mezisnímky i rozlišení zpracovává lokálně. Vývoj se zaměřuje na výkon GPU, přesné časování a minimalizaci latence s prioritou pro NVIDIA RTX. Podpora dalších grafických karet je plánovaná.</p><h2>Technologické součásti</h2><div class="studio-modules">'+modules.map(([name,status,focus,description],i)=>'<details class="component c'+i+'"><summary><small>'+status+'</small><strong>'+name+'</strong><span>'+focus+'</span></summary><p>'+description+'</p></details>').join('')+'</div><h2>Budoucí využití</h2><p>Mezi možné směry patří počítačové hry, Remote Play, cloud gaming, streamování obrazu a vzdálená plocha. Další prostor nabízejí videopřehrávače, multimediální a vizualizační aplikace. Integrace třetích stran, samostatné SDK a komerční licencování jsou možné budoucí kroky.</p><h2>Autor a vlastnictví</h2><p>Soukromou technologii samostatně vyvíjí a vlastní Lukáš Hubáček (The Yambo). Vlastní zdrojový kód, algoritmy a autorská práva zůstávají pod jeho kontrolou. Externí systémové komponenty se řídí příslušnými licencemi.</p>';
  const sections = {
    yamarender: engine,
    vyvoj: () => '<p class="eyebrow">Vývojové projekty</p><h1>Ve vývoji</h1><h2>YamaRender Engine™</h2><p>Soukromý vývoj obrazové technologie od analýzy pohybu po časování výsledného snímku.</p><a class="studio-action" href="#yamarender">Prohlédnout součásti →</a><h2>YamaMaker</h2><p>Připravovaná aplikace. Její aktuální stav najdeš v katalogu.</p><a href="#produkt-maker">Detail YamaMaker →</a>',
    infrastruktura: () => '<p class="eyebrow">Vlastní infrastruktura</p><h1>YamaServer</h1><p>Vlastní Linux server zajišťuje produkční hosting YamaPortalu. Uchovává veřejné instalační balíčky a poskytuje je uživatelům prostřednictvím stávajících distribučních odkazů.</p><h2>Od testu k vydání</h2><p>Oddělené testovací prostředí, správa aktualizací a zálohování umožňují kontrolovat, jaké vydání se dostane k uživatelům. Domácí hosting omezuje závislost na externích službách. Cloudflare Pages a R2 slouží jako záložní infrastruktura.</p><a class="studio-action" href="#aktualizace">Přejít na aktualizace →</a>',
    autor: () => '<p class="eyebrow">O autorovi</p><h1>Lukáš Hubáček</h1><p class="motto">The Yambo</p><p>Nezávislý vývojář vlastních aplikací a obrazových technologií. Vedle softwaru dlouhodobě rozvíjí vlastní serverovou infrastrukturu pro vydávání a distribuci.</p><h2>Směr vývoje</h2><p>YamaRender Engine™ otevírá prostor pro budoucí komerční spolupráci. Dnes projekt prochází soukromým vývojem.</p><a class="studio-action" href="#podpora">Podpořit vývoj →</a>'
  };
  return {hero,menu,sections};
})();
