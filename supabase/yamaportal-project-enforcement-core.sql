-- Central project authorization. Additive. Shared account/profile and recovery remain independent.
begin;
alter table public.yama_projects add column enforcement_scope text not null default '';
create table private.yama_project_mode_audit (
 id uuid primary key default gen_random_uuid(),
 project_key text not null references public.yama_projects(project_key),
 actor_user_id uuid not null,
 previous_mode text not null,
 next_mode text not null,
 reason text not null check(length(btrim(reason)) between 2 and 500),
 created_at timestamptz not null default now()
);
alter table private.yama_project_mode_audit enable row level security;
revoke all on private.yama_project_mode_audit from public,anon,authenticated,service_role;

-- This function answers only for the authenticated caller; it cannot reveal other users' rules.
-- Existing app-level policies still apply. Owner is exempt from these project-wide gates.
create function private.yama_project_allowed(p_project text,p_write boolean)
returns boolean language sql stable security definer set search_path='' as $$
 select case
   when auth.uid() is null or p_write is null then false
   when coalesce(public.service_is_platform_owner(auth.uid()),false) then true
   else coalesce((
     select case
       when p.integration_state<>'enforced' then true
       when p.desired_access='disabled' or a.access_state='denied' then false
       when p_write and (p.desired_access='maintenance' or a.access_state='restricted') then false
       else true end
     from public.yama_projects p
     left join public.yama_project_access a on a.project_key=p.project_key and a.user_id=auth.uid()
     where p.project_key=p_project
   ),false)
 end;
$$;
revoke all on function private.yama_project_allowed(text,boolean) from public,anon,authenticated,service_role;
grant execute on function private.yama_project_allowed(text,boolean) to authenticated;
grant usage on schema private to authenticated;

create function private.yama_require_project(p_project text,p_write boolean)
returns void language plpgsql stable security invoker set search_path='' as $$
begin
 if not private.yama_project_allowed(p_project,p_write) then
   raise exception 'YAMA_PROJECT_ACCESS_DENIED' using errcode='42501';
 end if;
end;
$$;
revoke all on function private.yama_require_project(text,boolean) from public,anon,authenticated,service_role;

-- Public self-check gives UI an honest status, without disclosing any third-party identity or grant.
create function public.yama_my_project_access(p_project text)
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare p public.yama_projects%rowtype;
begin
 if auth.uid() is null then raise exception 'Authentication required' using errcode='42501'; end if;
 select * into p from public.yama_projects where project_key=p_project;
 if not found then raise exception 'Unknown project' using errcode='22023'; end if;
 return jsonb_build_object('project_key',p.project_key,'integration_state',p.integration_state,
   'enforcement_scope',p.enforcement_scope,'read_allowed',private.yama_project_allowed(p_project,false),
   'write_allowed',private.yama_project_allowed(p_project,true));
end;
$$;
revoke all on function public.yama_my_project_access(text) from public,anon,authenticated,service_role;
grant execute on function public.yama_my_project_access(text) to authenticated;
commit;
