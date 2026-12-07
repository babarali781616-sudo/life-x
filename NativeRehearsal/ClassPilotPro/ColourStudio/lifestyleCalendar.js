'use strict';
const changeDate8=()=>input('Selected date','day8',day8(),'date','data-change="day8"');
changes.day8=v=>{if(!v)return;A.date=v;A.event='';A.source='';A.pieces=null;A.locks=[];A.manualActivity=false;render();};
const attire8=(p)=>p.map(x=>ix8().by.get(x.item)?.name||x.name+' (historical)').join(' + ')||'Outfit unassigned';
const prepare8=()=>[model.lookChoices?.hair,model.lookChoices?.beard,model.lookChoices?.frames].filter(Boolean).join(' · ');
const currentWeather=()=>A.weather?.day===day8()?A.weather:null;
const weatherText8=()=>currentWeather()?A.weather.city+' · '+A.weather.temp+' °C · '+A.weather.rain:'No weather reading for this date. Seasonal settings guide fit and layering.';
function dailyLooks(){return L.outfits(model,ix8(),day8(),A.activity,L.dateSeason(model,day8()),currentWeather(),A.locks);}
function artLook(pieces){
 return '<div class="outfitstrip8">'+pieces.slice(0,5).map(p=>{const g=ix8().by.get(p.item);if(!g)return '';const img=g.details.images?.[0];return '<figure>'+(img?'<img loading="lazy" data-garmentphoto="'+esc(img)+'" alt="'+esc(g.name)+'">':productArt({role:g.role,hex:g.hex,subtype:g.details.subcategory}))+ '<figcaption>'+esc(g.name)+'</figcaption></figure>';}).join('')+'</div>';
}
screen.today8=()=>{
 const cs=L.classes(model,day8()),recorded=s8().entries.filter(e=>e.day===day8()),pool=ix8().active.filter(W.canWear);
 if(!A.manualActivity)A.activity=recorded[0]?.activity||L.eventType(cs[0]?.title||'');
 const looks=dailyLooks();
 return heading8(nav8.today8,model.profile.name+' · '+day8()+' · '+L.dateSeason(model,day8()))+fields8(changeDate8(),select('Activity','todayActivity',L.activities,A.activity,true))+
 panel('Today’s schedule',cs.length||recorded.length?cs.map(c=>label8(c.time,c.title)).join('')+recorded.map(e=>label8(e.time||'Any time',e.title+' · '+e.activity)).join(''):note('No class or outfit entry recorded for this date.'))+
 panel('Weather',note(weatherText8())+fields8(select('Weather station','city8',['Lahore','Faisalabad','Multan','Rawalpindi'],A.city,true),btn('Check current weather','weather8')))+
 (looks.length?looks.map((o,n)=>panel(n?'Alternative '+n:'Primary outfit',artLook(o.pieces)+plain8(o.reason)+tags(o.pieces.map(p=>p.slot))+actionsRow(btn('Assign to calendar','assignLook',String(n)),btn('Record as worn','wearLook',String(n))))).join(''):panel('Owned clothing',note('No complete wearable combination matches these conditions. Review laundry or change the activity.')))+
 panel('Replace a garment',fields8(select('Keep this garment in the new outfit','lock8',[['','Choose garment'],...pool.map(g=>[g.id,g.name+' · '+W.slot(g)])],''))+actionsRow(btn('Apply replacement','addLock'),btn('Clear replacements','clearLocks'))+note(A.locks.map(id=>ix8().by.get(id)?.name).join(', ')||'No fixed garments.'))+
 panel('Grooming and accessories',fields8(label8('Hairstyle',model.lookChoices?.hair||'Unspecified'),label8('Beard',model.lookChoices?.beard||'Unspecified'),label8('Eyewear',model.lookChoices?.frames||'Unspecified'),label8('Optional fragrance',/interview|presentation|lab/i.test(A.activity)?'Fragrance-free for close settings':'Light, low-projection fresh scent if preferred'),label8('Accessories',looks[0]?.pieces.filter(p=>W.slots.slice(6).includes(p.slot)).map(p=>p.name).join(', ')||'No matching owned accessory')));
};
changes.todayActivity=v=>{A.manualActivity=true;A.activity=v;render();};changes.city8=v=>{A.city=v;render();};
actions.weather8=async()=>{if(day8()!==now8())throw Error('The weather service supplies a current reading. Select today.');const result=await native('liveWeather',{city:A.city});A.weather={temp:result.temperature,humidity:result.humidity,rain:result.rain,city:A.city,day:now8()};render();};
actions.addLock=()=>{const g=ix8().by.get(val('lock8'));if(!g)throw Error('Choose a wearable garment.');A.locks=A.locks.filter(k=>W.slot(ix8().by.get(k))!==W.slot(g));A.locks.push(g.id);render();};actions.clearLocks=()=>{A.locks=[];render();};
function seedEntry(){return {id:sid(),day:day8(),time:'09:00',activity:A.activity,title:A.activity,notes:'',grooming:prepare8(),weather:currentWeather()?weatherText8():'',pieces:[],saved:null,source:null,rotation:null};}
actions.assignLook=n=>{A.entryDraft={...seedEntry(),pieces:dailyLooks()[Number(n)].pieces};A.event='';go('calendar8');};
actions.wearLook=async n=>{const o=dailyLooks()[Number(n)],ids=o.pieces.map(p=>p.item),existing=model.ledger.wears.find(w=>w.day===day8()&&[...w.items].sort().join('|')===[...ids].sort().join('|'));if(existing){inform('Already recorded as worn on this date.');return;}
 await native('wardrobeCommand',{rev:model.bookRev,value:{op:'wear',wear:{id:sid(),day:day8(),season:L.dateSeason(model,day8()),title:A.activity,items:ids}}});await reload(true);inform('Wear saved to Digital Wardrobe.');};
