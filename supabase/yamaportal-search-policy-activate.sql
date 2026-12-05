begin;
update public.yama_projects set integration_state='enforced',enforcement_scope='Cloudová synchronizace původních účtů YamaSearch; přenos podepsaných pravidel každé 2 minuty, při nedostupnosti po 15 minutách cloud blokován. Lokální prohlížení zůstává dostupné.' where project_key='yamasearch';
commit;
