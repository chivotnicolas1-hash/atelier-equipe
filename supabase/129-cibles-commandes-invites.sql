-- MAJ129. À exécuter après les mises à jour précédentes, avant les nouveaux fichiers.
-- Aucune modification de commande, signalement, horaire ou congé historique.
begin;
do $$begin
 if to_regclass('workshop_private.accounts100')is null
 or to_regclass('public.workshop_guest_settings')is null
 or to_regprocedure('workshop_private.order_view90(jsonb,boolean)')is null
 or to_regprocedure('public.workshop_screen_read126(text,date)')is null then
  raise exception 'Installe les mises à jour précédentes (comptes100, consommables90 et écran126) avant MAJ129.';
 end if;
end $$;

create or replace function workshop_private.actor129(p_write boolean default false)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;begin
 a:=workshop_private.actor_before30();
 if not exists(select 1 from public.workshop_staff s join workshop_private.accounts100 m on m.staff_id=s.id and m.user_id=auth.uid()
 join auth.users u on u.id=m.user_id where s.id=a->>'self'and s.active and not coalesce(s.suspended,false)
 and(u.banned_until is null or u.banned_until<=now()))then raise exception 'Compte suspendu ou accès indisponible.'using errcode='42501';end if;
 if p_write and a->>'role'='guest'then raise exception 'Compte invité : consultation uniquement.'using errcode='42501';end if;
 return a;
end $$;
revoke all on function workshop_private.actor129(boolean)from public,anon,authenticated;

create table if not exists workshop_private.target_icons129(
 category text primary key check(length(category)between 1 and 100),
 icon text not null check(icon in('brake','battery','geometry','clim','oil','radiator','syringe','windshield','droplet','wrench','target')),
 updated_at timestamptz not null default now()
);
alter table workshop_private.target_icons129 enable row level security;
revoke all on workshop_private.target_icons129 from public,anon,authenticated;
create or replace function public.workshop_target_icons129()
returns jsonb language plpgsql security definer set search_path='' as $$begin
 perform workshop_private.actor129();
 return(select coalesce(jsonb_object_agg(category,icon),'{}'::jsonb)from workshop_private.target_icons129);
end $$;
revoke all on function public.workshop_target_icons129()from public,anon,authenticated;
grant execute on function public.workshop_target_icons129()to authenticated;

create or replace function public.workshop_target_create129(p_id uuid,p_name text,p_goal integer,p_date date,p_icon text default 'auto')
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;begin
 a:=workshop_private.actor129(true);if not coalesce((a->>'admin')::boolean,false)then raise exception 'Réservé à l’administrateur.' using errcode='42501';end if;
 if p_icon is null or p_icon not in('auto','brake','battery','geometry','clim','oil','radiator','syringe','windshield','droplet','wrench','target')then raise exception 'Pictogramme inconnu.';end if;
 perform pg_advisory_xact_lock(hashtextextended('target-icons129',0));
 perform public.workshop_target_create86(p_id,p_name,p_goal,p_date);
 if p_icon='auto'then delete from workshop_private.target_icons129 where category='custom:'||p_id::text;
 else insert into workshop_private.target_icons129(category,icon)values('custom:'||p_id::text,p_icon)
 on conflict(category)do update set icon=excluded.icon,updated_at=now();end if;
 return public.workshop_target_icons129();
end $$;
revoke all on function public.workshop_target_create129(uuid,text,integer,date,text)from public,anon,authenticated;
grant execute on function public.workshop_target_create129(uuid,text,integer,date,text)to authenticated;

