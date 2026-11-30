(()=>{
  'use strict';
  const apps=[
    ['Yamachat · YamaPortal','Připojeno · společný účet a databáze','Ověřeno přihlášením správce a odpovědí serverové role.','connected'],
    ['YamaHost','Připojeno · vybraná správa','Ověřené API pro stav hostingu, využití a správu serverů; rozsah závisí na dostupnosti služby.','connected'],
    ['YamaSearch','Samostatný účet a databáze','Identita není sjednocená s Yamachatem; centrální správa zde není připojená.','partial'],
    ['YamaView · YamaRealms','Data nalezena ve společné databázi','Samostatné administrační adaptéry a úplné uživatelské přehledy nejsou připojené.','partial'],
    ['YamaHelp · YamaConvert · YamaMaker','Bez administračního adaptéru','Portal zobrazuje aplikace, ale nemá ověřené API pro jejich uživatele, verze ani provoz.','unavailable'],
    ['YamaBrain · YamaLink · Azeroth Kingdoms','Nenalezeno mezi připojenými službami','V této kopii není ověřený zdroj ani integrační rozhraní; nejsou vykazovány jako aktivní.','unavailable'],
    ['Cloudflare · hosting · náklady a kvóty','Metriky nejsou dostupné','Živé vytížení, přenosy, kvóty, limity a náklady nelze bez monitorovacího napojení ověřit.','unavailable'],
    ['Relace a zařízení napříč aplikacemi','Omezeno dostupnými rozhraními','Centrum zatím neumí bezpečně zobrazit ani odvolat všechny relace a zařízení.','unavailable']
  ];
  const esc=value=>String(value).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
  function update(root,rows){
    const active=root.querySelector('[data-admin-active-count]'),inactive=root.querySelector('[data-admin-inactive-count]'),suspended=root.querySelector('[data-admin-suspended-count]'),registrations=root.querySelector('[data-admin-new-count]');
    if(!active||!inactive||!suspended||!registrations)return;
    const cutoff=Date.now()-30*86400000;
    const timestamp=value=>{const parsed=Date.parse(value||'');return Number.isFinite(parsed)?parsed:0};
    const activeCount=rows.filter(user=>timestamp(user.last_sign_in_at)>=cutoff).length;
    active.textContent=String(activeCount);
    inactive.textContent=String(Math.max(0,rows.length-activeCount));
    suspended.textContent=String(rows.filter(user=>user.is_banned===true).length);
    registrations.textContent=String(rows.filter(user=>timestamp(user.created_at)>=cutoff).length);
    const note=root.querySelector('[data-admin-live-note]'),registrationNote=root.querySelector('[data-admin-new-note]');
    if(note)note.textContent=rows.length>=1000?'Posledních 30 dní · načtený výpis je omezen na 1 000 účtů':'Posledních 30 dní · podle serverového výpisu účtů';
    if(registrationNote)registrationNote.textContent=rows.length>=1000?'Posledních 30 dní · výpis omezen na 1 000 účtů':'Nové účty za posledních 30 dní';
  }
  function attach(){
    const panel=document.querySelector('.owner-admin .admin-content');
    if(!panel||panel.dataset.controlCenter==='ready')return;
    const heading=document.querySelector('.owner-admin > h2');
    if(heading)heading.textContent='Yama Control Center';
    const overview=document.createElement('section');
    overview.className='admin-section admin-control-overview';
    overview.dataset.ownerOnly='true';
    overview.setAttribute('aria-labelledby','admin-control-heading');
    overview.innerHTML='<div class="admin-section-heading"><div><p class="eyebrow">STAV A NAPOJENÍ</p><h3 id="admin-control-heading">Přehled ekosystému</h3></div><span class="admin-source-label">Údaje podle dostupných zdrojů</span></div><p class="caption">Katalog vychází z aplikací Portalu a dostupných administračních rozhraní. „Není napojeno“ znamená, že Portal nemá ověřené API pro danou službu.</p><div class="admin-control-metrics"><article class="admin-stat"><span>Aktivní účty</span><strong data-admin-active-count>—</strong><small data-admin-live-note>Čekám na serverový výpis</small></article><article class="admin-stat"><span>Pozastavené účty</span><strong data-admin-suspended-count>—</strong><small>Stav z ověřeného výpisu účtů</small></article><article class="admin-stat"><span>Neaktivní účty</span><strong data-admin-inactive-count>—</strong><small>Bez přihlášení za posledních 30 dní</small></article><article class="admin-stat"><span>Nové registrace</span><strong data-admin-new-count>—</strong><small data-admin-new-note>Posledních 30 dní</small></article></div><div class="admin-ecosystem-grid">'+apps.map(([name,state,description,status])=>'<article class="admin-ecosystem-card is-'+status+'"><div><strong>'+esc(name)+'</strong><span class="admin-connection-state">'+esc(state)+'</span></div><small>'+esc(description)+'</small></article>').join('')+'</div><p class="admin-control-footnote">Žádné odhady: náklady, síťový přenos, limity hostingových tarifů, úplné relace a propojení oddělených účtů se zobrazí až po připojení a ověření příslušného zdroje. Soukromý obsah uživatelů se tímto přehledem nenačítá.</p>';
    const stats=panel.querySelector('.admin-stats');
    if(stats)stats.insertAdjacentElement('afterend',overview);else panel.prepend(overview);
    panel.dataset.controlCenter='ready';
    const roleBadge=panel.querySelector('[data-admin-role]');
    const guardOwner=()=>{overview.hidden=roleBadge?.textContent?.trim()!=='OWNER'};
    if(roleBadge)new MutationObserver(guardOwner).observe(roleBadge,{childList:true,subtree:true,characterData:true});
    guardOwner();
    const users=panel.querySelector('[data-admin-users]');
    const refresh=()=>{try{const rows=JSON.parse(users?.dataset.userRows||'[]');if(Array.isArray(rows)&&rows.length)update(panel,rows)}catch{}};
    if(users)new MutationObserver(refresh).observe(users,{attributes:true,attributeFilter:['data-user-rows'],childList:true});
    refresh();
  }
  const observer=new MutationObserver(attach);
  observer.observe(document.documentElement,{childList:true,subtree:true});
  if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',attach,{once:true});else attach();
  window.YamaControlCenter=Object.freeze({apps,update});
})();
