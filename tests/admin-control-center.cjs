const fs=require('node:fs');
const vm=require('node:vm');
const path=require('node:path');
const assert=require('node:assert/strict');
const source=fs.readFileSync(path.join(__dirname,'../products/yamaportal/preview/dist/admin-control-center.js'),'utf8');
const portal=path.join(__dirname,'../products/yamaportal/preview/dist');
const html=fs.readFileSync(path.join(portal,'index.html'),'utf8');
assert.match(html,/admin-control-center\.js/,'the dashboard extension is loaded by the current Portal entry point');
assert.match(html,/admin-control-center\.css/,'the dashboard styles are loaded by the current Portal entry point');
assert.match(source,/overview\.dataset\.ownerOnly='true'/,'the overview is restricted to the owner view');
assert.ok(fs.existsSync(path.join(portal,'admin-control-center.css')));
const listeners={};
class MutationObserver{constructor(callback){this.callback=callback}observe(){} }
const sandbox={window:{},document:{readyState:'loading',documentElement:{},addEventListener:(name,callback)=>{listeners[name]=callback},querySelector:()=>null,createElement:()=>({})},MutationObserver,Date};
vm.runInNewContext(source,sandbox);
assert.equal(typeof listeners.DOMContentLoaded,'function','script waits for the Portal document before mounting');
const elements=new Map(['[data-admin-active-count]','[data-admin-inactive-count]','[data-admin-suspended-count]','[data-admin-new-count]','[data-admin-live-note]','[data-admin-new-note]'].map(selector=>[selector,{textContent:''}]));
const root={querySelector:selector=>elements.get(selector)||null};
const now=Date.now();
sandbox.window.YamaControlCenter.update(root,[
  {last_sign_in_at:new Date(now-2*86400000).toISOString(),created_at:new Date(now-4*86400000).toISOString(),is_banned:false},
  {last_sign_in_at:new Date(now-60*86400000).toISOString(),created_at:new Date(now-60*86400000).toISOString(),is_banned:true},
  {last_sign_in_at:null,created_at:new Date(now-70*86400000).toISOString(),is_banned:false}
]);
assert.equal(elements.get('[data-admin-active-count]').textContent,'1');
assert.equal(elements.get('[data-admin-inactive-count]').textContent,'2');
assert.equal(elements.get('[data-admin-suspended-count]').textContent,'1');
assert.equal(elements.get('[data-admin-new-count]').textContent,'1');
assert.match(elements.get('[data-admin-live-note]').textContent,/serverového výpisu/);
assert.equal(sandbox.window.YamaControlCenter.apps.some(([name,state,,status])=>name==='YamaSearch'&&state.includes('Samostatný účet')&&status==='partial'),true,'separate YamaSearch identity is explicitly labeled');
assert.equal(sandbox.window.YamaControlCenter.apps.some(([,state,,status])=>state==='Metriky nejsou dostupné'&&status==='unavailable'),true,'unavailable infrastructure metrics are not fabricated');
console.log('PASS Control Center metrics use server-returned accounts and identify disconnected integrations.');
