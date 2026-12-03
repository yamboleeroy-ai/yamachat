'use strict';
const fs=require('node:fs');
const path=require('node:path');
const crypto=require('node:crypto');
const os=require('node:os');
const {execFileSync}=require('node:child_process');
const root=path.resolve(__dirname,'..');
const expected=Object.freeze({
  app:'yamatranslate',version:'0.24.1',
  url:'https://updates.yamachat.eu/yamatranslate/YamaTranslate-Setup-0.24.1-x64.exe',
  sha256:'79ebbd7928f0951fd62b600839684bb3e91b526c4bd43d3328eda65bd0c1929c',
  size:40015512
});
const manifestUrl='https://updates.yamachat.eu/yamatranslate/latest.json';
async function verify(fetchImpl=globalThis.fetch){
  const manifestResponse=await fetchImpl(manifestUrl,{redirect:'error',cache:'no-store',signal:AbortSignal.timeout(20000)});
  if(manifestResponse.status!==200)throw Error('Update manifest not available: '+manifestResponse.status);
  const manifestText=await manifestResponse.text();
  if(manifestText.length>16384)throw Error('Update manifest too large');
  const manifest=JSON.parse(manifestText);
  for(const [key,value] of Object.entries(expected))if(manifest[key]!==value)throw Error('Manifest mismatch: '+key);
  const response=await fetchImpl(expected.url,{redirect:'error',cache:'no-store',signal:AbortSignal.timeout(180000)});
  if(response.status!==200||!response.body)throw Error('Installer not available: '+response.status);
  const declared=response.headers.get('content-length');
  if(declared!==null&&Number(declared)!==expected.size)throw Error('Wrong Content-Length');
  let size=0;const digest=crypto.createHash('sha256');
  for await(const chunk of response.body){size+=chunk.length;if(size>expected.size)throw Error('Installer exceeds expected size');digest.update(chunk);}
  if(size!==expected.size||digest.digest('hex')!==expected.sha256)throw Error('Published installer size or SHA-256 mismatch');
  return {...expected};
}
function record(verified){
  for(const [key,value] of Object.entries(expected))if(verified[key]!==value)throw Error('Verified metadata mismatch: '+key);
  const now=new Date().toISOString();
  const availabilityPath=path.join(root,'products/yamaportal/preview/dist/app-availability.json');
  const report=JSON.parse(fs.readFileSync(availabilityPath,'utf8'));
  if(!Array.isArray(report.results))throw Error('Unexpected availability format');
  const entry={id:'yamatranslate:0.24.1',app:'yamatranslate',kind:'new-app',version:expected.version,title:'YamaTranslate 0.24.1',summary:'Offline překlad anglických titulků do češtiny v reálném čase.',details:'Windows 10/11 x64. Překlad a OCR probíhají místně. Volitelná kontrola aktualizací při spuštění; instalaci aktualizace potvrzuje uživatel. Viditelnost nad exkluzivním fullscreenem závisí na aplikaci. Instalátor není digitálně podepsán.',releasedAt:now,platforms:['Windows']};
  const feed=JSON.parse(fs.readFileSync(path.join(root,'release-feed.json'),'utf8'));
  const prior=feed.releases.find(item=>item.id===entry.id);
  if(prior)entry.releasedAt=prior.releasedAt;
  const temp=fs.mkdtempSync(path.join(os.tmpdir(),'yamatranslate-release-'));
  try{
    const entryFile=path.join(temp,'entry.json');fs.writeFileSync(entryFile,JSON.stringify(entry));
    execFileSync(process.execPath,[path.join(root,'scripts/record-portal-release.cjs'),entryFile],{stdio:'inherit'});
    const item={id:'translate-installer',url:expected.url,status:200,type:'application/vnd.microsoft.portable-executable',available:true,version:expected.version,verifiedAt:now.slice(0,10),bytes:expected.size,sha256:expected.sha256};
    report.results=[...report.results.filter(x=>x.id!==item.id),item];
    fs.writeFileSync(availabilityPath,JSON.stringify(report,null,2)+'\n');
  }finally{fs.rmSync(temp,{recursive:true,force:true});}
}
if(require.main===module)verify().then(result=>{
  console.log('Verified public installer:',result.sha256,result.size);
  if(process.argv.includes('--record'))record(result);
}).catch(error=>{console.error(error.message);process.exitCode=1;});
module.exports={verify,expected,manifestUrl};
