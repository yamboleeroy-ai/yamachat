begin;
set local role authenticated;
do $$
declare
  central constant text := '11111111-1111-4111-8111-111111111111';
  legacy constant text := '33333333-3333-4333-8333-333333333333';
  central_session constant text := '22222222-2222-4222-8222-222222222222';
  legacy_session constant text := '55555555-5555-4555-8555-555555555555';
  claims jsonb;
  central_claims jsonb;
  proof text;
  second_proof text;
  result jsonb;
begin
  if has_function_privilege('anon','public.yamasearch_issue_portal_link(uuid)','EXECUTE') or
     has_function_privilege('anon','public.yama_link_search_identity(text)','EXECUTE') or
     has_function_privilege('anon','public.yama_my_project_links()','EXECUTE') or
     has_function_privilege('anon','public.yama_owner_project_links(uuid)','EXECUTE') or
     has_table_privilege('authenticated','vault.decrypted_secrets','SELECT') then
    raise exception 'Unexpected public secret or proof privilege';
  end if;
  claims := jsonb_build_object('role','authenticated','sub',legacy,'session_id',legacy_session,'amr',jsonb_build_array(jsonb_build_object('method','oauth','timestamp',extract(epoch from now())::bigint)));
  central_claims := claims||jsonb_build_object('sub',central,'session_id',central_session,'aal','aal2');
  perform set_config('request.jwt.claims',claims::text,true);
  proof := public.yamasearch_issue_portal_link(central::uuid)->>'proof';
  second_proof := public.yamasearch_issue_portal_link(central::uuid)->>'proof';
  if proof is null or proof=second_proof then raise exception 'Invalid proof issuance'; end if;
  begin
    perform public.yama_link_search_identity(proof);
    raise exception 'Wrong central identity accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',(claims||jsonb_build_object('amr','[]'::jsonb))::text,true);
  begin
    perform public.yamasearch_issue_portal_link(central::uuid);
    raise exception 'Stale legacy login accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',central_claims::text,true);
  begin
    perform public.yama_link_search_identity(left(proof,length(proof)-1)||case when right(proof,1)='a' then 'b' else 'a' end);
    raise exception 'Tampered proof accepted';
  exception when insufficient_privilege then null;
  end;
  result:=public.yama_link_search_identity(proof);
  if result->>'linked' is distinct from 'true' then raise exception 'Valid proof rejected'; end if;
  if jsonb_array_length(public.yama_my_project_links())<>1 then raise exception 'Link status missing'; end if;
  if jsonb_array_length(public.yama_owner_project_links(central::uuid))<>1 then raise exception 'Owner link status missing'; end if;
  begin
    perform public.yama_link_search_identity(proof);
    raise exception 'Replay accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',claims::text,true);
  proof:=public.yamasearch_issue_portal_link(legacy::uuid)->>'proof';
  begin
    perform public.yama_link_search_identity(proof);
    raise exception 'Reassignment accepted';
  exception when unique_violation then null;
  end;
  if jsonb_array_length(public.yama_my_project_links())<>0 then raise exception 'Other account link exposed'; end if;
  begin
    perform public.yama_owner_project_links(central::uuid);
    raise exception 'Nonowner registry access accepted';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims',(central_claims||jsonb_build_object('session_id','99999999-9999-4999-8999-999999999999'))::text,true);
  begin
    perform public.yama_my_project_links();
    raise exception 'Revoked session accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
do $$ begin
  if (select count(*) from public.yama_identity_links)<>1 or
     (select count(*) from private.yama_search_link_receipts)<>1 then
    raise exception 'Link or receipt count mismatch';
  end if;
end $$;
rollback;
