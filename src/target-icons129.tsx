import {createContext,useContext,useEffect,useState,type ReactNode,type ComponentType} from 'react';
import {BatteryCharging,Snowflake,CarFront,ClipboardCheck,Target,Droplets,Wrench,Syringe} from 'lucide-react';
import {BrakeDiscIcon80,OilCanIcon80} from './section-icons79';
import {supabase} from './lib/supabase';
import {useAutoRefresh} from './lib/sync';
import './update129.css';
export const targetIconChoices129=[['auto','Automatique'],['brake','Freins'],['battery','Batterie'],['geometry','Géométrie'],['clim','Climatisation'],['oil','Huile'],['radiator','Radiateur de refroidissement'],['syringe','Seringue'],['windshield','Pare-brise'],['droplet','Liquide'],['wrench','Outillage'],['target','Cible']] as const;
export type TargetIconKey129=typeof targetIconChoices129[number][0];
export type TargetIconMap129=Record<string,string>;
const Icons=createContext<{icons:TargetIconMap129,refresh:()=>Promise<void>,error:string}>({icons:{},refresh:async()=>{},error:''});
export function TargetIconsProvider129({children,snapshot}:{children:ReactNode,snapshot?:TargetIconMap129}){
 const[icons,S]=useState<TargetIconMap129>(snapshot||{}),[error,E]=useState('');
 async function refresh(){if(snapshot!==undefined){S(snapshot);E('');return}const r=await supabase.rpc('workshop_target_icons129');if(r.error){E('Bibliothèque de pictogrammes indisponible. Vérifie le SQL129.');return}S(r.data||{});E('')}
 useEffect(()=>{let active=true;if(snapshot!==undefined){S(snapshot);E('');return}void supabase.rpc('workshop_target_icons129').then(r=>{if(!active)return;if(r.error)E('Bibliothèque de pictogrammes indisponible. Vérifie le SQL129.');else{S(r.data||{});E('')}});return()=>{active=false}},[snapshot]);
 useAutoRefresh(refresh,snapshot===undefined);
 return <Icons.Provider value={{icons,refresh,error}}>{children}</Icons.Provider>
}
export const useTargetIcons129=()=>useContext(Icons);
export function inferTargetIcon129(category:string,label=''):TargetIconKey129{const k=(category+' '+label).normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();return /quality|qualite/.test(k)?'target':/radiat|refroid/.test(k)?'radiator':/sering/.test(k)?'syringe':/pare.?brise/.test(k)?'windshield':/purge|frein/.test(k)?'brake':/batter/.test(k)?'battery':/geometr|parallel/.test(k)?'geometry':/clim/.test(k)?'clim':/huile|vidange/.test(k)?'oil':/meca|atelier/.test(k)?'wrench':'target'}
export function TargetIcon129({name,category='',label='',size=24}:{name?:string,category?:string,label?:string,size?:number}){
 const k=!name||name==='auto'?inferTargetIcon129(category,label):name;
 if(category==='quality'&&(!name||name==='auto'))return <ClipboardCheck size={size}/>;
 if(k==='radiator')return <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><rect x="4" y="5" width="16" height="14" rx="1.5"/><path d="M7 8v8m3-8v8m4-8v8m3-8v8M1 8h3m16 8h3M8 5V2h5v3M5 22v-3m14 3v-3"/></svg>;
 if(k==='windshield')return <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d="M5 4Q12 1 19 4l3 15Q12 22 2 19ZM5 16l7-9m4 10-4-10M4 19l9-10m7 10-8-10"/></svg>;
 const Icon=({brake:BrakeDiscIcon80,battery:BatteryCharging,geometry:CarFront,clim:Snowflake,oil:OilCanIcon80,syringe:Syringe,droplet:Droplets,wrench:Wrench,target:Target} as Record<string,ComponentType<{size?:number}>>)[k]||Target;
 return <Icon size={size}/>;
}
export function TargetIconPicker129({value,onChange,label,disabled=false,category=''}:{value:string,onChange:(v:string)=>void,label:string,disabled?:boolean,category?:string}){return <fieldset className="target-icon-picker129" disabled={disabled}><legend>Pictogramme · {label}</legend><div>{targetIconChoices129.map(([key,title])=><button type="button" className="secondary" key={key} aria-pressed={value===key} aria-label={title} title={title} onClick={()=>onChange(key)}><TargetIcon129 name={key} category={category} label={label}/><span>{title}</span></button>)}</div></fieldset>}
