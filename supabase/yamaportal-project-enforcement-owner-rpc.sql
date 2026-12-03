-- Direct PostgREST RPC transport: no new Edge Function slot required.
-- Uses only gateway-verified claims and live session/Owner checks.
-- New version accepts scoped enforced writes; old API cannot modify enforced project rules.
begin;
create function public.yama_owner_registry_v2(p_action text, p_payload jsonb default '{}'::jsonb)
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
    return jsonb_build_object('projects',rows_json,'enforcement','scoped','writes_enabled',true);
  end if;
  if p_action='set-project-mode' then
    if not exists(
      select 1 from jsonb_array_elements(case when jsonb_typeof(claims->'amr')='array' then claims->'amr' else '[]'::jsonb end) m
      where m->>'method' in ('totp','phone','webauthn')
        and case when jsonb_typeof(m->'timestamp')='number' then (m->>'timestamp')::numeric between now_epoch-300 and now_epoch+30 else false end
    ) then raise exception 'Fresh MFA verification required' using errcode='42501'; end if;
    declare
      project_row public.yama_projects%rowtype;
      next_mode text := p_payload->>'mode';
      reason text := btrim(p_payload->>'reason');
    begin
      if next_mode is null or next_mode not in ('enabled','maintenance','disabled')
        or reason is null or length(reason) not between 2 and 500 then
        raise exception 'Invalid project mode' using errcode='22023';
      end if;
      select * into project_row from public.yama_projects where project_key=p_payload->>'project_key' for update;
      if not found or project_row.integration_state<>'enforced' or project_row.enforcement_scope='' then
        raise exception 'Unverified enforcement scope' using errcode='22023';
      end if;
      if project_row.desired_access<>next_mode then
        update public.yama_projects set desired_access=next_mode where project_key=project_row.project_key;
        insert into private.yama_project_mode_audit(project_key,actor_user_id,previous_mode,next_mode,reason)
          values(project_row.project_key,actor,project_row.desired_access,next_mode,reason);
      end if;
      return jsonb_build_object('ok',true,'mode',next_mode,'enforcement_scope',project_row.enforcement_scope);
    end;
  end if;
  if p_action='get-project-mode-audit' then
    select coalesce(jsonb_agg(to_jsonb(a) order by a.created_at desc),'[]'::jsonb) into rows_json
      from (select project_key,previous_mode,next_mode,reason,created_at from private.yama_project_mode_audit order by created_at desc limit 100) a;
    return jsonb_build_object('rows',rows_json);
  end if;
  if p_action not in ('get-user-projects','get-access-audit','set-project-access') or p_action is null then
    raise exception 'Unknown action' using errcode='22023';
  end if;
  if coalesce(p_payload->>'user_id','') !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then
    raise exception 'Invalid user ID' using errcode='22023';
  end if;
  target := (p_payload->>'user_id')::uuid;
  if p_action='get-user-projects' then
    select coalesce(jsonb_agg(to_jsonb(r)||jsonb_build_object('enforcement_scope',p.enforcement_scope) order by r.project_key),'[]'::jsonb) into rows_json
      from public.service_yama_get_user_projects(actor,target) r join public.yama_projects p using(project_key);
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
      where p.project_key=p_payload->>'project_key') then
      raise exception 'Unknown project' using errcode='22023';
    end if;
    perform public.service_yama_set_project_access_v2(actor,session_id,p_payload->>'project_key',
      target,p_payload->>'access_state',p_payload->>'project_role',p_payload->>'reason');
    return jsonb_build_object('ok',true,'enforcement',coalesce((select integration_state from public.yama_projects where project_key=p_payload->>'project_key'),'discovered'));
  end if;
  return jsonb_build_object('rows',rows_json,'enforcement','scoped','writes_enabled',true);
end;
$$;
revoke all on function public.yama_owner_registry_v2(text,jsonb) from public,anon,authenticated,service_role;
grant execute on function public.yama_owner_registry_v2(text,jsonb) to authenticated;
commit;
