import {TargetIcon129,useTargetIcons129} from './target-icons129';
export default function TargetBackdrop117({category,label=''}:{category:string,label?:string}){const{icons}=useTargetIcons129();return <span className="cible-backdrop117" aria-hidden="true"><TargetIcon129 name={icons[category]} category={category} label={label} size={72}/></span>}
