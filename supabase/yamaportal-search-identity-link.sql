-- Central YamaPortal project ONLY.
-- Signed legacy proofs bind BOTH identities and expire after five minutes.
-- Legacy IDs and all application data are retained; this does not migrate sync data.
begin;
create table private.yama_search_link_receipts (
  nonce text primary key check (nonce ~ '^[0-9a-f]{32}$'),
  central_user_id uuid not null,
  legacy_user_id uuid not null,
  redeemed_at timestamptz not null default now()
);
alter table private.yama_search_link_receipts enable row level security;
revoke all on table private.yama_search_link_receipts from public,anon,authenticated,service_role;

create function private.yama_link_actor(p_recent boolean)
returns uuid language plpgsql stable security invoker set search_path='' as $$
declare
  actor uuid := auth.uid();
  claims jsonb := auth.jwt();
  session_id uuid;
begin
  if actor is null or claims is null or claims->>'role' is distinct from 'authenticated'
    or claims->>'sub' is distinct from actor::text or coalesce(claims->>'is_anonymous','false')='true'
    or coalesce(claims->>'session_id','') !~ '^[0-9a-fA-F-]{36}$' then
    raise exception 'Verified central account required' using errcode='42501';
  end if;
  session_id := (claims->>'session_id')::uuid;
  if not exists(select 1 from auth.sessions s join auth.users u on u.id=s.user_id
    where s.id=session_id and s.user_id=actor and (s.not_after is null or s.not_after>now())
      and (u.banned_until is null or u.banned_until<=now())) then
    raise exception 'Active central session required' using errcode='42501';
  end if;
  if p_recent and not exists(select 1 from jsonb_array_elements(case when jsonb_typeof(claims->'amr')='array' then claims->'amr' else '[]'::jsonb end) m
    where m->>'method' in ('password','oauth','otp','totp','phone','webauthn','sso/saml','magiclink')
    and case when jsonb_typeof(m->'timestamp')='number' then (m->>'timestamp')::numeric between extract(epoch from now())-900 and extract(epoch from now())+30 else false end) then
    raise exception 'Sign in again before linking' using errcode='42501';
  end if;
  return actor;
end;
$$;
revoke all on function private.yama_link_actor(boolean) from public,anon,authenticated,service_role;

create function public.yama_link_search_identity(p_proof text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  actor uuid := private.yama_link_actor(true);
  legacy_id uuid;
  central_id uuid;
  expires bigint;
  nonce_value text;
  secret_hex text;
  payload text;
  expected bytea;
  presented bytea;
  difference integer := 0;
  i integer;
  current_time_epoch bigint := floor(extract(epoch from clock_timestamp()))::bigint;
begin
  if p_proof is null or length(p_proof)>220 or p_proof !~ '^v1\.[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.[0-9]{10}\.[0-9a-f]{32}\.[0-9a-f]{64}$' then
    raise exception 'Invalid link proof' using errcode='22023';
  end if;
  legacy_id:=split_part(p_proof,'.',2)::uuid;
  central_id:=split_part(p_proof,'.',3)::uuid;
  expires:=split_part(p_proof,'.',4)::bigint;
  nonce_value:=split_part(p_proof,'.',5);
  if central_id<>actor or expires<current_time_epoch or expires>current_time_epoch+330 then
    raise exception 'Invalid or expired link proof' using errcode='42501';
  end if;
  select decrypted_secret into secret_hex from vault.decrypted_secrets where name='yama_search_link_signing_v1';
  if secret_hex is null or secret_hex !~ '^[0-9a-f]{64}$' then
    raise exception 'Account linking unavailable' using errcode='55000';
  end if;
  payload:=split_part(p_proof,'.',1)||'.'||split_part(p_proof,'.',2)||'.'||split_part(p_proof,'.',3)||'.'||split_part(p_proof,'.',4)||'.'||nonce_value;
  expected:=extensions.hmac(convert_to(payload,'UTF8'),decode(secret_hex,'hex'),'sha256');
  presented:=decode(split_part(p_proof,'.',6),'hex');
  -- Compare all 32 bytes, not a prefix or early-exit string comparison.
  for i in 0..31 loop
    difference := difference | (get_byte(expected,i) # get_byte(presented,i));
  end loop;
  if difference<>0 then raise exception 'Invalid link proof' using errcode='42501'; end if;

  insert into private.yama_search_link_receipts(nonce,central_user_id,legacy_user_id)
    values(nonce_value,actor,legacy_id) on conflict(nonce) do nothing;
  if not found then raise exception 'Link proof already used' using errcode='42501'; end if;
  insert into public.yama_identity_links(project_key,external_subject,user_id,verified_at)
    values('yamasearch',legacy_id::text,actor,now()) on conflict do nothing;
  if not exists(select 1 from public.yama_identity_links l
      where l.project_key='yamasearch' and l.external_subject=legacy_id::text and l.user_id=actor) then
    raise exception 'Account already linked to a different identity' using errcode='23505';
  end if;
  return jsonb_build_object('ok',true,'project_key','yamasearch','linked',true);
end;
$$;
revoke all on function public.yama_link_search_identity(text) from public,anon,authenticated,service_role;
grant execute on function public.yama_link_search_identity(text) to authenticated;

create function public.yama_my_project_links()
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  actor uuid := private.yama_link_actor(false);
  result jsonb;
begin
  select coalesce(jsonb_agg(jsonb_build_object('project_key',l.project_key,'verified_at',l.verified_at) order by l.project_key),'[]'::jsonb)
    into result from public.yama_identity_links l where l.user_id=actor;
  return result;
end;
$$;
revoke all on function public.yama_my_project_links() from public,anon,authenticated,service_role;
grant execute on function public.yama_my_project_links() to authenticated;
-- Owner sees verified associations without exposing external account identifiers.
create function public.yama_owner_project_links(p_target uuid)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  actor uuid := private.yama_link_actor(false);
  session_id uuid := (auth.jwt()->>'session_id')::uuid;
  result jsonb;
begin
  if auth.jwt()->>'aal' is distinct from 'aal2' or not public.service_yama_active_owner_session(actor,session_id) then
    raise exception 'Owner MFA required' using errcode='42501';
  end if;
  select coalesce(jsonb_agg(jsonb_build_object('project_key',l.project_key,'verified_at',l.verified_at) order by l.project_key),'[]'::jsonb)
    into result from public.yama_identity_links l where l.user_id=p_target;
  return result;
end;
$$;
revoke all on function public.yama_owner_project_links(uuid) from public,anon,authenticated,service_role;
grant execute on function public.yama_owner_project_links(uuid) to authenticated;
commit;
