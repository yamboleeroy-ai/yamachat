-- Run ONLY against a disposable staging database after applying phase 1.
-- No permanent fixture changes; rollback even after successful checks.
begin;
do $$
declare t text; r text; owner_id uuid; member_id uuid;
begin
  foreach t in array array['yama_projects','yama_project_access','yama_project_access_audit','yama_identity_links'] loop
    if not exists(select 1 from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid=c.relnamespace
      where n.nspname='public' and c.relname=t and c.relrowsecurity) then
      raise exception 'RLS missing for %',t;
    end if;
    foreach r in array array['anon','authenticated'] loop
      if has_table_privilege(r,'public.'||t,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER') then
        raise exception 'Unexpected table privilege for % on %',r,t;
      end if;
    end loop;
  end loop;
  foreach r in array array['anon','authenticated'] loop
    if has_function_privilege(r,'public.service_yama_list_projects(uuid)','EXECUTE') or
       has_function_privilege(r,'public.service_yama_set_project_access(uuid,text,uuid,text,text,text)','EXECUTE') then
      raise exception 'Unexpected RPC privilege for %',r;
    end if;
  end loop;
  if (select count(*) from public.yama_projects) <> 8 or
     exists(select 1 from public.yama_projects where integration_state <> 'discovered') then
    raise exception 'Unexpected initial registry state';
  end if;
  if exists(select 1 from public.yama_identity_links) then raise exception 'Unexpected identity links'; end if;
  begin
    perform public.service_yama_list_projects(null);
    raise exception 'Null actor accepted';
  exception when insufficient_privilege then null;
  end;
  select id into owner_id from auth.users where public.service_is_platform_owner(id) limit 1;
  select id into member_id from auth.users where not public.service_is_platform_owner(id) limit 1;
  if owner_id is null or member_id is null then raise exception 'Staging requires Owner and ordinary user fixtures'; end if;
  begin
    perform public.service_yama_list_projects(member_id);
    raise exception 'Ordinary user accepted';
  exception when insufficient_privilege then null;
  end;
  if (select count(*) from public.service_yama_list_projects(owner_id)) <> 8 then raise exception 'Owner registry failed'; end if;
  begin
    perform public.service_yama_set_project_access(owner_id,'yamachat',owner_id,'denied','user','test owner protection');
    raise exception 'Owner target accepted';
  exception when insufficient_privilege then null;
  end;
  perform public.service_yama_set_project_access(owner_id,'yamachat',member_id,'denied','user','staging test');
  if not exists(select 1 from public.yama_project_access where user_id=member_id and project_key='yamachat' and access_state='denied')
    or not exists(select 1 from public.yama_project_access_audit where target_user_id=member_id and actor_user_id=owner_id and reason='staging test') then
    raise exception 'Access or audit write failed';
  end if;
end $$;
rollback;
