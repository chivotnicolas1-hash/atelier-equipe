export type TargetPiece={text:string,x:number,y:number,width:number};
export type DailyTargets={date:string,purge:number,batteries:number,geometry:number,clim:number};
export const targetLabels={purge:'Purge de freins',batteries:'Batteries montées',geometry:'Géométrie',clim:'Clim'} as const;
type Category=keyof typeof targetLabels;
const categories=Object.keys(targetLabels) as Category[];
const normalize=(s:string)=>s.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().replace(/\s+/g,' ').trim();
const center=(p:TargetPiece)=>p.x+p.width/2;
const median=(xs:number[])=>{const a=[...xs].sort((a,b)=>a-b);return a[Math.floor(a.length/2)]};
const months=['janvier','fevrier','mars','avril','mai','juin','juillet','aout','septembre','octobre','novembre','decembre'];
const weekdays=['dim','lun','mar','mer','jeu','ven','sam'];
function categoryOf(text:string):Category|null{
 const s=normalize(text);
 if(/^qtes? purge(?: de freins?)?$/.test(s))return 'purge';
 if(/^qtes? batteries? montees?$/.test(s))return 'batteries';
 // Tableau may truncate this group as “hors Co..” or “hors Con..”.
 if(/^qtes? geometrie(?: hors\b.*)?$/.test(s))return 'geometry';
 if(/^qtes? clim(?:atisation)?$/.test(s))return 'clim';
 return null;
}
function readDate(text:string,year:number):string|null{
 // A week number is printed before the first short date of each week.
 const s=normalize(text).replace(/^\d{1,2}\s+(?=(?:lun|mar|mer|jeu|ven|sam|dim))/, '');
 const short=s.match(/^(?:(lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche|lun|mar|mer|jeu|ven|sam|dim)\.?\s+)?(\d{1,2})\/(\d{1,2})(?:\/(\d{4}))?$/);
 const long=s.match(/^(?:(lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche|lun|mar|mer|jeu|ven|sam|dim)\.?\s+)?(\d{1,2})(?:er)?\s+([a-z]+)\.?\s+(\d{4})$/);
 if(!short&&!long)return null;
 const m=short||long!;const day=Number(m[2]),month=short?Number(m[3]):months.indexOf(m[3])+1,yr=Number(m[4]||year);
 const date=new Date(Date.UTC(yr,month-1,day));
 if(yr!==year||month<1||month>12||date.getUTCFullYear()!==yr||date.getUTCMonth()!==month-1||date.getUTCDate()!==day||m[1]&&weekdays[date.getUTCDay()]!==m[1].slice(0,3))throw Error('La date « '+text+' » ne correspond pas à l’année '+year+'. Vérifie l’année du document.');
 return [yr,String(month).padStart(2,'0'),String(day).padStart(2,'0')].join('-');
}
function partialWarning(rows:DailyTargets[]){
 const byMonth=new Map<string,Set<number>>();
 for(const row of rows){const key=row.date.slice(0,7);if(!byMonth.has(key))byMonth.set(key,new Set());byMonth.get(key)!.add(Number(row.date.slice(8)))}
 const missing=[...byMonth].flatMap(([month,days])=>{const count=new Date(Date.UTC(Number(month.slice(0,4)),Number(month.slice(5)),0)).getUTCDate();return days.size<count?[month]:[]});
 return missing.length?'Document partiel pour '+missing.map(m=>m.slice(5)+'/'+m.slice(0,4)).join(', ')+' : seules les dates affichées ci-dessous seront importées. Aucun jour manquant n’est créé.':'';
}
export function parseDailyTargets(pieces:TargetPiece[],year:number){
 if(!Number.isInteger(year)||year<2020||year>2099)throw Error('Indique une année entre 2020 et 2099.');
 if(!pieces.every(p=>typeof p.text==='string'&&[p.x,p.y,p.width].every(Number.isFinite)&&p.width>=0))throw Error('Coordonnées du PDF illisibles. Réexporte le tableau.');
 const titles=pieces.filter(p=>categoryOf(p.text));
 if(categories.some(key=>titles.filter(p=>categoryOf(p.text)===key).length!==1))throw Error('Tableau A4 centre non reconnu : affiche les groupes Purge, Batteries montées, Géométrie et Clim dans le PDF.');
 const cibleLabels=pieces.filter(p=>normalize(p.text)==='cible');
 if(!cibleLabels.length)throw Error('Colonnes Cible absentes. Utilise un PDF texte et non une photo.');
 const unit=median(cibleLabels.map(p=>p.width).filter(w=>w>0));
 if(!unit)throw Error('Colonnes Cible illisibles.');
 const tolerance=unit/5,headerY=median(titles.map(p=>p.y));
 if(titles.some(p=>Math.abs(p.y-headerY)>tolerance))throw Error('Plusieurs tableaux ou groupes décalés sur cette page. Exporte un seul tableau A4 centre.');
 const below=cibleLabels.filter(p=>headerY-p.y>tolerance&&headerY-p.y<unit*3).sort((a,b)=>b.y-a.y);
 if(!below.length)throw Error('Colonnes Cible incomplètes. Réexporte le tableau avec ses en-têtes.');
 const labelY=below[0].y;
 const labels=pieces.filter(p=>Math.abs(p.y-labelY)<tolerance&&['cible','qtes','ecart'].includes(normalize(p.text))).sort((a,b)=>center(a)-center(b));
 // Locate each “Cible / Qtés / Écart” triple, including groups we do not import.
 // Match the group title to its triple by position, never by a fixed column index.
 const groups:{cible:TargetPiece,qtes:TargetPiece,ecart:TargetPiece}[]=[];
 for(let i=0;i<labels.length;i+=3){
  const [cible,qtes,ecart]=labels.slice(i,i+3);
  if(!cible||!qtes||!ecart||normalize(cible.text)!=='cible'||normalize(qtes.text)!=='qtes'||normalize(ecart.text)!=='ecart')throw Error('Colonnes Cible / Qtés / Écart incomplètes ou ambiguës. Réexporte le tableau complet.');
  const left=center(qtes)-center(cible),right=center(ecart)-center(qtes);
  if(left<=0||right<=0||Math.max(left,right)>Math.min(left,right)*2.5)throw Error('Espacement des colonnes ambigu. Réexporte le tableau.');
  groups.push({cible,qtes,ecart});
 }
 const columns=categories.map(key=>{
  const title=titles.find(p=>categoryOf(p.text)===key)!;
  const matching=groups.filter(g=>Math.abs(center(title)-(center(g.cible)+center(g.ecart))/2)<(center(g.ecart)-center(g.cible))/2);
  if(matching.length!==1)throw Error('Impossible d’associer la colonne Cible de '+targetLabels[key]+'.');
  return {key,...matching[0]};
 });
 if(new Set(columns.map(c=>c.cible)).size!==categories.length)throw Error('Groupes de cibles ambigus.');
 const first=groups[0],dateRight=center(first.cible)-(center(first.qtes)-center(first.cible))/2;
 // Join date fragments on the same baseline; exclude the table header and numeric cells.
 const left=pieces.filter(p=>p.y<labelY-tolerance&&center(p)<dateRight).sort((a,b)=>b.y-a.y||a.x-b.x);
 const lines:{y:number,pieces:TargetPiece[]}[]=[];
 for(const p of left){const row=lines.find(r=>Math.abs(r.y-p.y)<tolerance);if(row)row.pieces.push(p);else lines.push({y:p.y,pieces:[p]})}
 const dates=lines.flatMap(line=>{const text=line.pieces.sort((a,b)=>a.x-b.x).map(p=>p.text).join(' ');if(/^total(?:\s|$)/.test(normalize(text)))return [];const date=readDate(text,year);if(date)return [{...line,date}];if(/\d{1,2}\s*\/\s*\d|\d{1,2}\s+[a-z]+\s+20\d{2}/.test(normalize(text)))throw Error('Date non reconnue : « '+text+' ». Réexporte le tableau.');return []});
 if(!dates.length)throw Error('Aucune date lisible. Utilise un PDF texte A4 centre et non une photo.');
 if(new Set(dates.map(r=>r.date)).size!==dates.length)throw Error('Dates en double dans le tableau.');
 const rowGap=dates.length>1?Math.min(...dates.slice(1).map((p,i)=>Math.abs(p.y-dates[i].y))):unit;
 const rowTolerance=Math.min(unit/4,rowGap/3);
 const rows=dates.map(({date,y})=>{
  const row:DailyTargets={date,purge:0,batteries:0,geometry:0,clim:0};
  for(const column of columns){
   const x=center(column.cible),half=(center(column.qtes)-x)/2;
   const cells=pieces.filter(p=>Math.abs(p.y-y)<rowTolerance&&Math.abs(center(p)-x)<half);
   if(cells.length!==1)throw Error('Cible manquante ou ambiguë pour '+targetLabels[column.key]+' le '+date+'. Réexporte le PDF.');
   const value=cells[0].text.replace(/[\s\u00a0\u202f]/g,'');
   if(!/^\d+$/.test(value)||!Number.isSafeInteger(Number(value))||Number(value)>100000)throw Error('Cible invalide pour '+targetLabels[column.key]+' le '+date+'.');
   row[column.key]=Number(value);
  }
  return row;
 }).sort((a,b)=>a.date.localeCompare(b.date));
 const unknown=pieces.some(p=>p.y<labelY-tolerance&&columns.some(c=>Math.abs(center(p)-center(c.cible))<(center(c.qtes)-center(c.cible))/2)&&/^\d+$/.test(p.text.trim())&&!dates.some(d=>Math.abs(d.y-p.y)<rowTolerance)&&!lines.some(l=>Math.abs(l.y-p.y)<rowTolerance&&/^total(?:\s|$)/.test(normalize(l.pieces.map(p=>p.text).join(' ')))));
 return {rows,warning:[partialWarning(rows),unknown?'Des lignes sans date lisible sont ignorées. Vérifie les dates de l’aperçu.':''].filter(Boolean).join(' ')};
}
export function parseDailyTargetPages(pages:TargetPiece[][],year:number){
 if(!pages.length)throw Error('Le PDF ne contient aucune page lisible.');
 const parsed=pages.map((page,index)=>{try{return parseDailyTargets(page,year)}catch(e){throw Error('Page '+(index+1)+' : '+(e instanceof Error?e.message:'Lecture impossible.'))}});
 const rows=parsed.flatMap(page=>page.rows).sort((a,b)=>a.date.localeCompare(b.date));
 if(new Set(rows.map(r=>r.date)).size!==rows.length)throw Error('Plusieurs pages contiennent la même date. Importe un seul tableau.');
 return {rows,warning:[partialWarning(rows),...new Set(parsed.map(p=>p.warning.includes('Des lignes sans date')?'Des lignes sans date lisible sont ignorées. Vérifie les dates de l’aperçu.':''))].filter(Boolean).join(' ')};
}
