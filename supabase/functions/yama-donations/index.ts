import 'jsr:@supabase/functions-js/edge-runtime.d.ts'
import { createClient } from 'npm:@supabase/supabase-js@2.95.0'
import QRCode from 'npm:qrcode@1.5.4'

const ACCOUNT_IBAN = 'CZ3420100000002700849629'
const allowedOrigin = (origin: string) => {
  if (!origin) return false
  // Electron/file:// and sandboxed PWA shells report the opaque `null` origin.
  // This public endpoint still validates owner actions and rate-limits creation.
  if (origin === 'null') return true
  try {
    const url = new URL(origin)
    return url.protocol === 'https:' && ['yamachat.eu', 'www.yamachat.eu', 'yamaportal-redesign-preview.yamachat.pages.dev'].includes(url.hostname)
      || (url.protocol === 'http:' && ['localhost', '127.0.0.1'].includes(url.hostname))
  } catch { return false }
}

const corsHeaders = (origin: string) => ({
  ...(allowedOrigin(origin) ? { 'Access-Control-Allow-Origin': origin, 'Vary': 'Origin' } : {}),
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info',
  'Cache-Control': 'no-store, max-age=0',
  'Pragma': 'no-cache'
})
const json = (body: unknown, status = 200, origin = '') => new Response(JSON.stringify(body), {
  status,
  headers: { ...corsHeaders(origin), 'Content-Type': 'application/json; charset=utf-8' }
})
const clean = (value: unknown, max = 120) => String(value ?? '').trim().slice(0, max)
const digest = async (value: string) => Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(value)))).map(byte => byte.toString(16).padStart(2, '0')).join('')
const hmac = async (value: string, keyValue: string) => {
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(keyValue), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign'])
  return Array.from(new Uint8Array(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(value)))).map(byte => byte.toString(16).padStart(2, '0')).join('')
}
const randomToken = () => {
  const bytes = crypto.getRandomValues(new Uint8Array(32))
  return btoa(String.fromCharCode(...bytes)).replaceAll('+', '-').replaceAll('/', '_').replaceAll('=', '')
}
const randomSymbol = () => String(1000000000 + crypto.getRandomValues(new Uint32Array(1))[0] % 9000000000)
const fieldValue = (row: any, id: number) => row?.[`column${id}`]?.value ?? null
const configured = () => Boolean(Deno.env.get('FIO_API_TOKEN')?.trim())
const constantTimeEqual = async (left: string, right: string) => {
  if (!left || !right) return false
  const [a, b] = await Promise.all([digest(left), digest(right)])
  let difference = a.length ^ b.length
  for (let index = 0; index < Math.max(a.length, b.length); index++) {
    difference |= (a.charCodeAt(index) || 0) ^ (b.charCodeAt(index) || 0)
  }
  return difference === 0
}
const isCronRequest = async (req: Request) => {
  const supplied = req.headers.get('x-yama-donation-cron')?.trim() || ''
  const expectedHash = Deno.env.get('YAMA_DONATION_CRON_SECRET_SHA256')?.trim() || ''
  if (!supplied || !expectedHash) return false
  // Store only the hash in Edge Function secrets; the scheduler's raw key stays in Vault.
  return constantTimeEqual(await digest(supplied), expectedHash)
}
const envMissing = () => !Deno.env.get('SUPABASE_URL') || !Deno.env.get('SUPABASE_ANON_KEY') || !Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
const serviceClient = () => createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false, autoRefreshToken: false } })

