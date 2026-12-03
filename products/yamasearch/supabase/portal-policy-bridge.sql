-- Legacy Search project. Polling is server-only; no user-supplied destination or key.
begin;
create schema if not exists private;
revoke all on schema private from public,anon,authenticated;
grant usage on schema private to authenticated;
create extension if not exists http with schema extensions;
-- Prevent direct HTTP use by untrusted database roles.
do $$ declare f record; begin
 for f in select p.oid::regprocedure as signature from pg_proc p join pg_depend d on d.objid=p.oid and d.classid='pg_proc'::regclass join pg_extension e on e.oid=d.refobjid and d.refclassid='pg_extension'::regclass where e.extname='http' and d.deptype='e'
 loop execute format('revoke execute on function %s from public,anon,authenticated',f.signature); end loop;
end $$;
create table private.yama_search_policy_cache (
 singleton boolean primary key default true check(singleton),
 snapshot jsonb not null,
 synced_at timestamptz not null
);
alter table private.yama_search_policy_cache enable row level security;
revoke all on private.yama_search_policy_cache from public,anon,authenticated,service_role;

create function private.yama_search_accept_policy(p_envelope jsonb,p_nonce text)
returns void language plpgsql security invoker set search_path='' as $$
declare
 k text;
 body text:=p_envelope->>'body';
 sig text:=p_envelope->>'signature';
 parsed jsonb;
 expected bytea;
 provided bytea;
 diff integer:=0;
 i integer;
 now_epoch bigint:=floor(extract(epoch from clock_timestamp()))::bigint;
begin
 select decrypted_secret into k from vault.decrypted_secrets where name='yama_search_policy_signing_v1';
 if k is null or k !~ '^[0-9a-f]{64}$' or body is null or octet_length(body)>1048576 or sig is null or sig !~ '^[0-9a-f]{64}$' then raise exception 'Invalid policy envelope'; end if;
 expected:=extensions.hmac(convert_to('search-policy-response-v1.'||body,'UTF8'),decode(k,'hex'),'sha256');
 provided:=decode(sig,'hex');
 for i in 0..31 loop diff:=diff | (get_byte(expected,i)#get_byte(provided,i)); end loop;
 if diff<>0 then raise exception 'Invalid policy signature'; end if;
 parsed:=body::jsonb;
 if parsed->>'version' is distinct from '1' or parsed->>'nonce' is distinct from p_nonce
    or coalesce(parsed->>'issued_at','') !~ '^[0-9]{10}$'
    or (parsed->>'issued_at')::bigint not between now_epoch-60 and now_epoch+30
    or coalesce(parsed->>'mode','') not in ('enabled','maintenance','disabled')
    or jsonb_typeof(parsed->'members') is distinct from 'object' then raise exception 'Invalid policy snapshot'; end if;
 if exists(select 1 from jsonb_each(parsed->'members') m where m.key !~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' or jsonb_typeof(m.value->'read') is distinct from 'boolean' or jsonb_typeof(m.value->'write') is distinct from 'boolean' or (m.value->>'write'='true' and m.value->>'read'='false')) then raise exception 'Invalid member policy'; end if;
 insert into private.yama_search_policy_cache(singleton,snapshot,synced_at) values(true,parsed,clock_timestamp())
 on conflict(singleton) do update set snapshot=excluded.snapshot,synced_at=excluded.synced_at;
end;
$$;
revoke all on function private.yama_search_accept_policy(jsonb,text) from public,anon,authenticated,service_role;

create function private.yama_search_pull_policy()
returns boolean language plpgsql security invoker set search_path='' as $$
declare
 k text;
 api_key text;
 ts bigint:=floor(extract(epoch from clock_timestamp()))::bigint;
 nonce text:=encode(extensions.gen_random_bytes(16),'hex');
 sig text;
 response extensions.http_response;
begin
 if not pg_try_advisory_xact_lock(87526031) then return false; end if;
 select decrypted_secret into k from vault.decrypted_secrets where name='yama_search_policy_signing_v1';
 select decrypted_secret into api_key from vault.decrypted_secrets where name='yama_search_policy_central_publishable';
 if k is null or k !~ '^[0-9a-f]{64}$' or api_key is null then raise exception 'Policy bridge not configured'; end if;
 sig:=encode(extensions.hmac(convert_to('search-policy-request-v1.'||ts||'.'||nonce,'UTF8'),decode(k,'hex'),'sha256'),'hex');
 perform set_config('http.curlopt_timeout_ms','5000',true);
 perform set_config('http.curlopt_connecttimeout_ms','2000',true);
 perform set_config('http.curlopt_ssl_verifypeer','1',true);
 perform set_config('http.curlopt_ssl_verifyhost','2',true);
 select * into response from extensions.http(('POST','https://bxjvmjdppmqgbxfcowpf.supabase.co/rest/v1/rpc/yama_search_policy_snapshot',array[extensions.http_header('apikey',api_key)],'application/json',jsonb_build_object('p_timestamp',ts,'p_nonce',nonce,'p_signature',sig)::text)::extensions.http_request);
 if response.status<>200 then raise exception 'Policy endpoint returned HTTP %',response.status; end if;
 perform private.yama_search_accept_policy(response.content::jsonb,nonce);
 return true;
end;
$$;
revoke all on function private.yama_search_pull_policy() from public,anon,authenticated,service_role;

create function private.yama_search_cloud_allowed(p_write boolean)
returns boolean language sql stable security definer set search_path='' as $$
 select case when auth.uid() is null or p_write is null then false else coalesce((
 select case when c.synced_at<now()-interval '15 minutes' then false
 when c.snapshot->'members' ? auth.uid()::text then
   coalesce((c.snapshot->'members'->auth.uid()::text->>(case when p_write then 'write' else 'read' end))::boolean,false)
 else c.snapshot->>'mode' in ('enabled','maintenance') and (not p_write or c.snapshot->>'mode'='enabled') end
 from private.yama_search_policy_cache c where singleton
 ),false) end;
$$;
revoke all on function private.yama_search_cloud_allowed(boolean) from public,anon,authenticated,service_role;
grant execute on function private.yama_search_cloud_allowed(boolean) to authenticated;
create function private.yama_search_require_cloud(p_write boolean)
returns void language plpgsql stable security invoker set search_path='' as $$
begin
 if not private.yama_search_cloud_allowed(p_write) then raise exception 'YAMA_SEARCH_CLOUD_ACCESS_DENIED' using errcode='42501'; end if;
end;
$$;
revoke all on function private.yama_search_require_cloud(boolean) from public,anon,authenticated,service_role;

create function public.yamasearch_my_cloud_access()
returns jsonb language sql stable security invoker set search_path='' as $$
 select jsonb_build_object('read_allowed',private.yama_search_cloud_allowed(false),'write_allowed',private.yama_search_cloud_allowed(true));
$$;
revoke all on function public.yamasearch_my_cloud_access() from public,anon,authenticated,service_role;
grant execute on function public.yamasearch_my_cloud_access() to authenticated;
commit;
