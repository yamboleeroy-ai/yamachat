import 'jsr:@supabase/functions-js/edge-runtime.d.ts'
import { createClient } from 'npm:@supabase/supabase-js@2.95.0'

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
const projectKey = /^[a-z][a-z0-9-]{1,63}$/
const states = new Set(['allowed','restricted','denied'])
const roles = new Set(['project_admin','developer','moderator','tester','user'])
// Writes are opt-in only after staged integration tests; legacy apps are not enforcing these rules.
Deno.serve(async (req: Request) => {
  const origin = req.headers.get('origin')
  const allow = (Deno.env.get('YAMA_REGISTRY_ALLOWED_ORIGINS') || 'https://yamachat.eu,http://127.0.0.1:4188')
    .split(',').map(s => s.trim()).filter(Boolean)
  const headers: Record<string, string> = {
    'Cache-Control': 'no-store', 'Content-Type': 'application/json; charset=utf-8',
    'Vary': 'Origin', 'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info'
  }
  if (origin && allow.includes(origin)) headers['Access-Control-Allow-Origin'] = origin
  const json = (body: unknown, status = 200) =>
    new Response(JSON.stringify(body), { status, headers })
  if (origin && !allow.includes(origin)) return json({error: 'Forbidden origin'}, 403)
  if (req.method === 'OPTIONS') return new Response(null, {status: 204, headers})
  if (req.method !== 'POST') return json({error: 'Method not allowed'}, 405)
  const url = Deno.env.get('SUPABASE_URL')
  const anon = Deno.env.get('SUPABASE_ANON_KEY')
  const secret = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
  if (!url || !anon || !secret) return json({error: 'Unavailable'}, 503)
  const token = req.headers.get('authorization')?.match(/^Bearer\s+([^\s]+)$/i)?.[1]
  if (!token) return json({error: 'Unauthorized'}, 401)
  const options = {auth: {autoRefreshToken: false, persistSession: false}}
  const auth = createClient(url, anon, options)
  const service = createClient(url, secret, options)
  try {
    const {data: identity, error: identityError} = await auth.auth.getUser(token)
    if (identityError || !identity.user) return json({error: 'Unauthorized'}, 401)
    const actor = identity.user.id
    const {data: owner, error: ownerError} = await service.rpc('service_is_platform_owner', {p_user_id: actor})
    if (ownerError) return json({error: 'Unavailable'}, 503)
    if (owner !== true) return json({error: 'Forbidden'}, 403)
    const {data: assurance, error: assuranceError} = await auth.auth.mfa.getAuthenticatorAssuranceLevel(token)
    if (assuranceError || assurance?.currentLevel !== 'aal2') return json({error: 'MFA required'}, 403)
    const {data: claimsData, error: claimsError} = await auth.auth.getClaims(token)
    const claims = claimsData?.claims
    const sessionId = claims?.session_id
    if (claimsError || claims?.sub !== actor || typeof sessionId !== 'string' || !uuid.test(sessionId))
      return json({error: 'Invalid session'}, 401)
    const {data: active, error: activeError} = await service.rpc('service_yama_active_owner_session', {p_actor: actor,p_session: sessionId})
    if (activeError) return json({error:'Unavailable'},503)
    if (active !== true) return json({error:'Session no longer active'},401)
    const writesEnabled = Deno.env.get('YAMA_REGISTRY_ENABLE_WRITES') === 'true'
    const raw = await req.text()
    if (raw.length > 8192) return json({error: 'Request too large'}, 413)
    let body: Record<string, unknown>
    try { body = JSON.parse(raw) } catch { return json({error: 'Invalid JSON'}, 400) }
    if (!body || typeof body !== 'object' || Array.isArray(body)) return json({error: 'Invalid request'}, 400)
    if (body.action === 'list-projects') {
      const {data, error} = await service.rpc('service_yama_list_projects', {p_actor: actor})
      return error ? json({error: 'Unable to list projects'}, 503) : json({projects: data, enforcement: 'shadow-only', writes_enabled: writesEnabled})
    }
    if (body.action === 'get-user-projects' || body.action === 'get-access-audit' || body.action === 'set-project-access') {
      const target = body.user_id
      if (typeof target !== 'string' || !uuid.test(target)) return json({error:'Invalid user ID'},400)
      if (body.action === 'get-user-projects' || body.action === 'get-access-audit') {
        const rpc = body.action === 'get-user-projects' ? 'service_yama_get_user_projects' : 'service_yama_get_access_audit'
        const {data,error} = await service.rpc(rpc,{p_actor:actor,p_target:target})
        return error ? json({error:'Unable to read data'},503) : json({rows:data, enforcement:'shadow-only',writes_enabled:writesEnabled})
      }
      if (!writesEnabled) return json({error:'Access changes are not enabled'},409)
      const now = Math.floor(Date.now()/1000)
      const recentMfa = (assurance.currentAuthenticationMethods || []).some(item =>
        typeof item === 'object' && item !== null &&
        ['totp','phone','webauthn'].includes(item.method) &&
        Number.isFinite(item.timestamp) && item.timestamp <= now+30 && item.timestamp >= now-300)
      if (!recentMfa) return json({error:'MFA verification within the last five minutes required'},403)
      const project=body.project_key, access=body.access_state, role=body.project_role, reason=body.reason
      if (typeof project !== 'string' || !projectKey.test(project) ||
          typeof access !== 'string' || !states.has(access) ||
          typeof role !== 'string' || !roles.has(role) ||
          typeof reason !== 'string' || reason.trim().length<2 || reason.trim().length>500)
        return json({error:'Invalid access change'},400)
      const {error} = await service.rpc('service_yama_set_project_access_v2',{
        p_actor:actor,p_session:sessionId,p_project:project,p_target:target,p_access:access,p_role:role,p_reason:reason.trim()})
      if (error) return json({error:'Access change rejected'},error.code==='42501'?403:400)
      return json({ok:true,enforcement:'shadow-only'})
    }
    return json({error: 'Unknown action'}, 400)
  } catch {
    return json({error: 'Unavailable'}, 503)
  }
})