const entry8=()=>A.entryDraft||s8().entries.find(e=>e.id===A.event)||null;
function dateRange8(){const d=day8(),start=d.slice(0,7)+'-01',mode=A.calMode;
 if(mode==='Day')return [d,d];if(mode==='Week')return [L.add(d,-((L.wd(d)+6)%7)),L.add(d,6-((L.wd(d)+6)%7))];
 if(mode==='Month')return [start,L.add(L.month(start.slice(0,7),1)+'-01',-1)];
 if(mode==='Upcoming')return [d,L.add(d,89)];
 const count=mode==='Semester'?6:3;return [start,L.add(L.month(start.slice(0,7),count)+'-01',-1)];
}
function savedPieces(outfit){return outfit.pieces.map(p=>({item:p.item,slot:p.slot,name:ix8().by.get(p.item)?.name||ix8().retired.get(p.item)?.name||'Historical garment'}));}
function calendarBody(){
 const [from,to]=dateRange8(),by=new Map();for(const e of s8().entries){if(!by.has(e.day))by.set(e.day,[]);by.get(e.day).push(e);}
 const cells=[];for(let d=from;d<=to;d=L.add(d,1)){
  const es=by.get(d)||[],cs=L.classes(model,d);if(['Semester','Season','Upcoming'].includes(A.calMode)&&!es.length&&!cs.length)continue;
  const entries=es.map(e=>'<button type="button" draggable="true" data-dragentry="'+e.id+'" data-action="editEvent" data-v="'+e.id+'">'+esc((e.time||'Any time')+' · '+e.title)+'</button>').join('');
  const courses=cs.map(c=>'<button class="academic8" data-action="class8" data-v="'+esc(d+'|'+c.id)+'">'+esc(c.time+' '+c.title)+'</button>').join('');
  cells.push('<section class="calCell" data-dropday="'+d+'"><button class="dayHead" data-action="newDay" data-v="'+d+'">'+esc(d.slice(5))+' '+['Sun','Mon','Tue','Wed','Thu','Fri','Sat'][L.wd(d)]+'</button>'+courses+entries+'</section>');
 }return cells.length?'<div class="calgrid8">'+cells.join('')+'</div>':note('No recorded events in this range.');
}
function eventForm(e){const outfit=model.ledger.outfits.find(o=>o.id===e.saved),unavailable=e.pieces.filter(p=>{const g=ix8().by.get(p.item);return !g||!W.canWear(g);});
 const clash=s8().entries.filter(x=>x.id!==e.id&&x.day===e.day&&x.time&&x.time===e.time);
 return panel('Outfit entry',fields8(input('Entry title','evName',e.title),dateBox('Date','evDay',e.day),input('Time','evTime',e.time,'time'),select('Activity','evAct',L.activities,e.activity),select('Assign saved outfit','evOut',[['','Use selected pieces / unassigned'],...model.ledger.outfits.map(o=>[o.id,o.name])],outfit?.id||''))+
 note(attire8(e.pieces))+fields8(label8('Laundry & availability',unavailable.length?attire8(unavailable):e.pieces.length?'Selected garments currently wearable':'No garments assigned'),label8('Calendar overlap',clash.map(x=>x.title).join(', ')||'None for the saved time'))+
 area8('Grooming & preparation','evGroom',e.grooming)+input('Weather observation','evWeather',e.weather)+area8('Notes','evNote',e.notes)+actionsRow(btn('Save calendar entry','saveEvent','','primary'),btn('Close','closeEvent'),s8().entries.some(x=>x.id===e.id)?btn('Remove calendar entry','removeEvent',e.id):''));}
