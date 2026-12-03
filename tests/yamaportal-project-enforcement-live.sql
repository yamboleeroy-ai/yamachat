-- Run with synthetic accounts only, inside an enclosing rollback-only transaction.
-- These IDs are fixtures, not real users.
set local role authenticated;
do $$
declare
 owner_id constant uuid := '11111111-1111-4111-8111-111111111111';
 member_id constant uuid := '33333333-3333-4333-8333-333333333333';
 owner_claims jsonb := jsonb_build_object('role','authenticated','sub',owner_id,'session_id','22222222-2222-4222-8222-222222222222','aal','aal2','amr',jsonb_build_array(jsonb_build_object('method','totp','timestamp',extract(epoch from now())::bigint)));
 member_claims jsonb := jsonb_build_object('role','authenticated','sub',member_id,'session_id','55555555-5555-4555-8555-555555555555','aal','aal1');
 payload jsonb;
 response jsonb;
begin
 perform set_config('request.jwt.claims',member_claims::text,true);
 response:=public.yama_my_project_access('yamarealms');
 if not (response->>'read_allowed')::boolean or not (response->>'write_allowed')::boolean then raise exception 'Default grant lost'; end if;
 insert into public.portal_chat_messages(user_id,body) values(member_id,'Yama access synthetic fixture');
 perform public.yamaview_register_device('YamaAccessFixture333','987654321012345','private');
 if not exists(select 1 from public.yamaview_list_devices() where alias='YamaAccessFixture333') then raise exception 'Device registration failed'; end if;
 begin
  perform public.yama_owner_registry_v2('list-projects');
  raise exception 'Nonowner registry access accepted';
 exception when insufficient_privilege then null;
 end;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 payload:=jsonb_build_object('user_id',member_id,'project_key','yamaportal','access_state','restricted','project_role','user','reason','Synthetic permission regression');
 perform public.yama_owner_registry_v2('set-project-access',payload);
 begin
  perform public.yama_owner_registry('set-project-access',payload);
  raise exception 'Legacy shadow-only client may change live grant';
 exception when invalid_parameter_value then null;
 end;
 begin
  perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('user_id',owner_id));
  raise exception 'Owner lockout accepted';
 exception when insufficient_privilege then null;
 end;
 perform set_config('request.jwt.claims',member_claims::text,true);
 if not exists(select 1 from public.portal_chat_messages where user_id=member_id) then raise exception 'Restricted read unexpectedly blocked'; end if;
 begin
  insert into public.portal_chat_messages(user_id,body) values(member_id,'Must be denied');
  raise exception 'Restricted write accepted';
 exception when insufficient_privilege then null;
 end;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('access_state','denied'));
 perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('project_key','yamarealms','access_state','denied'));
 perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('project_key','yamaview','access_state','restricted'));
 perform set_config('request.jwt.claims',member_claims::text,true);
 if exists(select 1 from public.portal_chat_messages) then raise exception 'Denied portal read accepted'; end if;
 if exists(select 1 from public.yamarealms_factions) then raise exception 'Denied game read accepted'; end if;
 begin
  perform public.yamarealms_harvest_node('99999999-9999-4999-8999-999999999999');
  raise exception 'Denied game RPC accepted';
 exception when insufficient_privilege then null;
 end;
 if not exists(select 1 from public.yamaview_list_devices() where alias='YamaAccessFixture333') then raise exception 'Read-only device list blocked'; end if;
 begin
  perform public.yamaview_resolve_device('YamaAccessFixture333');
  raise exception 'Restricted device resolution accepted';
 exception when insufficient_privilege then null;
 end;
 begin
  perform public.yamaview_register_device('YamaAccessFixture333','987654321012345','private');
  raise exception 'Restricted device registration accepted';
 exception when insufficient_privilege then null;
 end;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 perform public.yama_owner_registry_v2('set-project-mode',jsonb_build_object('project_key','yamaview','mode','disabled','reason','Synthetic maintenance regression'));
 if not (public.yama_my_project_access('yamaview')->>'read_allowed')::boolean then raise exception 'Owner locked out'; end if;
 perform set_config('request.jwt.claims',member_claims::text,true);
 if exists(select 1 from public.yamaview_list_devices()) then raise exception 'Disabled service read accepted'; end if;
 if not (public.yama_my_project_access('yamachat')->>'write_allowed')::boolean then raise exception 'Unrelated app affected'; end if;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 perform public.yama_owner_registry_v2('set-project-mode',jsonb_build_object('project_key','yamaview','mode','enabled','reason','Restore after synthetic test'));
 perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('project_key','yamaview','access_state','allowed'));
 perform set_config('request.jwt.claims',member_claims::text,true);
 if not exists(select 1 from public.yamaview_list_devices() where alias='YamaAccessFixture333') then raise exception 'Re-enable failed'; end if;
end $$;
reset role;
do $$ begin
 if (select count(*) from private.yama_project_mode_audit)<>2 then raise exception 'Mode audit missing'; end if;
 if has_table_privilege('authenticated','public.yama_project_access','insert') or has_function_privilege('anon','public.yama_owner_registry_v2(text,jsonb)','execute') then raise exception 'Unauthorized direct grant access'; end if;
end $$;
