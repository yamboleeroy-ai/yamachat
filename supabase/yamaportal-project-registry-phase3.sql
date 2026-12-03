-- Direct PostgREST RPC transport: no new Edge Function slot required.
-- Uses only gateway-verified claims and live session/Owner checks.
-- Existing app RLS and login flows remain untouched.
begin;
create function public.yama_owner_registry(p_action text, p_payload jsonb default '{}'::jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := auth.uid();
  claims jsonb := auth.jwt();
  session_id uuid;
  target uuid;
  rows_json jsonb;
  now_epoch numeric := extract(epoch from clock_timestamp());
begin
  if actor is null or claims is null or claims->>'role' is distinct from 'authenticated'
    or claims->>'sub' is distinct from actor::text
    or claims->>'aal' is distinct from 'aal2'
    or not coalesce(public.service_is_platform_owner(actor),false) then
    raise exception 'Owner MFA required' using errcode='42501';
  end if;
  if coalesce(claims->>'session_id','') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then
    raise exception 'Invalid session' using errcode='42501';
  end if;
  session_id := (claims->>'session_id')::uuid;
  if not public.service_yama_active_owner_session(actor,session_id) then
    raise exception 'Session no longer active' using errcode='42501';
  end if;
  if p_payload is null or jsonb_typeof(p_payload)<>'object' or octet_length(p_payload::text)>8192 then
    raise exception 'Invalid payload' using errcode='22023';
  end if;
  if p_action='list-projects' then
    select coalesce(jsonb_agg(to_jsonb(r) order by r.project_key),'[]'::jsonb) into rows_json
      from public.service_yama_list_projects(actor) r;
    return jsonb_build_object('projects',rows_json,'enforcement','shadow-only','writes_enabled',true);
  end if;
  if p_action not in ('get-user-projects','get-access-audit','set-project-access') or p_action is null then
    raise exception 'Unknown action' using errcode='22023';
  end if;
  if coalesce(p_payload->>'user_id','') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then
    raise exception 'Invalid user ID' using errcode='22023';
  end if;
  target := (p_payload->>'user_id')::uuid;
  if p_action='get-user-projects' then
    select coalesce(jsonb_agg(to_jsonb(r) order by r.project_key),'[]'::jsonb) into rows_json
      from public.service_yama_get_user_projects(actor,target) r;
  elsif p_action='get-access-audit' then
    select coalesce(jsonb_agg(to_jsonb(r) order by r.created_at desc),'[]'::jsonb) into rows_json
      from public.service_yama_get_access_audit(actor,target) r;
  else
    if jsonb_typeof(claims->'amr') is distinct from 'array' or not exists(
      select 1 from jsonb_array_elements(
        case when jsonb_typeof(claims->'amr')='array' then claims->'amr' else '[]'::jsonb end
      ) m
      where m->>'method' in ('totp','phone','webauthn')
        and case when jsonb_typeof(m->'timestamp')='number'
          then (m->>'timestamp')::numeric between now_epoch-300 and now_epoch+30 else false end
    ) then
      raise exception 'Fresh MFA verification required (five minutes)' using errcode='42501';
    end if;
    if not exists(select 1 from public.yama_projects p
      where p.project_key=p_payload->>'project_key' and p.integration_state<>'enforced') then
      raise exception 'Unknown project or not in shadow mode' using errcode='22023';
    end if;
    perform public.service_yama_set_project_access_v2(actor,session_id,p_payload->>'project_key',
      target,p_payload->>'access_state',p_payload->>'project_role',p_payload->>'reason');
    return jsonb_build_object('ok',true,'enforcement','shadow-only');
  end if;
  return jsonb_build_object('rows',rows_json,'enforcement','shadow-only','writes_enabled',true);
end;
$$;
revoke all on function public.yama_owner_registry(text,jsonb) from public,anon,authenticated,service_role;
grant execute on function public.yama_owner_registry(text,jsonb) to authenticated;
commit;
