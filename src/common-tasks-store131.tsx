import {createContext,useCallback,useContext,useEffect,useRef,useState,type ReactNode}from'react';
import {supabase}from'./lib/supabase';import{useAutoRefresh}from'./lib/sync';import{demoCommon129}from'./lib/guest-demo129';
export type CommonStep131={id:string,label:string,done:boolean};
export type CommonTask131={id:string,title:string,steps:CommonStep131[],version:number,due_at?:string|null,assigned_people?:{id:string,name:string}[],assignment_version?:number,can_tick:boolean,mine:boolean,done:boolean};
type CommonState131={items:CommonTask131[],people:{id:string,name:string}[],can_assign:boolean,guest?:boolean,server_now?:string};
type Store131=CommonState131&{loading:boolean,busy:boolean,error:string,now:number,refresh:()=>Promise<void>,mutate:(name:string,args:Record<string,unknown>)=>Promise<void>,complete:(task:CommonTask131,done:boolean)=>Promise<void>,step:(task:CommonTask131,id:string,done:boolean)=>Promise<void>};
const empty:CommonState131={items:[],people:[],can_assign:false};
const Context=createContext<Store131|null>(null);
export function commonDone131(t:Pick<CommonTask131,'steps'>){return t.steps.length>0&&t.steps.every(s=>s.done)}
export function commonLate131(t:CommonTask131,now:number){return !t.done&&!!t.due_at&&Number.isFinite(Date.parse(t.due_at))&&Date.parse(t.due_at)<now}
export function commonMatches131(t:CommonTask131,filter:string,now:number){return filter==='done'?t.done:filter==='urgent'?commonLate131(t,now):!t.done}
export function CommonTasksProvider131({children}:{children:ReactNode}){
 const[state,S]=useState<CommonState131>(empty),[loading,L]=useState(true),[busy,B]=useState(false),[error,E]=useState(''),[now,N]=useState(Date.now());
 const gen=useRef(0),alive=useRef(true),writing=useRef(false),guest=useRef(false);
 const accept=useCallback((data:CommonState131)=>{if(!data||!Array.isArray(data.items)||!Array.isArray(data.people))throw Error('Réponse des tâches communes invalide.');guest.current=!!data.guest;const items=data.guest?demoCommon129().map(t=>({...t,mine:true,done:commonDone131(t),can_tick:false})):data.items.filter(t=>t&&typeof t.id==='string'&&typeof t.title==='string'&&Array.isArray(t.steps)).map(t=>{const steps=t.steps.filter(s=>s&&typeof s.id==='string'&&typeof s.label==='string').map(s=>({...s,done:s.done===true}));return {...t,steps,mine:t.mine===true,can_tick:t.can_tick===true,done:commonDone131({steps})}});S({...data,items});N(Date.parse(data.server_now||'')||Date.now());E('')},[]);
 const load=useCallback(async(force=false)=>{if(writing.current&&!force)return;const id=++gen.current;try{const r=await supabase.rpc('workshop_common131');if(r.error)throw Error(r.error.code==='PGRST202'?'Installe le SQL131 pour les tâches communes.':r.error.message);if(alive.current&&id===gen.current)accept(r.data)}catch(e:any){if(alive.current&&id===gen.current)E(e.message||'Actualisation des tâches indisponible.')}finally{if(alive.current&&id===gen.current)L(false)}},[accept]);
 useEffect(()=>{alive.current=true;void load();return()=>{alive.current=false;gen.current++}},[load]);useAutoRefresh(()=>load());
 async function mutate(name:string,args:Record<string,unknown>){if(writing.current)throw Error('Une validation est déjà en cours.');if(guest.current)throw Error('Démonstration en lecture seule.');writing.current=true;gen.current++;B(true);E('');try{const r=await supabase.rpc(name,args);if(r.error)throw Error(r.error.message);if(r.data&&Array.isArray(r.data.items)){if(alive.current)accept(r.data)}else await load(true)}catch(e:any){await load(true);if(alive.current)E(e.message||'Modification non confirmée.');throw e}finally{writing.current=false;if(alive.current)B(false)}}
 const complete=(t:CommonTask131,done:boolean)=>mutate('workshop_common_complete131',{p_task:t.id,p_done:done,p_version:t.version,p_assignment_version:t.assignment_version||0});
 const step=(t:CommonTask131,id:string,done:boolean)=>mutate('workshop_common_step131',{p_task:t.id,p_id:id,p_done:done,p_version:t.version,p_assignment_version:t.assignment_version||0});
 return <Context.Provider value={{...state,loading,busy,error,now,refresh:()=>load(),mutate,complete,step}}>{children}</Context.Provider>
}
export function useCommonTasks131(){const c=useContext(Context);if(!c)throw Error('Le fournisseur de tâches communes manque.');return c}
