create extension if not exists pg_cron;

create or replace function public.yama_donation_record_movement(
  p_movement_id text,
  p_variable_symbol text,
  p_amount_kc numeric,
  p_currency text,
  p_occurred_at timestamptz
) returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  d public.yama_donations%rowtype;
  movement public.yama_fio_movements%rowtype;
  inserted_id text;
begin
  insert into public.yama_fio_movements(movement_id, variable_symbol, amount_kc, currency, occurred_at)
  values (p_movement_id, p_variable_symbol, p_amount_kc, upper(p_currency), p_occurred_at)
  on conflict (movement_id) do nothing
  returning movement_id into inserted_id;

  if inserted_id is null then
    select * into movement
      from public.yama_fio_movements
     where movement_id = p_movement_id
     for update;
    if not found or movement.match_state = 'matched' then return 'duplicate'; end if;

    -- An unmatched movement may become matchable after its QR donation is created.
    p_variable_symbol := movement.variable_symbol;
    p_amount_kc := movement.amount_kc;
    p_currency := movement.currency;
    p_occurred_at := movement.occurred_at;
    inserted_id := movement.movement_id;
  end if;

  if upper(p_currency) <> 'CZK' or p_variable_symbol !~ '^[0-9]{10}$' then
    return 'unmatched';
  end if;

  select * into d from public.yama_donations
   where variable_symbol = p_variable_symbol
     and amount_kc = p_amount_kc
     and status = 'pending'
   for update;

  if not found then return 'unmatched'; end if;

  update public.yama_donations
     set status = 'paid', paid_at = p_occurred_at, fio_movement_id = p_movement_id
   where id = d.id and status = 'pending';

  if not found then return 'unmatched'; end if;

  update public.yama_fio_movements
     set donation_id = d.id, match_state = 'matched'
   where movement_id = p_movement_id and match_state = 'unmatched';

  if d.user_id is not null then
    insert into public.account_messages (recipient_user_id, title, body, kind, created_by)
    values (d.user_id, 'Děkujeme za podporu Yama',
      'Fio banka potvrdila tvůj dobrovolný příspěvek ' || d.amount_kc::text || ' Kč. Děkujeme, že pomáháš s vývojem aplikací, provozem serverů a rozšiřováním Yama ekosystému.',
      'info', null);
  end if;
  return 'matched';
end;
$$;
revoke all on function public.yama_donation_record_movement(text,text,numeric,text,timestamptz) from public, anon, authenticated;
grant execute on function public.yama_donation_record_movement(text,text,numeric,text,timestamptz) to service_role;

create or replace function public.yama_donation_enqueue_fio_sync()
returns void
language plpgsql
security definer
set search_path = public, net, vault, pg_temp
as $$
declare
  scheduler_secret text;
begin
  select decrypted_secret into scheduler_secret
    from vault.decrypted_secrets
   where name = 'yama_donation_cron_secret';

  if scheduler_secret is null or length(scheduler_secret) < 48 then
    raise exception 'Yama donation scheduler secret is not configured';
  end if;

  perform net.http_post(
    url := 'https://bxjvmjdppmqgbxfcowpf.supabase.co/functions/v1/yama-donations',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-yama-donation-cron', scheduler_secret
    ),
    body := jsonb_build_object('action', 'cron-sync'),
    timeout_milliseconds := 20000
  );
end;
$$;
revoke all on function public.yama_donation_enqueue_fio_sync() from public, anon, authenticated;
grant execute on function public.yama_donation_enqueue_fio_sync() to postgres;

do $$
declare existing_job record;
begin
  for existing_job in select jobid from cron.job where jobname = 'yama-donation-fio-sync-5m' loop
    perform cron.unschedule(existing_job.jobid);
  end loop;
  perform cron.schedule(
    'yama-donation-fio-sync-5m',
    '*/5 * * * *',
    'select public.yama_donation_enqueue_fio_sync();'
  );
end;
$$;