create or replace function public.workshop_targets_save129(p_date date,p_targets jsonb,p_expected jsonb,p_icons jsonb,p_expected_icons jsonb)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;k text;v jsonb;current_icon text;begin
 a:=workshop_private.actor129(true);if not(coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false))then raise exception 'Pictogrammes réservés à l’administration et à la modération.'using errcode='42501';end if;
 if jsonb_typeof(p_icons)is distinct from'object'or jsonb_typeof(p_expected_icons)is distinct from'object'or octet_length(p_icons::text)>30000 then raise exception 'Pictogrammes invalides.';end if;
 perform pg_advisory_xact_lock(hashtextextended('target-icons129',0));
 for k,v in select * from jsonb_each(p_icons)loop
  if not(p_targets?k)or length(k)not between 1 and 100 or jsonb_typeof(v)is distinct from'string'or(v#>>'{}')not in('auto','brake','battery','geometry','clim','oil','radiator','syringe','windshield','droplet','wrench','target')then raise exception 'Cible ou pictogramme invalide.';end if;
  select icon into current_icon from workshop_private.target_icons129 where category=k;
  if coalesce(current_icon,'auto')is distinct from coalesce(p_expected_icons->>k,'auto')and coalesce(current_icon,'auto')is distinct from(v#>>'{}')then raise exception 'Un pictogramme a changé entre-temps. Ferme puis rouvre les cibles.';end if;
 end loop;
 -- Le moteur existant conserve ses contrôles de date, quantités, droits et concurrence.
 perform public.workshop_targets_save86(p_date,p_targets,p_expected);
 for k,v in select * from jsonb_each(p_icons)loop
  if v#>>'{}'='auto'then delete from workshop_private.target_icons129 where category=k;
  else insert into workshop_private.target_icons129(category,icon)values(k,v#>>'{}')on conflict(category)do update set icon=excluded.icon,updated_at=now();end if;
 end loop;
 return public.workshop_target_icons129();
end $$;
revoke all on function public.workshop_targets_save129(date,jsonb,jsonb,jsonb,jsonb)from public,anon,authenticated;
grant execute on function public.workshop_targets_save129(date,jsonb,jsonb,jsonb,jsonb)to authenticated;

create or replace function public.workshop_screen_read129(p_token text,p_date date default null)
returns jsonb language plpgsql security definer set search_path='' as $$
declare r jsonb;begin
 -- Le lecteur126 vérifie le jeton du PC, la date et les rubriques avant toute lecture.
 r:=public.workshop_screen_read126(p_token,p_date);
 if r is null or r?'unavailable'then return r;end if;
 return r||jsonb_build_object('target_icons129',(select coalesce(jsonb_object_agg(category,icon),'{}'::jsonb)from workshop_private.target_icons129));
end $$;
revoke all on function public.workshop_screen_read129(text,date)from public,anon,authenticated;
grant execute on function public.workshop_screen_read129(text,date)to anon,authenticated;

create or replace function workshop_private.order_key129(p_label text)
returns text language sql immutable set search_path='' as $$
 select upper(btrim(regexp_replace(regexp_replace(coalesce(p_label,''),'[[:space:]]*[—–-][[:space:]]*livraison en cuve de[[:space:]]+[0-9]+([.,][0-9]+)?[[:space:]]*[lL][[:space:]]*$','','i'),'[[:space:]]+',' ','g')))
$$;
revoke all on function workshop_private.order_key129(text)from public,anon,authenticated;
create or replace function public.workshop_order_duplicates129(p_order uuid,p_items jsonb)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;week_after date;manager boolean;result jsonb;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('orders');manager:=coalesce((a->>'manager')::boolean,false)or coalesce((a->>'admin')::boolean,false);
 if jsonb_typeof(p_items)is distinct from'array'or jsonb_array_length(p_items)>100 or octet_length(p_items::text)>60000 then raise exception 'Articles invalides.';end if;
 if exists(select 1 from jsonb_array_elements(p_items)i where jsonb_typeof(i)is distinct from'object'or coalesce(length(i->>'label'),0)not between 1 and 200)then raise exception 'Désignation invalide.';end if;
 select week_start+7 into week_after from public.workshop_order_requests where id=p_order and deleted_at is null;
 if not found or week_after is null then raise exception 'Semaine de commande indisponible. Rouvre la liste.';end if;
 -- order_view90 applique les restrictions de produits du moteur existant.
 select coalesce(jsonb_agg(x),'[]'::jsonb)into result from(
  select distinct jsonb_build_object('label',i->>'label','quantity',i->'quantity','week_start',o.week_start,
   'week_number',extract(week from o.week_start),'week_year',extract(isoyear from o.week_start),'status',o.status)as x
  from public.workshop_order_requests o
  cross join lateral jsonb_array_elements(workshop_private.order_view90(to_jsonb(o),manager)->'items')i
  where o.week_start=week_after and o.deleted_at is null and not coalesce((i->>'out_of_stock')::boolean,false)
  and exists(select 1 from jsonb_array_elements(p_items)c where
   (nullif(c->>'id','')is not null and c->>'id'=i->>'id')or workshop_private.order_key129(c->>'label')=workshop_private.order_key129(i->>'label'))
 )matches;
 return result;
end $$;
revoke all on function public.workshop_order_duplicates129(uuid,jsonb)from public,anon,authenticated;
grant execute on function public.workshop_order_duplicates129(uuid,jsonb)to authenticated;

create or replace function public.workshop_guest_report_select129(p_id uuid)
returns void language plpgsql security definer set search_path='' as $$
declare a jsonb;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('reports');
 if not coalesce((a->>'admin')::boolean,false)then raise exception 'Réservé à l’administrateur.'using errcode='42501';end if;
 if p_id is not null and not exists(select 1 from public.workshop_reports r join workshop_private.accounts100 m on m.user_id=r.author_id and m.is_admin
  where r.id=p_id and to_jsonb(r)->>'deleted_at'is null)then raise exception 'Choisis un signalement créé par un administrateur.';end if;
 insert into public.workshop_guest_settings(id,report_id)values(1,p_id)on conflict(id)do update set report_id=excluded.report_id;
end $$;
revoke all on function public.workshop_guest_report_select129(uuid)from public,anon,authenticated;
grant execute on function public.workshop_guest_report_select129(uuid)to authenticated;

create or replace function public.workshop_guest_reports129(p_id uuid default null,p_search text default '')
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r public.workshop_reports%rowtype;q text;item jsonb;begin
 a:=workshop_private.actor129();perform workshop_private.assert_section('reports');
 if coalesce(a->>'role','')<>'guest'then raise exception 'Lecteur réservé à la démonstration.'using errcode='42501';end if;
 if p_search is null or length(p_search)>30 then raise exception 'Recherche limitée à 30 caractères.';end if;
 q:=regexp_replace(upper(p_search),'[^A-Z0-9]','','g');
 select r0.*into r from public.workshop_reports r0 join public.workshop_guest_settings g on g.id=1 and g.report_id=r0.id
 where (p_id is null or r0.id=p_id)and to_jsonb(r0)->>'deleted_at'is null
 and strpos(regexp_replace(upper(r0.registration),'[^A-Z0-9]','','g'),q)>0;
 if not found then
  if p_id is not null then raise exception 'Ce signalement n’est pas celui autorisé pour la démonstration.'using errcode='42501';end if;
  return jsonb_build_object('total',0,'items','[]'::jsonb);
 end if;
 item:=jsonb_build_object('id',r.id,'registration',r.registration,'author_name',r.author_name,'notes',r.notes,'created_at',r.created_at,
  'photo_count',(select count(*)from public.workshop_report_photos where report_id=r.id),
  'before_intervention',r.before_intervention,'client_notified',r.client_notified,'author_job',r.author_job,
  'author_signature',r.author_signature,'signed_at',r.signed_at,'guest_example',true,'can_edit',false,'can_delete',false,'can_share_guest',false);
 if p_id is not null then return item||jsonb_build_object('photos',(select coalesce(jsonb_agg(photo order by position),'[]'::jsonb)from public.workshop_report_photos where report_id=r.id));end if;
 return jsonb_build_object('total',1,'items',jsonb_build_array(item));
end $$;
revoke all on function public.workshop_guest_reports129(uuid,text)from public,anon,authenticated;
grant execute on function public.workshop_guest_reports129(uuid,text)to authenticated;

-- Ferme les anciennes entrées de récupération par code. Invalidate117 reste
-- disponible pour la réinitialisation par l’administrateur (workshop-accounts).
do $$declare f record;begin
 for f in select p.oid::regprocedure as signature from pg_proc p join pg_namespace n on n.oid=p.pronamespace
 where n.nspname='public'and p.proname in('workshop_recovery_status117','workshop_recovery_budget117','workshop_recovery_save117','workshop_recovery_claim117','workshop_recovery_release117','workshop_recovery_notice117')loop
  execute format('revoke all on function %s from public,anon,authenticated,service_role',f.signature);
 end loop;
end $$;
notify pgrst,'reload schema';
commit;