async function syncFio(service: ReturnType<typeof serviceClient>) {
  if (!configured()) return { configured: false, checked: false, matched: 0 }
  const { data: claimed, error: lockError } = await service.rpc('yama_donation_take_sync_slot')
  if (lockError) throw new Error('Synchronizaci plateb se nepodařilo bezpečně připravit.')
  if (claimed !== true) return { configured: true, checked: false, matched: 0 }

  try {
    const now = new Date()
    const from = new Date(now.getTime() - 7 * 86400000).toISOString().slice(0, 10)
    const to = now.toISOString().slice(0, 10)
    const token = Deno.env.get('FIO_API_TOKEN')!.trim()
    const endpoint = `https://fioapi.fio.cz/v1/rest/periods/${encodeURIComponent(token)}/${from}/${to}/transactions.json`
    const response = await fetch(endpoint, { headers: { Accept: 'application/json' }, signal: AbortSignal.timeout(15000), cache: 'no-store' })
    if (!response.ok) throw new Error('Fio API returned a non-success status')
    const statement = await response.json()
    const listed = statement?.accountStatement?.transactionList?.transaction
    const rows: any[] = Array.isArray(listed) ? listed : listed ? [listed] : []
    let matched = 0
    for (const row of rows) {
      const id = clean(fieldValue(row, 22), 80)
      const amount = Number(fieldValue(row, 1))
      const vs = clean(fieldValue(row, 5), 10)
      const currency = clean(fieldValue(row, 14), 3).toUpperCase() || 'CZK'
      const dateValue = fieldValue(row, 0)
      const occurredAt = new Date(dateValue || '')
      if (!id || amount <= 0 || !Number.isFinite(amount) || amount > 9999999999.99 || !/^\d{10}$/.test(vs) || !Number.isFinite(occurredAt.getTime())) continue
      const { data: result, error } = await service.rpc('yama_donation_record_movement', {
        p_movement_id: id,
        p_variable_symbol: vs,
        p_amount_kc: amount,
        p_currency: currency,
        p_occurred_at: occurredAt.toISOString()
      })
      if (error) throw new Error('Bankovní pohyb se nepodařilo bezpečně spárovat.')
      if (result === 'matched') matched++
    }
    await service.from('yama_donation_sync_state').update({ last_success_at: now.toISOString(), last_result: 'ok' }).eq('singleton', true)
    await service.from('yama_donation_admin_audit').insert({ action: 'fio-sync', outcome: `success · ${matched} spárováno` })
    return { configured: true, checked: true, matched }
  } catch (error) {
    await service.from('yama_donation_sync_state').update({ last_result: 'error' }).eq('singleton', true)
    await service.from('yama_donation_admin_audit').insert({ action: 'fio-sync', outcome: 'failed' })
    // Never return or log the Fio URL: the read-only token is part of its path.
    return { configured: true, checked: false, matched: 0, error: 'Fio se teď nepodařilo ověřit. Zkusíme to znovu při další kontrole.' }
  }
}

async function callerUser(req: Request) {
  const authorization = req.headers.get('Authorization') || ''
  const bearer = authorization.replace(/^Bearer\s+/i, '').trim()
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!
  if (!bearer || bearer === anonKey) return null
  const caller = createClient(Deno.env.get('SUPABASE_URL')!, anonKey, {
    global: { headers: { Authorization: authorization } },
    auth: { persistSession: false, autoRefreshToken: false }
  })
  const { data, error } = await caller.auth.getUser(bearer)
  return error ? null : data?.user || null
}

async function requireOwner(req: Request, service: ReturnType<typeof serviceClient>) {
  const user = await callerUser(req)
  if (!user?.id) return null
  const { data, error } = await service.rpc('service_is_platform_owner', { p_user_id: user.id })
  if (error || data !== true) return null
  return user
}

