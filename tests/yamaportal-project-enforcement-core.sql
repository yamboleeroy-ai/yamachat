begin;
update public.yama_projects set integration_state='enforced',enforcement_scope='Synthetic verified scope' where project_key='yamarealms';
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
 if not (public.yama_my_project_access('yamarealms')->>'write_allowed')::boolean then raise exception 'Default grant lost'; end if;
 begin
  perform public.yama_owner_registry_v2('list-projects');
  raise exception 'Nonowner registry accepted';
 exception when insufficient_privilege then null;
 end;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 payload:=jsonb_build_object('user_id',member_id,'project_key','yamarealms','access_state','restricted','project_role','user','reason','CI test');
 perform public.yama_owner_registry_v2('set-project-access',payload);
 begin
  perform public.yama_owner_registry('set-project-access',payload);
  raise exception 'Old shadow API accepted enforced write';
 exception when invalid_parameter_value then null;
 end;
 perform set_config('request.jwt.claims',member_claims::text,true);
 response:=public.yama_my_project_access('yamarealms');
 if not (response->>'read_allowed')::boolean or (response->>'write_allowed')::boolean then raise exception 'Read-only semantics failed'; end if;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 perform public.yama_owner_registry_v2('set-project-mode',jsonb_build_object('project_key','yamarealms','mode','disabled','reason','CI disable'));
 if not (public.yama_my_project_access('yamarealms')->>'write_allowed')::boolean then raise exception 'Owner locked out'; end if;
 perform set_config('request.jwt.claims',member_claims::text,true);
 if (public.yama_my_project_access('yamarealms')->>'read_allowed')::boolean then raise exception 'Disabled project still readable'; end if;
 if not (public.yama_my_project_access('yamachat')->>'write_allowed')::boolean then raise exception 'Other project affected'; end if;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 perform public.yama_owner_registry_v2('set-project-mode',jsonb_build_object('project_key','yamarealms','mode','enabled','reason','CI restore'));
 perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('access_state','allowed'));
 perform set_config('request.jwt.claims',member_claims::text,true);
 if not (public.yama_my_project_access('yamarealms')->>'write_allowed')::boolean then raise exception 'Restore failed'; end if;
 perform set_config('request.jwt.claims',(owner_claims||jsonb_build_object('amr','[]'::jsonb))::text,true);
 begin
  perform public.yama_owner_registry_v2('set-project-access',payload);
  raise exception 'Stale MFA accepted';
 exception when insufficient_privilege then null;
 end;
end $$;
reset role;
do $$ begin
 if (select count(*) from private.yama_project_mode_audit)<>2 then raise exception 'Mode audit missing'; end if;
 if has_function_privilege('anon','public.yama_owner_registry_v2(text,jsonb)','execute') or has_table_privilege('authenticated','public.yama_project_access','insert') then raise exception 'Unauthorized direct grant access'; end if;
end $$;
rollback;
