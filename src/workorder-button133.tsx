import type{MouseEvent}from'react';
export const workOrderUrl133='https://smartworkshop.digiforce.io/workorders-view/';
export async function navigateWorkOrder133(before:undefined|(()=>Promise<boolean>|boolean),navigate:(url:string)=>void=url=>window.location.assign(url)){
 if(before&&!await before())return false;
 navigate(workOrderUrl133);return true;
}
export default function WorkOrderButton133({busy=false,beforeNavigate}:{busy?:boolean,beforeNavigate?:()=>Promise<boolean>|boolean}){
 async function click(e:MouseEvent<HTMLAnchorElement>){if(busy){e.preventDefault();return}if(beforeNavigate){e.preventDefault();await navigateWorkOrder133(beforeNavigate)}}
 return <div className="import-launch workorder-launch"><a className="secondary workorder-button" href={workOrderUrl133} target="_self" aria-busy={busy} aria-disabled={busy} onClick={click}><img className="workorder-logo" src="/workorder-logo.png" alt=""/> Accéder à WorkOrder</a></div>;
}
