-- Diagnostic sans écriture ni donnée de compte affichée.
begin read only;
select jsonb_build_object(
 'bibliotheque_pictogrammes',to_regclass('workshop_private.target_icons129')is not null,
 'rls_pictogrammes',(select relrowsecurity from pg_class where oid=to_regclass('workshop_private.target_icons129')),
 'pictogrammes_sans_lecture_anonyme',not has_function_privilege('anon','public.workshop_target_icons129()','execute'),
 'pictogrammes_connectes',has_function_privilege('authenticated','public.workshop_target_icons129()','execute'),
 'controle_doublons',to_regprocedure('public.workshop_order_duplicates129(uuid,jsonb)')is not null,
 'selection_signalement_admin',to_regprocedure('public.workshop_guest_report_select129(uuid)')is not null,
 'lecteur_invite',to_regprocedure('public.workshop_guest_reports129(uuid,text)')is not null,
 'lecteur_invite_sans_acces_anonyme',not has_function_privilege('anon','public.workshop_guest_reports129(uuid,text)','execute'),
 'lecteur_ecran_avec_controle_jeton',to_regprocedure('public.workshop_screen_read129(text,date)')is not null,
 'recuperation_code_fermee',not exists(select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace
  where n.nspname='public'and p.proname in('workshop_recovery_status117','workshop_recovery_budget117','workshop_recovery_save117','workshop_recovery_claim117','workshop_recovery_release117','workshop_recovery_notice117')
  and(has_function_privilege('anon',p.oid,'execute')or has_function_privilege('authenticated',p.oid,'execute')or has_function_privilege('service_role',p.oid,'execute'))),
 'demande_mot_de_passe_conservee',to_regprocedure('public.workshop_request_password100(text)')is not null,
 'reinitialisation_admin_conservee',case when to_regprocedure('public.workshop_recovery_invalidate117(uuid)')is not null then has_function_privilege('service_role','public.workshop_recovery_invalidate117(uuid)','execute')else false end
)as verification129;
commit;
