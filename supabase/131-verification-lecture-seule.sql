begin read only;
select jsonb_build_object(
 'lecture_taches',to_regprocedure('public.workshop_common131()')is not null,
 'validation_tache',to_regprocedure('public.workshop_common_complete131(uuid,boolean,integer,integer)')is not null,
 'validation_sous_action',to_regprocedure('public.workshop_common_step131(uuid,text,boolean,integer,integer)')is not null,
 'validation_non_anonyme',not has_function_privilege('anon','public.workshop_common_complete131(uuid,boolean,integer,integer)','execute'),
 'moteur_prive_non_client',not has_function_privilege('authenticated','workshop_private.common_update131(uuid,boolean,integer,integer,text)','execute'),
 'lecture_messages',to_regprocedure('public.workshop_scheduled131()')is not null,
 'suppression_historique',to_regprocedure('public.workshop_scheduled_hide131(uuid)')is not null,
 'suppression_non_anonyme',not has_function_privilege('anon','public.workshop_scheduled_hide131(uuid)','execute'),
 'rls_historique',(select relrowsecurity from pg_class where oid=to_regclass('workshop_private.scheduled_hidden131')),
 'historique_sans_lecture_directe',not has_table_privilege('authenticated','workshop_private.scheduled_hidden131','select')
)as verification131;
commit;