screen.calendar8=()=>heading8(nav8.calendar8,'Class periods come from LIFE X. Select a date to add an outfit, or edit its date to reschedule using the keyboard.')+fields8(changeDate8(),select('View','calMode',['Day','Week','Month','Semester','Season','Upcoming'],A.calMode,true))+actionsRow(btn('Add outfit entry','newDay',day8()),link8('Generate owned outfit','today8'))+(entry8()?eventForm(entry8()):'')+calendarBody();
changes.calMode=v=>{A.calMode=v;render();};
actions.newDay=d=>{A.date=d;A.event='';A.entryDraft=seedEntry();render();$('evName')?.focus();};
actions.class8=v=>{const [d,id]=v.split('|'),c=L.classes(model,d).find(c=>c.id===id),existing=s8().entries.find(e=>e.source===id&&e.day===d);A.date=d;A.event=existing?.id||'';A.entryDraft=existing?null:{...seedEntry(),time:c.time,source:id,title:c.title,activity:L.eventType(c.title)};render();$('evName')?.focus();};
actions.editEvent=id=>{A.event=id;A.entryDraft=null;render();$('evName')?.focus();};
actions.closeEvent=()=>{A.event='';A.entryDraft=null;render();};
actions.saveEvent=async()=>{const old=entry8(),saved=val('evOut'),o=model.ledger.outfits.find(o=>o.id===saved),date=val('evDay'),e={...old,title:val('evName'),day:date,time:val('evTime'),activity:val('evAct'),notes:val('evNote'),grooming:val('evGroom'),weather:val('evWeather'),saved:saved||null,pieces:o?savedPieces(o):old.pieces,source:date===old.day?old.source:null};
 if(!e.title||!date)throw Error('Enter a title and date.');const clash=s8().entries.find(x=>x.id!==e.id&&x.day===date&&x.time===e.time&&e.time);await save8(b=>{const n=b.entries.findIndex(x=>x.id===e.id);if(n<0)b.entries.push(e);else b.entries[n]=e;});A.date=date;A.event=e.id;A.entryDraft=null;render();inform(clash?'Saved. Another activity shares this time.':'Calendar entry saved.');};
actions.removeEvent=async id=>{await save8(b=>{b.entries=b.entries.filter(e=>e.id!==id);for(const o of b.occasions)if(o.entry===id)o.entry=null;});actions.closeEvent();};
async function move8(id,day){await save8(b=>{const e=b.entries.find(e=>e.id===id);if(!e)throw Error('Event unavailable.');e.day=day;e.source=null;});A.entryDraft=null;render();inform('Outfit rescheduled.');}
screen.weekly=()=>heading8(nav8.weekly,'Preview a rotation using your recorded garments, timetable, laundry tasks and repeat preferences.')+
 panel('Rotation settings',fields8(dateBox('Start date','rotStart',A.start||day8()),select('Length','rotLen',['7 days','14 days','30 days','Custom'],A.length||'7 days',true),dateBox('Custom end date','rotEnd',A.end||L.add(day8(),6)),input('Minimum days between garment uses','itemRepeat',s8().settings.itemRepeat,'number','min="0" max="30"'),input('Minimum days between complete repeats','outfitRepeat',s8().settings.outfitRepeat,'number','min="0" max="90"'),input('Laundry cycle, days','laundryDays',s8().settings.laundryDays,'number','min="1" max="60"'))+btn('Save preferences & preview','generateRot')+note('A shorter repeat interval helps a small wardrobe. Skipped dates remain open.'))+
 (A.rotation?panel('Rotation preview',note(A.rotation.rows.length+' outfits · '+A.rotation.skipped.length+' dates left open')+A.rotation.rows.map(e=>label8(e.day,attire8(e.pieces))).join('')+A.rotation.skipped.map(note).join('')+(A.rotation.rows.length?btn('Save rotation to calendar','saveRot','','primary'):'')):'')+
 panel('Saved rotations',s8().rotations.map(r=>label8(r.name,r.start+' – '+r.end)).join('')||note('No rotations saved.'));
