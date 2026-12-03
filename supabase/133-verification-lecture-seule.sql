begin read only;
select jsonb_build_object(
 'commentaires',to_regprocedure('public.workshop_save_order133(uuid,integer,jsonb,text)')is not null,
 'import_reunions',to_regprocedure('public.workshop_import_planning133(jsonb,jsonb,boolean)')is not null,
 'horaires_reunions',to_regprocedure('public.workshop_save_schedule133(text,date,text,jsonb,jsonb)')is not null,
 'statut_reunion',(select position('''meeting'''in pg_get_expr(conbin,conrelid))>0 from pg_constraint where conrelid='public.workshop_days'::regclass and conname='workshop_days_presence_check'),
 'commandes_non_anonymes',not has_function_privilege('anon','public.workshop_save_order133(uuid,integer,jsonb,text)','execute'),
 'import_non_anonyme',not has_function_privilege('anon','public.workshop_import_planning133(jsonb,jsonb,boolean)','execute'),
 'horaires_non_anonymes',not has_function_privilege('anon','public.workshop_save_schedule133(text,date,text,jsonb,jsonb)','execute'),
 'commandes_accessibles_connecte',has_function_privilege('authenticated','public.workshop_save_order133(uuid,integer,jsonb,text)','execute'),
 'import_accessible_connecte',has_function_privilege('authenticated','public.workshop_import_planning133(jsonb,jsonb,boolean)','execute'),
 'horaires_accessibles_connecte',has_function_privilege('authenticated','public.workshop_save_schedule133(text,date,text,jsonb,jsonb)','execute')
)as verification133;
commit;
