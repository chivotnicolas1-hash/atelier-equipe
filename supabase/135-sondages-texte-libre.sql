-- MAJ135 : sondages à réponse libre. Les sondages et votes existants sont conservés.
begin;
do $$begin
 if to_regclass('public.workshop_polls')is null or to_regclass('public.workshop_votes')is null
 or to_regprocedure('workshop_private.actor129(boolean)')is null
 or to_regprocedure('public.workshop_poll_get(uuid)')is null
 or to_regprocedure('public.workshop_required_buttons()')is null then raise exception 'Installe les mises à jour précédentes avant MAJ135.';end if;
end $$;
create table if not exists workshop_private.poll_text135(
 poll_id uuid primary key references public.workshop_polls(id)on delete cascade,
 required boolean not null default false,
 reason text not null default''check(length(reason)<=500),
 version integer not null default 1 check(version>0)
);
create table if not exists workshop_private.poll_text_answers135(
 poll_id uuid not null references workshop_private.poll_text135(poll_id)on delete cascade,
 user_id uuid not null references auth.users(id)on delete cascade,
 response_id uuid not null unique default gen_random_uuid(),
 answer_text text,
 abstain boolean not null,
 prefer_anonymous boolean not null,
 display_name text,
 version integer not null default 1 check(version>0),
 created_at timestamptz not null default now(),updated_at timestamptz not null default now(),
 corrected_name text,corrected_at timestamptz,
 primary key(poll_id,user_id),
 check((abstain and answer_text is null)or(not abstain and answer_text is not null and length(btrim(answer_text))between 1 and 4000)),
 check(not prefer_anonymous or(display_name is null and corrected_name is null and corrected_at is null))
);
alter table workshop_private.poll_text135 enable row level security;
alter table workshop_private.poll_text_answers135 enable row level security;
revoke all on workshop_private.poll_text135,workshop_private.poll_text_answers135 from public,anon,authenticated;

-- Les lecteurs historiques ne doivent jamais rendre nominatif un sondage texte.
-- Leurs votes ne contiennent que la participation, jamais le texte ni le nom.
create or replace function workshop_private.poll_text_guard135()
returns trigger language plpgsql security definer set search_path='' as $$begin
 if not new.anonymous and exists(select 1 from workshop_private.poll_text135 where poll_id=new.id)then
 raise exception 'Le mode technique des sondages à texte libre est protégé. Chaque répondant choisit son anonymat.';end if;
 return new;
end $$;
revoke all on function workshop_private.poll_text_guard135()from public,anon,authenticated;
drop trigger if exists workshop_poll_text_guard135 on public.workshop_polls;
create trigger workshop_poll_text_guard135 before update of anonymous on public.workshop_polls for each row execute function workshop_private.poll_text_guard135();

create or replace function public.workshop_poll_create_text135(p_title text,p_description text,p_required boolean default false,p_reason text default'')
returns uuid language plpgsql security definer set search_path='' as $$
declare a jsonb;pid uuid;why text:=btrim(coalesce(p_reason,''));begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('polls');
 if p_required is null or length(why)>500 then raise exception 'Réglage obligatoire invalide.';end if;
 if p_required and not coalesce((a->>'admin')::boolean,false)then raise exception 'Seul l’administrateur rend un sondage obligatoire.'using errcode='42501';end if;
 if p_required and why=''then why:='Ta réponse à ce sondage est attendue.';end if;
 pid:=public.workshop_poll_create_v52(p_title=>p_title,p_description=>p_description,p_options=>'["Réponse libre","Ne se prononce pas"]'::jsonb,p_multiple=>false,p_anonymous=>true);
 insert into workshop_private.poll_text135(poll_id,required,reason)values(pid,p_required,why);
 return pid;
end $$;
revoke all on function public.workshop_poll_create_text135(text,text,boolean,text)from public,anon,authenticated;
grant execute on function public.workshop_poll_create_text135(text,text,boolean,text)to authenticated;

