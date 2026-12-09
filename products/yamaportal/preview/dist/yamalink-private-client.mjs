// Authenticated browser adapter for the private Cloudflare R2 release gateway.
const ENDPOINT = 'https://link-download.yamachat.eu';
const ALLOWED = /^(?:windows\/0\.2\.34\/part-00[0-4]|windows\/0\.2\.58\/(?:YamaLink-Setup-0\.2\.58\.exe|YamaLink-Portable-0\.2\.58\.zip)\.part-00[0-4])$/;
export function privateReleaseClient(supabase) {
  return {
    auth: supabase.auth,
    storage: {from(bucket) {
      if(bucket !== 'yamalink-releases') throw new Error('Invalid release bucket');
      return {async download(path) {
        if(typeof path !== 'string' || !ALLOWED.test(path)) return {data:null,error:new Error('Invalid release path')};
        const {data,error}=await supabase.auth.getSession();
        const token=data?.session?.access_token;
        if(error || typeof token!=='string' || !token) return {data:null,error:new Error('Přihlas se znovu.')};
        try {
          const response=await fetch(ENDPOINT+'/yamalink/'+path,{method:'GET',headers:{Authorization:'Bearer '+token},cache:'no-store',redirect:'error'});
          if(!response.ok) return {data:null,error:new Error('Stažení není dostupné.')};
          return {data:await response.blob(),error:null};
        } catch { return {data:null,error:new Error('Stažení není dostupné.')}; }
      }};
    }}
  };
}
