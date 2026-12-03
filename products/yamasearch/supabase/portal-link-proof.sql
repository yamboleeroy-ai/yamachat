-- Legacy YamaSearch project ONLY. No changes to existing users or sync tables.
-- Shared signing key must be provisioned in Vault (never in source).
begin;
create function public.yamasearch_issue_portal_link(p_central_user_id uuid)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  actor uuid := auth.uid();
  claims jsonb := auth.jwt();
  session_id uuid;
  secret_hex text;
  expires bigint;
  nonce text;
  payload text;
begin
  if actor is null or p_central_user_id is null or claims is null
    or claims->>'role' is distinct from 'authenticated'
    or claims->>'sub' is distinct from actor::text
    or coalesce(claims->>'is_anonymous','false')='true'
    or coalesce(claims->>'session_id','') !~ '^[0-9a-fA-F-]{36}$' then
    raise exception 'Verified legacy account required' using errcode='42501';
  end if;
  session_id := (claims->>'session_id')::uuid;
  if not exists(select 1 from auth.sessions s join auth.users u on u.id=s.user_id
      where s.id=session_id and s.user_id=actor
        and (s.not_after is null or s.not_after>now())
        and (u.banned_until is null or u.banned_until<=now())) then
    raise exception 'Active legacy session required' using errcode='42501';
  end if;
  -- Require a recent login or MFA event; token refresh alone is not enough.
  if not exists(select 1 from jsonb_array_elements(case when jsonb_typeof(claims->'amr')='array' then claims->'amr' else '[]'::jsonb end) m
    where m->>'method' in ('password','oauth','otp','totp','phone','webauthn','sso/saml','magiclink')
    and case when jsonb_typeof(m->'timestamp')='number' then (m->>'timestamp')::numeric between extract(epoch from now())-900 and extract(epoch from now())+30 else false end) then
    raise exception 'Sign in again before linking' using errcode='42501';
  end if;
  select decrypted_secret into secret_hex from vault.decrypted_secrets where name='yama_search_link_signing_v1';
  if secret_hex is null or secret_hex !~ '^[0-9a-f]{64}$' then
    raise exception 'Account linking unavailable' using errcode='55000';
  end if;
  expires := floor(extract(epoch from clock_timestamp()))::bigint+300;
  nonce := encode(extensions.gen_random_bytes(16),'hex');
  payload := 'v1.'||actor::text||'.'||p_central_user_id::text||'.'||expires::text||'.'||nonce;
  return jsonb_build_object('proof',payload||'.'||encode(extensions.hmac(convert_to(payload,'UTF8'),decode(secret_hex,'hex'),'sha256'),'hex'),'expires_in',300);
end;
$$;
revoke all on function public.yamasearch_issue_portal_link(uuid) from public,anon,authenticated,service_role;
grant execute on function public.yamasearch_issue_portal_link(uuid) to authenticated;
commit;
