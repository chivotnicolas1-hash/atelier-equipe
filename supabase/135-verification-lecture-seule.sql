begin read only;
with signatures(s)as(values
 ('public.workshop_poll_create_text135(text,text,boolean,text)'),
 ('public.workshop_poll_list135()'),('public.workshop_poll_get135(uuid)'),
 ('public.workshop_poll_text_vote135(uuid,text,boolean,boolean,integer)'),
 ('public.workshop_poll_text_required135(uuid,boolean,text,integer)'),
 ('public.workshop_poll_text_response135(uuid,integer,text,boolean,boolean)'),
 ('public.workshop_required_buttons135()')
)
select jsonb_build_object(
 'fonctions_installees',(select bool_and(to_regprocedure(s)is not null)from signatures),
 'fonctions_sans_acces_anonyme',(select bool_and(coalesce(not has_function_privilege('anon',to_regprocedure(s),'execute'),false))from signatures),
 'fonctions_accessibles_connecte',(select bool_and(coalesce(has_function_privilege('authenticated',to_regprocedure(s),'execute'),false))from signatures),
 'tables_privees_rls',(select count(*)=2 and bool_and(c.relrowsecurity)from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='workshop_private'and c.relname in('poll_text135','poll_text_answers135')),
 'tables_privees_non_client',(select bool_and(not has_table_privilege('authenticated',c.oid,'select')and not has_table_privilege('authenticated',c.oid,'insert')and not has_table_privilege('authenticated',c.oid,'update')and not has_table_privilege('authenticated',c.oid,'delete'))from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='workshop_private'and c.relname in('poll_text135','poll_text_answers135')),
 'protection_lecteurs_historiques',exists(select 1 from pg_trigger where tgrelid=to_regclass('public.workshop_polls')and tgname='workshop_poll_text_guard135'and tgenabled<>'D')
)as verification135;
commit;
