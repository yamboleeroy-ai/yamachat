-- Run ONLY after bridge creation, Vault provisioning and a successful initial live pull.
begin;
do $$ begin
 if not exists(select 1 from private.yama_search_policy_cache where singleton and synced_at>now()-interval '2 minutes' and snapshot->>'mode'='enabled') then
   raise exception 'Fresh enabled snapshot required';
 end if;
end $$;
select cron.schedule('yama-search-central-policy-v1','*/2 * * * *','select private.yama_search_pull_policy();');
commit;