create or replace function public.workshop_poll_list135()
returns jsonb language plpgsql security definer set search_path='' as $$
declare r jsonb;begin
 perform workshop_private.actor129();
 -- Compatible avec un lecteur historique JSONB ou un ensemble de lignes.
 select coalesce(jsonb_agg(to_jsonb(x)),'[]'::jsonb)into r from public.workshop_poll_list()x;
 if jsonb_array_length(r)=1 and jsonb_typeof(r->0)='array'then r:=r->0;end if;
 return(select coalesce(jsonb_agg(i||jsonb_build_object('response_type',case when t.poll_id is null then'choice'else'text'end,'text_required',coalesce(t.required,false))order by ord),'[]'::jsonb)
 from jsonb_array_elements(r)with ordinality x(i,ord)left join workshop_private.poll_text135 t on t.poll_id::text=i->>'id' where jsonb_typeof(i)='object');
end $$;
revoke all on function public.workshop_poll_list135()from public,anon,authenticated;
grant execute on function public.workshop_poll_list135()to authenticated;

create or replace function public.workshop_poll_get135(p_id uuid)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r jsonb;p public.workshop_polls%rowtype;t workshop_private.poll_text135%rowtype;mine workshop_private.poll_text_answers135%rowtype;manager boolean;visible_results boolean;answers jsonb:='[]';stats jsonb;begin
 a:=workshop_private.actor129();r:=public.workshop_poll_get(p_id);
 select *into t from workshop_private.poll_text135 where poll_id=p_id;
 if not found then return r||jsonb_build_object('response_type','choice');end if;
 select *into p from public.workshop_polls where id=p_id;
 manager:=coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false);
 if coalesce(a->>'role','')not in('guest','director')then select *into mine from workshop_private.poll_text_answers135 where poll_id=p_id and user_id=auth.uid();end if;
 visible_results:=manager or(coalesce(a->>'role','')<>'guest'and p.closed and p.results_published);
 if visible_results then
  select coalesce(jsonb_agg(jsonb_build_object(
   'id',case when manager and not x.prefer_anonymous then x.response_id end,
   'version',case when manager and not x.prefer_anonymous then x.version end,
   'name',case when manager and not x.prefer_anonymous then x.display_name end,
   'anonymous',x.prefer_anonymous or not manager,'abstain',x.abstain,'text',x.answer_text,
   'corrected_name',case when manager and not x.prefer_anonymous then x.corrected_name end,
   'corrected_at',case when manager and not x.prefer_anonymous then x.corrected_at end
  )order by x.response_id),'[]'::jsonb)into answers from workshop_private.poll_text_answers135 x where poll_id=p_id;
  select jsonb_build_object('total',count(*),'abstentions',count(*)filter(where abstain))into stats from workshop_private.poll_text_answers135 where poll_id=p_id;
 end if;
 return r||jsonb_build_object('response_type','text','options','[]'::jsonb,'responses','[]'::jsonb,'results','[]'::jsonb,'my_vote',null,'my_choices','[]'::jsonb,'my_correction',null,'can_change_mode',false,
 'readonly',coalesce(a->>'role','')in('guest','director'),'can_manage',manager,
 'text_required',t.required,'text_required_reason',t.reason,'text_version',t.version,
 'my_text_response',case when mine.user_id is not null then jsonb_build_object('text',mine.answer_text,'abstain',mine.abstain,'anonymous',mine.prefer_anonymous,'version',mine.version,'corrected_name',mine.corrected_name,'corrected_at',mine.corrected_at)end,
 'text_responses',answers,'text_summary',stats,'text_results_visible',visible_results);
end $$;
revoke all on function public.workshop_poll_get135(uuid)from public,anon,authenticated;
grant execute on function public.workshop_poll_get135(uuid)to authenticated;

