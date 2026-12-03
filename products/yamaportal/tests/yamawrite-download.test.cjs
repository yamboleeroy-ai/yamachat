const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const links=require('../preview/dist/app-links.js');
const root=path.resolve(__dirname,'../../..');
const url='https://updates.yamachat.eu/yamawrite/YamaWrite-Setup-0.9.2-x64.exe';
test('YamaWrite only links the approved installer after a successful availability check',()=>{
 const entry={id:'write-installer',url,available:true,status:200,version:'0.9.2'};
 assert.equal(links.verified({results:[]},'write').length,0);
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
