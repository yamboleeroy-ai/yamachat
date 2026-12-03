const test=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const path=require('node:path');
const {stripTypeScriptTypes}=require('node:module');
const root=path.join(__dirname,'..');
const edge=fs.readFileSync(path.join(root,'supabase/functions/yamaportal-project-registry/index.ts'),'utf8').replace(/^import .*$/gm,'');
const js=stripTypeScriptTypes(edge,{mode:'strip'});
const actor='11111111-1111-4111-8111-111111111111',session='22222222-2222-4222-8222-222222222222',target='33333333-3333-4333-8333-333333333333';
function harness(overrides={}){
  const cfg={owner:true,valid:true,aal:'aal2',active:true,writes:false,fresh:true,...overrides};
  const calls=[];
  const auth={auth:{
    getUser:async()=>cfg.valid?{data:{user:{id:actor}}}:{data:{user:null},error:new Error('bad token')},
    getClaims:async()=>({data:{claims:{sub:actor,session_id:session}}}),
    mfa:{getAuthenticatorAssuranceLevel:async()=>({data:{currentLevel:cfg.aal,currentAuthenticationMethods:[{method:'totp',timestamp:Math.floor(Date.now()/1000)-(cfg.fresh?0:600)}]}})}
  }};
  const service={rpc:async(name,args)=>{
    calls.push({name,args});
    if(name==='service_is_platform_owner')return {data:cfg.owner};
    if(name==='service_yama_active_owner_session')return {data:cfg.active};
    if(name==='service_yama_list_projects')return {data:[{project_key:'yamachat'}]};
    if(name==='service_yama_get_user_projects'||name==='service_yama_get_access_audit')return {data:[]};
    if(name==='service_yama_set_project_access_v2')return {data:null};
    throw Error('Unexpected RPC '+name);
  }};
  let handler;
  const env={SUPABASE_URL:'https://test.invalid',SUPABASE_ANON_KEY:'anon',SUPABASE_SERVICE_ROLE_KEY:'server',YAMA_REGISTRY_ENABLE_WRITES:String(cfg.writes)};
  vm.runInNewContext(js,{Deno:{env:{get:k=>env[k]},serve:fn=>{handler=fn;}},createClient:(_url,key)=>key==='anon'?auth:service,Response,Request,Date,JSON,Number,Set});
  return {calls,send:(body,opts={})=>handler(new Request('https://test.invalid',{method:'POST',headers:{Authorization:'Bearer fake-token','Content-Type':'application/json',...opts},body:JSON.stringify(body)}))};
}
const change={action:'set-project-access',user_id:target,project_key:'yamachat',access_state:'denied',project_role:'user',reason:'test change',p_actor:target};
test('non-owner cannot read or write project data',async()=>{const h=harness({owner:false,writes:true});assert.equal((await h.send(change)).status,403);assert.deepEqual(h.calls.map(x=>x.name),['service_is_platform_owner']);});
test('invalid JWT, insufficient MFA and revoked sessions fail closed',async()=>{for(const [cfg,status] of [[{valid:false},401],[{aal:'aal1'},403],[{active:false},401]]){const h=harness(cfg);assert.equal((await h.send({action:'list-projects'})).status,status);assert(!h.calls.some(x=>x.name==='service_yama_list_projects'));}});
test('writes off by default, even with owner and MFA',async()=>{const h=harness();const r=await h.send(change);assert.equal(r.status,409);assert(!h.calls.some(x=>x.name==='service_yama_set_project_access_v2'));});
test('stale MFA and malformed access state rejected',async()=>{assert.equal((await harness({writes:true,fresh:false}).send(change)).status,403);assert.equal((await harness({writes:true}).send({...change,access_state:'owner'})).status,400);});
test('write actor and session are derived from verified identity, never request JSON',async()=>{const h=harness({writes:true});const r=await h.send(change);assert.equal(r.status,200);assert.equal((await r.json()).enforcement,'shadow-only');const call=h.calls.find(x=>x.name==='service_yama_set_project_access_v2');assert.equal(call.args.p_actor,actor);assert.equal(call.args.p_session,session);assert.equal(call.args.p_target,target);});
test('registry and user reads work and report shadow-only mode',async()=>{const h=harness();for(const body of [{action:'list-projects'},{action:'get-user-projects',user_id:target},{action:'get-access-audit',user_id:target}]){const r=await h.send(body);assert.equal(r.status,200);const data=await r.json();assert.equal(data.enforcement,'shadow-only');assert.equal(data.writes_enabled,false);}});
test('unapproved browser origin rejected',async()=>{assert.equal((await harness().send(change,{origin:'https://other.invalid'})).status,403);});
test('legacy UI and central registry integration remain separate',()=>{const ui=fs.readFileSync(path.join(root,'products/yamaportal/preview/dist/admin-ui.js'),'utf8');assert.match(ui,/functions\.invoke\('yamachat-snapshot-v11'/);assert.match(ui,/rpc\('yama_owner_registry_v2'/);assert.match(ui,/set-project-mode/);assert.match(ui,/enforcement_scope/);assert.match(ui,/data-yama-registry/);assert.match(ui,/shadow|plánovan/i);assert.doesNotMatch(ui,/service_role|sb_secret_/i);});
