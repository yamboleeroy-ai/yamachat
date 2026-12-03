-- Synthetic PostgreSQL CI only; never use real signing keys or real users.
create schema extensions;
create extension pgcrypto with schema extensions;
create schema vault;
create table vault.decrypted_secrets(name text primary key,decrypted_secret text);
insert into vault.decrypted_secrets values ('yama_search_link_signing_v1',repeat('ab',32));
