-- À utiliser uniquement si le correctif refuse de s’installer ou si le conflit persiste.
-- Lecture seule. Définitions des seules fonctions de cibles, sans données de compte.
begin read only;
select n.nspname as schema,p.proname as fonction,pg_get_function_identity_arguments(p.oid)as arguments,pg_get_functiondef(p.oid)as definition
from pg_proc p join pg_namespace n on n.oid=p.pronamespace
where n.nspname='public'and p.proname in('workshop_service_targets','workshop_save_service_targets','workshop_targets86','workshop_targets_save86')
order by p.proname;
commit;
