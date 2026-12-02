-- Phase 1: additive central project registry. No legacy auth, policy, or data changes.
-- Apply in staging first. Access decisions are shadow-only until each app integrates.
begin;

create table public.yama_projects (
  project_key text primary key check (project_key ~ '^[a-z][a-z0-9-]{1,63}$'),
  display_name text not null check (length(btrim(display_name)) between 1 and 120),
  identity_mode text not null check (identity_mode in ('shared','external','unverified','offline')),
  integration_state text not null default 'discovered' check (integration_state in ('discovered','shadow','enforced')),
  desired_access text not null default 'enabled' check (desired_access in ('enabled','maintenance','disabled')),
  created_at timestamptz not null default now()
);
create table public.yama_project_access (
  project_key text not null references public.yama_projects(project_key),
  user_id uuid not null references auth.users(id) on delete cascade,
  access_state text not null check (access_state in ('allowed','restricted','denied')),
  project_role text not null default 'user' check (project_role in ('project_admin','developer','moderator','tester','user')),
  changed_at timestamptz not null default now(),
  primary key (project_key,user_id)
);
create table public.yama_project_access_audit (
  id uuid primary key default gen_random_uuid(),
  actor_user_id uuid not null,
  target_user_id uuid not null,
  project_key text not null,
  previous_access text,
  next_access text not null,
  previous_role text,
  next_role text not null,
  reason text not null check (length(btrim(reason)) between 2 and 500),
  created_at timestamptz not null default now()
);
create table public.yama_identity_links (
  project_key text not null references public.yama_projects(project_key),
  external_subject text not null check (length(btrim(external_subject)) between 1 and 255),
  user_id uuid not null references auth.users(id) on delete cascade,
  verified_at timestamptz not null,
  primary key (project_key,external_subject),
  unique (project_key,user_id)
);
-- No identity links are seeded. Linking requires a separate dual-proof server flow.
alter table public.yama_projects enable row level security;
alter table public.yama_project_access enable row level security;
alter table public.yama_project_access_audit enable row level security;
alter table public.yama_identity_links enable row level security;
revoke all on table public.yama_projects, public.yama_project_access, public.yama_project_access_audit, public.yama_identity_links from public, anon, authenticated, service_role;
grant select on public.yama_projects, public.yama_identity_links to service_role;
grant select,insert,update on public.yama_project_access to service_role;
grant select,insert on public.yama_project_access_audit to service_role;

insert into public.yama_projects(project_key,display_name,identity_mode) values
 ('yamaportal','YamaPortal','shared'),
 ('yamachat','YamaChat','shared'),
 ('yamasearch','YamaSearch','external'),
 ('yamaview','YamaView','shared'),
 ('yamarealms','YamaRealms','shared'),
 ('yamaconvert','YamaConvert','unverified'),
 ('yamahost','YamaHost','unverified'),
 ('yamapowa','YamaPowa','unverified');

-- The service must derive actor from a validated user session, not request JSON,
-- and require a fresh AAL2 session for writes before exposing this RPC in an API.
create function public.service_yama_list_projects(p_actor uuid)
returns setof public.yama_projects language plpgsql stable security invoker set search_path = '' as $$
begin
  if not coalesce(public.service_is_platform_owner(p_actor),false) then
    raise exception 'Owner required' using errcode='42501';
  end if;
  return query select p.* from public.yama_projects p order by p.project_key;
end;
$$;

create function public.service_yama_set_project_access(
  p_actor uuid,p_project text,p_target uuid,p_access text,p_role text,p_reason text
) returns void language plpgsql security invoker set search_path = '' as $$
declare previous public.yama_project_access%rowtype;
begin
  if not coalesce(public.service_is_platform_owner(p_actor),false)
     or coalesce(public.service_is_platform_owner(p_target),false) then
    raise exception 'Owner required; owner target is protected' using errcode='42501';
  end if;
  if p_target is null or p_project is null or p_access is null or p_role is null
     or p_reason is null or length(btrim(p_reason)) not between 2 and 500 then
    raise exception 'Invalid input' using errcode='22023';
  end if;
  -- Serialize updates to this project/user pair, including first insertion.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_project || ':' || p_target::text,0));
  select a.* into previous from public.yama_project_access a
    where a.project_key=p_project and a.user_id=p_target;
  insert into public.yama_project_access(project_key,user_id,access_state,project_role)
    values(p_project,p_target,p_access,p_role)
    on conflict(project_key,user_id) do update
      set access_state=excluded.access_state,project_role=excluded.project_role,changed_at=now();
  insert into public.yama_project_access_audit(actor_user_id,target_user_id,project_key,previous_access,next_access,previous_role,next_role,reason)
    values(p_actor,p_target,p_project,previous.access_state,p_access,previous.project_role,p_role,btrim(p_reason));
end;
$$;

revoke all on function public.service_yama_list_projects(uuid) from public,anon,authenticated;
revoke all on function public.service_yama_set_project_access(uuid,text,uuid,text,text,text) from public,anon,authenticated;
grant execute on function public.service_yama_list_projects(uuid) to service_role;
grant execute on function public.service_yama_set_project_access(uuid,text,uuid,text,text,text) to service_role;
commit;
