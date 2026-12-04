// Candidate browser adapter for the private R2 gateway; not enabled on the live portal.
const ENDPOINT = 'https://yamalink-preview-download.yamboleeroy.workers.dev';
export function privateReleaseClient(supabase) {
  return {
    auth: supabase.auth,
    storage: {from(bucket) {
      if(bucket !== 'yamalink-releases') throw new Error('Invalid release bucket');
      return {async download(path) {
        if(!/^windows\/0\.2\.34\/part-00[0-4]$/.test(path)) return {data:null,error:new Error('Invalid release path')};
        const {data,error}=await supabase.auth.getSession();
        const token=data?.session?.access_token;
        if(error || typeof token!=='string' || !token) return {data:null,error:new Error('Přihlas se znovu.')};
        try {
          const response=await fetch(ENDPOINT+'/yamalink/'+path,{method:'GET',headers:{Authorization:'Bearer '+token},cache:'no-store',redirect:'error'});
          if(!response.ok) return {data:null,error:new Error('Stažení není dostupné (HTTP '+response.status+').')};
          return {data:await response.blob(),error:null};
        } catch { return {data:null,error:new Error('Stažení není dostupné.')}; }
      }};
    }}
  };
}
