import 'jsr:@supabase/functions-js/edge-runtime.d.ts'
import { createClient } from 'npm:@supabase/supabase-js@2.95.0'

// The endpoint is not deployed or connected to legacy apps during phase 1.
Deno.serve(async (req: Request) => {
  const origin = req.headers.get('origin')
  const allow = (Deno.env.get('YAMA_REGISTRY_ALLOWED_ORIGINS') || 'https://yamachat.eu')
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
    const raw = await req.text()
    if (raw.length > 8192) return json({error: 'Request too large'}, 413)
    let body: Record<string, unknown>
    try { body = JSON.parse(raw) } catch { return json({error: 'Invalid JSON'}, 400) }
    if (!body || typeof body !== 'object' || Array.isArray(body)) return json({error: 'Invalid request'}, 400)
    if (body.action === 'list-projects') {
      const {data, error} = await service.rpc('service_yama_list_projects', {p_actor: actor})
      return error ? json({error: 'Unable to list projects'}, 503) : json({projects: data, enforcement: 'shadow-only'})
    }
    if (body.action === 'set-project-access') {
      // Fail closed until staging verifies the fresh-MFA and active-session flow.
      // No client can currently make access mutations through this endpoint.
      return json({error: 'Access changes are not enabled in phase 1'}, 409)
    }
    return json({error: 'Unknown action'}, 400)
  } catch {
    return json({error: 'Unavailable'}, 503)
  }
})
