-- MAJ131. Les tâches existantes sont conservées et restent partagées.
begin;
do $$begin
 if to_regclass('workshop_private.common83')is null or to_regclass('workshop_private.common_assign86')is null
 or to_regclass('workshop_private.scheduled83')is null or to_regprocedure('public.workshop_common86()')is null
 or to_regprocedure('workshop_private.actor129(boolean)')is null then raise exception 'Installe les mises à jour précédentes avant MAJ131.';end if;
end $$;

create table if not exists workshop_private.scheduled_hidden131(
 user_id uuid not null references auth.users(id)on delete cascade,
 message_id uuid not null references workshop_private.scheduled83(id)on delete cascade,
 hidden_at timestamptz not null default now(),primary key(user_id,message_id)
);
alter table workshop_private.scheduled_hidden131 enable row level security;
revoke all on workshop_private.scheduled_hidden131 from public,anon,authenticated;
create or replace function public.workshop_scheduled131()
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r jsonb;begin
 a:=workshop_private.actor129();if a->>'role'='guest'or not(coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false)or coalesce(workshop_private.encadrant86(),false))then raise exception 'Réservé aux encadrants.'using errcode='42501';end if;r:=public.workshop_scheduled83();
 return jsonb_set(r,'{items}',(select coalesce(jsonb_agg(item order by ord),'[]'::jsonb)
 from jsonb_array_elements(r->'items')with ordinality x(item,ord)
 where not exists(select 1 from workshop_private.scheduled_hidden131 h where h.user_id=auth.uid()and h.message_id::text=item->>'id')));
end $$;
revoke all on function public.workshop_scheduled131()from public,anon,authenticated;
grant execute on function public.workshop_scheduled131()to authenticated;
create or replace function public.workshop_scheduled_hide131(p_id uuid)
returns void language plpgsql security definer set search_path='' as $$
declare a jsonb;r workshop_private.scheduled83%rowtype;nid uuid;begin
 a:=workshop_private.actor129(true);if not(coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false)or coalesce(workshop_private.encadrant86(),false))then raise exception 'Réservé aux encadrants.'using errcode='42501';end if;
 -- Le lecteur existant conserve les règles de visibilité des messages entre encadrants.
 perform public.workshop_scheduled83();
 select *into r from workshop_private.scheduled83 where id=p_id and sent_at is not null
 and(author_id=auth.uid()or auth.uid()=any(recipients))for share;
 if not found then raise exception 'Message envoyé introuvable ou inaccessible.'using errcode='42501';end if;
 insert into workshop_private.scheduled_hidden131(user_id,message_id)values(auth.uid(),p_id)on conflict(user_id,message_id)do nothing;
 -- Nettoyer seulement la copie de notification de cet utilisateur. Les autres
 -- destinataires et l’historique d’envoi ne sont pas modifiés.
 for nid in select id from public.workshop_messages where user_id=auth.uid()and event_key='scheduled83:'||p_id::text loop
  perform public.workshop_delete_notification(nid);
 end loop;
end $$;
revoke all on function public.workshop_scheduled_hide131(uuid)from public,anon,authenticated;
grant execute on function public.workshop_scheduled_hide131(uuid)to authenticated;

-- Normalise l’ancienne attribution simple et les attributions multiples existantes.
create or replace function workshop_private.common_assignees131(p_task uuid)
returns text[] language sql stable security definer set search_path='' as $$
 select coalesce((select case when cardinality(staff_ids)>0 then staff_ids when staff_id is not null then array[staff_id]else'{}'::text[]end from workshop_private.common_assign86 where task_id=p_task),'{}'::text[])
$$;
revoke all on function workshop_private.common_assignees131(uuid)from public,anon,authenticated;
create or replace function public.workshop_common131()
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r jsonb;t jsonb;ids text[];rows jsonb:='[]';assigned boolean;privileged boolean;begin
 a:=workshop_private.actor129();
 if a->>'role'='guest'then return jsonb_build_object('guest',true,'can_assign',false,'people','[]'::jsonb,'items','[]'::jsonb,'server_now',clock_timestamp());end if;
 r:=public.workshop_common86();privileged:=coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false)or coalesce(workshop_private.encadrant86(),false);
 for t in select value from jsonb_array_elements(r->'items')loop
  ids:=workshop_private.common_assignees131((t->>'id')::uuid);
  assigned:=cardinality(ids)=0 or(a->>'self')=any(ids);
  rows:=rows||jsonb_build_array(t||jsonb_build_object('mine',assigned and coalesce(a->>'role','')<>'director',
   'assigned_people',(select coalesce(jsonb_agg(jsonb_build_object('id',i,'name',coalesce(st.name,'Ancien collaborateur'))order by st.name,i),'[]'::jsonb)from unnest(ids)i left join public.workshop_staff st on st.id=i),
   'can_tick',coalesce(a->>'role','')not in('guest','director')and(privileged or assigned),
   'done',jsonb_array_length(t->'steps')>0 and not exists(select 1 from jsonb_array_elements(t->'steps')s where not coalesce((s->>'done')::boolean,false))));
 end loop;
 return r||jsonb_build_object('items',rows,'guest',false,'server_now',clock_timestamp());
