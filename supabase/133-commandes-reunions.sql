-- MAJ133 : commentaires de lignes et journées « En réunion ».
-- À examiner puis exécuter entièrement avant les fichiers du site.
-- Les moteurs existants sont appelés ; aucune commande ni journée n'est réécrite à l'installation.
begin;
do $$begin
 if to_regprocedure('workshop_private.actor129(boolean)')is null
 or to_regprocedure('public.workshop_save_order(uuid,integer,jsonb,text)')is null
 or not exists(select 1 from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public'and p.proname='workshop_import_planning'and p.proargnames @>array['p_rows','p_targets','p_replace']::text[])
 or to_regprocedure('public.workshop_save_schedule125(text,date,text,jsonb,jsonb)')is null then
 raise exception 'Installe les mises à jour précédentes avant MAJ133.';end if;
end $$;

create or replace function public.workshop_save_order133(p_id uuid,p_version integer,p_items jsonb,p_notes text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;prior jsonb;result jsonb;clean jsonb;line jsonb;old_line jsonb;input_line jsonb;note text;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('orders');
 if jsonb_typeof(p_items)is distinct from'array'or jsonb_array_length(p_items)>100 or octet_length(p_items::text)>250000 then raise exception 'Liste invalide (100 articles maximum).';end if;
 for line in select value from jsonb_array_elements(p_items)loop
  if jsonb_typeof(line)is distinct from'object'then raise exception 'Article invalide.';end if;
  if line?'comment'and line->'comment'<>'null'::jsonb then
   if jsonb_typeof(line->'comment')is distinct from'string'or length(line->>'comment')>500 then raise exception 'Commentaire limité à 500 caractères par article.';end if;
   if nullif(line->>'id','')is null then raise exception 'Identifiant d’article requis pour son commentaire.';end if;
  end if;
 end loop;
 -- Même ordre de verrouillage que le moteur de commande. Une seule transaction/version.
 perform pg_advisory_xact_lock(hashtextextended('order:'||p_id::text,0));
 select items into prior from public.workshop_order_requests where id=p_id for update;
 -- Conserve les contrôles de version, rôle, verrouillage, rupture, catalogue et lignes masquées.
 result:=public.workshop_save_order(p_id,p_version,p_items,p_notes);
 clean:='[]'::jsonb;
 for line in select i from public.workshop_order_requests o cross join lateral jsonb_array_elements(o.items)i where o.id=p_id loop
  select i into input_line from jsonb_array_elements(p_items)i where i->>'id'=line->>'id';
  select i into old_line from jsonb_array_elements(coalesce(prior,'[]'))i where i->>'id'=line->>'id';
  -- L'absence du champ conserve la note, notamment lors d'un ajout depuis le catalogue.
  note:=case when input_line?'comment'then nullif(btrim(input_line->>'comment'),'')else nullif(btrim(old_line->>'comment'),'')end;
  clean:=clean||jsonb_build_array((line-'comment')||case when note is null then'{}'::jsonb else jsonb_build_object('comment',note)end);
 end loop;
 update public.workshop_order_requests set items=clean where id=p_id;
 -- Enrichir uniquement les lignes renvoyées par le moteur autorisé : aucune ligne réservée révélée.
 if jsonb_typeof(result->'items')='array'then
  result:=jsonb_set(result,'{items}',(select coalesce(jsonb_agg((i-'comment')||case when saved?'comment'then jsonb_build_object('comment',saved->>'comment')else'{}'::jsonb end order by ord),'[]'::jsonb)
   from jsonb_array_elements(result->'items')with ordinality x(i,ord)
   left join lateral(select c as saved from jsonb_array_elements(clean)c where c->>'id'=i->>'id')s on true));
 end if;
 return result;
end $$;
revoke all on function public.workshop_save_order133(uuid,integer,jsonb,text)from public,anon,authenticated;
grant execute on function public.workshop_save_order133(uuid,integer,jsonb,text)to authenticated;

-- Ajouter un statut sans retirer les valeurs déjà autorisées.
do $$declare c record;begin
 select conname,pg_get_expr(conbin,conrelid)expr into c from pg_constraint
 where conrelid='public.workshop_days'::regclass and conname='workshop_days_presence_check'and contype='c';
 if c.conname is null then raise exception 'Contrainte de statut non reconnue. Arrêt sans modification.';end if;
 if position('''meeting'''in c.expr)=0 then execute format('alter table public.workshop_days drop constraint %I, add constraint %I check((%s) or presence=%L)',c.conname,c.conname,c.expr,'meeting');end if;
end $$;
create or replace function public.workshop_save_schedule133(p_staff_id text,p_date date,p_presence text,p_slots jsonb,p_expected jsonb)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r jsonb;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('plan');
 if p_presence is distinct from'meeting'then return public.workshop_save_schedule125(p_staff_id,p_date,p_presence,p_slots,p_expected);end if;
 if jsonb_typeof(p_slots)is distinct from'array'or jsonb_array_length(p_slots)<>0 then raise exception 'Une journée en réunion ne comporte pas de créneau disponible à l’atelier.';end if;
 -- Les droits et le contrôle de concurrence sont ceux du moteur125.
 r:=public.workshop_save_schedule125(p_staff_id,p_date,'absent',p_slots,p_expected);
 update public.workshop_days set presence='meeting',station=null,geometry=false,confirmed=null where staff_id=p_staff_id and date=p_date;
 if not found then raise exception 'Journée non enregistrée.';end if;
 return r||jsonb_build_object('presence','meeting');
end $$;
revoke all on function public.workshop_save_schedule133(text,date,text,jsonb,jsonb)from public,anon,authenticated;
grant execute on function public.workshop_save_schedule133(text,date,text,jsonb,jsonb)to authenticated;

create or replace function public.workshop_import_planning133(p_rows jsonb,p_targets jsonb,p_replace boolean default false)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r jsonb;part jsonb;line jsonb;normal jsonb;meetings jsonb;saved integer;skipped integer;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('plan');
 if p_replace is null or jsonb_typeof(p_rows)is distinct from'array'or jsonb_array_length(p_rows)>1050 or octet_length(p_rows::text)>1500000 then raise exception 'Planning invalide.';end if;
 if exists(select 1 from jsonb_array_elements(p_rows)i where jsonb_typeof(i)is distinct from'object')then raise exception 'Journée invalide.';end if;
 if exists(select 1 from jsonb_array_elements(p_rows)i group by i->>'staff_id',i->>'date' having count(*)>1)then raise exception 'Une journée est présente plusieurs fois pour la même personne.';end if;
 select coalesce(jsonb_agg(i order by ord),'[]'::jsonb)into normal from jsonb_array_elements(p_rows)with ordinality x(i,ord)where i->>'presence'is distinct from'meeting';
 select coalesce(jsonb_agg(i order by ord),'[]'::jsonb)into meetings from jsonb_array_elements(p_rows)with ordinality x(i,ord)where i->>'presence'='meeting';
 if exists(select 1 from jsonb_array_elements(meetings)i where jsonb_typeof(i->'slots')is distinct from'array'or jsonb_array_length(i->'slots')<>0)then raise exception 'Une journée en réunion ne comporte pas de créneau disponible à l’atelier.';end if;
 -- Ordre de verrouillage du moteur manuel ; les imports concurrents ne peuvent pas changer les décisions saved/skipped.
 lock table public.workshop_staff in share mode;
 lock table public.workshop_days in share row exclusive mode;
 -- Le moteur existant vérifie aussi l'autorisation d'import, les objectifs, ratios, dates et collaborateurs.
 if jsonb_array_length(normal)>0 or jsonb_array_length(meetings)=0 then
 r:=public.workshop_import_planning(p_rows=>normal,p_targets=>p_targets,p_replace=>p_replace);
 if coalesce(r->>'saved','')!~'^[0-9]+$'or coalesce(r->>'skipped','')!~'^[0-9]+$'then raise exception 'Réponse du moteur de planning non reconnue.';end if;
 saved:=(r->>'saved')::integer;skipped:=(r->>'skipped')::integer;
 else saved:=0;skipped:=0;end if;
 for line in select value from jsonb_array_elements(meetings)loop
  part:=public.workshop_import_planning(p_rows=>jsonb_build_array(line||jsonb_build_object('presence','absent')),p_targets=>case when r is null then p_targets else'[]'::jsonb end,p_replace=>p_replace);
  if r is null then r:=part;end if;
  if coalesce(part->>'saved','')!~'^[01]$'or coalesce(part->>'skipped','')!~'^[01]$'or(part->>'saved')::integer+(part->>'skipped')::integer<>1 then raise exception 'Réponse du moteur de planning non reconnue.';end if;
  if(part->>'saved')::integer=1 then
   update public.workshop_days set presence='meeting',slots='[]',station=null,geometry=false,confirmed=null where staff_id=line->>'staff_id'and date=(line->>'date')::date;
   if not found then raise exception 'Journée en réunion non enregistrée.';end if;
  end if;
  saved:=saved+(part->>'saved')::integer;skipped:=skipped+(part->>'skipped')::integer;
 end loop;
 return r||jsonb_build_object('saved',saved,'skipped',skipped);
end $$;
revoke all on function public.workshop_import_planning133(jsonb,jsonb,boolean)from public,anon,authenticated;
grant execute on function public.workshop_import_planning133(jsonb,jsonb,boolean)to authenticated;
notify pgrst,'reload schema';
commit;