create or replace function public.workshop_poll_text_vote135(p_id uuid,p_text text,p_abstain boolean,p_anonymous boolean,p_expected integer)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;p public.workshop_polls%rowtype;mine workshop_private.poll_text_answers135%rowtype;body text:=nullif(btrim(coalesce(p_text,'')),'');person text;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('polls');
 if coalesce(a->>'role','')in('guest','director')then raise exception 'Compte en lecture seule.'using errcode='42501';end if;
 if p_abstain is null or p_anonymous is null or p_expected is null or p_expected<0 then raise exception 'Réponse invalide.';end if;
 if(p_abstain and body is not null)or(not p_abstain and body is null)or length(body)>4000 then raise exception 'Écris une réponse de 1 à 4000 caractères ou coche Ne se prononce pas.';end if;
 select *into p from public.workshop_polls where id=p_id for update;
 if not found or p.closed or not exists(select 1 from workshop_private.poll_text135 where poll_id=p_id)then raise exception 'Sondage texte fermé ou introuvable.';end if;
 select *into mine from workshop_private.poll_text_answers135 where poll_id=p_id and user_id=auth.uid()for update;
 if coalesce(mine.version,0)is distinct from p_expected then raise exception 'Ta réponse a changé entre-temps. Rouvre le sondage avant de réessayer.';end if;
 -- Une participation compatible avec les boutons historiques, sans nom ni texte.
 perform public.workshop_poll_vote_v52(p_id=>p_id,p_choices=>array[case when p_abstain then 1 else 0 end],p_anonymous=>true);
 if not p_anonymous then select name into person from public.workshop_staff where id=a->>'self';person:=coalesce(person,'Collaborateur');end if;
 insert into workshop_private.poll_text_answers135(poll_id,user_id,answer_text,abstain,prefer_anonymous,display_name)
 values(p_id,auth.uid(),body,p_abstain,p_anonymous,person)
 on conflict(poll_id,user_id)do update set answer_text=excluded.answer_text,abstain=excluded.abstain,prefer_anonymous=excluded.prefer_anonymous,display_name=excluded.display_name,version=poll_text_answers135.version+1,updated_at=now(),corrected_name=null,corrected_at=null;
 return public.workshop_poll_get135(p_id);
end $$;
revoke all on function public.workshop_poll_text_vote135(uuid,text,boolean,boolean,integer)from public,anon,authenticated;
grant execute on function public.workshop_poll_text_vote135(uuid,text,boolean,boolean,integer)to authenticated;

create or replace function public.workshop_poll_text_required135(p_id uuid,p_required boolean,p_reason text,p_version integer)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;t workshop_private.poll_text135%rowtype;why text:=btrim(coalesce(p_reason,''));begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('polls');
 if not coalesce((a->>'admin')::boolean,false)then raise exception 'Réservé à l’administrateur.'using errcode='42501';end if;
 if p_required is null or length(why)>500 then raise exception 'Réglage invalide.';end if;
 perform 1 from public.workshop_polls where id=p_id for update;
 select *into t from workshop_private.poll_text135 where poll_id=p_id for update;
 if not found or t.version is distinct from p_version then raise exception 'Le réglage a changé. Rouvre le sondage.';end if;
 if p_required and why=''then why:='Ta réponse à ce sondage est attendue.';end if;
 update workshop_private.poll_text135 set required=p_required,reason=why,version=version+1 where poll_id=p_id;
 return public.workshop_poll_get135(p_id);
end $$;
revoke all on function public.workshop_poll_text_required135(uuid,boolean,text,integer)from public,anon,authenticated;
grant execute on function public.workshop_poll_text_required135(uuid,boolean,text,integer)to authenticated;

