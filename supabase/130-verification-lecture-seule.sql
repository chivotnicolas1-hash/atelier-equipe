begin read only;
select jsonb_build_object(
 'heure_paris',now()at time zone'Europe/Paris',
 'correctif_cibles_installe',strpos(pg_get_functiondef('public.workshop_save_service_targets(date,jsonb,jsonb)'::regprocedure),'-- MAJ130_NULL_TARGETS')>0,
 'definition_origine_sauvegardee',exists(select 1 from workshop_private.function_backup130 where signature='public.workshop_save_service_targets(date,jsonb,jsonb)'),
 'filtre_commandes_validees',strpos(pg_get_functiondef('public.workshop_order_duplicates129(uuid,jsonb)'::regprocedure),'o.status=''validated''')>0,
 'filtre_sur_date_validation',strpos(pg_get_functiondef('public.workshop_order_duplicates129(uuid,jsonb)'::regprocedure),'o.validated_at>=period_start')>0,
 'semaine_verifiee_du',date_trunc('week',now()at time zone'Europe/Paris')::date-7,
 'semaine_verifiee_au',date_trunc('week',now()at time zone'Europe/Paris')::date-1,
 'controle_commande_non_anonyme',not has_function_privilege('anon','public.workshop_order_duplicates129(uuid,jsonb)','execute')
)as verification130;
commit;
