-- Legacy cloud data only. Local browser and sign-in recovery are unaffected.
begin;
create policy yama_search_cloud_read on public.yamasearch_accounts as restrictive for select to authenticated using ((select private.yama_search_cloud_allowed(false)));
create policy yama_search_cloud_insert on public.yamasearch_accounts as restrictive for insert to authenticated with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_update on public.yamasearch_accounts as restrictive for update to authenticated using ((select private.yama_search_cloud_allowed(true))) with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_delete on public.yamasearch_accounts as restrictive for delete to authenticated using ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_read on public.yamasearch_browser_profiles as restrictive for select to authenticated using ((select private.yama_search_cloud_allowed(false)));
create policy yama_search_cloud_insert on public.yamasearch_browser_profiles as restrictive for insert to authenticated with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_update on public.yamasearch_browser_profiles as restrictive for update to authenticated using ((select private.yama_search_cloud_allowed(true))) with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_delete on public.yamasearch_browser_profiles as restrictive for delete to authenticated using ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_read on public.yamasearch_devices as restrictive for select to authenticated using ((select private.yama_search_cloud_allowed(false)));
create policy yama_search_cloud_insert on public.yamasearch_devices as restrictive for insert to authenticated with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_update on public.yamasearch_devices as restrictive for update to authenticated using ((select private.yama_search_cloud_allowed(true))) with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_delete on public.yamasearch_devices as restrictive for delete to authenticated using ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_read on public.yamasearch_sync_preferences as restrictive for select to authenticated using ((select private.yama_search_cloud_allowed(false)));
create policy yama_search_cloud_insert on public.yamasearch_sync_preferences as restrictive for insert to authenticated with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_update on public.yamasearch_sync_preferences as restrictive for update to authenticated using ((select private.yama_search_cloud_allowed(true))) with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_delete on public.yamasearch_sync_preferences as restrictive for delete to authenticated using ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_read on public.yamasearch_sync_records as restrictive for select to authenticated using ((select private.yama_search_cloud_allowed(false)));
create policy yama_search_cloud_insert on public.yamasearch_sync_records as restrictive for insert to authenticated with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_update on public.yamasearch_sync_records as restrictive for update to authenticated using ((select private.yama_search_cloud_allowed(true))) with check ((select private.yama_search_cloud_allowed(true)));
create policy yama_search_cloud_delete on public.yamasearch_sync_records as restrictive for delete to authenticated using ((select private.yama_search_cloud_allowed(true)));
CREATE OR REPLACE FUNCTION public.yamasearch_ensure_account()
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  uid uuid := auth.uid();
  profile uuid;
begin
  perform private.yama_search_require_cloud(true);
  if uid is null or coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then
    raise exception 'Authenticated non-anonymous account required.' using errcode = '42501';
  end if;

  insert into public.yamasearch_accounts (user_id)
  values (uid)
  on conflict (user_id) do nothing;

  select id into profile
  from public.yamasearch_browser_profiles
  where user_id = uid and is_default
  limit 1;

  if profile is null then
    insert into public.yamasearch_browser_profiles (user_id, name, is_default)
    values (uid, 'Osobní', true)
    on conflict (user_id) where is_default do nothing
    returning id into profile;
    if profile is null then
      select id into profile
      from public.yamasearch_browser_profiles
      where user_id = uid and is_default
      limit 1;
    end if;
  end if;

  insert into public.yamasearch_sync_preferences (profile_id, user_id)
  values (profile, uid)
  on conflict (profile_id) do nothing;
  return profile;
end;
$function$;
CREATE OR REPLACE FUNCTION public.yamasearch_register_device(device uuid, profile uuid, device_name text, device_platform text, client_version text)
 RETURNS yamasearch_devices
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  uid uuid := auth.uid();
  result public.yamasearch_devices%rowtype;
  device_count integer;
begin
  perform private.yama_search_require_cloud(true);
  if uid is null or coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then
    raise exception 'Authenticated non-anonymous account required.' using errcode = '42501';
  end if;
  if char_length(device_name) not between 1 and 100
    or device_platform not in ('windows', 'android', 'ios-pwa')
    or char_length(client_version) > 40 then
    raise exception 'Invalid device metadata.' using errcode = '22023';
  end if;
  if not exists (select 1 from public.yamasearch_browser_profiles p where p.id = profile and p.user_id = uid) then
    raise exception 'Profile does not belong to current user.' using errcode = '42501';
  end if;

  perform 1
  from public.yamasearch_accounts a
  where a.user_id = uid
  for update;
  if not found then
    raise exception 'YamaSearch account not found.' using errcode = '42501';
  end if;

  if not exists (select 1 from public.yamasearch_devices d where d.id = device and d.user_id = uid) then
    select count(*) into device_count
    from public.yamasearch_devices d
    where d.user_id = uid;
    if device_count >= 20 then
      raise exception 'Device quota exceeded.' using errcode = '54000';
    end if;
  end if;

  insert into public.yamasearch_devices (id, user_id, profile_id, name, platform, app_version)
  values (device, uid, profile, device_name, device_platform, client_version)
  on conflict (id) do update
    set profile_id = excluded.profile_id,
        name = excluded.name,
        platform = excluded.platform,
        app_version = excluded.app_version,
        last_seen_at = pg_catalog.clock_timestamp()
    where public.yamasearch_devices.user_id = uid
  returning * into result;
  if result.id is null then raise exception 'Device identifier belongs to another account.' using errcode = '42501'; end if;
  return result;
