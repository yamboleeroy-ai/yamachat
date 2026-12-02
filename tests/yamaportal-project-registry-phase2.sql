-- Synthetic CI fixture only. Tests the actual service_role privileges and SQL functions.
begin;
set local role service_role;
do $$
declare
  owner_id constant uuid := '11111111-1111-4111-8111-111111111111';
  member_id constant uuid := '33333333-3333-4333-8333-333333333333';
  valid_session constant uuid := '22222222-2222-4222-8222-222222222222';
  weak_session constant uuid := '44444444-4444-4444-8444-444444444444';
  other_session constant uuid := '55555555-5555-4555-8555-555555555555';
  caller text; signature text;
begin
  foreach caller in array array['anon','authenticated'] loop
    foreach signature in array array[
      'public.service_yama_active_owner_session(uuid,uuid)',
      'public.service_yama_get_user_projects(uuid,uuid)',
      'public.service_yama_get_access_audit(uuid,uuid)',
      'public.service_yama_set_project_access_v2(uuid,uuid,text,uuid,text,text,text)'
    ] loop
      if has_function_privilege(caller,signature,'EXECUTE') then
        raise exception 'Unexpected RPC privilege: % %',caller,signature;
      end if;
    end loop;
  end loop;
  if public.service_yama_active_owner_session(owner_id,valid_session) is distinct from true
    or public.service_yama_active_owner_session(owner_id,weak_session) is distinct from false
    or public.service_yama_active_owner_session(owner_id,other_session) is distinct from false
    or public.service_yama_active_owner_session(member_id,other_session) is distinct from false
    or public.service_yama_active_owner_session(owner_id,null) is distinct from false then
    raise exception 'Session authorization mismatch';
  end if;
  if (select count(*) from public.service_yama_get_user_projects(owner_id,member_id)) <> 8 then
    raise exception 'Expected eight projects';
  end if;
  begin
    perform public.service_yama_get_user_projects(member_id,owner_id);
    raise exception 'Ordinary account read accepted';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.service_yama_set_project_access_v2(owner_id,weak_session,'yamachat',member_id,'denied','user','weak session');
    raise exception 'AAL1 write accepted';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.service_yama_set_project_access_v2(owner_id,valid_session,'yamachat',owner_id,'denied','user','owner lockout');
    raise exception 'Owner lockout accepted';
  exception when insufficient_privilege then null;
  end;
  perform public.service_yama_set_project_access_v2(owner_id,valid_session,'yamachat',member_id,'denied','user','first test');
  perform public.service_yama_set_project_access_v2(owner_id,valid_session,'yamachat',member_id,'allowed','tester','second test');
  if not exists(select 1 from public.service_yama_get_user_projects(owner_id,member_id) where project_key='yamachat' and access_state='allowed' and project_role='tester') then
    raise exception 'Updated access missing';
  end if;
  if not exists(select 1 from public.service_yama_get_access_audit(owner_id,member_id) where previous_access='denied' and next_access='allowed' and previous_role='user' and next_role='tester' and reason='second test') then
    raise exception 'Audit transition missing';
  end if;
end $$;
reset role;
update auth.sessions set not_after=now()-interval '1 minute' where id='22222222-2222-4222-8222-222222222222';
set local role service_role;
do $$ begin
  if public.service_yama_active_owner_session('11111111-1111-4111-8111-111111111111','22222222-2222-4222-8222-222222222222') is distinct from false then
    raise exception 'Expired session accepted';
  end if;
end $$;
rollback;
