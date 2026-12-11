(function(root,factory){const api=factory();if(typeof module==='object'&&module.exports)module.exports=api;else root.YamaAppLinks=api;})(typeof globalThis!=='undefined'?globalThis:this,()=>{
  'use strict';
  const links={chat:[['chat-web','Otevřít Yamachat na webu','https://yamachat.eu/yamachat.html'],['chat-download','Stažení Yamachatu','https://yamachat.eu/download/']],search:[['search-android','Android APK','https://updates.yamachat.eu/yamasearch/YamaSearch-Android-latest.apk'],['search-ios','iPhone / iPad PWA','https://yamachat.eu/yamasearch/'],['search-installer','Windows instalátor','https://updates.yamachat.eu/yamasearch/YamaSearch-Setup-latest.exe'],['search-portable','Windows portable','https://updates.yamachat.eu/yamasearch/YamaSearch-Portable-latest.zip']],help:[['help-installer','Windows instalátor','https://updates.yamachat.eu/yamahelp/YamaHelp-Setup-latest.exe'],['help-portable','Windows portable','https://updates.yamachat.eu/yamahelp/YamaHelp-Portable-latest.zip']],view:[['view-installer','Windows instalátor 1.6.8','https://updates.yamachat.eu/yamaview/YamaView-Setup-1.6.8.exe'],['view-portable','Windows portable 1.6.8','https://updates.yamachat.eu/yamaview/YamaView-Portable-1.6.8.zip'],['view-android','Android APK 1.6.9','https://updates.yamachat.eu/yamaview/YamaView-Android-1.6.9.apk']]};
  links['yamahost-launcher']=[['yamahost-desktop','Stáhnout pro Windows (.zip)','https://yamahost.yamachat.eu/desktop-downloads/YamaHost-Desktop-Windows.zip']];
  links.convert=[['convert-android','Stáhnout Android APK','https://updates.yamachat.eu/yamaconvert/YamaConvert-Android-latest.apk'],['convert-android-pwa','Otevřít Android PWA','https://yamachat.eu/yamaconvert/'],['convert-windows','Instalátor pro Windows (.exe)','https://updates.yamachat.eu/yamaconvert/YamaConvert-Setup-latest.exe'],['convert-windows-portable','Windows portable (.zip)','https://updates.yamachat.eu/yamaconvert/YamaConvert-Portable-latest.zip']];
  links.write=[['write-installer','Stáhnout pro Windows 0.9.2 (.exe)','https://updates.yamachat.eu/yamawrite/YamaWrite-Setup-0.9.2-x64.exe']];
  links.yamatranslate=[['translate-installer','Stáhnout pro Windows 0.24.1 (.exe)','https://updates.yamachat.eu/yamatranslate/YamaTranslate-Setup-0.24.1-x64.exe']];
  const publishedWrite=Object.freeze({id:'write-installer',url:links.write[0][2],available:true,status:200,version:'0.9.2'});
  const escape=value=>String(value??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
  function verified(report,id){
    let results=Array.isArray(report?.results)?report.results:[];
    if(id==='write'&&!results.some(item=>item?.id==='write-installer'))results=[...results,publishedWrite];
    return (links[id]||[]).filter(([key,,url])=>results.some(result=>result?.id===key&&result.url===url&&result.available===true&&result.status===200)).map(([,label,url])=>({label,url}));
  }
  const hostedDownloads = new Set([
    "https://updates.yamachat.eu/yamasearch/YamaSearch-Setup-latest.exe",
    "https://updates.yamachat.eu/yamasearch/YamaSearch-Portable-latest.zip",
    "https://updates.yamachat.eu/yamasearch/YamaSearch-Android-latest.apk",
    "https://updates.yamachat.eu/yamahelp/YamaHelp-Setup-latest.exe",
    "https://updates.yamachat.eu/yamahelp/YamaHelp-Portable-latest.zip",
    "https://updates.yamachat.eu/yamaview/YamaView-Setup-1.6.8.exe",
    "https://updates.yamachat.eu/yamaview/YamaView-Portable-1.6.8.zip",
    "https://updates.yamachat.eu/yamaview/YamaView-Android-1.6.9.apk",
    "https://updates.yamachat.eu/yamaconvert/YamaConvert-Setup-latest.exe",
    "https://updates.yamachat.eu/yamaconvert/YamaConvert-Portable-latest.zip",
    "https://updates.yamachat.eu/yamaconvert/YamaConvert-Android-latest.apk",
    "https://updates.yamachat.eu/yamatranslate/YamaTranslate-Setup-0.24.1-x64.exe",
  ]);
  function downloadHref(url){
    return hostedDownloads.has(url)?'/install/'+url.slice(url.lastIndexOf('/')+1):url;
  }
  function cardShell({app,version,iconHTML='',contentHTML='',className=''}){
    const name=typeof app==='string'?app:app?.name||'Aplikace';
    const platform=typeof app==='string'?'':app?.platform||'';
    const cls=('app-download-card '+className).trim();
    return '<article class="'+escape(cls)+'" data-app-download-card><header class="app-download-card__header"><div class="app-download-card__identity"><span class="app-download-card__icon">'+iconHTML+'</span><div class="app-download-card__heading"><p class="app-download-card__platform">'+escape(platform)+'</p><h4>'+escape(name)+'</h4></div></div><aside class="app-download-card__version"><span>Aktuální verze</span><strong>'+escape(version||'Podrobnosti se připravují')+'</strong></aside></header><div class="app-download-card__content">'+contentHTML+'</div></article>';
  }
  function markup(report,app,options={}){
    const id=typeof app==='string'?app:app?.id||'';
    const appData=typeof app==='string'?{id,name:app,platform:''}:app||{id:'',name:'Aplikace',platform:''};
    let actions=id==='yamaportal'?[
      '<button class="secondary" type="button" data-portal-route="stazeni">Windows a PWA ke stažení →</button>',
      '<button class="secondary" type="button" data-portal-route="aktualizace">Historie aktualizací →</button>'
    ]:id==='azeroth-kingdoms'?(options.primaryAction?[options.primaryAction]:[]):id==='convert'?(links.convert||[]).map(([,label,url])=>({label,url})).map(action=>'<a class="secondary" href="'+escape(downloadHref(action.url))+'" target="_blank" rel="noopener noreferrer">'+escape(action.label)+' ↗</a>'):verified(report,id).map(action=>{
      let href=downloadHref(action.url);
      if(id==='write')href='/yamawrite-installer';
      if(id==='chat'&&action.url==='https://yamachat.eu/yamachat.html')href=standaloneChatUrl(action.url);
      return '<a class="secondary" href="'+escape(href)+'" target="_blank" rel="noopener noreferrer">'+escape(action.label)+' ↗</a>';
    });
    if(id==='yamaportal')actions.unshift('<a class="secondary" href="https://yamachat.eu/" target="_blank" rel="noopener noreferrer">Otevřít web / PWA ↗</a>');
    const notes={
      yamaportal:'Web, PWA a Windows se otevírají nebo stahují přes oficiální sekce Yamaportalu.',
      chat:'Webové spuštění a stažení vedou na oficiální Yamachat.',
      search:'Android, Windows a iPhone/iPad mají samostatné odkazy podle dostupné platformy.',
      help:'Instalátor a portable ZIP jsou dostupné po ověření distribučního zdroje.',
      view:'Android APK i Windows instalátor a portable ZIP mají vlastní verze. Windows varianta používá ruční přihlášení e-mailem a heslem. Fyzický Android test jsme zde samostatně neprovedli.',
      'yamahost-launcher':'Rozbal celý ZIP a spusť YamaHost.exe. Při aktualizaci zachovej původní složku s uživatelskými daty.',
      convert:'Windows aplikace běží místně. Odkazy zachovávají dostupné Android, Windows a webové varianty.',
      write:'Windows 10/11 x64. Instalační soubor není digitálně podepsán; aktualizaci uživatel potvrzuje.',
      yamatranslate:'Windows 10/11 x64. Překlad je offline; instalátor není digitálně podepsán.',
      'azeroth-kingdoms':'Hra se otevírá ve webovém prohlížeči.'
    };
    const hasActions=actions.length>0;
    const message=hasActions?'Odkazy níže odpovídají dostupným možnostem této aplikace.':'Pro tuto aplikaci zatím není potvrzené veřejné stažení.';
    const content='<p class="app-download-card__intro">'+escape(message)+'</p>'+(hasActions?'<div class="app-actions app-download-card__actions">'+actions.join('')+'</div>':'<div class="app-download-card__empty" role="status">Stažení se připravuje nebo není pro tuto platformu dostupné.</div>')+(notes[id]?'<p class="caption">'+escape(notes[id])+'</p>':'');
    return cardShell({app:appData,version:options.version||appData.status,iconHTML:options.iconHTML||'',contentHTML:content});
  }
  function standaloneChatUrl(fallback){try{if(typeof location!=='undefined'&&/^https?:$/.test(location.protocol))return new URL('/yamachat.html',location.origin).href;}catch{}return fallback;}
  return {verified,markup,cardShell};
});