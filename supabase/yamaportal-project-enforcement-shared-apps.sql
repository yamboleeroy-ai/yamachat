-- Restrictive policies preserve every original permissive policy.
-- Exact service RPC bodies below retain original logic and add only an authorization gate.
begin;
create policy yama_project_read on public.portal_chat_messages as restrictive for select to authenticated using ((select private.yama_project_allowed('yamaportal',false)));
create policy yama_project_insert on public.portal_chat_messages as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_update on public.portal_chat_messages as restrictive for update to authenticated using ((select private.yama_project_allowed('yamaportal',true))) with check ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_delete on public.portal_chat_messages as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_read on public.portal_forum_topics as restrictive for select to authenticated using ((select private.yama_project_allowed('yamaportal',false)));
create policy yama_project_insert on public.portal_forum_topics as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_update on public.portal_forum_topics as restrictive for update to authenticated using ((select private.yama_project_allowed('yamaportal',true))) with check ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_delete on public.portal_forum_topics as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_read on public.portal_forum_replies as restrictive for select to authenticated using ((select private.yama_project_allowed('yamaportal',false)));
create policy yama_project_insert on public.portal_forum_replies as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_update on public.portal_forum_replies as restrictive for update to authenticated using ((select private.yama_project_allowed('yamaportal',true))) with check ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_delete on public.portal_forum_replies as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamaportal',true)));
create policy yama_project_read on public.yamarealms_building_catalog as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_building_catalog as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_building_catalog as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_building_catalog as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_caravans as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_caravans as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_caravans as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_caravans as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_characters as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_characters as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_characters as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_characters as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_connections as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_connections as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_connections as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_connections as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_factions as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_factions as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_factions as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_factions as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_kingdoms as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_kingdoms as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_kingdoms as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_kingdoms as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_locations as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_locations as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_locations as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_locations as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_player_realms as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_player_realms as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_player_realms as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_player_realms as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_realm_buildings as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_realm_buildings as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_realm_buildings as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_realm_buildings as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_realm_troops as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_realm_troops as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_realm_troops as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_realm_troops as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_resource_ledger as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_resource_ledger as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_resource_ledger as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_resource_ledger as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_read on public.yamarealms_resource_nodes as restrictive for select to authenticated using ((select private.yama_project_allowed('yamarealms',false)));
create policy yama_project_insert on public.yamarealms_resource_nodes as restrictive for insert to authenticated with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_update on public.yamarealms_resource_nodes as restrictive for update to authenticated using ((select private.yama_project_allowed('yamarealms',true))) with check ((select private.yama_project_allowed('yamarealms',true)));
create policy yama_project_delete on public.yamarealms_resource_nodes as restrictive for delete to authenticated using ((select private.yama_project_allowed('yamarealms',true)));
CREATE OR REPLACE FUNCTION public.yamarealms_claim_caravan(p_caravan_id uuid)
 RETURNS yamarealms_caravans
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare caravan public.yamarealms_caravans;
begin
  perform private.yama_require_project('yamarealms',true);
 select * into caravan from public.yamarealms_caravans where id=p_caravan_id and user_id=auth.uid() for update;
 if caravan.id is null then raise exception 'Karavana nenalezena.'; end if;
 if caravan.status<>'traveling' then raise exception 'Tato karavana již byla převzata.'; end if;
 if caravan.arrives_at>now() then raise exception 'Karavana je ještě na cestě.'; end if;
 update public.yamarealms_caravans set status='claimed' where id=caravan.id returning * into caravan;
 insert into public.yamarealms_resource_ledger(user_id,resource_key,amount,reason) values(auth.uid(),'salt',caravan.reward_amount,'trade');
 return caravan;
