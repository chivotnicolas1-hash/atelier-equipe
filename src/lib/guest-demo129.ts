// Démonstration isolée : ces objets ne sont jamais envoyés aux RPC de mutation.
import {guestDemoDay} from './guest-demo';
import {parisToday} from './workshop';
export const demoNote129='Démonstration · Informations fictives, sans effet sur l’équipe.';
export function demoTargets129(date:string){return {labels:{},base_targets:{date,purge:3,batteries:4,geometry:5,clim:2},custom_goals:{},targets:{date,purge:3,batteries:4,geometry:5,clim:2},totals:{purge:2,batteries:3,geometry:1,clim:2},manager:false,guest:true,can_add:false,server_now:new Date().toISOString(),next_allowed_by_category:{}}}
export function demoQuality129(date:string){return {goal:new Date(date+'T12:00:00Z').getUTCDay()===0?0:2,total:1,version:0,manager:false,can_edit:false}}
export function demoSnapshot129<T extends Record<string,any>>(input:T,date:string,stationIds:string[],seed:number):T{
 if(!input.guest&&input.role!=='guest')return input;
 const id=input.self||'demo-self129',name=input.staff?.find((s:any)=>s.id===id)?.name||'Invité de démonstration';
 const staff=[{id,name,role:'guest',team:null,photo:input.profile?.photo||null},{id:'demo-camille129',name:'Camille DÉMO',role:'employee',team:'Mécanicien'},{id:'demo-alex129',name:'Alex DÉMO',role:'employee',team:'Électrotechnicien'}];
 const choices=stationIds.filter(x=>!['organisation','devis'].includes(x));
 const days=staff.map((s,i)=>guestDemoDay(s.id,date,choices,seed+i));
 return {...input,guest:true,role:'guest',admin:false,manager:false,self:id,staff,days,plan_draft:null,skills:[],station_status:[],announcement:{enabled:false,message:''},can_manage_schedule:false,reports_all:false,
  selected_target:{date,amount:6500},selected_ratio:1.65,can_view_ratio:true,
  tasks:[{id:'demo-task129',staff_id:id,title:'Préparer le poste pour la prochaine intervention',details:'Exemple de tâche urgente, visible uniquement en démonstration.',due:date,priority:'urgent',done:false,completed_at:null}],
  custom_buttons:[{id:'demo-poll129',label:'Sondage de démonstration',url:location.origin+'/?poll=demo-poll129',enabled:true,color:'#1479ba'}]};
}
function monday(date:string){const d=new Date(date+'T12:00:00Z');d.setUTCDate(d.getUTCDate()-(d.getUTCDay()+6)%7);return d}
function weekNumber(d:Date){const x=new Date(d);x.setUTCDate(x.getUTCDate()+3-(x.getUTCDay()+6)%7);const year=x.getUTCFullYear(),first=new Date(Date.UTC(year,0,4));return {week_year:year,week_number:1+Math.round(((+x-+first)/86400000-3+(first.getUTCDay()+6)%7)/7)}}
export function demoOrders129(date=parisToday()){
 const m=monday(date),previous=new Date(m);previous.setUTCDate(previous.getUTCDate()-7);
 return [m,previous].map((d,i)=>({id:'demo-order129-'+i,version:1,items:i?[{id:'demo-item2',label:'Gants de protection',quantity:2,section90:'Hygiène, protection et nettoyage',icon90:'divers'}]:[{id:'demo-item1',label:'5W30 RCP — livraison en cuve de 500 L',quantity:1,section90:'Divers liquides',icon90:'tank'}],notes:'Commande fictive de démonstration',status:i?'validated' as const:'pending' as const,author_name:'Camille DÉMO',created_at:d.toISOString(),updated_at:d.toISOString(),validated_at:i?d.toISOString():null,validated_name:i?'Responsable DÉMO':null,can_edit:false,week_start:d.toISOString().slice(0,10),...weekNumber(d)}));
}
export function demoWaste129(date=parisToday()){return [
 {id:'demo-waste129-1',provider:'Grandidier',author_name:'Camille DÉMO',categories:['batteries','ferraille'],bin_counts:{batteries:2,ferraille:1},notes:'Demande fictive · bacs prêts à enlever.',created_at:date+'T09:00:00+01:00',version:0,validated_at:date+'T10:00:00+01:00',validated_name:'Responsable DÉMO',collected_at:null},
 {id:'demo-waste129-2',provider:'Chimirec',author_name:'Alex DÉMO',categories:['huiles'],bin_counts:{huiles:600},notes:'Demande fictive · collecte à programmer.',created_at:date+'T09:30:00+01:00',version:0,validated_at:null,collected_at:null}
]}
export function demoRack129(){const samples=['2 fûts huile','1 bac batteries','1 bac chiffons','1 palette plastique','','1 bac fonte'];return Array.from({length:12},(_,i)=>({id:i+1,contents:samples[i]||'',locked:true,version:0,fill_state100:i===1?'full' as const:'empty' as const}))}
export const demoCommon129=()=>[{id:'demo-common129',title:'Préparation de l’atelier · Exemple',steps:[{id:'a',label:'Vérifier le rangement du poste',done:true},{id:'b',label:'Préparer les consommables',done:false}],version:0,can_tick:false}];
export const demoMessages129=(date:string)=>({recap_date:null,recap_unread:false,items:[{id:'demo-message129',body:'Bienvenue sur la démonstration Atelier Fayet 33.',url:'/',created_at:date+'T08:00:00+01:00',read_at:null}]});