create or replace function public.workshop_poll_text_response135(p_response uuid,p_version integer,p_text text,p_abstain boolean,p_delete boolean default false)
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;v workshop_private.poll_text_answers135%rowtype;pid uuid;body text:=nullif(btrim(coalesce(p_text,'')),'');person text;begin
 a:=workshop_private.actor129(true);perform workshop_private.assert_section('polls');
 if not(coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false))then raise exception 'Réservé aux gestionnaires.'using errcode='42501';end if;
 select poll_id into pid from workshop_private.poll_text_answers135 where response_id=p_response;
 perform 1 from public.workshop_polls where id=pid for update;
 select *into v from workshop_private.poll_text_answers135 where response_id=p_response for update;
 if not found or v.version is distinct from p_version then raise exception 'Réponse modifiée entre-temps ou introuvable.';end if;
 if v.prefer_anonymous then raise exception 'Réponse anonyme protégée.'using errcode='42501';end if;
 if p_delete is null then raise exception 'Action invalide.';end if;
 if p_delete then
  delete from workshop_private.poll_text_answers135 where response_id=p_response;
  delete from public.workshop_votes where poll_id=pid and user_id=v.user_id;
 else
  if p_abstain is null or(p_abstain and body is not null)or(not p_abstain and body is null)or length(body)>4000 then raise exception 'Réponse de 1 à 4000 caractères ou abstention attendue.';end if;
  select name into person from public.workshop_staff where id=a->>'self';
  update workshop_private.poll_text_answers135 set answer_text=body,abstain=p_abstain,version=version+1,updated_at=now(),corrected_name=coalesce(person,'Gestionnaire'),corrected_at=now()where response_id=p_response;
  update public.workshop_votes set choice=case when p_abstain then 1 else 0 end,choices=array[case when p_abstain then 1 else 0 end],version=version+1 where poll_id=pid and user_id=v.user_id;
 end if;
 return public.workshop_poll_get135(pid);
end $$;
revoke all on function public.workshop_poll_text_response135(uuid,integer,text,boolean,boolean)from public,anon,authenticated;
grant execute on function public.workshop_poll_text_response135(uuid,integer,text,boolean,boolean)to authenticated;

create or replace function public.workshop_required_buttons135()
returns jsonb language plpgsql security definer set search_path='' as $$
declare a jsonb;r jsonb;row jsonb;begin
 a:=workshop_private.actor129();r:=public.workshop_required_buttons();
 if coalesce((a->>'admin')::boolean,false)or coalesce((a->>'manager')::boolean,false)or coalesce(a->>'role','')in('guest','director')then return r;end if;
 -- Les boutons texte utilisent la véritable réponse, pas un vote factice ancien.
 r:=(select coalesce(jsonb_agg(i order by ord),'[]'::jsonb)from jsonb_array_elements(r)with ordinality x(i,ord)where not exists(select 1 from workshop_private.poll_text135 t join workshop_private.poll_text_answers135 v on v.poll_id=t.poll_id where t.poll_id::text=i->>'required_poll'and v.user_id=auth.uid()));
 if exists(select 1 from public.workshop_sections where section='polls'and disabled)then return r;end if;
 for row in
  select to_jsonb(b)from public.workshop_custom_buttons b join workshop_private.poll_text135 t on t.poll_id=b.required_poll join public.workshop_polls p on p.id=t.poll_id
  where b.enabled and b.required and not p.closed and(b.audience='all'or(b.audience='encadrants'and exists(select 1 from public.workshop_staff s where s.id=a->>'self'and lower(btrim(s.team))='encadrants')))
  and not exists(select 1 from workshop_private.poll_text_answers135 v where v.poll_id=t.poll_id and v.user_id=auth.uid())order by b.position,b.label
 loop if not exists(select 1 from jsonb_array_elements(r)i where i->>'required_poll'=row->>'required_poll')then r:=r||jsonb_build_array(row);end if;end loop;
 for row in
  select jsonb_build_object('id','text135:'||p.id::text,'label',p.title,'required_reason',t.reason,'required_poll',p.id,'requirement_version',t.version)
  from workshop_private.poll_text135 t join public.workshop_polls p on p.id=t.poll_id where t.required and not p.closed
  and not exists(select 1 from workshop_private.poll_text_answers135 v where v.poll_id=t.poll_id and v.user_id=auth.uid())order by p.created_at,p.id
 loop if not exists(select 1 from jsonb_array_elements(r)i where i->>'required_poll'=row->>'required_poll')then r:=r||jsonb_build_array(row);end if;end loop;
 return r;
end $$;
revoke all on function public.workshop_required_buttons135()from public,anon,authenticated;
grant execute on function public.workshop_required_buttons135()to authenticated;
notify pgrst,'reload schema';
commit;
