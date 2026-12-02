-- Disposable CI PostgreSQL only. Minimal Auth fixture, never production data.
create role anon nologin;
create role authenticated nologin;
create role service_role nologin bypassrls;
create schema auth;
create schema private;
create table auth.users(id uuid primary key,banned_until timestamptz);
create table auth.sessions(id uuid primary key,user_id uuid not null references auth.users(id),aal text,not_after timestamptz);
create table private.platform_admins(user_id uuid references auth.users(id),role text not null,created_at timestamptz default now());
insert into auth.users(id) values ('11111111-1111-4111-8111-111111111111'),('33333333-3333-4333-8333-333333333333');
insert into private.platform_admins(user_id,role) values ('11111111-1111-4111-8111-111111111111','owner');
insert into auth.sessions(id,user_id,aal) values
 ('22222222-2222-4222-8222-222222222222','11111111-1111-4111-8111-111111111111','aal2'),
 ('44444444-4444-4444-8444-444444444444','11111111-1111-4111-8111-111111111111','aal1'),
 ('55555555-5555-4555-8555-555555555555','33333333-3333-4333-8333-333333333333','aal2');
