const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const links=require('../preview/dist/app-links.js');
const root=path.resolve(__dirname,'../../..');
const url='https://updates.yamachat.eu/yamawrite/YamaWrite-Setup-0.9.2-x64.exe';
test('YamaWrite retains the published installer when metadata is missing, but rejects explicitly invalid records',()=>{
 const entry={id:'write-installer',url,available:true,status:200,version:'0.9.2'};
 assert.equal(links.verified({results:[]},'write')[0].url,url);
 assert.equal(links.verified(null,'write')[0].url,url);
 assert.equal(links.verified(null,'help').length,0);
 assert.equal(links.verified({results:[{...entry,available:false}]},'write').length,0);
 assert.equal(links.verified({results:[{...entry,url:'https://example.com/fake.exe'}]},'write').length,0);
 assert.equal(links.verified({results:[entry]},'write')[0].url,url);
 assert.match(links.markup({results:[entry]},'write'),/není digitálně podepsán/);
});
test('availability endpoint fails closed for missing, redirected, or wrong-size installer',async()=>{
 const source=fs.readFileSync(path.join(root,'functions/yamawrite-download.json.js'),'utf8');
 const {onRequestGet}=await import('data:text/javascript;base64,'+Buffer.from(source).toString('base64'));
 const saved=global.fetch;
 try{
  for(const [status,size,expected] of [[404,0,false],[200,123,false],[200,52672230,true]]){
   global.fetch=async (target,options)=>{assert.equal(target,url);assert.equal(options.method,'HEAD');assert.equal(options.redirect,'error');return new Response(null,{status,headers:{'content-length':String(size)}});};
   assert.equal((await (await onRequestGet()).json()).available,expected);
  }
  global.fetch=async()=>{throw Error('network');};
  assert.equal((await (await onRequestGet()).json()).available,false);
 }finally{global.fetch=saved;}
});

test('YamaWrite catalog version and verified detail download remain available before metadata loads',()=>{
 const vm=require('node:vm');
 const app=fs.readFileSync(path.join(__dirname,'../preview/dist/app.js'),'utf8');
 const availability=JSON.parse(fs.readFileSync(path.join(__dirname,'../preview/dist/app-availability.json'),'utf8'));
 assert.equal(availability.results.find(x=>x.id==='write-installer').sha256,'329bfb93b83c69d7bc08b3b5073d9ef51d7628f6a799441a481b25ea4e53145c');
 const source=app.slice(0,app.indexOf('function renderWelcome'));
 const context={document:{querySelector:()=>null},YamaAppLinks:links};
 vm.runInNewContext(source+'\n;globalThis.card=cards(["write"]);',context);
 assert.ok(context.card.includes('Windows 0.9.2'));
 assert.match(context.card,/class="card app-write"/);
 assert.doesNotMatch(context.card,/Připravuje se/);
 const detailLinks=links.markup(null,'write');
 assert.ok(detailLinks.includes('href="/yamawrite-installer"'));
 assert.ok(detailLinks.includes('Stáhnout pro Windows 0.9.2'));
 assert.ok(!app.includes('checkYamaWriteDownload'));
});

test('production download prefers verified home storage and falls back to R2',async()=>{
 const source=fs.readFileSync(path.join(root,'functions/yamawrite-installer.js'),'utf8');
 const {onRequestGet}=await import('data:text/javascript;base64,'+Buffer.from(source).toString('base64'));
 const saved=global.fetch;
 const home='https://downloads-test.yamachat.eu/files/YamaWrite-Setup-0.9.2-x64.exe';
 try{
  for(const [status,size,destination] of [[200,52672230,home],[200,123,url],[526,0,url]]){
   global.fetch=async (target,options)=>{
    assert.equal(target,home);
    assert.equal(options.method,'HEAD');
    assert.equal(options.redirect,'manual');
    return new Response(null,{status,headers:{'content-length':String(size)}});
   };
   const reply=await onRequestGet();
   assert.equal(reply.status,302);
   assert.equal(reply.headers.get('cache-control'),'no-store');
   assert.equal(reply.headers.get('location'),destination);
  }
  global.fetch=async()=>{throw Error('offline');};
  assert.equal((await onRequestGet()).headers.get('location'),url);
 }finally{global.fetch=saved;}
});
