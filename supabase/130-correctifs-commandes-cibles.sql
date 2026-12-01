-- MAJ130. Correctifs sur MAJ129 ; aucune donnée métier historique modifiée.
begin;
do $$begin
 if to_regprocedure('workshop_private.actor129(boolean)')is null
 or to_regprocedure('workshop_private.order_view90(jsonb,boolean)')is null
 or to_regprocedure('public.workshop_save_service_targets(date,jsonb,jsonb)')is null then
 raise exception 'Installe les mises à jour précédentes, dont MAJ129, avant ce correctif.';end if;
end $$;

-- Conserver la définition présente avant la correction. Aucun accès client.
create table if not exists workshop_private.function_backup130(signature text primary key,definition text not null,saved_at timestamptz not null default now());
alter table workshop_private.function_backup130 enable row level security;
revoke all on workshop_private.function_backup130 from public,anon,authenticated;
do $$declare d text;patched text;pattern text:='if[[:space:]]+current_targets[[:space:]]+is[[:space:]]+distinct[[:space:]]+from[[:space:]]+p_expected[[:space:]]+then';begin
 d:=pg_get_functiondef('public.workshop_save_service_targets(date,jsonb,jsonb)'::regprocedure);
 if strpos(d,'-- MAJ130_NULL_TARGETS')>0 then return;end if;
 if(select count(*)from regexp_matches(d,pattern,'gi'))<>1 then raise exception 'Le contrôle de version des cibles a une autre forme. Aucune fonction n’a été remplacée : fournir sa définition pour adapter le correctif.';end if;
 insert into workshop_private.function_backup130(signature,definition)values('public.workshop_save_service_targets(date,jsonb,jsonb)',d)on conflict(signature)do nothing;
 -- SQL NULL et JSON null désignent tous deux l’absence de cible, jamais une ligne à zéro.
 patched:=regexp_replace(d,pattern,E'-- MAJ130_NULL_TARGETS\n if nullif(current_targets, ''null''::jsonb) is distinct from nullif(p_expected, ''null''::jsonb) then','i');
 execute patched;
end $$;

create or replace function public.workshop_order_duplicates129(p_order uuid,p_items jsonb)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;period_start date;period_end date;manager boolean;result jsonb;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('orders');manager:=coalesce((a->>'manager')::boolean,false)or coalesce((a->>'admin')::boolean,false);
 if jsonb_typeof(p_items)is distinct from'array'or jsonb_array_length(p_items)>100 or octet_length(p_items::text)>60000 then raise exception 'Articles invalides.';end if;
 if exists(select 1 from jsonb_array_elements(p_items)i where jsonb_typeof(i)is distinct from'object'or coalesce(length(i->>'label'),0)not between 1 and 200)then raise exception 'Désignation invalide.';end if;
 if not exists(select 1 from public.workshop_order_requests where id=p_order and deleted_at is null)then raise exception 'Commande indisponible. Rouvre la liste.';end if;
 period_end:=date_trunc('week',now()at time zone'Europe/Paris')::date;
 period_start:=period_end-7;
 select coalesce(jsonb_agg(x),'[]'::jsonb)into result from(
  select distinct jsonb_build_object('order_id',o.id,'label',i->>'label','quantity',i->'quantity','week_start',o.week_start,
   'week_number',extract(week from o.week_start),'week_year',extract(isoyear from o.week_start),'status',o.status,
   'validated_at',o.validated_at,'period_start',period_start,'period_end',period_end-1,'legacy_date',o.validated_at is null)as x
  from public.workshop_order_requests o
  cross join lateral jsonb_array_elements(workshop_private.order_view90(to_jsonb(o),manager)->'items')i
  where o.id<>p_order and o.status='validated'and o.deleted_at is null
  and case when o.validated_at is not null then
    o.validated_at>=period_start::timestamp at time zone'Europe/Paris'and o.validated_at<period_end::timestamp at time zone'Europe/Paris'
   else coalesce(o.week_start,(o.created_at at time zone'Europe/Paris')::date)>=period_start and coalesce(o.week_start,(o.created_at at time zone'Europe/Paris')::date)<period_end end
  and not coalesce((i->>'out_of_stock')::boolean,false)
  and exists(select 1 from jsonb_array_elements(p_items)c where
   (nullif(c->>'id','')is not null and c->>'id'=i->>'id')or workshop_private.order_key129(c->>'label')=workshop_private.order_key129(i->>'label'))
 )matches;
 return result;
end $$;
revoke all on function public.workshop_order_duplicates129(uuid,jsonb)from public,anon,authenticated;
grant execute on function public.workshop_order_duplicates129(uuid,jsonb)to authenticated;
notify pgrst,'reload schema';
commit;
