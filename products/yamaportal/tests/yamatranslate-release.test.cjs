'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const vm=require('node:vm');
const links=require('../preview/dist/app-links.js');
const {verify,expected,manifestUrl}=require('../../../scripts/verify-yamatranslate-release.cjs');
const good={id:'translate-installer',url:expected.url,available:true,status:200};
test('YamaTranslate card stays hidden until verified and its detail download link is verified',()=>{
  assert.equal(links.verified(null,'yamatranslate').length,0);
  assert.equal(links.verified({results:[{...good,available:false}]},'yamatranslate').length,0);
  assert.equal(links.verified({results:[{...good,url:'https://example.com/'}]},'yamatranslate').length,0);
  assert.equal(links.verified({results:[good]},'yamatranslate')[0].url,expected.url);
  const source=fs.readFileSync(path.join(__dirname,'../preview/dist/app.js'),'utf8').split('function renderWelcome')[0];
  const context={document:{querySelector:()=>null},YamaAppLinks:links};
  vm.runInNewContext(source+"\n;globalThis.before=cards();availability={results:[{id:'translate-installer',url:'"+expected.url+"',available:true,status:200}]};globalThis.after=cards();",context);
  assert.doesNotMatch(context.before,/card app-yamatranslate/);
  assert.match(context.after,/card app-yamatranslate/);
  assert.match(context.after,/class="card app-yamatranslate"/);
  const detailLinks=links.markup({results:[good]},'yamatranslate');
  assert.ok(detailLinks.includes(expected.url));
  assert.doesNotMatch(links.markup({results:[{...good,available:false}]},'yamatranslate'),/YamaTranslate-Setup/);
});
test('public verification fails closed on incorrect manifest and invalid installer',async()=>{
  await assert.rejects(verify(async()=>new Response(JSON.stringify({...expected,sha256:'bad'}))),/Manifest mismatch/);
  await assert.rejects(verify(async url=>url===manifestUrl?new Response(JSON.stringify(expected)):new Response('wrong',{status:200})),/size or SHA-256 mismatch/);
  await assert.rejects(verify(async url=>url===manifestUrl?new Response(JSON.stringify(expected)):new Response(null,{status:404})),/Installer not available/);
});