end $$;
revoke all on function public.workshop_common131()from public,anon,authenticated;
grant execute on function public.workshop_common131()to authenticated;

create or replace function workshop_private.common_update131(p_task uuid,p_done boolean,p_version integer,p_assignment_version integer,p_step text default null)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r workshop_private.common83%rowtype;ids text[];av integer;visible jsonb;next_steps jsonb;begin
 a:=workshop_private.actor129(true);
 if p_done is null or p_version is null or p_assignment_version is null or p_assignment_version<0 then raise exception 'État ou version de tâche invalide.';end if;
 -- Même verrou d’attribution que common_assign94, puis verrou de la tâche.
 perform pg_advisory_xact_lock(hashtextextended('common86:'||p_task,0));
 select *into r from workshop_private.common83 where id=p_task and not deleted for update;
 if not found then raise exception 'Tâche introuvable.';end if;
 select coalesce((select version from workshop_private.common_assign86 where task_id=p_task),0)into av;
 ids:=workshop_private.common_assignees131(p_task);
 if coalesce(a->>'role','')in('guest','director')or not(coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false)or coalesce(workshop_private.encadrant86(),false)or cardinality(ids)=0 or(a->>'self')=any(ids))then
  raise exception 'Seuls les destinataires et les encadrants peuvent terminer cette tâche.'using errcode='42501';end if;
 select t into visible from jsonb_array_elements(public.workshop_common86()->'items')t where t->>'id'=p_task::text;
 if visible is null then raise exception 'Tâche inaccessible.'using errcode='42501';end if;
 if av is distinct from p_assignment_version then raise exception 'Les destinataires ont changé. La liste a été actualisée : vérifie la tâche.';end if;
 if r.version is distinct from p_version then raise exception 'La tâche a changé. La liste a été actualisée : vérifie les actions.';end if;
 if jsonb_typeof(r.steps)is distinct from'array'or jsonb_array_length(r.steps)=0 then raise exception 'Cette tâche ne contient aucune action à valider.';end if;
 if p_step is not null and(select count(*)from jsonb_array_elements(r.steps)s where s->>'id'=p_step)<>1 then raise exception 'Action introuvable ou ambiguë.';end if;
 select jsonb_agg(case when p_step is null or s->>'id'=p_step then jsonb_set(s,'{done}',to_jsonb(p_done),true)else s end order by ord)
 into next_steps from jsonb_array_elements(r.steps)with ordinality x(s,ord);
 if next_steps is distinct from r.steps then update workshop_private.common83 set steps=next_steps,version=version+1 where id=p_task;end if;
 return public.workshop_common131();
end $$;
revoke all on function workshop_private.common_update131(uuid,boolean,integer,integer,text)from public,anon,authenticated;
create or replace function public.workshop_common_complete131(p_task uuid,p_done boolean,p_version integer,p_assignment_version integer)
returns jsonb language sql security definer set search_path='' as $$select workshop_private.common_update131(p_task,p_done,p_version,p_assignment_version,null)$$;
revoke all on function public.workshop_common_complete131(uuid,boolean,integer,integer)from public,anon,authenticated;
grant execute on function public.workshop_common_complete131(uuid,boolean,integer,integer)to authenticated;
create or replace function public.workshop_common_step131(p_task uuid,p_id text,p_done boolean,p_version integer,p_assignment_version integer)
returns jsonb language plpgsql security definer set search_path='' as $$begin
 if p_id is null or length(p_id)not between 1 and 100 then raise exception 'Action invalide.';end if;
 return workshop_private.common_update131(p_task,p_done,p_version,p_assignment_version,p_id);
end $$;
revoke all on function public.workshop_common_step131(uuid,text,boolean,integer,integer)from public,anon,authenticated;
grant execute on function public.workshop_common_step131(uuid,text,boolean,integer,integer)to authenticated;
notify pgrst,'reload schema';
commit;
