const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const {pathToFileURL}=require('node:url');

const root=path.join(__dirname,'..','..','..');
const product=path.join(root,'products','yamaportal');
const pkg=JSON.parse(fs.readFileSync(path.join(product,'package.json'),'utf8'));
const lock=JSON.parse(fs.readFileSync(path.join(product,'package-lock.json'),'utf8'));
const release=JSON.parse(fs.readFileSync(path.join(product,'release-notes',`v${pkg.version}.json`),'utf8'));
const app=fs.readFileSync(path.join(product,'preview','dist','app.js'),'utf8');
const links=fs.readFileSync(path.join(product,'preview','dist','app-links.js'),'utf8');
const html=fs.readFileSync(path.join(product,'preview','dist','index.html'),'utf8');
const releaseWorkflow=fs.readFileSync(path.join(root,'.github','workflows','yamaportal-release.yml'),'utf8');
const pagesWorkflow=fs.readFileSync(path.join(root,'.github','workflows','yamaportal-pages-production.yml'),'utf8');
const pagesBuilder=fs.readFileSync(path.join(root,'scripts','prepare-cloudflare-pages.mjs'),'utf8');
const donationsFunction=fs.readFileSync(path.join(root,'supabase','functions','yama-donations','index.ts'),'utf8');

test('Yamaportal release version has one package source and complete release notes',()=>{
  assert.match(pkg.version,/^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$/);
  assert.equal(lock.version,pkg.version);
  assert.equal(lock.packages[''].version,pkg.version);
  assert.equal(release.title,`Yamaportal ${pkg.version}`);
  for(const key of ['kind','summary','details'])assert.ok(release[key]);
  assert.ok(Array.isArray(release.platforms)&&release.platforms.length>0);
  assert.match(releaseWorkflow,/release-notes\/v\$\(\$package\.version\)\.json/);
});


test('Web/PWA version follows its release feed while Windows remains independently versioned',async()=>{
  const {resolveYamaportalWebVersion}=await import(pathToFileURL(path.join(root,'scripts','yamaportal-web-version.mjs')).href);
  const feed=JSON.parse(fs.readFileSync(path.join(root,'release-feed.json'),'utf8'));
  const webRelease=feed.releases.find(item=>item.id==='yamaportal:v0.2.8');
  const windowsRelease=feed.releases.find(item=>item.id==='yamaportal:v0.2.7');
  assert.equal(pkg.version,'0.2.7');
  assert.deepEqual(webRelease.platforms,['Web / PWA']);
  assert.deepEqual(windowsRelease.platforms,['Windows']);
  assert.equal(resolveYamaportalWebVersion(feed),'0.2.8');
});

test('Windows release names and latest manifest use the package version and publish notes',()=>{
  assert.match(releaseWorkflow,/outputs:[\s\S]*version: \$\{\{ steps\.portal-version\.outputs\.version \}\}/);
  assert.match(releaseWorkflow,/Yamaportal-\$kind-\$VERSION-x64\.exe/);
  assert.match(releaseWorkflow,/version,publishedAt:releasedAt/);
  assert.match(releaseWorkflow,/\.release\.id == \("yamaportal:v" \+ \$v\)/);
  assert.ok(releaseWorkflow.includes('Smoke-test the packaged Windows application'));
  assert.ok(releaseWorkflow.includes("ArgumentList '--smoke-test'"));
  assert.doesNotMatch(releaseWorkflow,/Yamaportal-Setup-0\.2\.0-x64\.exe/);
  assert.doesNotMatch(releaseWorkflow,/"version":"0\.2\.0"/);
});

test('Pages release verification follows the published Web/PWA version independently of Windows',()=>{
  assert.ok(pagesWorkflow.includes('matchingWebRelease=feed.releases.find'));
  assert.ok(pagesWorkflow.includes('matchingWebRelease.platforms.includes'));
  assert.ok(pagesWorkflow.includes('portal-version.json'));
  assert.equal(pagesWorkflow.includes("portalVersion=JSON.parse(fs.readFileSync('products/yamaportal/package.json'"),false);
  assert.ok(pagesBuilder.includes('resolveYamaportalWebVersion(releaseFeed)'));
  assert.equal(pagesBuilder.includes('version:portalPackage.version'),false);
  assert.ok(pagesWorkflow.includes('web-dist/portal-version.json'));
});

test('production Pages deployment is limited to verified release feed and explicit existing web hotfix paths',()=>{
  const push=pagesWorkflow.match(/push:[\s\S]*?paths:([\s\S]*?)permissions:/)?.[1]||'';
  assert.match(push,/release-feed\.json/);
  // Existing web-only hotfix exceptions are explicitly allowlisted; no broad path trigger.
  const paths=[...push.matchAll(/^\s*-\s*'([^']+)'/gm)].map(item=>item[1]);
  assert.deepEqual(paths.sort(),['release-feed.json','products/yamaportal/preview/dist/yamahost-ui.js','products/yamaportal/preview/dist/app.js','scripts/prepare-cloudflare-pages.mjs','scripts/yamaportal-web-version.mjs'].sort());
  assert.ok(releaseWorkflow.includes('git commit -m \"Record Yamaportal $VERSION release\"'));
  assert.ok(!releaseWorkflow.includes('[skip ci]'));
  assert.ok(releaseWorkflow.includes('actions: write'));
  assert.ok(releaseWorkflow.includes('/actions/workflows/yamaportal-pages-production.yml/dispatches'));
});

test('donation endpoint rejects opaque origins and keeps Fio access server-side',()=>{
  assert.ok(donationsFunction.includes("'yamachat.eu'"));
  assert.ok(donationsFunction.includes("'www.yamachat.eu'"));
  assert.equal(donationsFunction.includes("if (origin === 'null') return true"),false);
  assert.equal(donationsFunction.includes("'Access-Control-Allow-Origin': '*'"),false);
  assert.ok(donationsFunction.includes("Deno.env.get('FIO_API_TOKEN')"));
  assert.equal((app+links+html).includes('FIO_API_TOKEN'),false);
  assert.equal((app+links+html).includes('fioapi.fio.cz'),false);
});

test('Yamaportal is listed with working web, PWA and current download routes',()=>{
  assert.match(app,/id:'yamaportal',name:'Yamaportal',icon:'yamaportal\.png'/);
  assert.match(app,/cards\(\['yamaportal','chat','search','help','view','convert','write','yamatranslate','yamalink','yamahost-launcher','azeroth-kingdoms'\]\)/);
  assert.match(app,/id==='yamaportal'\?'<button class="primary" data-detail="yamaportal"/);
  assert.match(links,/Otevřít web \/ PWA/);
  assert.match(links,/data-portal-route="stazeni"/);
  assert.match(html,/id="portal-version"/);
});
