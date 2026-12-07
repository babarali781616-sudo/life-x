'use strict';
globalThis.LifestyleEngine=(()=>{
 const W=WardrobeEngine,E=ColourEngine;
 const categories=['Clothing','Grooming','Footwear','Accessories','Tailoring','Maintenance'],limits=['Monthly','Annual','Summer','Winter',...categories];
 const priorities=['Essential','High priority','Useful','Optional','Luxury','Not recommended at present'];
 const seasons=['Summer 2027','Winter 2027–2028','Summer 2028','Winter 2028–2029','Future season','Eid','Wedding','University semester','Gym','Presentation','Interview'];
 const activities=['University','Presentation','Examination','Practical lab','Interview','Meeting','Gym','University event','Eid','Wedding','Family gathering','Casual outing','Formal'];
 const alerts=['Tomorrow’s outfit','University presentation','Laundry','Alterations','Essential purchases','Budget limits','Product replacement','Price drops','Seasonal preparation','Grooming'];
 const amount=v=>v==null?'Unrecorded':'PKR '+(v/100).toLocaleString('en-PK',{maximumFractionDigits:2});
 function paisa(s){const v=String(s??'').trim();if(!v)return null;if(!/^\d{1,10}(?:\.\d{1,2})?$/.test(v))throw Error('Enter a non-negative PKR amount with up to two decimal places.');const [whole,frac='']=v.split('.'),n=Number(whole)*100+Number(frac.padEnd(2,'0'));if(n>100000000000)throw Error('Amount exceeds the supported range.');return n;}
 const day=d=>d.toISOString().slice(0,10), add=(d,n)=>day(new Date(Date.parse(d+'T12:00:00Z')+n*86400000)), wd=d=>new Date(d+'T12:00:00Z').getUTCDay();
 const month=(m,k)=>{const d=new Date(m+'-01T12:00:00Z');d.setUTCMonth(d.getUTCMonth()+k);return day(d).slice(0,7);};
 const sum=(a,fn)=>a.reduce((s,v)=>s+fn(v),0), open=i=>['Wishlist','Planned','Delayed'].includes(i.status);
 const activeQuote=l=>[...l.history].sort((a,b)=>a.day.localeCompare(b.day)).at(-1);
 const unitPrice=q=>q?.sale??q?.price??null;
 function quoted(b,i){
  const ls=b.listings.filter(l=>l.item===i.id&&!l.comparable).map(activeQuote).filter(q=>q&&q.stock!=='Unavailable');
  const known=ls.filter(q=>q.shipping!=null).sort((a,b)=>(unitPrice(a)+a.shipping)-(unitPrice(b)+b.shipping));
  return known.length?{price:unitPrice(known[0])+known[0].shipping,label:'Recorded price + shipping',day:known[0].day}:i.target!=null?{price:i.target,label:'Personal target estimate'}:ls.length?{price:Math.min(...ls.map(unitPrice)),label:'Recorded price; shipping unknown'}:{price:null,label:'Price unavailable'};
 }
 function finances(b,m){
  const policies=[...b.budgets].sort((a,b)=>a.month.localeCompare(b.month)),rule=t=>policies.filter(p=>p.month<=t).at(-1)||{limits:{},rollover:false};
  const byMonth=new Map();for(const e of b.expenses){const key=e.day.slice(0,7);byMonth.set(key,(byMonth.get(key)||0)+e.total);}
  let carry=0;const first=policies[0]?.month;
  if(first&&first<m)for(let t=first;t<m;t=month(t,1)){const prior=rule(t),next=rule(month(t,1));carry=next.rollover&&prior.limits.Monthly!=null?Math.max(0,prior.limits.Monthly+carry-(byMonth.get(t)||0)):0;}
  const p=rule(m),cap=p.limits.Monthly,yr=m.slice(0,4),rows=b.expenses.filter(e=>e.day.startsWith(m)),year=b.expenses.filter(e=>e.day.startsWith(yr)),spent=sum(rows,e=>e.total),annual=sum(year,e=>e.total);
  const remaining=cap==null?null:cap+carry-spent,yearLeft=p.limits.Annual==null?null:p.limits.Annual-annual,available=[remaining,yearLeft].filter(x=>x!=null);
  const pending=b.items.filter(i=>i.status==='Planned'&&(!i.due||i.due.startsWith(m))),prices=pending.map(i=>quoted(b,i).price);
  const category=Object.fromEntries(categories.map(k=>[k,sum(rows.filter(e=>e.category===k),e=>e.total)]));
  const seasonal={};for(const season of ['Summer','Winter']){let y=Number(yr);if(season==='Winter'&&Number(m.slice(5))<4)y--;const start=season==='Winter'?y+'-10-01':yr+'-04-01',end=season==='Winter'?(y+1)+'-04-01':yr+'-10-01';seasonal[season]=sum(b.expenses.filter(e=>e.season===season&&e.day>=start&&e.day<end),e=>e.total);}
  return {p,carry,rows,year,spent,annual,remaining,yearLeft,available:available.length?Math.min(...available):null,category,seasonal,pending,planned:sum(prices.filter(x=>x!=null),x=>x),unpriced:prices.filter(x=>x==null).length,byMonth};
 }
 const normalized=s=>String(s||'').toLowerCase();
 function scene(m,activity,season,weather){
  const mode=/gym/i.test(activity)?'Gym':/eid|eastern|wedding/i.test(activity)?'Eastern':/formal|present|interview|meeting/i.test(activity)?'Formal':'University';
  const c=W.context(mode,m.seasonal);c.occasion=mode==='Gym'?'Gym':mode==='Eastern'?(/wedding/i.test(activity)?'Wedding':'Eid'):mode==='Formal'?'Formal':'University';
  if(season){c.season=season;if(season!==m.seasonal.season)c.temp=({Winter:14,Summer:33,Monsoon:30,Autumn:24,Spring:22})[season]??22;}
  if(weather&&Number.isFinite(weather.temp)){c.temp=weather.temp;c.humidity=weather.humidity??c.humidity;}
  return c;
 }
 function candidate(i,m){return {id:'proposal',name:i.name,role:i.role,hex:i.hex,details:{...m.itemDefaults,category:i.role==='Top'?'Tops':i.role==='Shoes'?'Footwear':i.role==='Trousers'?'Trousers':'Accessories',subcategory:i.subtype,system:/kurta|kameez|waistcoat/i.test(i.subtype)?'Eastern':'Unspecified',fabric:i.fabric,fit:i.fit,seasons:i.season?[i.season]:[],occasions:[],colourKnown:true}};}
 function simulate(i,m,index,c){
  const g=candidate(i,m),slot=W.slot(g),wearable=index.active.filter(v=>!W.conflict(v,c)),same=index.active.filter(v=>v.role===g.role&&normalized(v.details.subcategory)===normalized(g.details.subcategory));
  const close=same.filter(v=>v.details.colourKnown&&Math.hypot(...E.lab(g.hex).map((x,n)=>x-E.lab(v.hex)[n]))<18);
  let combos=[];if(['Clothing','Footwear','Accessories'].includes(i.category)&&!W.conflict(g,c)){
   if([W.slots[1],W.slots[2],W.slots[5]].includes(slot))combos=W.combinations([g,...wearable],c,120,g.id);
   else combos=W.combinations(wearable.filter(o=>W.harmonize(o,g)),c,120).map(ids=>[...ids,g.id]);
  }
  const companions=[...new Set(combos.flat().filter(id=>id!==g.id))].map(id=>index.by.get(id)).filter(Boolean);
  const accessories=wearable.filter(v=>W.slots.slice(6).includes(W.slot(v))&&combos.some(ids=>ids.every(id=>W.harmonize(v,id===g.id?g:index.by.get(id))))).slice(0,8);
  return {g,same,close,combos,companions,accessories};
 }
 function assess(i,m,index,c,fin){
  const b=m.shopping,z=simulate(i,m,index,c),estimate=quoted(b,i),cost=estimate.price,categoryRoom=fin.p.limits[i.category]==null?null:fin.p.limits[i.category]-fin.category[i.category],seasonRoom=fin.p.limits[i.season]==null?null:fin.p.limits[i.season]-fin.seasonal[i.season];
  const rooms=[fin.available,categoryRoom,seasonRoom].filter(n=>n!=null),room=rooms.length?Math.min(...rooms):null;
  const inSeason=!i.season||i.season===c.season,need=z.same.some(g=>/repair|tailor|worn out/i.test(g.details.status+' '+g.details.condition)),duplicate=z.close.some(g=>W.canWear(g)),cover=z.same.some(W.canWear),fab=FabricBook.byName[i.fabric];
  const reasons=[duplicate?'A close wearable alternative is already owned.':need?'A similar piece needs repair or replacement.':cover?'An owned piece already fills this role.':'No owned match in this subcategory.',z.combos.length+' checked complete combinations (up to 120).',room==null?'No applicable spending cap set.':cost==null?'Price unknown; affordability remains open.':cost>room?'The recorded cost exceeds remaining funds.':'The recorded cost fits the available budget.',inSeason?'Useful for the selected season.':'Selected season differs from this garment.',fab?fab.advantage+' · '+fab.care:'Check material, comfort and care in person.',(m.profile.styles.join(', ')||'Personal style unspecified')+' · '+(m.fitGuidance||'Try on for movement.')];
  const basicGap=[W.slots[1],W.slots[2],W.slots[5]].includes(W.slot(z.g))&&!index.active.some(g=>W.slot(g)===W.slot(z.g)&&!W.conflict(g,c));
  let tier=duplicate||room!=null&&(room<=0||cost!=null&&cost>room)?5:(basicGap||need&&!cover)&&inSeason?0:!cover&&inSeason&&z.combos.length>=2?1:z.combos.length&&inSeason?2:3;
  if(tier===3&&/cashmere|luxury|designer/i.test(i.fabric+' '+i.name))tier=4;
  return {...z,cost,estimate,priority:priorities[tier],reasons,per:cost!=null&&z.combos.length?Math.round(cost/z.combos.length):null};
 }
 function recommendations(m,index,season,activity='University'){
  const ctx=scene(m,activity,season),f=finances(m.shopping,(m.calendarDay||day(new Date())).slice(0,7));
  return W.gaps(index,ctx,m.itemDefaults).map(r=>{const g=r.g,i={name:g.name,category:g.role==='Shoes'?'Footwear':W.slots.slice(6).includes(W.slot(g))?'Accessories':'Clothing',role:g.role,subtype:g.details.subcategory,hex:g.hex,fabric:g.details.fabric,fit:g.details.fit,season:g.details.seasons[0]||'',occasion:activity,target:r.estimate==null?null:Math.round(r.estimate*100),status:'Planned',notes:'',due:'',url:'',priority:'Useful'};
   const a=assess(i,m,index,ctx,f);return {i:{...i,priority:a.priority,reason:a.reasons.slice(0,3).join(' ')},a};}).filter(r=>!m.shopping.dismissed.includes(r.i.name)).sort((a,b)=>priorities.indexOf(a.a.priority)-priorities.indexOf(b.a.priority)||b.a.combos.length-a.a.combos.length);
 }
 function classes(m,date){
  const w=wd(date),rows=(m.timetable||[]).flatMap(c=>(c.periods||[]).filter(p=>p.weekday===w+1).map(p=>({id:c.id+'/'+p.id,title:c.name,time:p.time,day:date})));
  for(const t of m.scheduleActivities||[]){
   if(t.day?t.day!==date:t.weekend!==[0,6].includes(w))continue;
   if(!rows.some(r=>r.time===t.time&&normalized(r.title)===normalized(t.title)))rows.push({...t,day:date});
  }
  return rows.sort((a,b)=>(a.time||'99').localeCompare(b.time||'99'));
 }
 function dateSeason(m,date){
  if(date.slice(0,7)===(m.calendarDay||day(new Date())).slice(0,7))return m.seasonal.season;
  return ['Winter','Winter','Spring','Spring','Summer','Summer','Monsoon','Monsoon','Monsoon','Autumn','Winter','Winter'][Number(date.slice(5,7))-1];
 }
 const signature=pieces=>pieces.map(p=>p.item).sort().join('|');
 function eventType(text){return /present/i.test(text)?'Presentation':/exam|quiz/i.test(text)?'Examination':/lab|practical/i.test(text)?'Practical lab':/interview/i.test(text)?'Interview':/meeting/i.test(text)?'Meeting':/gym|workout|training/i.test(text)?'Gym':/university event|seminar/i.test(text)?'University event':'University';}
 function outfits(m,index,date,activity,season,weather,locks=[],prior=[],rotate=false){
  const c=scene(m,activity,season||dateSeason(m,date),weather),b=m.shopping,s=b.settings,p=m.profile,blocked=new Set(b.maintenance.filter(t=>due(t,date)&&['Laundry','Repair','Tailoring','Seasonal storage'].includes(t.kind)).map(t=>t.garment));
  const wearHistory=rotate?index.ledger.wears.map(w=>({day:w.day,pieces:w.items.map(id=>({item:id,slot:index.by.has(id)?W.slot(index.by.get(id)):''}))})):[];
  const before=[...b.entries,...prior,...wearHistory].filter(e=>e.day<date&&e.day>=add(date,-Math.max(s.itemRepeat,s.outfitRepeat,s.laundryDays)));
  const elapsed=(d)=>Math.round((Date.parse(date)-Date.parse(d))/86400000);
  const wornBefore=new Set(before.filter(e=>elapsed(e.day)<s.itemRepeat).flatMap(e=>e.pieces.map(p=>p.item))),recent=new Set(before.filter(e=>elapsed(e.day)<s.outfitRepeat).map(e=>signature(e.pieces.filter(p=>[W.slots[1],W.slots[2],W.slots[5]].includes(p.slot)))));
  const pool=index.active.filter(g=>!blocked.has(g.id)&&!W.conflict(g,c)&&(!rotate||!wornBefore.has(g.id)));
  const scores=new Map(pool.map(g=>[g.id,W.score(g,c,index,p,m.notebook,date)-(rotate?before.filter(e=>elapsed(e.day)<=s.laundryDays&&e.pieces.some(p=>p.item===g.id)).length*5:0)]));
  const sorted=pool.sort((a,b)=>(locks.includes(b.id)?1:0)-(locks.includes(a.id)?1:0)||scores.get(b.id)-scores.get(a.id));
  const rows=W.combinations(sorted,c,180),result=[];
  for(const ids of rows){
   if(rotate&&recent.has([...ids].sort().join('|')))continue;
   const core=ids.map(id=>index.by.get(id)),extra=sorted.filter(g=>!core.includes(g)&&!([W.slots[1],W.slots[2],W.slots[5]].includes(W.slot(g)))&&core.every(o=>W.harmonize(g,o)));
   const chosen=[...core],slots=new Set(core.map(W.slot));
   for(const g of extra){const slot=W.slot(g);if(!slots.has(slot)&&(locks.includes(g.id)||W.slots.slice(6).includes(slot)||c.temp<20)&&chosen.every(o=>W.harmonize(g,o))){chosen.push(g);slots.add(slot);}}
   if(!locks.every(id=>chosen.some(g=>g.id===id)))continue;
   result.push({pieces:chosen.map(g=>({item:g.id,name:g.name,slot:W.slot(g)})),score:sum(core,g=>scores.get(g.id)),reason:W.factors(chosen.map(g=>({item:g.id,slot:W.slot(g)})),index,c,p,m.notebook).slice(0,3).map(v=>v.join(' · ')).join(' / ')});
   if(result.length>=6)break;
  }
  return result.sort((a,b)=>b.score-a.score).slice(0,3);
 }
 function rotation(m,index,start,end,uid){
  if(!start||!end||end<start||end>add(start,365))throw Error('Choose a forward date range of up to 366 days.');
  const id=uid(),rows=[],skipped=[];
  for(let d=start;d<=end;d=add(d,1)){
   const academic=classes(m,d)[0],act=eventType(academic?.title||''),time=academic?.time||'09:00',source=academic?.id||'rotation';
   if(m.shopping.entries.some(e=>e.day===d&&(e.time===time||e.source===source))){skipped.push(d+' · already planned');continue;}
   const look=outfits(m,index,d,act,null,null,[],rows,true)[0];
   if(!look){skipped.push(d+' · availability or repeat interval');continue;}
   rows.push({id:uid(),day:d,time,activity:act,title:academic?.title||'Daily rotation',notes:'',weather:'',grooming:'',source,rotation:id,pieces:look.pieces});
  }
  return {plan:{id,name:'Outfit rotation',start,end},rows,skipped};
 }
 function due(t,date){if(t.done||t.day>date||t.rest.includes(wd(date)))return false;const diff=Math.round((Date.parse(date)-Date.parse(t.day))/86400000);return diff===0||t.interval>0&&diff%t.interval===0;}
 function report(m,index,period){
  const b=m.shopping,ex=b.expenses.filter(e=>e.day.startsWith(period)),wears=index.ledger.wears.filter(w=>w.day.startsWith(period)),counts=new Map();
  for(const w of wears)for(const id of w.items)counts.set(id,(counts.get(id)||0)+1);
  const contexts=new Map();for(const w of wears)for(const id of w.items){if(!contexts.has(id))contexts.set(id,new Set());contexts.get(id).add([...w.items].sort().join('|'));}
  const rows=[['Period',period],['Recorded spending (PKR)',sum(ex,e=>e.total)/100],...categories.map(c=>[c+' expenditure (PKR)',sum(ex.filter(e=>e.category===c),e=>e.total)/100]),['Completed purchases / recorded expenses',ex.length],['Open planned purchases',b.items.filter(i=>i.status==='Planned').length]];
  for(const e of ex)rows.push(['Expense',e.name,e.day,e.category,e.total/100]);
  for(const i of b.items.filter(i=>i.status==='Planned'))rows.push(['Planned',i.name,i.due||'Undated',i.priority]);
  const garments=[...index.items].sort((a,b)=>(counts.get(b.id)||0)-(counts.get(a.id)||0));
  for(const g of garments){const life=W.usage(index,g.id).count,cpw=W.costPerWear(g,life);rows.push(['Garment',g.name,'Wears in period',counts.get(g.id)||0,'Distinct worn outfits',contexts.get(g.id)?.size||0,'Lifetime PKR/wear',cpw==null?'Unrecorded':Number(cpw.toFixed(2))]);for(const v of [...g.details.care,...g.details.alterations].filter(v=>v.day.startsWith(period)))rows.push(['Maintenance',g.name,v.day,v.text]);}
  for(const g of index.ledger.retired.filter(g=>counts.has(g.id)))rows.push(['Historical garment',g.name,'Wears in period',counts.get(g.id)]);
  for(const k of ['Summer','Winter','Transitional'])rows.push(['Current seasonal coverage',k,index.active.filter(g=>g.details.seasons.includes(k)||g.details.seasons.includes('All seasons')).length]);
  return rows;
 }
 function csv(rows){return '\uFEFF'+rows.map(r=>r.map(v=>{let s=String(v??'');if(typeof v==='string'&&/^[\s]*[=+@-]/.test(s))s="'"+s;return '"'+s.replace(/"/g,'""')+'"';}).join(',')).join('\r\n');}
 return {categories,limits,priorities,seasons,activities,alerts,amount,paisa,day,add,wd,month,sum,open,activeQuote,unitPrice,quoted,finances,scene,assess,simulate,recommendations,classes,dateSeason,eventType,outfits,rotation,due,report,csv};
})();
