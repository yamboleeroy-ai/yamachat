-- Chat-specific data gates. Public catalogue, account recovery/profile, reports, user blocks and account notices remain available.
-- Existing in-flight media and legacy Edge Functions are not covered by database policy.
begin;
create policy yama_project_read on public.attachments as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.attachments as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.attachments as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.attachments as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.channel_visible_roles as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.channel_visible_roles as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.channel_visible_roles as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.channel_visible_roles as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.channels as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.channels as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.channels as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.channels as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.communities as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.communities as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.communities as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.communities as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_bans as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_bans as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_bans as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_bans as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_emojis as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_emojis as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_emojis as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_emojis as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_member_permissions as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_member_permissions as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_member_permissions as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_member_permissions as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_member_roles as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_member_roles as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_member_roles as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_member_roles as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_member_xp as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_member_xp as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_member_xp as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_member_xp as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_members as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_members as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_members as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_members as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_ranks as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_ranks as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_ranks as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_ranks as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_roles as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_roles as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_roles as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_roles as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_stream_presence as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_stream_presence as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_stream_presence as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_stream_presence as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.community_timeouts as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.community_timeouts as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.community_timeouts as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.community_timeouts as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.desktop_server_headers as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.desktop_server_headers as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.desktop_server_headers as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.desktop_server_headers as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.desktop_server_role_layout as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.desktop_server_role_layout as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.desktop_server_role_layout as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.desktop_server_role_layout as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.direct_thread_members as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.direct_thread_members as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.direct_thread_members as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.direct_thread_members as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.direct_thread_reads as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.direct_thread_reads as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.direct_thread_reads as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.direct_thread_reads as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.direct_threads as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.direct_threads as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.direct_threads as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.direct_threads as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.discord_channel_bridges as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.discord_channel_bridges as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.discord_channel_bridges as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.discord_channel_bridges as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.discord_links as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.discord_links as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.discord_links as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.discord_links as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.friendships as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.friendships as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.friendships as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.friendships as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.message_mentions as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.message_mentions as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.message_mentions as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.message_mentions as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.message_reactions as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.message_reactions as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.message_reactions as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.message_reactions as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.message_unread_marks as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.message_unread_marks as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.message_unread_marks as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.message_unread_marks as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.messages as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.messages as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.messages as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.messages as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.soundboard_events as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.soundboard_events as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.soundboard_events as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.soundboard_events as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.soundboard_sounds as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.soundboard_sounds as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.soundboard_sounds as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.soundboard_sounds as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.voice_participants as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.voice_participants as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.voice_participants as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.voice_participants as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_read on public.voice_signals as restrictive for select to authenticated using ((select private.yama_project_allowed('yamachat',false)));
create policy yama_project_insert on public.voice_signals as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_update on public.voice_signals as restrictive for update to authenticated using ((select private.yama_project_allowed('yamachat',true))) with check ((select private.yama_project_allowed('yamachat',true)));
create policy yama_project_delete on public.voice_signals as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamachat',true)));
CREATE OR REPLACE FUNCTION private.join_community_by_code_impl(p_code text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare
  v_uid uuid := auth.uid();
  v_community_id uuid;
begin
  perform private.yama_require_project('yamachat',true);
  if v_uid is null then raise exception 'Not authenticated'; end if;

  select community_id into v_community_id
  from private.community_invites
  where code=upper(trim(p_code))
    and is_active=true
    and (expires_at is null or expires_at>now())
  limit 1;

  if v_community_id is null then raise exception 'Invite code is invalid or expired'; end if;

  insert into public.community_members(community_id,user_id,role)
  values(v_community_id,v_uid,'member')
  on conflict (community_id,user_id) do nothing;

  return v_community_id;
end;
$function$;
CREATE OR REPLACE FUNCTION public.assign_community_role(p_community_id uuid, p_user_id uuid, p_role_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
begin
  perform private.yama_require_project('yamachat',true);
  if not private.has_member_permission(p_community_id,'manage_permissions') then raise exception 'Nemáš oprávnění spravovat role.'; end if;
  if not exists(select 1 from public.community_members where community_id=p_community_id and user_id=p_user_id) then raise exception 'Uživatel není členem serveru.'; end if;
  if not exists(select 1 from public.community_roles where id=p_role_id and community_id=p_community_id) then raise exception 'Role nepatří tomuto serveru.'; end if;
  insert into public.community_member_roles(community_id,user_id,role_id,assigned_by) values(p_community_id,p_user_id,p_role_id,auth.uid()) on conflict do nothing;
  return true;
end $function$;
CREATE OR REPLACE FUNCTION public.award_stream_xp(p_community_id uuid, p_channel_id uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_user uuid := auth.uid();
  v_started timestamptz;
  v_last timestamptz;
  v_others integer;
  v_award integer := 0;
begin
  perform private.yama_require_project('yamachat',true);
  if v_user is null then return 0; end if;
  select started_at into v_started from public.community_stream_presence
    where user_id=v_user and community_id=p_community_id and channel_id=p_channel_id
      and updated_at>now()-interval '30 seconds' limit 1;
  if v_started is null or v_started>now()-interval '10 minutes' then return 0; end if;
  select count(distinct user_id) into v_others from public.voice_participants
    where channel_id=p_channel_id and user_id<>v_user and last_seen>now()-interval '20 seconds';
  if v_others<1 then return 0; end if;
  insert into public.profile_xp_daily(user_id,day) values(v_user,(now() at time zone 'UTC')::date)
    on conflict(user_id,day) do nothing;
  select stream_last_award_at into v_last from public.profile_xp_daily
    where user_id=v_user and day=(now() at time zone 'UTC')::date;
  if v_last is not null and v_last>now()-interval '10 minutes' then return 0; end if;
  v_award := private.yc_apply_activity_xp(v_user,'stream',2,20);
  if v_award>0 then update public.profile_xp_daily set stream_last_award_at=now()
    where user_id=v_user and day=(now() at time zone 'UTC')::date; end if;
  return v_award;
end;
$function$;
CREATE OR REPLACE FUNCTION public.award_voice_xp(p_channel_id uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_user uuid := auth.uid();
  v_joined timestamptz;
  v_last timestamptz;
  v_people integer;
  v_award integer := 0;
begin
  perform private.yama_require_project('yamachat',true);
  if v_user is null then return 0; end if;
  select joined_at into v_joined from public.voice_participants
    where user_id=v_user and channel_id=p_channel_id and last_seen>now()-interval '20 seconds'
    order by last_seen desc limit 1;
  if v_joined is null or v_joined>now()-interval '5 minutes' then return 0; end if;
  select count(distinct user_id) into v_people from public.voice_participants
    where channel_id=p_channel_id and last_seen>now()-interval '20 seconds';
  if v_people<2 then return 0; end if;
  insert into public.profile_xp_daily(user_id,day) values(v_user,(now() at time zone 'UTC')::date)
    on conflict(user_id,day) do nothing;
  select voice_last_award_at into v_last from public.profile_xp_daily
    where user_id=v_user and day=(now() at time zone 'UTC')::date;
  if v_last is not null and v_last>now()-interval '5 minutes' then return 0; end if;
  v_award := private.yc_apply_activity_xp(v_user,'voice',3,120);
  if v_award>0 then update public.profile_xp_daily set voice_last_award_at=now()
    where user_id=v_user and day=(now() at time zone 'UTC')::date; end if;
  return v_award;
end;
$function$;
CREATE OR REPLACE FUNCTION public.ban_community_member(p_community_id uuid, p_user_id uuid, p_reason text DEFAULT ''::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare v_owner uuid; v_actor uuid:=auth.uid(); v_target_role text;
begin
  perform private.yama_require_project('yamachat',true);
  if v_actor is null then raise exception 'Not authenticated'; end if;
  select owner_id into v_owner from public.communities where id=p_community_id;
  if v_owner is null then raise exception 'Community not found'; end if;
  if p_user_id=v_owner then raise exception 'The owner cannot be banned'; end if;
  if not private.has_member_permission(p_community_id,'ban') then raise exception 'Missing ban permission'; end if;
  select role into v_target_role from public.community_members where community_id=p_community_id and user_id=p_user_id;
  if not private.is_platform_admin(v_actor) and v_actor<>v_owner and v_target_role='admin' then raise exception 'Only the owner can moderate an admin'; end if;
  insert into public.community_bans(community_id,user_id,banned_by,reason)
  values(p_community_id,p_user_id,v_actor,left(coalesce(p_reason,''),240))
  on conflict(community_id,user_id) do update set banned_by=excluded.banned_by,reason=excluded.reason,created_at=now();
  delete from public.community_members where community_id=p_community_id and user_id=p_user_id;
  delete from public.voice_participants vp using public.channels ch where vp.channel_id=ch.id and ch.community_id=p_community_id and vp.user_id=p_user_id;
end;
$function$;
CREATE OR REPLACE FUNCTION public.can_enter_channel(p_channel_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
  select private.yama_project_allowed('yamachat',false) and coalesce(private.can_access_channel(p_channel_id),false);
$function$;
CREATE OR REPLACE FUNCTION public.clear_community_timeout(p_community_id uuid, p_user_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
begin
  perform private.yama_require_project('yamachat',true);
 if auth.uid() is null then raise exception 'Not authenticated'; end if;
 if not private.has_member_permission(p_community_id,'timeout') then raise exception 'Missing timeout permission'; end if;
 delete from public.community_timeouts where community_id=p_community_id and user_id=p_user_id;
end;$function$;
CREATE OR REPLACE FUNCTION public.create_community_role(p_community_id uuid, p_name text, p_color text DEFAULT '#7bdcff'::text, p_permissions jsonb DEFAULT '{}'::jsonb)
 RETURNS community_roles
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare r public.community_roles; pos integer;
begin
  perform private.yama_require_project('yamachat',true);
  if not private.has_member_permission(p_community_id,'manage_permissions') then raise exception 'Nemáš oprávnění spravovat role.'; end if;
  if trim(coalesce(p_name,''))='' then raise exception 'Název role je povinný.'; end if;
  if coalesce(p_color,'') !~ '^#[0-9A-Fa-f]{6}$' then raise exception 'Neplatná barva role.'; end if;
  select coalesce(max(position),0)+10 into pos from public.community_roles where community_id=p_community_id;
  insert into public.community_roles(community_id,name,color,position,permissions,created_by)
  values(p_community_id,left(trim(p_name),40),p_color,pos,coalesce(p_permissions,'{}'::jsonb),auth.uid()) returning * into r;
  return r;
end $function$;
CREATE OR REPLACE FUNCTION public.create_hidden_channel(p_community_id uuid, p_name text, p_kind text DEFAULT 'text'::text, p_role_ids uuid[] DEFAULT '{}'::uuid[])
 RETURNS channels
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare
  v_channel public.channels;
  v_kind text := lower(trim(coalesce(p_kind,'text')));
  v_name text := left(trim(coalesce(p_name,'')),40);
begin
  perform private.yama_require_project('yamachat',true);
  if auth.uid() is null then raise exception 'Not authenticated'; end if;
  if not private.is_community_owner_admin(p_community_id) then
    raise exception 'Neviditelný kanál může vytvořit jen vlastník nebo admin serveru.';
  end if;
  if v_kind not in ('text','voice') then raise exception 'Neplatný typ kanálu.'; end if;
  if v_name = '' then raise exception 'Název kanálu je povinný.'; end if;

  if exists (
    select 1
    from unnest(coalesce(p_role_ids,'{}'::uuid[])) as x(role_id)
    where not exists (
      select 1 from public.community_roles r
      where r.id = x.role_id and r.community_id = p_community_id
    )
  ) then
    raise exception 'Vybraná role nepatří tomuto serveru.';
  end if;

  insert into public.channels(community_id,name,kind,position,created_by,is_hidden)
  values(
    p_community_id,
    v_name,
    v_kind,
    coalesce((select max(position)+10 from public.channels where community_id=p_community_id),0),
    auth.uid(),
    true
  )
  returning * into v_channel;

  insert into public.channel_visible_roles(channel_id,role_id)
  select v_channel.id, x.role_id
  from (select distinct unnest(coalesce(p_role_ids,'{}'::uuid[])) as role_id) x
  where x.role_id is not null;

  return v_channel;
end;
$function$;
CREATE OR REPLACE FUNCTION public.create_secure_channel(p_community_id uuid, p_name text, p_kind text DEFAULT 'text'::text, p_is_hidden boolean DEFAULT false, p_role_ids uuid[] DEFAULT '{}'::uuid[], p_password text DEFAULT NULL::text)
 RETURNS channels
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth', 'extensions'
AS $function$
declare
  v_channel public.channels;
  v_kind text := lower(trim(coalesce(p_kind,'text')));
  v_name text := left(trim(coalesce(p_name,'')),40);
  v_password text := coalesce(p_password,'');
  v_has_password boolean := char_length(v_password)>0;
begin
  perform private.yama_require_project('yamachat',true);
  if auth.uid() is null then raise exception 'Not authenticated'; end if;
  if not private.is_community_owner_admin(p_community_id) then
    raise exception 'Skrytý nebo zaheslovaný kanál může vytvořit jen vlastník nebo admin serveru.';
  end if;
  if v_kind not in ('text','voice') then raise exception 'Neplatný typ kanálu.'; end if;
  if v_name='' then raise exception 'Název kanálu je povinný.'; end if;
  if v_has_password and char_length(v_password)>64 then raise exception 'Heslo může mít maximálně 64 znaků.'; end if;

  if exists (
    select 1
    from unnest(coalesce(p_role_ids,'{}'::uuid[])) as x(role_id)
    where not exists (
      select 1 from public.community_roles r
      where r.id=x.role_id and r.community_id=p_community_id
    )
  ) then
    raise exception 'Vybraná role nepatří tomuto serveru.';
  end if;

  insert into public.channels(community_id,name,kind,position,created_by,is_hidden,is_password_protected)
  values(
    p_community_id,
    v_name,
    v_kind,
    coalesce((select max(position)+10 from public.channels where community_id=p_community_id),0),
    auth.uid(),
    coalesce(p_is_hidden,false),
    v_has_password
  )
  returning * into v_channel;

  if coalesce(p_is_hidden,false) then
    insert into public.channel_visible_roles(channel_id,role_id)
    select v_channel.id,x.role_id
    from (select distinct unnest(coalesce(p_role_ids,'{}'::uuid[])) as role_id) x
    where x.role_id is not null;
  end if;

  if v_has_password then
    insert into private.channel_passwords(channel_id,password_hash,updated_by)
    values(v_channel.id,extensions.crypt(v_password,extensions.gen_salt('bf',10)),auth.uid());
  end if;

  return v_channel;
end;
$function$;
CREATE OR REPLACE FUNCTION public.delete_community_role(p_role_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare cid uuid; def boolean;
begin
  perform private.yama_require_project('yamachat',true);
  select community_id,is_default into cid,def from public.community_roles where id=p_role_id;
  if cid is null then return false; end if;
  if not private.has_member_permission(cid,'manage_permissions') then raise exception 'Nemáš oprávnění spravovat role.'; end if;
  if def then raise exception 'Výchozí roli nelze odstranit.'; end if;
  delete from public.community_roles where id=p_role_id;
  return true;
end $function$;
CREATE OR REPLACE FUNCTION public.join_public_community(p_community_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  perform private.yama_require_project('yamachat',true);
  if auth.uid() is null then raise exception 'Not authenticated'; end if;
  if not exists(select 1 from public.communities where id=p_community_id and is_public=true) then
    raise exception 'Community is not public or does not exist';
  end if;
  if exists(select 1 from public.community_bans where community_id=p_community_id and user_id=auth.uid()) then
    raise exception 'You are banned from this community';
  end if;
  insert into public.community_members(community_id,user_id,role)
  values(p_community_id,auth.uid(),'member')
  on conflict (community_id,user_id) do nothing;
end;
$function$;
CREATE OR REPLACE FUNCTION public.kick_community_member(p_community_id uuid, p_user_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare v_owner uuid; v_actor uuid:=auth.uid(); v_target_role text;
begin
  perform private.yama_require_project('yamachat',true);
  if v_actor is null then raise exception 'Not authenticated'; end if;
  select owner_id into v_owner from public.communities where id=p_community_id;
  if v_owner is null then raise exception 'Community not found'; end if;
  if p_user_id=v_owner then raise exception 'The owner cannot be kicked'; end if;
  if not private.has_member_permission(p_community_id,'kick') then raise exception 'Missing kick permission'; end if;
  select role into v_target_role from public.community_members where community_id=p_community_id and user_id=p_user_id;
  if not private.is_platform_admin(v_actor) and v_actor<>v_owner and v_target_role='admin' then raise exception 'Only the owner can moderate an admin'; end if;
  delete from public.community_members where community_id=p_community_id and user_id=p_user_id;
  delete from public.voice_participants vp using public.channels ch where vp.channel_id=ch.id and ch.community_id=p_community_id and vp.user_id=p_user_id;
end;
$function$;
CREATE OR REPLACE FUNCTION public.mark_message_unread(p_message_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare v_uid uuid:=auth.uid(); v_channel uuid; v_thread uuid;
begin
  perform private.yama_require_project('yamachat',true);
  if v_uid is null then raise exception 'Not authenticated'; end if;
  if not private.can_access_message(p_message_id) then raise exception 'Message not accessible'; end if;
  select channel_id,direct_thread_id into v_channel,v_thread from public.messages where id=p_message_id;
  if v_channel is not null then delete from public.message_unread_marks where user_id=v_uid and channel_id=v_channel;
  else delete from public.message_unread_marks where user_id=v_uid and direct_thread_id=v_thread; end if;
  insert into public.message_unread_marks(user_id,message_id,channel_id,direct_thread_id)
  values(v_uid,p_message_id,v_channel,v_thread)
  on conflict(user_id,message_id) do update set created_at=now();
end;
$function$;
CREATE OR REPLACE FUNCTION public.remove_community_role(p_community_id uuid, p_user_id uuid, p_role_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
begin
  perform private.yama_require_project('yamachat',true);
  if not private.has_member_permission(p_community_id,'manage_permissions') then raise exception 'Nemáš oprávnění spravovat role.'; end if;
  delete from public.community_member_roles where community_id=p_community_id and user_id=p_user_id and role_id=p_role_id;
  return true;
end $function$;
CREATE OR REPLACE FUNCTION public.rename_community(p_community_id uuid, p_name text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare
  v_actor uuid := auth.uid();
  v_owner uuid;
  v_role text;
  v_allowed boolean := false;
  v_name text := btrim(coalesce(p_name,''));
begin
  perform private.yama_require_project('yamachat',true);
  if v_actor is null then raise exception 'Not authenticated'; end if;
  if char_length(v_name) < 2 or char_length(v_name) > 48 then
    raise exception 'Server name must have 2 to 48 characters';
  end if;

  select owner_id into v_owner from public.communities where id=p_community_id;
  if v_owner is null then raise exception 'Community not found'; end if;

  if v_actor = v_owner or private.is_platform_admin(v_actor) then
    v_allowed := true;
  else
    select role into v_role from public.community_members where community_id=p_community_id and user_id=v_actor;
    if v_role='admin' then
      v_allowed := true;
    else
      select coalesce(can_manage_server,false) into v_allowed
      from public.community_member_permissions
      where community_id=p_community_id and user_id=v_actor;
      v_allowed := coalesce(v_allowed,false);
    end if;
  end if;

  if not v_allowed then raise exception 'No permission to rename server'; end if;

  update public.communities set name=v_name where id=p_community_id;
  return v_name;
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_channel_password(p_channel_id uuid, p_password text DEFAULT NULL::text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth', 'extensions'
AS $function$
declare
  v_channel public.channels;
  v_password text := coalesce(p_password,'');
begin
  perform private.yama_require_project('yamachat',true);
  if auth.uid() is null then raise exception 'Not authenticated'; end if;
  select * into v_channel from public.channels where id=p_channel_id;
  if not found then raise exception 'Kanál nebyl nalezen.'; end if;
  if not private.is_community_owner_admin(v_channel.community_id) then
    raise exception 'Heslo kanálu může měnit jen vlastník nebo admin serveru.';
  end if;
  if char_length(v_password)>64 then raise exception 'Heslo může mít maximálně 64 znaků.'; end if;

  delete from private.channel_password_unlocks where channel_id=p_channel_id;

  if char_length(v_password)=0 then
    delete from private.channel_passwords where channel_id=p_channel_id;
    update public.channels set is_password_protected=false where id=p_channel_id;
  else
    insert into private.channel_passwords(channel_id,password_hash,updated_by,updated_at)
    values(p_channel_id,extensions.crypt(v_password,extensions.gen_salt('bf',10)),auth.uid(),now())
    on conflict(channel_id) do update set
      password_hash=excluded.password_hash,
      updated_by=excluded.updated_by,
      updated_at=now();
    update public.channels set is_password_protected=true where id=p_channel_id;
  end if;
  return true;
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_channel_visibility(p_channel_id uuid, p_is_hidden boolean, p_role_ids uuid[] DEFAULT '{}'::uuid[])
 RETURNS channels
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare
  v_channel public.channels;
begin
  perform private.yama_require_project('yamachat',true);
  if auth.uid() is null then raise exception 'Not authenticated'; end if;

  select * into v_channel from public.channels where id=p_channel_id;
  if not found then raise exception 'Kanál nebyl nalezen.'; end if;
  if not private.is_community_owner_admin(v_channel.community_id) then
    raise exception 'Viditelnost kanálu může měnit jen vlastník nebo admin serveru.';
  end if;

  if exists (
    select 1
    from unnest(coalesce(p_role_ids,'{}'::uuid[])) as x(role_id)
    where not exists (
      select 1 from public.community_roles r
      where r.id = x.role_id and r.community_id = v_channel.community_id
    )
  ) then
    raise exception 'Vybraná role nepatří tomuto serveru.';
  end if;

  delete from public.channel_visible_roles where channel_id=p_channel_id;
  if coalesce(p_is_hidden,false) then
    insert into public.channel_visible_roles(channel_id,role_id)
    select p_channel_id, x.role_id
    from (select distinct unnest(coalesce(p_role_ids,'{}'::uuid[])) as role_id) x
    where x.role_id is not null;
  end if;

  update public.channels
  set is_hidden = coalesce(p_is_hidden,false)
  where id=p_channel_id
  returning * into v_channel;

  return v_channel;
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_community_member_role(p_community_id uuid, p_user_id uuid, p_role text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare v_owner uuid; v_actor uuid:=auth.uid();
begin
  perform private.yama_require_project('yamachat',true);
  if v_actor is null then raise exception 'Not authenticated'; end if;
  if p_role not in ('member','admin') then raise exception 'Invalid role'; end if;
  select owner_id into v_owner from public.communities where id=p_community_id;
  if v_owner is null then raise exception 'Community not found'; end if;
  if v_actor<>v_owner and not private.is_platform_admin(v_actor) then raise exception 'Only owner or platform admin can change roles'; end if;
  if p_user_id=v_owner then raise exception 'Owner role cannot be changed'; end if;
  update public.community_members set role=p_role where community_id=p_community_id and user_id=p_user_id;
  if not found then raise exception 'User is not a member'; end if;
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_community_server_color(p_community_id uuid, p_color text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_color text;
begin
  perform private.yama_require_project('yamachat',true);
  if auth.uid() is null then
    raise exception 'not authenticated';
  end if;
  if not exists(select 1 from public.communities c where c.id=p_community_id and c.owner_id=auth.uid()) then
    raise exception 'only the community owner can change the server color';
  end if;
  v_color := lower(trim(coalesce(p_color,'')));
  if v_color !~ '^#[0-9a-f]{6}$' then
    raise exception 'invalid color';
  end if;
  update public.communities set server_color=v_color where id=p_community_id;
  return v_color;
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_member_permissions(p_community_id uuid, p_user_id uuid, p_permissions jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare v_owner uuid; v_actor uuid:=auth.uid();
begin
  perform private.yama_require_project('yamachat',true);
  if v_actor is null then raise exception 'Not authenticated'; end if;
  select owner_id into v_owner from public.communities where id=p_community_id;
  if v_owner is null then raise exception 'Community not found'; end if;
  if v_owner<>v_actor and not private.is_platform_admin(v_actor) then raise exception 'Only owner or platform admin can change member permissions'; end if;
  if p_user_id=v_owner then raise exception 'Owner permissions cannot be changed'; end if;
  if not exists(select 1 from public.community_members where community_id=p_community_id and user_id=p_user_id) then raise exception 'User is not a member'; end if;
  insert into public.community_member_permissions(
    community_id,user_id,can_manage_channels,can_manage_members,can_kick,can_ban,can_timeout,can_manage_invites,can_manage_soundboard,can_manage_messages,can_manage_emojis,can_manage_server,can_manage_permissions,updated_at
  ) values(
    p_community_id,p_user_id,
    coalesce((p_permissions->>'can_manage_channels')::boolean,false),
    coalesce((p_permissions->>'can_manage_members')::boolean,false),
    coalesce((p_permissions->>'can_kick')::boolean,false),
    coalesce((p_permissions->>'can_ban')::boolean,false),
    coalesce((p_permissions->>'can_timeout')::boolean,false),
    coalesce((p_permissions->>'can_manage_invites')::boolean,false),
    coalesce((p_permissions->>'can_manage_soundboard')::boolean,false),
    coalesce((p_permissions->>'can_manage_messages')::boolean,false),
    coalesce((p_permissions->>'can_manage_emojis')::boolean,false),
    coalesce((p_permissions->>'can_manage_server')::boolean,false),
    false,now()
  ) on conflict(community_id,user_id) do update set
    can_manage_channels=excluded.can_manage_channels,
    can_manage_members=excluded.can_manage_members,
    can_kick=excluded.can_kick,
    can_ban=excluded.can_ban,
    can_timeout=excluded.can_timeout,
    can_manage_invites=excluded.can_manage_invites,
    can_manage_soundboard=excluded.can_manage_soundboard,
    can_manage_messages=excluded.can_manage_messages,
    can_manage_emojis=excluded.can_manage_emojis,
    can_manage_server=excluded.can_manage_server,
    can_manage_permissions=false,
    updated_at=now();
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_voice_participant(p_channel_id uuid, p_session_id uuid, p_username text, p_muted boolean DEFAULT false, p_deafened boolean DEFAULT false, p_speaking boolean DEFAULT false)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare
  v_uid uuid := auth.uid();
begin
  perform private.yama_require_project('yamachat',true);
  if v_uid is null then
    raise exception 'Not authenticated';
  end if;

  if p_channel_id is null or p_session_id is null then
    raise exception 'Invalid voice session';
  end if;

  if not private.can_access_channel(p_channel_id) then
    raise exception 'No access to voice channel';
  end if;

  delete from public.voice_participants
  where user_id = v_uid
    and channel_id <> p_channel_id;

  insert into public.voice_participants(
    channel_id,user_id,session_id,username,muted,deafened,speaking,joined_at,last_seen
  ) values (
    p_channel_id,v_uid,p_session_id,left(coalesce(nullif(trim(p_username),''),'Uživatel'),80),
    coalesce(p_muted,false),coalesce(p_deafened,false),coalesce(p_speaking,false),now(),now()
  )
  on conflict (user_id) do update set
    channel_id = excluded.channel_id,
    session_id = excluded.session_id,
    username = excluded.username,
    muted = excluded.muted,
    deafened = excluded.deafened,
    speaking = excluded.speaking,
    joined_at = case
      when public.voice_participants.session_id is distinct from excluded.session_id
        or public.voice_participants.channel_id is distinct from excluded.channel_id
      then now()
      else public.voice_participants.joined_at
    end,
    last_seen = now();
end;
$function$;
CREATE OR REPLACE FUNCTION public.timeout_community_member(p_community_id uuid, p_user_id uuid, p_minutes integer, p_reason text DEFAULT ''::text)
 RETURNS timestamp with time zone
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare v_owner uuid; v_until timestamptz; v_actor uuid:=auth.uid(); v_target_role text;
begin
  perform private.yama_require_project('yamachat',true);
  if v_actor is null then raise exception 'Not authenticated'; end if;
  select owner_id into v_owner from public.communities where id=p_community_id;
  if v_owner is null then raise exception 'Community not found'; end if;
  if p_user_id=v_owner then raise exception 'The owner cannot be timed out'; end if;
  if not private.has_member_permission(p_community_id,'timeout') then raise exception 'Missing timeout permission'; end if;
  select role into v_target_role from public.community_members where community_id=p_community_id and user_id=p_user_id;
  if not private.is_platform_admin(v_actor) and v_actor<>v_owner and v_target_role='admin' then raise exception 'Only the owner can moderate an admin'; end if;
  if p_minutes is null or p_minutes<1 or p_minutes>10080 then raise exception 'Timeout must be 1 to 10080 minutes'; end if;
  v_until:=now()+make_interval(mins=>p_minutes);
  insert into public.community_timeouts(community_id,user_id,timeout_until,moderated_by,reason,updated_at)
  values(p_community_id,p_user_id,v_until,v_actor,left(coalesce(p_reason,''),240),now())
  on conflict(community_id,user_id) do update set timeout_until=excluded.timeout_until,moderated_by=excluded.moderated_by,reason=excluded.reason,updated_at=now();
  return v_until;
end;
$function$;
CREATE OR REPLACE FUNCTION public.toggle_message_reaction(p_message_id uuid, p_emoji text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare v_uid uuid:=auth.uid(); v_emoji text:=trim(coalesce(p_emoji,''));
begin
  perform private.yama_require_project('yamachat',true);
  if v_uid is null then raise exception 'Not authenticated'; end if;
  if not private.can_access_message(p_message_id) then raise exception 'Message not accessible'; end if;
  if v_emoji='' or char_length(v_emoji)>16 then raise exception 'Invalid reaction'; end if;
  if exists(select 1 from public.message_reactions where message_id=p_message_id and user_id=v_uid and emoji=v_emoji) then
    delete from public.message_reactions where message_id=p_message_id and user_id=v_uid and emoji=v_emoji;
    return false;
  end if;
  insert into public.message_reactions(message_id,user_id,emoji) values(p_message_id,v_uid,v_emoji);
  return true;
end;
$function$;
CREATE OR REPLACE FUNCTION public.unban_community_member(p_community_id uuid, p_user_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
begin
  perform private.yama_require_project('yamachat',true);
 if auth.uid() is null then raise exception 'Not authenticated'; end if;
 if not private.has_member_permission(p_community_id,'ban') then raise exception 'Missing ban permission'; end if;
 delete from public.community_bans where community_id=p_community_id and user_id=p_user_id;
end;$function$;
CREATE OR REPLACE FUNCTION public.unlock_channel(p_channel_id uuid, p_password text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth', 'extensions'
AS $function$
declare
  v_channel public.channels;
  v_hash text;
  v_password text := coalesce(p_password,'');
begin
  perform private.yama_require_project('yamachat',true);
  if auth.uid() is null then raise exception 'Not authenticated'; end if;
  select * into v_channel from public.channels where id=p_channel_id;
  if not found or not private.can_see_channel(p_channel_id) then
    raise exception 'K tomuto kanálu nemáš přístup.';
  end if;

  if not coalesce(v_channel.is_password_protected,false) then return true; end if;
  if private.is_platform_admin(auth.uid()) or private.is_community_owner_admin(v_channel.community_id) then return true; end if;

  select password_hash into v_hash from private.channel_passwords where channel_id=p_channel_id;
  if v_hash is null or extensions.crypt(v_password,v_hash)<>v_hash then return false; end if;

  insert into private.channel_password_unlocks(channel_id,user_id,unlocked_at,expires_at)
  values(p_channel_id,auth.uid(),now(),now()+interval '12 hours')
  on conflict(channel_id,user_id) do update set unlocked_at=now(),expires_at=excluded.expires_at;
  return true;
end;
$function$;
CREATE OR REPLACE FUNCTION public.update_community_role(p_role_id uuid, p_name text, p_color text, p_position integer, p_permissions jsonb)
 RETURNS community_roles
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare r public.community_roles;
begin
  perform private.yama_require_project('yamachat',true);
  select * into r from public.community_roles where id=p_role_id;
  if r.id is null then raise exception 'Role nebyla nalezena.'; end if;
  if not private.has_member_permission(r.community_id,'manage_permissions') then raise exception 'Nemáš oprávnění spravovat role.'; end if;
  if trim(coalesce(p_name,''))='' then raise exception 'Název role je povinný.'; end if;
  if coalesce(p_color,'') !~ '^#[0-9A-Fa-f]{6}$' then raise exception 'Neplatná barva role.'; end if;
  update public.community_roles set name=left(trim(p_name),40),color=p_color,position=coalesce(p_position,position),permissions=coalesce(p_permissions,'{}'::jsonb),updated_at=now() where id=p_role_id returning * into r;
  return r;
end $function$;
CREATE OR REPLACE FUNCTION public.update_community_settings(p_community_id uuid, p_name text, p_description text, p_is_public boolean, p_server_color text)
 RETURNS communities
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'auth'
AS $function$
declare c public.communities;
begin
  perform private.yama_require_project('yamachat',true);
  if not private.has_member_permission(p_community_id,'manage_server') then raise exception 'Nemáš oprávnění měnit nastavení serveru.'; end if;
  if trim(coalesce(p_name,''))='' then raise exception 'Název serveru je povinný.'; end if;
  if p_server_color is not null and p_server_color !~ '^#[0-9A-Fa-f]{6}$' then raise exception 'Neplatná barva serveru.'; end if;
  update public.communities
  set name=left(trim(p_name),64),description=left(coalesce(p_description,''),500),is_public=coalesce(p_is_public,is_public),server_color=coalesce(p_server_color,server_color)
  where id=p_community_id returning * into c;
  if c.id is null then raise exception 'Server nebyl nalezen.'; end if;
  return c;
end $function$;
-- Only private chat media and soundboard reads are restricted; public assets and shared avatars stay public.
create policy yama_chat_media_read on storage.objects as restrictive for select to authenticated
 using (bucket_id not in ('chat-media','soundboard') or (select private.yama_project_allowed('yamachat',false)));
create policy yama_chat_media_insert on storage.objects as restrictive for insert to authenticated
 with check (bucket_id not in ('chat-media','soundboard','community-assets') or (select private.yama_project_allowed('yamachat',true)));
create policy yama_chat_media_update on storage.objects as restrictive for update to authenticated
 using (bucket_id not in ('chat-media','soundboard','community-assets') or (select private.yama_project_allowed('yamachat',true)))
 with check (bucket_id not in ('chat-media','soundboard','community-assets') or (select private.yama_project_allowed('yamachat',true)));
create policy yama_chat_media_delete on storage.objects as restrictive for delete to authenticated
 using (bucket_id not in ('chat-media','soundboard','community-assets') or (select private.yama_project_allowed('yamachat',true)));
update public.yama_projects set integration_state='enforced',enforcement_scope='Chatová databáze, herní/komunitní akce a soukromá média; veřejný katalog, bezpečnostní hlášení, již navázané P2P relace a samostatné Edge služby mimo rozsah' where project_key='yamachat';
commit;
