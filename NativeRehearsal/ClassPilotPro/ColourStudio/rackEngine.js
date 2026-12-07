'use strict';
globalThis.WardrobeEngine=(()=>{
 const E=ColourEngine,C=ColourCatalogue;
 const catalogue={
  'Tops':['Casual shirt','Formal shirt','Oxford shirt','Linen shirt','Polo shirt','Crew-neck T-shirt','Henley T-shirt','Overshirt','Sweatshirt','Hoodie'],
  'Trousers':['Chinos','Jeans','Formal trousers','Linen trousers','Pleated trousers','Cargo trousers','Joggers','Shorts'],
  'Winter clothing':['Sweater','Sweater vest','Quarter-zip sweater','Cardigan','Jacket','Blazer','Coat','Thermal clothing'],
  'Eastern clothing':['Shalwar kameez','Kurta','Eastern trousers','Waistcoat','Traditional formalwear'],
  'Footwear':['Sneakers','Loafers','Formal shoes','Boots','Sandals','Peshawari chappal','Khussa','Gym shoes'],
  'Accessories':['Watch','Belt','Eyeglasses','Sunglasses','Bag','Ring','Scarf','Cap','Tie']
 };
 const slots=['Base layer','Shirt or T-shirt','Trousers','Sweater','Jacket or coat','Footwear','Belt','Watch','Eyewear','Bag','Additional accessories'];
 const statuses=['Available','Recently worn','Needs washing','Washing','Drying','Needs ironing','Needs repair','At tailor','Archived'];
 const modes=['University','Summer','Winter','Eastern','Smart casual','Old Money','Minimalist','Formal','Gym','Random compatible'];
 const starters=[['White shirt','Tops','Casual shirt','White'],['Light olive trousers','Trousers','Chinos','Light olive'],['White sneakers','Footwear','Sneakers','White'],['Light cream kurta','Eastern clothing','Kurta','Cream'],['Light maroon shirt','Tops','Casual shirt','Maroon']];
 const suggestions=[['Navy polo','Tops','Polo shirt','Navy blue','Piqué cotton','Summer','Useful'],['Charcoal sweater vest','Winter clothing','Sweater vest','Charcoal','Cotton-rich fine knit','Winter','Optional'],['Beige chinos','Trousers','Chinos','Beige','Lightweight cotton twill','Summer','Essential'],['Cream linen shirt','Tops','Linen shirt','Cream','Linen','Summer','Useful'],['Brown loafers','Footwear','Loafers','Medium brown','Smooth leather','Spring','Useful'],['Navy quarter-zip sweater','Winter clothing','Quarter-zip sweater','Navy blue','Merino wool','Winter','Luxury'],['Dark brown waistcoat','Eastern clothing','Waistcoat','Dark brown','Wool blend','Winter','Optional']];
 const mappedRole={Tops:'Top',Trousers:'Trousers','Winter clothing':'Layer','Eastern clothing':'Top',Footwear:'Shoes',Accessories:'Bag'};
 function role(cat,sub){if(sub==='Eastern trousers')return 'Trousers';if(['Overshirt','Hoodie','Sweatshirt','Waistcoat'].includes(sub))return 'Layer';if(sub==='Thermal clothing')return 'Top';return ({Watch:'Watch',Belt:'Belt',Eyeglasses:'Glasses',Sunglasses:'Glasses'}[sub]||mappedRole[cat]||'Top');}
 function slot(g){
  const d=g.details,k=d.subcategory;if(k==='Thermal clothing')return slots[0];
  if(g.role==='Layer')return /sweater|cardigan|sweatshirt|hoodie/i.test(k||g.name)?slots[3]:slots[4];
  if(d.category==='Accessories'&&!['Watch','Belt','Eyeglasses','Sunglasses','Bag'].includes(k)&&k)return slots[10];
  return {Top:slots[1],Trousers:slots[2],Shoes:slots[5],Belt:slots[6],Watch:slots[7],Glasses:slots[8],Bag:slots[9]}[g.role]||slots[10];
 }
 const canWear=g=>statuses.slice(0,2).includes(g.details.status);
 const fullSuit=g=>g?.details.subcategory==='Shalwar kameez';
 function normalize(g,defaults){return {...g,details:{...defaults,category:({Top:'Tops',Layer:'Winter clothing',Trousers:'Trousers',Shoes:'Footwear'})[g.role]||'Accessories',...g.details}};}
 const norm=s=>String(s||'').toLowerCase().trim();
 function build(raw,ledger,defaults){
  const items=raw.map(g=>normalize(g,defaults)),by=new Map(items.map(g=>[g.id,g])),retired=new Map(ledger.retired.map(g=>[g.id,g])),stats=new Map(),tokens=new Map();
  for(const w of ledger.wears)for(const id of w.items){const a=stats.get(id)||{count:0,last:''};a.count++;if(a.last<w.day)a.last=w.day;stats.set(id,a);}
  const cols=new Map(ledger.collections.map(c=>[c.id,c.name])),labels=new Map();
  for(const g of items){const d=g.details;if(d.colourKnown&&!labels.has(g.hex))labels.set(g.hex,E.nearest(g.hex).name);tokens.set(g.id,norm([g.name,labels.get(g.hex),...d.secondary,d.category,d.subcategory,d.brand,d.fabric,d.pattern,d.size,d.fit,g.hex,...d.tags,...d.styles,...d.seasons,...d.occasions,...d.collections.map(i=>cols.get(i)||'')].join(' ')));}
  return {items,by,retired,stats,tokens,ledger,active:items.filter(g=>g.details.status!=='Archived')};
 }
 function search(index,q={}){
  const bits=norm(q.text).split(/\s+/).filter(Boolean);
  return index.items.filter(g=>{const d=g.details;return (q.status?d.status===q.status:q.archived||d.status!=='Archived')&&(!q.category||d.category===q.category)&&(!q.season||d.seasons.includes(q.season))&&(!q.favourite||d.favourite)&&(!q.collection||d.collections.includes(q.collection))&&bits.every(k=>index.tokens.get(g.id).includes(k));});
 }
 function usage(ix,id){return ix.stats.get(id)||{count:0,last:''};}
 function costPerWear(g,count){return g.details.price!=null&&count>0?g.details.price/count:null;}
 function stats(ix){
  const active=ix.active,counts=Object.fromEntries(statuses.map(s=>[s,0]));for(const g of ix.items)counts[g.details.status]++;
  const collections=new Map(ix.ledger.collections.map(c=>[c.id,c.name]));
  const inSeason=(g,s)=>g.details.seasons.includes(s)||g.details.seasons.includes('All seasons')||g.details.collections.some(id=>(collections.get(id)||'').toLowerCase().startsWith(s.toLowerCase()+' '));
  const sorted=active.slice().sort((a,b)=>usage(ix,b.id).count-usage(ix,a.id).count);
  return {clothes:active.filter(g=>!['Footwear','Accessories'].includes(g.details.category)).length,shoes:active.filter(g=>g.details.category==='Footwear').length,accessories:active.filter(g=>g.details.category==='Accessories').length,
   summer:active.filter(g=>inSeason(g,'Summer')).length,winter:active.filter(g=>inSeason(g,'Winter')).length,eastern:active.filter(g=>g.details.system==='Eastern'||g.details.category==='Eastern clothing').length,western:active.filter(g=>g.details.system==='Western').length,
   favourites:active.filter(g=>g.details.favourite),frequent:sorted.filter(g=>usage(ix,g.id).count>0).slice(0,5),rare:sorted.slice().reverse().slice(0,5),recent:active.filter(g=>g.details.added).sort((a,b)=>b.details.added.localeCompare(a.details.added)).slice(0,5),counts,
   priced:ix.items.filter(g=>g.details.price!=null).length,spend:ix.items.reduce((s,g)=>s+(g.details.price||0),0),organized:active.filter(g=>g.details.collections.length||g.details.tags.length).length,saved:ix.ledger.outfits.length};
 }
 function harmonize(a,b){
  if(!a.details.colourKnown||!b.details.colourKnown)return true;
  const [ha,sa,la]=E.hsl(a.hex),[hb,sb,lb]=E.hsl(b.hex),delta=Math.min(Math.abs(ha-hb),360-Math.abs(ha-hb));
  return !(sa>.59&&sb>.59&&Math.min(la,lb)>.24&&delta>12&&delta<55);
 }
 const temperatures=new Map();
 function colourTemp(hex){if(!temperatures.has(hex)){if(temperatures.size>=512)temperatures.delete(temperatures.keys().next().value);temperatures.set(hex,E.nearest(hex).temp);}return temperatures.get(hex);}
 const seasonTags=s=>s==='Spring'||s==='Autumn'?[s,'Transitional','All seasons']:[s,'All seasons'];
 function conflict(g,c){
  const d=g.details;
  if(!canWear(g))return d.status;
  if(d.low!=null&&c.temp<d.low||d.high!=null&&c.temp>d.high)return 'Outside recorded temperature range';
  if(d.seasons.length&&!seasonTags(c.season).some(v=>d.seasons.includes(v)))return 'Outside recorded season';
  const occ=norm(c.occasion),tags=d.occasions.map(norm);
  if(tags.length&&!tags.includes(occ)&&!tags.includes('any')&&!(occ==='university'&&tags.includes('everyday')))return 'Different recorded occasion';
  if(c.mode==='Eastern'&&slot(g)===slots[1]&&d.system!=='Eastern'&&d.category!=='Eastern clothing'&&d.system!=='Fusion')return 'Western base for Eastern mode';
  if(c.mode==='Gym'&&/formal|blazer|loafers|khussa/i.test(d.subcategory))return 'Formal piece for training';
  if(c.mode==='Formal'&&/shorts|gym shoes|hoodie|joggers/i.test(d.subcategory))return 'Training or casual cut';
  const f=FabricBook.byName[d.fabric];if(c.temp>=32&&f?.warmth>=4&&[slots[1],slots[3],slots[4]].includes(slot(g)))return 'Insulating cloth in high heat';
  return '';
 }
 function score(g,c,ix,profile,n,today){
  const d=g.details,counts=usage(ix,g.id),f=FabricBook.byName[d.fabric];
  let result=0;if(d.favourite)result+=2;if(d.colourKnown&&n.tested.includes(g.hex))result+=4;if(d.colourKnown&&n.favourites.includes(g.hex))result+=2;
  if(d.colourKnown&&profile.traits?.season){const scheme=C.seasons.find(x=>x.name===profile.traits.season);if(scheme&&scheme.primary.some(x=>C.byName[x].hex===g.hex))result+=3;}
  if(d.colourKnown&&['warm','cool','neutral'].includes(norm(profile.undertone))&&colourTemp(g.hex)===norm(profile.undertone))result+=1;
  if(d.styles.map(norm).includes(norm(c.mode)))result+=5;if(d.styles.some(s=>profile.styles.map(norm).includes(norm(s))))result+=2;
  if(d.seasons.includes(c.season))result+=2;if(d.occasions.map(norm).includes(norm(c.occasion)))result+=3;
  if(f){if(c.humidity>=68)result+=f.dry*.6;if(c.temp>=27)result+=f.air*.6;if(c.temp<14)result+=f.warmth*.6;}
  if(profile.body==='Trapezoid'&&/regular|tailored/i.test(d.fit))result+=1;
  if(c.temp>=28&&/tight|slim/i.test(d.fit))result-=2;
  if(counts.last){const days=(Date.parse(today)-Date.parse(counts.last))/86400000;if(days>=0&&days<=3)result-=4;}
  if(c.tolerance==='Runs hot'&&f)result+=f.air*.35;
  if(c.tolerance==='Runs cold'&&f&&c.temp<=20)result+=f.warmth*.35;
  for(const [key,cm] of Object.entries(d.measurements||{})){
   const part=key.toLowerCase(),body=profile.bodyMeasures?.[part];if(!body||!['chest','waist','hips'].includes(part))continue;
   const ease=cm-body;if(ease<0)result-=4;else if(ease<=16)result+=1;
  }
  return result;
 }
 function context(mode,s){const season=mode==='Summer'||mode==='Winter'?mode:s.season;return {mode,season,tolerance:s.tolerance,temp:season===s.season?s.temperature:season==='Winter'?13:31,humidity:s.humidity,occasion:mode==='Gym'?'Gym':mode==='Formal'?'Formal':mode==='Eastern'?'Everyday':['University','Summer','Winter'].includes(mode)?'University':s.activity};}
 function generate(ix,c,p,n,locks=[],today='',random=Math.random){
  const pieces=[],missing=[],used=new Set(),ranked=new Map(),locked=new Map(locks.map(x=>[x.slot,x]));
  for(const g of ix.active){
   if(conflict(g,c))continue;const k=slot(g);if(!ranked.has(k))ranked.set(k,[]);
   ranked.get(k).push({g,v:score(g,c,ix,p,n,today)+(c.mode==='Random compatible'?8:.9)*random()-(c.previous?.includes(g.id)?1.1:0)});
  }
  for(const a of ranked.values())a.sort((x,y)=>y.v-x.v);
  // Seek a full base before settling for a partial outfit. Identical colours are interchangeable for harmony.
  const core=[slots[1],slots[2],slots[5]],fixedValues=[...locked.values()].map(v=>ix.by.get(v.item)).filter(Boolean);
  function choices(k){
   const fixed=locked.get(k);if(fixed){const g=ix.by.get(fixed.item);return g&&!conflict(g,c)?[g]:[];}
   const seen=new Set(),out=[];
   for(const {g} of ranked.get(k)||[]){
    const key=(g.details.colourKnown?g.hex:'unknown')+(fullSuit(g)?'/suit':'');
    if(!seen.has(key)&&fixedValues.every(f=>harmonize(f,g))){seen.add(key);out.push(g);if(out.length===48)break;}
   }
   return out;
  }
  const [tops,bottoms,shoes]=core.map(choices),base=new Map();
  searchBase:for(const t of tops)for(const b of (fullSuit(t)&&!locked.has(slots[2])?[null]:bottoms)){
   if(b&&!harmonize(t,b))continue;
   for(const f of shoes)if(harmonize(t,f)&&(!b||harmonize(b,f))){
    base.set(slots[1],t);if(b)base.set(slots[2],b);base.set(slots[5],f);break searchBase;
   }
  }
  const required=[slots[1],slots[2],slots[5]],order=[slots[1],slots[2],slots[5],...(c.temp<=20?[slots[3]]:[]),...(c.temp<=12?[slots[4]]:[]),...slots.slice(6),...locked.keys()];
  for(const k of new Set(order)){
   if(k===slots[2]&&pieces.some(v=>fullSuit(ix.by.get(v.item)))&&!locked.has(k))continue;
   const fixed=locked.get(k);let g;
   if(fixed){g=ix.by.get(fixed.item);if(!g||conflict(g,c)){missing.push(k+' · locked garment unavailable or unsuitable');continue;}}
   else if(base.has(k)){g=base.get(k);}
   else {const chosen=(ranked.get(k)||[]).find(x=>!used.has(x.g.id)&&pieces.every(i=>harmonize(x.g,ix.by.get(i.item)))&&[...locked.values()].every(i=>!ix.by.has(i.item)||harmonize(x.g,ix.by.get(i.item))));g=chosen?.g;}
   if(g&&!used.has(g.id)){pieces.push({slot:k,item:g.id});used.add(g.id);}else if(required.includes(k)||(k===slots[3]&&c.temp<=14)||(k===slots[4]&&c.temp<=8))missing.push(k);
  }
  return {pieces,missing};
 }
 function factors(pieces,ix,c,p,n){
  const chosen=pieces.map(v=>ix.by.get(v.item)),owned=chosen.filter(Boolean),absent=chosen.length-owned.length,unavailable=owned.filter(g=>!canWear(g)),conflicts=owned.filter(g=>conflict(g,c));
  const clash=owned.flatMap((a,i)=>owned.slice(i+1).filter(b=>!harmonize(a,b)).map(b=>a.name+' / '+b.name));
  const fitted=owned.filter(g=>g.details.fit),fabrics=owned.filter(g=>FabricBook.byName[g.details.fabric]),matches=owned.filter(g=>g.details.styles.some(x=>p.styles.map(norm).includes(norm(x))));
  const top=owned.find(g=>slot(g)===slots[1]),leg=owned.find(g=>slot(g)===slots[2]),shoes=owned.find(g=>slot(g)===slots[5]);
  const known=owned.filter(g=>g.details.colourKnown),liked=known.filter(g=>n.tested.includes(g.hex)||n.favourites.includes(g.hex));
  return [
   ['Colour harmony',clash.length?'Review '+clash.join(', '):known.length>=2?'Recorded colours can share a base. '+(liked.length?liked.map(x=>x.name).join(', ')+' uses a saved personal colour.':'Try the top near your face in daylight.'):'Record two colours to compare them.'],
   ['Fit and proportions',fitted.length?fitted.map(g=>g.name+' · '+g.details.fit).join(', ')+'. '+(p.body==='Trapezoid'?'Check natural shoulder placement and room through the waist.':'Check reach and seated ease in the chosen cut.'):'Fit is unrecorded. Add the cut or measurements after a fitting.'],
   ['Season and temperature',conflicts.length?conflicts.map(g=>g.name+' · '+conflict(g,c)).join(', '):owned.length?'No recorded constraint excludes '+c.temp+' °C in '+c.season+'.':'Select a garment to compare conditions.'],
   ['Fabric coordination',fabrics.length?fabrics.map(g=>g.details.fabric).join(', ')+'. '+(c.humidity>=68?'Prioritize drying speed and ventilation.':'Check how the layers move together.'):'Add fabric information to assess warmth and drying.'],
   ['Layering',top&&(leg||fullSuit(top))&&shoes?'Top, lower garment and footwear are covered. '+(c.temp<=14&&!pieces.some(x=>x.slot===slots[3]||x.slot===slots[4])?'Consider an insulating layer.':'Arrange the outer layer above the base.'):'Check the top, lower garment and footwear positions.'],
   ['Occasion',owned.filter(g=>g.details.occasions.length).map(g=>g.name+' · '+g.details.occasions.join('/')).join(', ')||'Occasion tags are unrecorded. Compare the outfit with the dress code.'],
   ['Personal style',matches.length?matches.map(x=>x.name).join(', ')+' matches your saved style preferences.':'Your preferred directions include '+(p.styles.join(', ')||'the style you choose')+'. You can keep a different pairing.'],
   ['Availability',absent||unavailable.length?[absent?absent+' deleted piece(s)':'',...unavailable.map(g=>g.name+' · '+g.details.status)].filter(Boolean).join(', '):owned.length?'All selected items are currently wearable.':'No owned pieces selected.']
  ];
 }
 function combinations(items,c,cap=40,must=null){
  const groups=new Map();for(const g of items){if(conflict(g,c))continue;const k=slot(g);if(!groups.has(k))groups.set(k,[]);groups.get(k).push(g);}
  const limit=28,priority=list=>must?[...list.filter(x=>x.id===must),...list.filter(x=>x.id!==must)]:list;
  const choices=k=>priority(groups.get(k)||[]).slice(0,limit);
  const out=[];
  for(const top of choices(slots[1]))for(const bottom of (fullSuit(top)?[null]:choices(slots[2])))for(const foot of choices(slots[5])){
   const combo=[top,bottom,foot].filter(Boolean);
   if(must&&!combo.some(g=>g.id===must))continue;
   if(combo.every((a,i)=>combo.slice(i+1).every(b=>harmonize(a,b))))out.push(combo.map(g=>g.id));
   if(out.length>=cap)return out;
  }
  return out;
 }
 function capsule(ix,count,c,p,n,today){
  const pool=ix.active.filter(g=>!conflict(g,c)).map(g=>({g,v:score(g,c,ix,p,n,today)})).sort((a,b)=>b.v-a.v).map(x=>x.g);
  const selected=[],ids=new Set(),add=g=>{if(g&&selected.length<count&&!ids.has(g.id)){selected.push(g);ids.add(g.id);}};
  const by=new Map(pool.map(g=>[g.id,g])), core=[slots[1],slots[2],slots[5]];
  const shortlist=core.flatMap(k=>pool.filter(g=>slot(g)===k).slice(0,12));
  const combos=combinations(shortlist,c,1800);
  const seed=combos.find(row=>row.length<=count);if(seed)seed.forEach(id=>add(by.get(id)));
  if(c.temp<=20)add(pool.find(g=>slot(g)===slots[3]));if(c.temp<=12)add(pool.find(g=>slot(g)===slots[4]));
  while(selected.length<count){
   const gain=new Map();
   for(const row of combos){
    const remaining=row.filter(id=>!ids.has(id));
    if(remaining.length===1){const id=remaining[0];gain.set(id,(gain.get(id)||0)+1);}
   }
   if(!gain.size)break;
   const best=[...gain].reduce((a,b)=>a[1]>=b[1]?a:b)[0];add(by.get(best));
  }
  pool.forEach(add);return {selected,combos:combinations(selected,c,30),shortfall:Math.max(0,count-selected.length)};
 }
 function gaps(ix,c,defaults){
  return suggestions.map(([name,cat,sub,col,fabric,season,priority],i)=>{
   const g=normalize({id:'suggestion-'+i,name,role:role(cat,sub),hex:E.value(col),details:{category:cat,subcategory:sub,fabric,fit:'Regular',seasons:[season]}},defaults);
   const similar=ix.active.filter(x=>x.details.subcategory===sub),duplicate=similar.find(x=>x.details.colourKnown&&Math.hypot(...E.lab(g.hex).map((v,j)=>v-E.lab(x.hex)[j]))<18);
   const ctx={...c,season,temp:season==='Winter'?13:season==='Summer'?31:23,mode:'University',occasion:'University'},eligible=ix.active.filter(x=>!conflict(x,ctx)&&harmonize(x,g));
   let combos;
   if([slots[1],slots[2],slots[5]].includes(slot(g)))combos=combinations([g,...eligible],ctx,30,g.id);
   else combos=combinations(eligible,ctx,30).map(ids=>[...ids,g.id]);
   const price=similar.filter(x=>x.details.price!=null).map(x=>x.details.price).sort((a,b)=>a-b);
   const core=[slots[1],slots[2],slots[5]].includes(slot(g));
   const covered=eligible.some(x=>slot(x)===slot(g));
   const rankedPriority=duplicate?'Already covered':!combos.length?'Optional':core&&!covered?'Essential':priority==='Essential'?'Useful':priority;
   return {g,priority:rankedPriority,duplicate,companions:[...new Set(combos.flat().filter(id=>id!==g.id))],combos,estimate:price.length?(price[Math.floor((price.length-1)/2)]+price[Math.floor(price.length/2)])/2:null};
  });
 }
 function periods(ix,prefix){
  const events=ix.ledger.wears.filter(w=>w.day.startsWith(prefix)),items=new Map(),seasons=new Map(),repeat=new Map();
  for(const w of events){for(const id of w.items)items.set(id,(items.get(id)||0)+1);seasons.set(w.season,(seasons.get(w.season)||0)+1);const sig=w.items.slice().sort().join('|');repeat.set(sig,(repeat.get(sig)||0)+1);}
  return {events,items,seasons,repeat:[...repeat].filter(([,v])=>v>1).sort((a,b)=>b[1]-a[1])};
 }
 return {catalogue,slots,statuses,modes,starters,suggestions,role,slot,canWear,build,search,usage,costPerWear,stats,harmonize,conflict,score,context,generate,factors,combinations,capsule,gaps,periods};
})();
