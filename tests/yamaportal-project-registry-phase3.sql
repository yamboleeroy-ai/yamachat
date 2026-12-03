begin;
-- Only synthetic test accounts and sessions are used.
set local role authenticated;
do $$
declare
  owner_id constant text := '11111111-1111-4111-8111-111111111111';
  member_id constant text := '33333333-3333-4333-8333-333333333333';
  session_id constant text := '22222222-2222-4222-8222-222222222222';
  claims jsonb;
  payload jsonb;
  result jsonb;
begin
  if has_function_privilege('anon','public.yama_owner_registry(text,jsonb)','EXECUTE') then
    raise exception 'Anonymous execution granted';
  end if;
  claims := jsonb_build_object('role','authenticated','sub',owner_id,'aal','aal2','session_id',session_id,'amr',jsonb_build_array(jsonb_build_object('method','totp','timestamp',extract(epoch from now())::bigint)));
  perform set_config('request.jwt.claims',claims::text,true);
  result := public.yama_owner_registry('list-projects');
  if jsonb_array_length(result->'projects')<>8 then raise exception 'Registry list missing'; end if;
  payload := jsonb_build_object('project_key','yamachat','user_id',member_id,'access_state','denied','project_role','user','reason','RPC test');
  perform public.yama_owner_registry('set-project-access',payload);
  result := public.yama_owner_registry('get-access-audit',jsonb_build_object('user_id',member_id));
  if jsonb_array_length(result->'rows')<>1 then raise exception 'Audit missing'; end if;
  begin
    perform public.yama_owner_registry('set-project-access',payload||jsonb_build_object('user_id',owner_id));
    raise exception 'Owner lockout accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',(claims||jsonb_build_object('amr',jsonb_build_array(jsonb_build_object('method','totp','timestamp',extract(epoch from now())::bigint-600))))::text,true);
  begin
    perform public.yama_owner_registry('set-project-access',payload);
    raise exception 'Stale MFA accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',(claims||jsonb_build_object('aal','aal1'))::text,true);
  begin
    perform public.yama_owner_registry('list-projects');
    raise exception 'AAL1 accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',(claims||jsonb_build_object('sub',member_id))::text,true);
  begin
    perform public.yama_owner_registry('list-projects');
    raise exception 'Member accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',(claims||jsonb_build_object('session_id','99999999-9999-4999-8999-999999999999'))::text,true);
  begin
    perform public.yama_owner_registry('list-projects');
    raise exception 'Revoked session accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;