changes.rotLen=v=>{A.start=val('rotStart');A.end=val('rotEnd');A.length=v;render();};
actions.generateRot=async()=>{const start=val('rotStart'),length=val('rotLen'),end=length==='Custom'?val('rotEnd'):L.add(start,parseInt(length)-1),settings={itemRepeat:Number(val('itemRepeat')),outfitRepeat:Number(val('outfitRepeat')),laundryDays:Number(val('laundryDays'))};A.start=start;A.end=end;A.length=length;await save8(b=>Object.assign(b.settings,settings));A.rotation=L.rotation(model,ix8(),start,end,sid);A.rotRev=model.bookRev;render();};
actions.saveRot=async()=>{if(model.bookRev!==A.rotRev)throw Error('The wardrobe or planner changed. Generate another preview.');const r=A.rotation;await save8(b=>{b.rotations.push(r.plan);b.entries.push(...r.rows);});A.rotation=null;render();inform('Rotation saved.');};
const occasionKinds=['Presentation','Interview','Meeting','Eid','Wedding','Family gathering','University event','Casual outing','Formal'];
screen.occasion8=()=>heading8(nav8.occasion8,'Prepare an outfit, shoes, accessories and grooming in the time you have available.')+
 panel('Create preparation plan',fields8(input('Event name','occTitle',''),select('Occasion','occKind',occasionKinds,'Presentation'),dateBox('Event date','occDay',day8()),money8('Available spending cap','occBudget',null),select('Saved outfit','occOut',[['','Choose from wearable outfits'],...model.ledger.outfits.map(o=>[o.id,o.name])],''))+input('Optional shopping requirement','occShop','')+btn('Create occasion & outfit entry','makeOcc'))+
 s8().occasions.map(o=>panel(o.title,note(o.day+' · '+L.amount(o.budget)+' · '+(o.shopping||'Use existing clothing'))+note(attire8(s8().entries.find(e=>e.id===o.entry)?.pieces||[]))+'<div class="checks8">'+o.steps.map((step,n)=>'<label><input type="checkbox" data-checkocc="'+o.id+'" data-n="'+n+'" '+(o.done.includes(step)?'checked':'')+'> '+esc(step)+'</label>').join('')+'</div>'+btn('Open outfit entry','occasionEntry',o.entry||''))).join('');
actions.makeOcc=async()=>{const d=val('occDay'),title=val('occTitle'),kind=val('occKind'),cap=L.paisa(val('occBudget'));if(!d||!title)throw Error('Enter an occasion name and date.');
 const o=model.ledger.outfits.find(o=>o.id===val('occOut')),pieces=o?savedPieces(o):L.outfits(model,ix8(),d,kind)[0]?.pieces||[],entry={...seedEntry(),id:sid(),day:d,time:'',activity:kind,title,saved:o?.id||null,pieces},steps=[[7,'Try the outfit and check fit'],[5,'Arrange tailoring if needed'],[2,'Clean shoes and check accessories'],[1,'Prepare clothing and grooming tools'],[0,'Style hair and check grooming']].map(([offset,v])=>(L.add(d,-offset)<now8()?now8():L.add(d,-offset))+' · '+v);
 const occasion={id:sid(),title,day:d,entry:entry.id,steps,done:[],budget:cap,shopping:val('occShop')};await save8(b=>{b.entries.push(entry);b.occasions.push(occasion);});};
actions.occasionEntry=id=>{A.event=id;A.entryDraft=null;go('calendar8');};