end; $function$;
CREATE OR REPLACE FUNCTION public.yamarealms_found_realm(p_kingdom_id text, p_name text, p_x numeric, p_y numeric)
 RETURNS yamarealms_player_realms
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare hero public.yamarealms_characters; kingdom public.yamarealms_kingdoms; realm public.yamarealms_player_realms;
begin
  perform private.yama_require_project('yamarealms',true);
  select * into hero from public.yamarealms_characters where user_id=auth.uid() for update;
  if hero.id is null then raise exception 'Nejdříve vytvoř postavu.'; end if;
  if p_x < 5 or p_x > 95 or p_y < 5 or p_y > 95 then raise exception 'Vyber místo uvnitř hranic království.'; end if;
  if exists(select 1 from public.yamarealms_player_realms where founder_id=auth.uid()) then raise exception 'Každý vládce může založit jen jedno první sídlo.'; end if;
  select * into kingdom from public.yamarealms_kingdoms where id=p_kingdom_id;
  if kingdom.id is null or kingdom.faction_id<>hero.faction_id then raise exception 'Sídlo lze založit pouze v domovské frakci.'; end if;
  if exists(select 1 from public.yamarealms_player_realms r where r.kingdom_id=p_kingdom_id and ((r.map_x-p_x)^2+(r.map_y-p_y)^2)<64) then raise exception 'Toto místo je příliš blízko jiného sídla.'; end if;
  insert into public.yamarealms_player_realms(founder_id,faction_id,kingdom_id,name,map_x,map_y) values(auth.uid(),hero.faction_id,p_kingdom_id,trim(p_name),p_x,p_y) returning * into realm;
  insert into public.yamarealms_realm_buildings(realm_id,building_key,level) values(realm.id,'townhall',1),(realm.id,'warehouse',1);
  insert into public.yamarealms_resource_ledger(user_id,resource_key,amount,reason) values
    (auth.uid(),'timber',50,'reward'),(auth.uid(),'iron',50,'reward'),(auth.uid(),'aether',35,'reward'),(auth.uid(),'salt',35,'reward');
  return realm;
