-- Phase 2, apply after yamaportal-project-registry-phase1.sql in staging.
-- All existing auth and application policies remain unchanged.
begin;
update public.yama_projects set identity_mode='shared' where project_key='yamaconvert';
-- Portal already sends its verified central token to the YamaHost controller,
-- but keep its identity mode unverified until the controller is independently tested.

-- Service-only wrapper; private Auth tables are never exposed to client roles.
create function public.service_yama_active_owner_session(p_actor uuid,p_session uuid)
returns boolean language sql stable security definer set search_path='' as $$
  select coalesce(public.service_is_platform_owner(p_actor),false)
    and exists (
      select 1 from auth.sessions s join auth.users u on u.id=s.user_id
      where s.id=p_session and s.user_id=p_actor and s.aal::text='aal2'
        and (s.not_after is null or s.not_after>now())
        and (u.banned_until is null or u.banned_until<=now())
    );
$$;
revoke all on function public.service_yama_active_owner_session(uuid,uuid) from public,anon,authenticated;
grant execute on function public.service_yama_active_owner_session(uuid,uuid) to service_role;

create function public.service_yama_get_user_projects(p_actor uuid,p_target uuid)
returns table(project_key text,display_name text,identity_mode text,integration_state text,desired_access text,access_state text,project_role text,changed_at timestamptz)
language plpgsql stable security invoker set search_path='' as $$
begin
  if not coalesce(public.service_is_platform_owner(p_actor),false) then
    raise exception 'Owner required' using errcode='42501';
  end if;
  return query select p.project_key,p.display_name,p.identity_mode,p.integration_state,p.desired_access,
    a.access_state,a.project_role,a.changed_at
    from public.yama_projects p left join public.yama_project_access a
    on a.project_key=p.project_key and a.user_id=p_target order by p.project_key;
end;
$$;
revoke all on function public.service_yama_get_user_projects(uuid,uuid) from public,anon,authenticated;
grant execute on function public.service_yama_get_user_projects(uuid,uuid) to service_role;

create function public.service_yama_get_access_audit(p_actor uuid,p_target uuid)
returns table(project_key text,previous_access text,next_access text,previous_role text,next_role text,reason text,created_at timestamptz)
language plpgsql stable security invoker set search_path='' as $$
begin
  if not coalesce(public.service_is_platform_owner(p_actor),false) then
    raise exception 'Owner required' using errcode='42501';
  end if;
  return query select a.project_key,a.previous_access,a.next_access,a.previous_role,a.next_role,a.reason,a.created_at
    from public.yama_project_access_audit a where a.target_user_id=p_target
    order by a.created_at desc,a.id desc limit 100;
end;
$$;
revoke all on function public.service_yama_get_access_audit(uuid,uuid) from public,anon,authenticated;
grant execute on function public.service_yama_get_access_audit(uuid,uuid) to service_role;

-- Atomic wrapper checks the active owner session again inside the write transaction.
create function public.service_yama_set_project_access_v2(
  p_actor uuid,p_session uuid,p_project text,p_target uuid,p_access text,p_role text,p_reason text
) returns void language plpgsql security invoker set search_path='' as $$
begin
  if not public.service_yama_active_owner_session(p_actor,p_session) then
    raise exception 'Active Owner MFA session required' using errcode='42501';
  end if;
  perform public.service_yama_set_project_access(p_actor,p_project,p_target,p_access,p_role,p_reason);
end;
$$;
revoke all on function public.service_yama_set_project_access_v2(uuid,uuid,text,uuid,text,text,text) from public,anon,authenticated;
grant execute on function public.service_yama_set_project_access_v2(uuid,uuid,text,uuid,text,text,text) to service_role;
commit;