Deno.serve(async req => {
  const origin = req.headers.get('Origin') || ''
  // The scheduler authenticates with its private header. Server-to-server
  // gateways may add an Origin header, so Origin must not invalidate that auth.
  const cronAuthorized = await isCronRequest(req)
  if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: corsHeaders(origin) })
  if (req.method !== 'POST') return json({ error: 'Tato metoda není povolená.' }, 405, origin)
  if (!cronAuthorized && !allowedOrigin(origin)) return json({ error: 'Požadavek přišel z nepovolené stránky.' }, 403, origin)
  if (envMissing()) return json({ error: 'Serverové napojení darů není dokončené.' }, 503, origin)

  let payload: any
  if (Number(req.headers.get('content-length') || 0) > 8192) return json({ error: 'Požadavek je příliš velký.' }, 413, origin)
  try {
    const reader = req.body?.getReader()
    if (!reader) return json({ error: 'Požadavek není platný.' }, 400, origin)
    const chunks: Uint8Array[] = []
    let size = 0
    while (true) {
      const { done, value } = await reader.read()
      if (done) break
      size += value.byteLength
      if (size > 8192) {
        await reader.cancel()
        return json({ error: 'Požadavek je příliš velký.' }, 413, origin)
      }
      chunks.push(value)
    }
    const body = new Uint8Array(size)
    let offset = 0
    for (const chunk of chunks) { body.set(chunk, offset); offset += chunk.byteLength }
    payload = JSON.parse(new TextDecoder().decode(body))
  } catch { return json({ error: 'Požadavek není platný.' }, 400, origin) }
  const action = clean(payload?.action, 40)
  const service = serviceClient()

  try {
    if (action === 'settings') return json({ enabled: configured(), accountName: 'Fio banka', methods: ['QR platba'], currency: 'CZK' }, 200, origin)

    if (action === 'cron-sync') {
      if (!cronAuthorized) return json({ error: 'Tato operace není dostupná.' }, 403, origin)
      const result = await syncFio(service)
      return json({ checked: result.checked, matched: result.matched, configured: result.configured }, 200, origin)
    }

    if (action === 'create') {
      if (!configured()) return json({ error: 'Automatické ověřování příspěvků se právě připravuje.' }, 503, origin)
      const amount = Number(payload?.amount)
      if (!Number.isSafeInteger(amount) || amount < 10 || amount > 1000000) return json({ error: 'Částka musí být celé číslo od 10 do 1 000 000 Kč.' }, 400, origin)
      const sourceAddress = clean(req.headers.get('cf-connecting-ip'), 100)
      if (!sourceAddress) return json({ error: 'Ochranu proti opakovaným požadavkům se nepodařilo ověřit.' }, 503, origin)
      const fingerprint = await hmac(sourceAddress, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!)
      const { data: allowed, error: rateLimitError } = await service.rpc('yama_donation_claim_rate_limit', { p_ip_fingerprint: fingerprint })
      if (rateLimitError) throw new Error('Ochranu proti opakovaným požadavkům se nepodařilo ověřit.')
      if (allowed !== true) return json({ error: 'Z tohoto připojení už bylo založeno několik plateb. Počkej deset minut a zkus to znovu.' }, 429, origin)
      const publicOptIn = payload?.publicOptIn === true
      const user = await callerUser(req)
      let nickname: string | null = null
      if (publicOptIn && user) {
        const { data: profile, error } = await service.from('profiles').select('username').eq('id', user.id).maybeSingle()
        if (error || !profile?.username) return json({ error: 'Yama přezdívku se nepodařilo ověřit.' }, 400, origin)
        nickname = clean(profile.username, 32)
      } else if (publicOptIn) {
        nickname = clean(payload?.nickname, 32)
        if (!/^[\p{L}\p{N}_.-]{3,32}$/u.test(nickname)) return json({ error: 'Veřejná přezdívka musí mít 3–32 znaků: písmena, čísla, _, . nebo -.' }, 400, origin)
      }

      const statusToken = randomToken()
      const statusHash = await digest(statusToken)
      let donation: any = null
      for (let attempt = 0; attempt < 4; attempt++) {
        const variableSymbol = randomSymbol()
        const { data, error } = await service.from('yama_donations').insert({
          status_token_hash: statusHash,
          user_id: user?.id || null,
          amount_kc: amount,
          variable_symbol: variableSymbol,
          public_opt_in: publicOptIn,
          public_nickname: publicOptIn ? nickname : null,
          public_consent_at: publicOptIn ? new Date().toISOString() : null
        }).select('id,variable_symbol,amount_kc').single()
        if (!error) { donation = data; break }
        if (!String(error.code || '').startsWith('23505')) throw new Error('Příspěvek se nepodařilo bezpečně založit.')
      }
      if (!donation) throw new Error('Nepodařilo se vytvořit jedinečný variabilní symbol. Zkus to znovu.')

      const amountText = `${amount}.00`
      const message = 'Podpora Yama'
      const payloadText = `SPD*1.0*ACC:${ACCOUNT_IBAN}*AM:${amountText}*CC:CZK*X-VS:${donation.variable_symbol}*MSG:${message}`
      const qrDataUrl = await QRCode.toDataURL(payloadText, { errorCorrectionLevel: 'M', margin: 2, width: 260 })
      return json({ id: donation.id, amount, variableSymbol: donation.variable_symbol, statusToken, publicOptIn, qrDataUrl }, 200, origin)
    }

    if (action === 'status') {
      const token = clean(payload?.statusToken, 128)
      if (token.length < 32) return json({ error: 'Platbu se nepodařilo ověřit.' }, 400, origin)
      const tokenHash = await digest(token)
      const { data: existing, error: lookupError } = await service.from('yama_donations').select('id')
        .eq('status_token_hash', tokenHash).maybeSingle()
      if (lookupError || !existing) return json({ error: 'Příspěvek nebyl nalezen.' }, 404, origin)
      const sync = await syncFio(service)
      const { data: donation, error } = await service.from('yama_donations').select('status,amount_kc,paid_at,public_opt_in')
        .eq('id', existing.id).maybeSingle()
      if (error || !donation) return json({ error: 'Příspěvek nebyl nalezen.' }, 404, origin)
      return json({ status: donation.status, amount: donation.amount_kc, paidAt: donation.paid_at, publicOptIn: donation.public_opt_in === true, checking: sync.checked, verificationError: sync.error || '' }, 200, origin)
    }

    if (action === 'withdraw-public') {
      const token = clean(payload?.statusToken, 128)
      if (token.length < 32) return json({ error: 'Odkaz pro změnu souhlasu není platný.' }, 400, origin)
      const { data: changed, error } = await service.rpc('yama_donation_withdraw_public', { p_status_token_hash: await digest(token) })
      if (error || changed !== true) return json({ error: 'Veřejné zveřejnění se nepodařilo změnit.' }, 400, origin)
      return json({ ok: true }, 200, origin)
    }

    if (action === 'supporters') {
      const [{ data: metric, error: metricError }, { data: supporters, error: supportersError }] = await Promise.all([
        service.rpc('yama_donation_metrics'),
        service.from('yama_donations').select('public_nickname,amount_kc,paid_at')
          .eq('status', 'paid').eq('public_opt_in', true).is('public_hidden_at', null)
          .order('paid_at', { ascending: false }).limit(24)
      ])
      if (metricError || supportersError) throw new Error('Přehled podporovatelů se nepodařilo načíst.')
      return json({ total: Number(metric?.paid_total_kc || 0), count: Number(metric?.public_count || 0), supporters: (supporters || []).map((row: any) => ({ nickname: row.public_nickname, amount: row.amount_kc, paidAt: row.paid_at })) }, 200, origin)
    }

    if (action.startsWith('admin-')) {
      const owner = await requireOwner(req, service)
      if (!owner) return json({ error: 'Přístup je dostupný jen vlastníkovi Yama účtu.' }, 403, origin)
      if (action === 'admin-sync') {
        const result = await syncFio(service)
        await service.from('yama_donation_admin_audit').insert({ actor_user_id: owner.id, action: 'fio-sync', outcome: result.checked ? 'checked' : 'cooldown' })
        return json({ sync: result }, 200, origin)
      }
      if (action === 'admin-hide') {
        const id = clean(payload?.id, 40)
        const { data: row, error } = await service.from('yama_donations').update({ public_hidden_at: new Date().toISOString() })
          .eq('id', id).eq('status', 'paid').eq('public_opt_in', true).is('public_hidden_at', null)
          .select('id').maybeSingle()
        if (error || !row) return json({ error: 'Veřejný záznam se nepodařilo skrýt.' }, 400, origin)
        await service.from('yama_donation_admin_audit').insert({ actor_user_id: owner.id, action: 'hide-public-donation', donation_id: row.id, outcome: 'hidden' })
        return json({ ok: true }, 200, origin)
      }
      if (action === 'admin-data') {
        const sync = await syncFio(service)
        const requestedOffset = Number(payload?.offset)
        const donationOffset = Number.isSafeInteger(requestedOffset) ? Math.min(100000, Math.max(0, requestedOffset)) : 0
        const [{ data: metrics, error: metricError }, { data: donations, error: donationsError, count: donationCount }, { data: movements, error: movementsError }, { data: audit, error: auditError }, { data: syncState, error: syncError }] = await Promise.all([
          service.rpc('yama_donation_metrics'),
          service.from('yama_donations').select('id,user_id,amount_kc,variable_symbol,status,public_opt_in,public_nickname,public_hidden_at,created_at,paid_at', { count: 'exact' }).order('created_at', { ascending: false }).range(donationOffset, donationOffset + 199),
          service.from('yama_fio_movements').select('movement_id,variable_symbol,amount_kc,currency,occurred_at,match_state').eq('match_state', 'unmatched').order('occurred_at', { ascending: false }).limit(100),
          service.from('yama_donation_admin_audit').select('action,outcome,donation_id,created_at').order('created_at', { ascending: false }).limit(100),
          service.from('yama_donation_sync_state').select('last_attempt_at,last_success_at,last_result').eq('singleton', true).maybeSingle()
        ])
        if (metricError || donationsError || movementsError || auditError || syncError) throw new Error('Správu příspěvků se nepodařilo načíst.')
        const accountIds = [...new Set((donations || []).map((row: any) => row.user_id).filter(Boolean))]
        const { data: profiles, error: profilesError } = accountIds.length
          ? await service.from('profiles').select('id,username').in('id', accountIds)
          : { data: [], error: null }
        if (profilesError) throw new Error('Jména účtů se nepodařilo načíst.')
        const accountNames = Object.fromEntries((profiles || []).map((profile: any) => [profile.id, profile.username]))
        return json({ metrics, donations, donationTotal: donationCount || 0, donationOffset, accountNames, unmatched: movements, audit, syncState, sync }, 200, origin)
      }
    }

    return json({ error: 'Požadovaná operace není dostupná.' }, 400, origin)
  } catch (error) {
    return json({ error: 'Službu podpory se teď nepodařilo dokončit. Zkus to později.' }, 500, origin)
  }
})