end; $function$;
CREATE OR REPLACE FUNCTION public.yamarealms_harvest_node(target_node_id uuid)
 RETURNS TABLE(resource_key text, amount integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare hero public.yamarealms_characters; node public.yamarealms_resource_nodes; last_harvest timestamptz;
begin
  perform private.yama_require_project('yamarealms',true);
 select * into hero from public.yamarealms_characters where user_id = auth.uid() for update;
 if hero.id is null then raise exception 'Nejdříve vytvoř postavu.'; end if;
 select * into node from public.yamarealms_resource_nodes where id = target_node_id;
 if node.id is null or node.location_id <> hero.current_location then raise exception 'Tento zdroj není v aktuální lokaci.'; end if;
 select max(created_at) into last_harvest from public.yamarealms_resource_ledger where user_id = auth.uid() and node_id = node.id and reason = 'harvest';
 if last_harvest is not null and last_harvest + make_interval(secs => node.cooldown_seconds) > now() then raise exception 'Zdroj se ještě obnovuje.'; end if;
 insert into public.yamarealms_resource_ledger(user_id,resource_key,amount,reason,node_id) values(auth.uid(),node.resource_key,node.yield_amount,'harvest',node.id);
 return query select node.resource_key,node.yield_amount;
end; $function$;
CREATE OR REPLACE FUNCTION public.yamarealms_recruit_militia(p_amount integer)
 RETURNS yamarealms_realm_troops
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare realm public.yamarealms_player_realms; wood integer; iron integer; troop public.yamarealms_realm_troops;
begin
  perform private.yama_require_project('yamarealms',true);
 if p_amount<1 or p_amount>25 then raise exception 'Naverbuj 1 až 25 vojáků.'; end if;
 select * into realm from public.yamarealms_player_realms where founder_id=auth.uid() for update;
 if realm.id is null then raise exception 'Nejdříve založ sídlo.'; end if;
 select coalesce(sum(amount),0) into wood from public.yamarealms_resource_ledger where user_id=auth.uid() and resource_key='timber';
 select coalesce(sum(amount),0) into iron from public.yamarealms_resource_ledger where user_id=auth.uid() and resource_key='iron';
 if wood<5*p_amount or iron<3*p_amount then raise exception 'Nedostatek dřeva nebo železa.'; end if;
 insert into public.yamarealms_resource_ledger(user_id,resource_key,amount,reason) values(auth.uid(),'timber',-5*p_amount,'building'),(auth.uid(),'iron',-3*p_amount,'building');
 insert into public.yamarealms_realm_troops(realm_id,unit_key,amount) values(realm.id,'militia',p_amount)
 on conflict(realm_id,unit_key) do update set amount=public.yamarealms_realm_troops.amount+excluded.amount,updated_at=now() returning * into troop;
 return troop;
end; $function$;
CREATE OR REPLACE FUNCTION public.yamarealms_send_caravan(p_target_kingdom_id text, p_amount integer)
 RETURNS yamarealms_caravans
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare realm public.yamarealms_player_realms; balance integer; caravan public.yamarealms_caravans;
begin
  perform private.yama_require_project('yamarealms',true);
 if p_amount<5 or p_amount>50 then raise exception 'Karavana veze 5 až 50 dřeva.'; end if;
 select * into realm from public.yamarealms_player_realms where founder_id=auth.uid() for update;
 if realm.id is null then raise exception 'Nejdříve založ sídlo.'; end if;
 if not exists(select 1 from public.yamarealms_kingdoms where id=p_target_kingdom_id) then raise exception 'Neznámý cíl karavany.'; end if;
 select coalesce(sum(amount),0) into balance from public.yamarealms_resource_ledger where user_id=auth.uid() and resource_key='timber';
 if balance<p_amount then raise exception 'Nedostatek dřeva pro obchod.'; end if;
 insert into public.yamarealms_resource_ledger(user_id,resource_key,amount,reason) values(auth.uid(),'timber',-p_amount,'trade');
 insert into public.yamarealms_caravans(user_id,realm_id,target_kingdom_id,payload_resource,payload_amount,reward_amount,arrives_at) values(auth.uid(),realm.id,p_target_kingdom_id,'timber',p_amount,ceil(p_amount*.8)::integer,now()+interval '90 seconds') returning * into caravan;
 return caravan;
end; $function$;
CREATE OR REPLACE FUNCTION public.yamarealms_travel_to_location(destination_id uuid)
 RETURNS yamarealms_characters
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare hero public.yamarealms_characters; allowed boolean;
begin
  perform private.yama_require_project('yamarealms',true);
  select * into hero from public.yamarealms_characters where user_id = auth.uid() for update;
  if hero.id is null then raise exception 'Nejdříve vytvoř postavu.'; end if;
  select exists(select 1 from public.yamarealms_connections where from_location = hero.current_location and to_location = destination_id) into allowed;
  if not allowed then raise exception 'Tato cesta není z aktuální lokace dostupná.'; end if;
  update public.yamarealms_characters set current_location = destination_id, updated_at = now() where id = hero.id returning * into hero;
  return hero;
end; $function$;
CREATE OR REPLACE FUNCTION public.yamarealms_upgrade_building(p_building_key text)
 RETURNS yamarealms_realm_buildings
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare realm public.yamarealms_player_realms; catalog public.yamarealms_building_catalog; building public.yamarealms_realm_buildings; item record; current_level integer:=0; required_amount integer; balance integer; result public.yamarealms_realm_buildings;
begin
  perform private.yama_require_project('yamarealms',true);
  select * into realm from public.yamarealms_player_realms where founder_id=auth.uid() for update;
  if realm.id is null then raise exception 'Nejdříve založ sídlo.'; end if;
  select * into catalog from public.yamarealms_building_catalog where building_key=p_building_key;
  if catalog.building_key is null then raise exception 'Neznámá stavba.'; end if;
  select * into building from public.yamarealms_realm_buildings where realm_id=realm.id and building_key=p_building_key for update;
  current_level:=coalesce(building.level,0);
  if current_level >= 25 then raise exception 'Tato stavba je již na nejvyšší úrovni.'; end if;
  for item in select key, value from jsonb_each_text(catalog.base_cost) loop
    required_amount:=ceil(item.value::numeric * power(1.45,current_level));
    select coalesce(sum(amount),0) into balance from public.yamarealms_resource_ledger where user_id=auth.uid() and resource_key=item.key;
    if balance < required_amount then raise exception 'Nedostatek suroviny: %.', item.key; end if;
  end loop;
  for item in select key, value from jsonb_each_text(catalog.base_cost) loop
    required_amount:=ceil(item.value::numeric * power(1.45,current_level));
    insert into public.yamarealms_resource_ledger(user_id,resource_key,amount,reason) values(auth.uid(),item.key,-required_amount,'building');
  end loop;
  insert into public.yamarealms_realm_buildings(realm_id,building_key,level) values(realm.id,p_building_key,1)
  on conflict(realm_id,building_key) do update set level=public.yamarealms_realm_buildings.level+1, upgraded_at=now()
  returning * into result;
  return result;
end; $function$;
CREATE OR REPLACE FUNCTION public.yamaview_delete_device(p_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_owner uuid := auth.uid();
begin
  perform private.yama_require_project('yamaview',true);
  if v_owner is null then
    raise exception 'sign_in_required' using errcode = '42501';
  end if;
  delete from public.yamaview_devices
  where id = p_id and owner_id = v_owner;
  return found;
end;
$function$;
CREATE OR REPLACE FUNCTION public.yamaview_list_devices()
 RETURNS TABLE(id uuid, alias text, visibility text, created_at timestamp with time zone, updated_at timestamp with time zone)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select d.id, d.alias, d.visibility, d.created_at, d.updated_at
  from public.yamaview_devices d
  where private.yama_project_allowed('yamaview',false) and d.owner_id = (select auth.uid())
  order by d.updated_at desc;
$function$;
CREATE OR REPLACE FUNCTION public.yamaview_my_device(p_rustdesk_id text)
 RETURNS TABLE(id uuid, alias text, visibility text, created_at timestamp with time zone, updated_at timestamp with time zone)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select d.id, d.alias, d.visibility, d.created_at, d.updated_at
  from public.yamaview_devices d
  where private.yama_project_allowed('yamaview',false) and d.owner_id = (select auth.uid())
    and d.rustdesk_id = replace(coalesce(p_rustdesk_id, ''), ' ', '')
  limit 1;
$function$;
CREATE OR REPLACE FUNCTION public.yamaview_register_device(p_alias text, p_rustdesk_id text, p_visibility text DEFAULT 'portal'::text)
 RETURNS TABLE(id uuid, alias text, visibility text, created_at timestamp with time zone, updated_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_owner uuid := auth.uid();
  v_alias text := btrim(p_alias);
  v_device text := replace(coalesce(p_rustdesk_id, ''), ' ', '');
  v_visibility text := case when p_visibility = 'private' then 'private' else 'portal' end;
begin
  perform private.yama_require_project('yamaview',true);
  if v_owner is null then
    raise exception 'sign_in_required' using errcode = '42501';
  end if;
  if v_alias !~ '^[A-Za-z][A-Za-z0-9-]{2,31}$' then
    raise exception 'invalid_alias' using errcode = '22023';
  end if;
  if v_device !~ '^[0-9]{6,16}$' then
    raise exception 'invalid_device_id' using errcode = '22023';
  end if;

  insert into public.yamaview_devices (owner_id, alias, rustdesk_id, visibility, updated_at)
  values (v_owner, v_alias, v_device, v_visibility, now())
  on conflict (owner_id, rustdesk_id) do update
    set alias = excluded.alias,
        visibility = excluded.visibility,
        updated_at = now()
  returning yamaview_devices.id,
            yamaview_devices.alias,
            yamaview_devices.visibility,
            yamaview_devices.created_at,
            yamaview_devices.updated_at
  into id, alias, visibility, created_at, updated_at;
  return next;
exception
  when unique_violation then
    raise exception 'alias_taken' using errcode = '23505';
end;
$function$;
CREATE OR REPLACE FUNCTION public.yamaview_resolve_device(p_alias text)
 RETURNS TABLE(alias text, rustdesk_id text)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_alias text := btrim(p_alias);
begin
  perform private.yama_require_project('yamaview',true);
  if auth.uid() is null then
    raise exception 'sign_in_required' using errcode = '42501';
  end if;
  if v_alias !~ '^[A-Za-z][A-Za-z0-9-]{2,31}$' then
    raise exception 'invalid_alias' using errcode = '22023';
  end if;
  return query
    select d.alias, d.rustdesk_id
    from public.yamaview_devices d
    where d.alias_key = lower(v_alias)
      and d.visibility = 'portal'
    limit 1;
end;
$function$;
-- Only scopes audited above are activated; all current users retain default access.
update public.yama_projects set integration_state='enforced',enforcement_scope='Komunitní chat a fórum Portalu; společný účet a správa zůstávají dostupné' where project_key='yamaportal';
update public.yama_projects set integration_state='enforced',enforcement_scope='Herní tabulky a 7 herních RPC' where project_key='yamarealms';
update public.yama_projects set integration_state='enforced',enforcement_scope='Cloudový registr a vyhledávání zařízení; přímé RustDesk spojení mimo tento rozsah' where project_key='yamaview';
commit;
