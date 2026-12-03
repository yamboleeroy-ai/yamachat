-- Synthetic accounts and a private community only; enclosing transaction must roll back.
set local role authenticated;
do $$
declare
 owner_id constant uuid := '11111111-1111-4111-8111-111111111111';
 member_id constant uuid := '33333333-3333-4333-8333-333333333333';
 community_id constant uuid := '66666666-6666-4666-8666-666666666666';
 owner_claims jsonb := jsonb_build_object('role','authenticated','sub',owner_id,'session_id','22222222-2222-4222-8222-222222222222','aal','aal2','amr',jsonb_build_array(jsonb_build_object('method','totp','timestamp',extract(epoch from now())::bigint)));
 member_claims jsonb := jsonb_build_object('role','authenticated','sub',member_id,'session_id','55555555-5555-4555-8555-555555555555','aal','aal1');
 payload jsonb;
begin
 perform set_config('request.jwt.claims',member_claims::text,true);
 insert into public.communities(id,owner_id,name,is_public) values(community_id,member_id,'Synthetic access check',false);
 if not exists(select 1 from public.communities c where c.id=community_id) then raise exception 'Allowed own community read failed'; end if;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 payload:=jsonb_build_object('user_id',member_id,'project_key','yamachat','access_state','restricted','project_role','user','reason','Synthetic permission regression');
 perform public.yama_owner_registry_v2('set-project-access',payload);
 perform set_config('request.jwt.claims',member_claims::text,true);
 if not exists(select 1 from public.communities c where c.id=community_id) then raise exception 'Restricted read failed'; end if;
 begin
   insert into public.communities(owner_id,name,is_public) values(member_id,'Restricted write must fail',false);
   raise exception 'Restricted write accepted';
 exception when insufficient_privilege then null;
 end;
 begin
   perform public.rename_community(community_id,'Restricted rename must fail');
   raise exception 'Restricted definer RPC accepted';
 exception when insufficient_privilege then null;
 end;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('access_state','denied'));
 perform set_config('request.jwt.claims',member_claims::text,true);
 if exists(select 1 from public.communities c where c.id=community_id) then raise exception 'Denied community read accepted'; end if;
 if exists(select 1 from public.messages) then raise exception 'Denied message read accepted'; end if;
 if public.can_enter_channel('99999999-9999-4999-8999-999999999999') then raise exception 'Denied channel entry accepted'; end if;
 begin
   perform public.join_community_by_code('INVALID-SYNTHETIC-CODE');
   raise exception 'Denied invitation RPC accepted';
 exception when insufficient_privilege then null;
 end;
 begin
   perform public.set_voice_participant('99999999-9999-4999-8999-999999999999','88888888-8888-4888-8888-888888888888','Synthetic',false,false,false);
   raise exception 'Denied voice RPC accepted';
 exception when insufficient_privilege then null;
 end;
 -- Account and safety actions are not removed by a scoped chat restriction.
 if public.yamachat_ensure_my_profile()<>member_id then raise exception 'Shared account unavailable'; end if;
 perform public.clear_voice_participant(null);
 if not (public.yama_my_project_access('yamarealms')->>'write_allowed')::boolean then raise exception 'Unrelated game affected'; end if;
 perform set_config('request.jwt.claims',owner_claims::text,true);
 perform public.yama_owner_registry_v2('set-project-access',payload||jsonb_build_object('access_state','allowed'));
 perform set_config('request.jwt.claims',member_claims::text,true);
 if not exists(select 1 from public.communities c where c.id=community_id) then raise exception 'Restored grant failed'; end if;
end $$;
reset role;
do $$ begin
 if (select count(*) from pg_policies where schemaname='storage' and tablename='objects' and policyname like 'yama_chat_media_%')<>4 then raise exception 'Private-media guards missing'; end if;
end $$;
