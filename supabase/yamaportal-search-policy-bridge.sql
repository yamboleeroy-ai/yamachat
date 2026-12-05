-- Central YamaPortal side. A dedicated Vault key is required; no key is in source.
begin;
create function public.yama_search_policy_snapshot(p_timestamp bigint,p_nonce text,p_signature text)
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare
  key_hex text;
  expected bytea;
  presented bytea;
  difference integer:=0;
  i integer;
  now_epoch bigint:=floor(extract(epoch from statement_timestamp()))::bigint;
  mode_value text;
  active boolean;
  links jsonb;
  body text;
begin
  if p_timestamp is null or p_timestamp not between now_epoch-60 and now_epoch+30
     or p_nonce is null or p_nonce !~ '^[0-9a-f]{32}$'
     or p_signature is null or p_signature !~ '^[0-9a-f]{64}$' then
    raise exception 'Invalid bridge proof' using errcode='42501';
  end if;
  select decrypted_secret into key_hex from vault.decrypted_secrets where name='yama_search_policy_signing_v1';
  if key_hex is null or key_hex !~ '^[0-9a-f]{64}$' then
    raise exception 'Bridge unavailable' using errcode='42501';
  end if;
  expected:=extensions.hmac(convert_to('search-policy-request-v1.'||p_timestamp||'.'||p_nonce,'UTF8'),decode(key_hex,'hex'),'sha256');
  presented:=decode(p_signature,'hex');
  for i in 0..31 loop difference:=difference | (get_byte(expected,i)#get_byte(presented,i)); end loop;
  if difference<>0 then raise exception 'Invalid bridge proof' using errcode='42501'; end if;
  select case when integration_state='enforced' then desired_access else 'enabled' end, integration_state='enforced' into strict mode_value,active
    from public.yama_projects where project_key='yamasearch';
  select coalesce(jsonb_object_agg(l.external_subject,jsonb_build_object(
    'read',coalesce(public.service_is_platform_owner(l.user_id),false) or (mode_value<>'disabled' and (not active or coalesce(a.access_state,'allowed')<>'denied')),
    'write',coalesce(public.service_is_platform_owner(l.user_id),false) or (mode_value='enabled' and (not active or coalesce(a.access_state,'allowed')='allowed'))
  )),'{}'::jsonb) into links
    from public.yama_identity_links l
    left join public.yama_project_access a on a.project_key=l.project_key and a.user_id=l.user_id
    where l.project_key='yamasearch' and l.external_subject ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$';
  body:=jsonb_build_object('version',1,'nonce',p_nonce,'issued_at',now_epoch,'mode',mode_value,'members',links)::text;
  return jsonb_build_object('body',body,'signature',encode(extensions.hmac(convert_to('search-policy-response-v1.'||body,'UTF8'),decode(key_hex,'hex'),'sha256'),'hex'));
end;
$$;
-- Intentionally exposed only to the project anon role. Valid HMAC proof is mandatory.
revoke all on function public.yama_search_policy_snapshot(bigint,text,text) from public,anon,authenticated,service_role;
grant execute on function public.yama_search_policy_snapshot(bigint,text,text) to anon;
commit;
