-- Additive audit for verified operator-led identity migrations.
-- No public function grants a client the ability to assign external identities.
begin;
create table private.yama_identity_migration_audit (
  id uuid primary key default gen_random_uuid(),
  project_key text not null,
  external_subject text not null,
  central_user_id uuid not null,
  actor_user_id uuid not null,
  evidence_method text not null check (evidence_method in ('verified_google_subject')),
  reason text not null check (length(btrim(reason)) between 2 and 500),
  created_at timestamptz not null default now(),
  unique(project_key,external_subject,central_user_id)
);
alter table private.yama_identity_migration_audit enable row level security;
revoke all on table private.yama_identity_migration_audit from public,anon,authenticated,service_role;
commit;
