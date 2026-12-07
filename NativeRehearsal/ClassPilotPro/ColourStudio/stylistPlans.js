'use strict';
function dateOffset6(day,n){const d=new Date(day+'T12:00:00Z');d.setUTCDate(d.getUTCDate()+n);return d.toISOString().slice(0,10);}
function classNames6(day){const weekday=new Date(day+'T12:00:00Z').getUTCDay()+1;return (model.timetable||[]).filter(x=>x.weekdays.includes(weekday)).map(x=>x.name);}
function planNote(kind,b,c,i,classes){
 const missing=c?.uncertainty?.filter(s=>s.startsWith('Missing')).join('. ');
 switch(kind){
 case 'Weekly grooming':{const routine=model.groom.routine;return (routine.length?routine[i%routine.length]:'Review grooming supplies')+'. '+(i%2?'Prepare clean tools for the next session.':'Check comfort and keep the routine manageable.');}
 case 'Budget upgrade':return i===0?'Inspect existing pieces and log a realistic PKR ceiling.':i===1?'Compare additions with recorded prices and the outfits they would unlock.':'Get a current local quote before deciding. Retain the owned alternative.';
 case 'Presentation':return ['Test the outfit seated and standing.','Press the shirt and inspect shoes.','Allow enough movement at the lectern.'][i];
 case 'Special occasion':return ['Confirm the dress code and travel time.','Try the complete outfit and check the care label.','Prepare accessories and air the clothing.'][i];
 default:return [classes.length?'Timetable · '+classes.join(', '):b.occasion,missing||'Keep the selected base clean and ready.',i%3===2?'Reserve a drying interval before repeating next-to-skin garments.':'Air worn garments after use.'].join(' ');
 }
}
async function buildPlan6(){
 const kind=val('planKind'),name=val('planName')||kind,start=val('planStart'),wait=Number(val('planLaundry'));
 if(!/^\d{4}-\d{2}-\d{2}$/.test(start)||!Number.isInteger(wait)||wait<0||wait>7)throw Error('Choose a start date and 0–7 rest days.');
 const rev=model.bookRev,dayCount=kind==='Thirty-day rotation'?30:['Special occasion','Presentation','Budget upgrade'].includes(kind)?3:7,last=new Map(),allCards=[],days=[],current=ix(),book=book6(),groom=kind==='Weekly grooming',root=b6();
 let base=T.modeBrief(root,({'Summer wardrobe':'Summer','Winter wardrobe':'Winter',Presentation:'Formal','Special occasion':'Eastern'})[kind]||'University',s5());if(kind==='Presentation')base.occasion='Presentation';
 base.additions=kind==='Budget upgrade';base.locks=[];
 for(let i=0;i<dayCount;i++){
  const date=dateOffset6(start,i),classes=classNames6(date),b={...base,day:date},remaining=current.active.filter(g=>!last.has(g.id)||i-last.get(g.id)>wait);
  let c=null;if(!groom){const cs=T.rank({...current,active:remaining},b,model,rid,Math.random,1);c=kind==='Budget upgrade'&&cs.length>1?cs[1]:cs[0];c.alternatives=[];allCards.push(c);for(const p of c.pieces)if([W.slots[0],W.slots[1],W.slots[2]].includes(p.slot))last.set(p.item,i);}
  const title=groom?'Grooming · '+(i+1):classes.length?classes.join(' / ').slice(0,160):kind+' · '+(i+1);
  days.push({id:rid(),date,title,note:planNote(kind,b,c,i,classes).slice(0,1400),card:c?.id||null});
  if(i%4===3)await new Promise(ok=>setTimeout(ok,0));
 }
 if(model.bookRev!==rev)throw Error('The notebook changed while building the plan. Generate again.');
 S.plan={id:S.plan?.id||rid(),kind,name,days};S.planRev=rev;S.planCards=allCards;S.planWait=wait;S.planKind=kind;S.planStart=start;render();
}
function planEditor(p){
 const choices=[['','No outfit'],...[...new Map([...(S.planCards||[]),...book6().cards,...S.results].map(c=>[c.id,c])).values()].map(c=>[c.id,c.summary])];
 return panel('Edit plan days',p.days.map((d,i)=>detailBlock(d.date+' · '+d.title,fields(input('Date','planDate'+i,d.date,'date','data-day6="'+i+'" data-prop="date"'),input('Title','planTitle'+i,d.title,'text','maxlength="180" data-day6="'+i+'" data-prop="title"'),field('Outfit','<select data-day6="'+i+'" data-prop="card">'+options(choices,d.card||'')+'</select>'))+
 field('Preparation notes','<textarea data-day6="'+i+'" data-prop="note" maxlength="1400">'+esc(d.note)+'</textarea>')+(d.card&&cardBy(d.card)?visuals(cardBy(d.card)):'')+(p.kind==='Weekly grooming'?btn('Add to LOOKS X weekly routine','routine6',String(i)):''),i===0)).join('')+actionsRow(btn('Save plan','savePlan6','','primary'),btn('New plan','newPlan6')));
}
screen.plans6=()=>{
 const p=S.plan;
 return heading6('Style plans','Organize your rotation around the timetable, wearable garments and laundry intervals.')+
 panel('Planning brief',fields(select('Plan type','planKind',T.planTypes,p?.kind||S.planKind),input('Plan name','planName',p?.name||S.planName||'','text','maxlength="150"'),input('Start date','planStart',S.planStart||model.calendarDay||today(),'date'),input('Rest days between repeating a base or trousers','planLaundry',S.planWait??1,'number','min="0" max="7"'))+actionsRow(btn(p?'Regenerate plan':'Generate plan','buildPlan6','','primary'),p?btn('Start another','newPlan6'):'')+
 (model.groom.linked.length?fact('Existing DISCIPLINE X linked routines',model.groom.linked.join(' · ')):''))+
 (p?planEditor(p):'')+panel('Saved plans',book6().plans.length?book6().plans.map(p=>'<div class="between"><b>'+esc(p.name)+'</b>'+actionsRow(btn('Edit','openPlan6',p.id),btn('Delete…','deletePlan6',p.id))+'</div>').join(''):note('No plans saved.'));
};
actions.buildPlan6=()=>pending6('Checking the rotation and laundry intervals…',buildPlan6);
actions.openPlan6=id=>{S.plan=clone(book6().plans.find(p=>p.id===id));S.planRev=model.bookRev;S.planCards=[];S.planStart=S.plan.days[0].date;render();};
actions.newPlan6=()=>{S.plan=null;S.planName='';S.planCards=[];S.planStart='';render();};
actions.savePlan6=async()=>{const p=clone(S.plan);p.name=val('planName');if(!p.name||p.days.some(d=>!d.title||!d.date))throw Error('Enter a plan name, date and title for every day.');await save6(b=>{for(const d of p.days){if(d.card){const c=cardBy(d.card);remember(b,[c,...c.alternatives.map(cardBy).filter(Boolean)]);}}const i=b.plans.findIndex(x=>x.id===p.id);if(i<0)b.plans.push(p);else b.plans[i]=p;},{},S.planRev);S.plan=p;S.planRev=model.bookRev;inform('Plan saved.');};
actions.deletePlan6=async id=>{if(await confirmAction('Delete this style plan?','Other saved outfits and conversations remain available.')){await save6(b=>{b.plans=b.plans.filter(p=>p.id!==id);});if(S.plan?.id===id)actions.newPlan6();}};
actions.routine6=async i=>{const name=S.plan.days[+i].note.split('.')[0].slice(0,140);await native('stylistRoutine',{name,rev:model.bookRev});await reload(true);S.planRev=model.bookRev;inform('Weekly task saved in LOOKS X.');};