end;
$function$;
CREATE OR REPLACE FUNCTION public.yamasearch_set_sync_preferences(profile uuid, bookmarks boolean, settings boolean, history boolean, open_tabs boolean)
 RETURNS yamasearch_sync_preferences
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  uid uuid := auth.uid();
  result public.yamasearch_sync_preferences%rowtype;
begin
  perform private.yama_search_require_cloud(true);
  if uid is null or coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then
    raise exception 'Authenticated non-anonymous account required.' using errcode = '42501';
  end if;
  update public.yamasearch_sync_preferences
  set sync_bookmarks = bookmarks,
      sync_settings = settings,
      sync_history = history,
      sync_open_tabs = open_tabs
  where profile_id = profile and user_id = uid
  returning * into result;
  if result.profile_id is null then raise exception 'Sync profile not found.' using errcode = '42501'; end if;

  delete from public.yamasearch_sync_records r
  where r.profile_id = profile and r.user_id = uid
    and ((r.collection = 'bookmarks' and not bookmarks)
      or (r.collection = 'settings' and not settings)
      or (r.collection = 'history' and not history)
      or (r.collection = 'open_tabs' and not open_tabs));
  return result;
end;
$function$;
CREATE OR REPLACE FUNCTION public.yamasearch_upsert_sync_record(profile uuid, collection_name text, record_key text, record_payload jsonb, expected_revision bigint, source_device uuid DEFAULT NULL::uuid, tombstone boolean DEFAULT false, payload_schema_version integer DEFAULT 1)
 RETURNS yamasearch_sync_records
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  uid uuid := auth.uid();
  current_revision bigint;
  category_enabled boolean;
  category_limit integer;
  profile_payload_bytes bigint;
  stored_payload jsonb;
  result public.yamasearch_sync_records%rowtype;
begin
  perform private.yama_search_require_cloud(true);
  if uid is null or coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then
    raise exception 'Authenticated non-anonymous account required.' using errcode = '42501';
  end if;
  stored_payload := case when tombstone then '{}'::jsonb else coalesce(record_payload, '{}'::jsonb) end;
  if expected_revision is null
    or collection_name not in ('bookmarks', 'settings', 'history', 'open_tabs')
    or char_length(record_key) not between 1 and 256
    or payload_schema_version <> 1
    or octet_length(stored_payload::text) > 32768
    or jsonb_typeof(stored_payload) <> 'object'
    or (collection_name = 'settings' and record_key <> 'browser') then
    raise exception 'Invalid sync record.' using errcode = '22023';
  end if;
  if collection_name in ('bookmarks', 'history', 'open_tabs') and not tombstone then
    if jsonb_typeof(stored_payload -> 'url') is distinct from 'string'
      or char_length(stored_payload ->> 'url') not between 1 and 8192 then
      raise exception 'Sync record URL is missing or invalid.' using errcode = '22023';
    end if;
  end if;
  if source_device is not null and not exists (
    select 1 from public.yamasearch_devices d where d.id = source_device and d.user_id = uid and d.profile_id = profile
  ) then
    raise exception 'Source device does not belong to profile.' using errcode = '42501';
  end if;

  select case collection_name
      when 'bookmarks' then p.sync_bookmarks
      when 'settings' then p.sync_settings
      when 'history' then p.sync_history
      when 'open_tabs' then p.sync_open_tabs
    end
  into category_enabled
  from public.yamasearch_sync_preferences p
  where p.profile_id = profile and p.user_id = uid
  for update;
  if not coalesce(category_enabled, false) then
    raise exception 'This sync category is disabled.' using errcode = '42501';
  end if;

  select r.revision into current_revision
  from public.yamasearch_sync_records r
  where r.profile_id = profile and r.collection = collection_name and r.record_id = record_key and r.user_id = uid
  for update;

  select coalesce(sum(octet_length(r.payload::text)), 0) + octet_length(stored_payload::text)
  into profile_payload_bytes
  from public.yamasearch_sync_records r
  where r.profile_id = profile
    and r.user_id = uid
    and not (r.collection = collection_name and r.record_id = record_key);
  if profile_payload_bytes > 33554432 then
    raise exception 'Sync profile storage quota exceeded.' using errcode = '54000';
  end if;

  if current_revision is null then
    if expected_revision <> 0 then raise exception 'Sync revision conflict.' using errcode = '40001'; end if;
    category_limit := case collection_name when 'settings' then 1 when 'bookmarks' then 5000 when 'history' then 20000 else 1000 end;
    if (select count(*) from public.yamasearch_sync_records r where r.profile_id = profile and r.collection = collection_name) >= category_limit then
      raise exception 'Sync category quota exceeded.' using errcode = '54000';
    end if;
    insert into public.yamasearch_sync_records
      (profile_id, user_id, collection, record_id, schema_version, payload, deleted_at, device_id)
    values
       (profile, uid, collection_name, record_key, 1, stored_payload,
       case when tombstone then pg_catalog.clock_timestamp() else null end, source_device)
    returning * into result;
  else
    if current_revision <> expected_revision then raise exception 'Sync revision conflict.' using errcode = '40001'; end if;
    update public.yamasearch_sync_records r
    set payload = stored_payload,
        deleted_at = case when tombstone then pg_catalog.clock_timestamp() else null end,
        device_id = source_device
    where r.profile_id = profile and r.collection = collection_name and r.record_id = record_key and r.user_id = uid
    returning * into result;
  end if;
  return result;
end;
$function$;
commit;
