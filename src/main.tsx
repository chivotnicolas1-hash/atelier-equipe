import {TargetIconsProvider129} from './target-icons129';
import NotificationGate128 from './notification-gate128';
import './maj88.css';
import WindowScreen85,{autoScreen85} from './window-screen85';
import ChristmasLogo from './christmas-logo';
import RequiredActions from './required-actions';
import AccessGate from './access-gate';
import SignatureGate from './signature-gate';
import Maintenance from './maintenance';
import {PasswordRequest} from './password-tools';
import {DesignProvider,useDesign} from './design';
import LoadingScreen from './loading-screen';
import {ThemeToggle} from './theme';
import {useEffect,useState} from 'react';
import {createRoot} from 'react-dom/client';
import type {Session} from '@supabase/supabase-js';
import {Wrench,LogIn,RefreshCw,Eye,EyeOff} from 'lucide-react';
import {supabase,loginPassword,desktopSession,isSessionTemporary121} from './lib/supabase';
import Workshop from './workshop';
import './globals.css';
import './professional.css';
import './update117.css';
import './update118.css';
import './update119.css';
function App(){
 const {design}=useDesign();
 const [showPassword,setShowPassword]=useState(false);
 const [temporarySession121,T121]=useState(isSessionTemporary121);
 useEffect(()=>{const check=()=>T121(isSessionTemporary121());check();window.addEventListener('workshop-session-temporary121',check);return()=>window.removeEventListener('workshop-session-temporary121',check)},[]);
 const storageNotice121=temporarySession121?<p className="error-banner" role="status">Cet appareil bloque le stockage sécurisé. Ta session est temporaire : une nouvelle connexion pourra être nécessaire après fermeture.</p>:null;
 const [session,setSession]=useState<Session|null>(null),[loading,setLoading]=useState(true),[busy,setBusy]=useState(false),[error,setError]=useState('');
 useEffect(()=>{let active=true;const url=new URL(location.href);const callbackError=url.searchParams.get('error_description')||new URLSearchParams(url.hash.slice(1)).get('error_description');if(callbackError){setError(callbackError);history.replaceState({},'',location.pathname);}
 supabase.auth.getSession().then(({data,error})=>{if(!active)return;if(error)setError(error.message);setSession(data.session);setLoading(false);}).catch(()=>{if(active){setError('Connexion indisponible. Réessaie.');setLoading(false);}});
 const {data:{subscription}}=supabase.auth.onAuthStateChange((_event,s)=>{if(active){setSession(s);setLoading(false);}});
 return()=>{active=false;subscription.unsubscribe();};},[]);
 if(loading)return <LoadingScreen/>;
 if(session)return <>{storageNotice121}<AccessGate key={session.user.id}><Maintenance userId={session.user.id}><NotificationGate128 key={session.user.id}><TargetIconsProvider129><SignatureGate key={session.user.id}><RequiredActions><Workshop/></RequiredActions></SignatureGate></TargetIconsProvider129></NotificationGate128></Maintenance></AccessGate></>;
 return <Maintenance><div className="login-page login-v55"><section className="login-card"><div className="login-theme"><ThemeToggle/></div><span className="brand-mark"><ChristmasLogo src="/icon-fayet-v34-512.png" alt="Logo Atelier Fayet 33" className="app-logo"/></span><div className="eyebrow">{design.appName.toUpperCase()}</div><h1>{design.loginTitle}</h1><p className="muted">{design.loginDescription}</p>{storageNotice121}{error&&<div className="error-banner" role="alert">{error}</div>}<form className="login-form" onSubmit={async e=>{e.preventDefault();const f=new FormData(e.currentTarget);setBusy(true);setError('');try{await loginPassword(String(f.get('login')),String(f.get('password')))}catch(e:any){setError(e.message)}finally{setBusy(false)}}}><label>ID de connexion<input name="login" type="text" maxLength={32} autoCapitalize="none" spellCheck={false} autoComplete="username" required placeholder="ID fourni par ton administrateur"/></label><label>Mot de passe<span className="password-field"><input name="password" type={showPassword?'text':'password'} autoComplete="current-password" required/><button type="button" className="icon-btn" aria-label={showPassword?'Masquer le mot de passe':'Afficher le mot de passe'} aria-pressed={showPassword} onClick={()=>setShowPassword(v=>!v)}>{showPassword?<EyeOff size={20}/>:<Eye size={20}/>}</button></span></label><button className="primary full" disabled={busy}><LogIn size={20}/>{busy?'Connexion…':'Se connecter'}</button></form><PasswordRequest/>{desktopSession&&<p className="login-note">Sur ordinateur, une fermeture ou un rechargement complet nécessite une nouvelle connexion.</p>}<p className="login-note">{design.loginNote}</p></section></div></Maintenance>;
}
// Inscription indépendante de l’espace privé : nécessaire dès la première activation mobile.
if('serviceWorker'in navigator)void navigator.serviceWorker.register('/sw.js').catch(()=>{});
createRoot(document.getElementById('root')!).render(autoScreen85()?<WindowScreen85/>:<DesignProvider><App/></DesignProvider>);
