'use strict';
globalThis.StylistEngine=(()=>{
 const W=WardrobeEngine,E=ColourEngine;
 const modes=['University','Summer','Winter','Old Money','Eastern','Formal','Gym and casual'];
 const styles=['Old Money','Quiet Luxury','Minimalist','Smart Casual','Clean Casual','Classic Menswear','Modern Eastern','Contemporary University Style'];
 const keys=['Colour','Weather','Fit','Occasion','Style','Availability','Comfort','Budget'];
 const feedback=['Like','Dislike','Save as favourite','Not my style','Too expensive','Uncomfortable','Wrong fit','Wrong colour','Already own something similar','Prefer a different fabric','Prefer Eastern clothing'];
 const planTypes=['Seven-day university','Thirty-day rotation','Summer wardrobe','Winter wardrobe','Special occasion','Presentation','Budget upgrade','Weekly grooming'];
 const norm=x=>String(x||'').trim().toLowerCase(), clamp=x=>Math.max(0,Math.min(100,Math.round(x))), signature=c=>c.pieces.map(p=>p.slot+p.item).sort().join('|');
 const score=c=>Math.round(c.factors.reduce((s,f)=>s+f.value*f.weight,0)/Math.max(1,c.factors.reduce((s,f)=>s+f.weight,0)));
 function brief(m){const s=m.seasonal,p=m.stylist.preferences;return {mode:'University',season:s.season,temp:s.temperature,humidity:s.humidity,rain:s.rain,occasion:s.activity,style:p.style||m.profile.styles[0]||'Clean Casual',comfort:p.comfort==='Balanced'?(s.tolerance==='Runs warm'?'Runs hot':s.tolerance):p.comfort,tradition:'Any',layers:'Weather-based',additions:p.additions,cap:m.spendingLimit??({'Under Rs 3,000':2999,'Rs 3,000–7,999':7999,'Rs 8,000–14,999':14999})[m.budget]??null,locks:[],focus:'Outfit'};}
 function modeBrief(b,mode,s){
  const k=mode==='Gym and casual'?'Gym':mode,c=W.context(k,s);
  return {...b,mode,season:c.season,temp:c.temp,occasion:c.occasion,tradition:mode==='Eastern'?'Eastern':b.tradition,style:mode==='Old Money'?'Old Money':mode==='Eastern'?'Modern Eastern':b.style};
 }
 function interpret(text,previous,m,ix){
  const t=norm(text),urdu=/[\u0600-\u06ff]/.test(t),roman=/\b(kya|kia|mujhe|meri|mera|mere|liye|saath|sath|pehn\w*|kapr\w*|garmi|sardi|batao|chahiye|acha|kon|kaun|rang|kharid\w*|khar(e)?ed\w*|chashm\w*|baal|daarhi|kapray|aj|aaj|kaisa|kons[ai]|karo)\b/.test(t);
  const language=urdu?'Urdu':roman?'Roman Urdu':'English';let b={...brief(m),...previous,locks:[...(previous?.locks||[])]};
  let focus='Outfit',detected=false;
  const mode=[
   ['Eastern',/eastern|shalwar|kameez|kurta|qameez|شلوار|کرتا|قمیض|عید/],['Formal',/formal|interview|presentation|meeting|انٹرویو|پریزنٹیشن|رسمی|میٹنگ/],['Gym and casual',/gym|training|workout|ورزش|جم/],['Old Money',/old money|اولڈ منی/],['Winter',/winter|sardi|سردی|سردیوں/],['Summer',/summer|garmi|گرمی|گرمیوں/],['University',/university|campus|class|exam|یونیورسٹی|جامعہ|کلاس|امتحان/]].find(([,r])=>r.test(t));
  if(mode){b=modeBrief(b,mode[0],m.seasonal);detected=true;}
  for(const [k,r] of [['Shopping',/\bbuy|shop|purchase|kharid|khareed|خرید|خریداری/],['Alterations',/alteration|tailor|darzi|درزی|سلائی|ترمیم/],['Grooming',/hair|beard|glasses|eyewear|fragrance|baal|chashm|darhi|داڑھی|بال|چشم|عینک|خوشبو/],['Layering',/sweater|layer|cardigan|سویٹر|تہہ/],['Fit',/fit|body shape|jism|جسم|فٹ|ناپ/],['Colour',/colour|color|rang|رنگ/]]){
   if(r.test(t)){focus=k;detected=true;break;}
  }
  const occasion=[['Presentation',/presentat|پریزنٹیشن/],['Examination',/exam|امتحان/],['Interview',/interview|انٹرویو/],['Meeting',/meeting|میٹنگ/],['Family gathering',/family|ghar wal|خاندان|گھر والوں/],['University event',/university event|campus event|تقریب/]].find(([,r])=>r.test(t));if(occasion)b.occasion=occasion[0];
  const st=styles.find(s=>t.includes(norm(s)));if(st)b.style=st;
  const cost=t.replace(/,/g,'').match(/(?:pkr|rs\.?|budget(?: of)?|under|tak|بجٹ)\s*(\d{1,8})|([0-9]{2,8})\s*(?:rupees|rupay|rupe|روپے)/);if(cost)b.cap=Number(cost[1]||cost[2]);
  if(focus==='Shopping')b.additions=true;if(/only my|only owned|wardrobe only|sirf|صرف/.test(t))b.additions=false;
  const direct=ix.active.filter(g=>t.includes(norm(g.name))).sort((a,b)=>b.name.length-a.name.length)[0];
  if(direct)b.locks=[direct.id];
  else if(/white shirt|saf[ea]id .*shirt|safed shirt|سفید (?:شرٹ|قمیض)/.test(t)){const white=ix.active.find(g=>W.slot(g)==='Shirt or T-shirt'&&g.details.colourKnown&&E.nearest(g.hex).name==='White');if(white)b.locks=[white.id];else b.anchorMissing=true;}
  else if(/unlock|بغیر لاک|lock hata/.test(t)){b.locks=[];b.anchorMissing=false;}
  if(direct)b.anchorMissing=false;
  const two=/both|dono|دونوں/.test(t)&&focus==='Layering';
  const known=detected||direct||st||/wear|outfit|trouser|shirt|another|instead|warmer|cooler|cheaper|again|same|pehn|kapr|پہن|لباس|اور|جوڑا|پتلون|شرٹ/.test(t);
  if(/warmer|more layers|zyada garam|زیادہ گرم/.test(t))b.layers='Add a layer';if(/cooler|lighter|halka|ہلکا/.test(t))b.layers='Light';
  b.focus=focus;b.both=two;return {b,language,known:!!known};
 }
 function grooming(m,b){
  if(!m.stylist.preferences.grooming)return [];
  const d=m.groom,s=d.selected,l=m.lookChoices,face=m.profile.face||'unrecorded face shape';
  return ['Hair · '+(s['Hairstyle Studio']||l.hair||'Compare a low-maintenance textured cut')+(d.texture&&d.texture!=='Unspecified'?' for your recorded '+d.texture.toLowerCase()+' texture.':'.'),
   'Beard · '+(s['Beard Studio']||(d.beard&&!/open|unspecified/i.test(d.beard)?d.beard:l.beard)||'Natural short beard')+'. Keep the outline comfortable.',
   'Eyewear · '+(s['Eyewear Studio']||l.frames||'Compare soft rectangular and browline frames')+'; '+(m.profile.frames||[]).slice(0,2).join(' or ')+'. Check temple width. '+face+(m.profile.provisional?' shape is provisional.':'.'),
   'Watch and accessories · '+(b.mode==='Gym and casual'?'Choose a washable strap and remove loose accessories.':'A quiet dial and coordinated hardware keep attention on the outfit.'),
   'Fragrance · '+(s.fragrance||(/Gym/.test(b.mode)?'Keep shared training spaces scent-light.':'A light fresh or woody profile, if the setting permits.')),
   'Grooming · '+(s.hygiene||'Air clothing and check the collar and footwear before leaving.')];
 }
 function learned(m){
  const map=new Map(),add=(k,v)=>map.set(k,(map.get(k)||0)+v);
  if(!m.stylist.preferences.learning)return map;
  const cards=new Map(m.stylist.cards.map(c=>[c.id,c]));
  for(const f of m.stylist.feedback){
   const card=cards.get(f.card);if(!card)continue;const k=f.kind,positive=k==='Like'||k==='Save as favourite',sign=positive?1:-1;
   if(positive||k==='Dislike'||k==='Not my style')add('style:'+norm(card.style),sign*4);
   for(const p of card.pieces){if(positive||k==='Dislike'||k==='Not my style'||k==='Uncomfortable'||k==='Wrong fit'||k==='Prefer a different fabric')add('item:'+p.item,sign*4);if(k==='Wrong colour')add('colour:'+p.previewHex,-9);}
   if(k==='Prefer Eastern clothing')add('eastern',12);
   if(k==='Prefer a different fabric'&&f.detail)add('fabric:'+norm(f.detail),10);
   if(k==='Too expensive')add('spend',-10);if(k==='Already own something similar')add('duplicate',-10);
  }return map;
 }
 function evaluate(owned,b,m,ix,purchases,prefs){
  const n=Math.max(1,owned.length),d=owned.map(g=>g.details),mean=fn=>owned.reduce((s,g)=>s+fn(g),0)/n;
  const known=owned.filter(g=>g.details.colourKnown),liked=known.filter(g=>m.notebook.tested.includes(g.hex)||m.notebook.favourites.includes(g.hex));
  let pairs=0,matches=0;for(let i=0;i<known.length;i++)for(const g of known.slice(i+1)){pairs++;if(W.harmonize(known[i],g))matches++;}
  const f=owned.map(g=>FabricBook.byName[g.details.fabric]).filter(Boolean),cuts=d.filter(x=>x.fit),comfortable=d.filter(x=>/regular|relaxed|tailored|straight/i.test(x.fit)).length;
  const evidence=owned.flatMap(g=>Object.entries(g.details.measurements).flatMap(([k,v])=>m.bodyMeasures[k.toLowerCase()]?[v-m.bodyMeasures[k.toLowerCase()]]:[])),styles=d.filter(x=>x.styles.some(t=>norm(t)===norm(b.style)||m.profile.styles.map(norm).includes(norm(t)))).length;
  const required=['Shirt or T-shirt','Trousers','Footwear'],coverage=required.filter(k=>owned.some(g=>W.slot(g)===k||(k==='Trousers'&&g.details.subcategory==='Shalwar kameez'))).length;
  const adjust=mean(g=>(prefs.get('item:'+g.id)||0)+(prefs.get('colour:'+g.hex)||0)+(prefs.get('fabric:'+norm(g.details.fabric))||0)+(g.details.category==='Eastern clothing'?(prefs.get('eastern')||0):0));
  const climateFit=f.length?f.reduce((sum,x)=>sum+((b.humidity>=65||b.rain!=='Dry')?x.dry:b.temp>=26?x.air:x.warmth),0)/(5*f.length):0;
  const weatherShoes=owned.some(g=>W.slot(g)==='Footwear'&&/grip|water.resist|rubber|rain/i.test([g.name,g.details.fabric,...g.details.tags].join(' ')));
  const wrongColour=mean(g=>prefs.get('colour:'+g.hex)||0);
  const estimates=purchases.filter(p=>p.maxPKR!=null),recent=owned.filter(g=>W.usage(ix,g.id).last===b.day).length;
  const values=[
   [pairs?65+25*matches/pairs+10*liked.length/n+wrongColour:known.length?55+wrongColour:30,known.length+' recorded colours, '+matches+'/'+pairs+' harmonious pairs, '+liked.length+' personally saved colours.'],
   [owned.length?50+mean(g=>(g.details.seasons.includes(b.season)?25:0)+(g.details.low!=null||g.details.high!=null?10:0))+12*climateFit+(b.rain!=='Dry'&&weatherShoes?8:0):0,b.season+' · '+b.temp+' °C · '+b.humidity+'% humidity · '+b.rain+'. '+d.filter(x=>x.seasons.length).length+' pieces have seasonal tags.'],
   [owned.length?45+30*cuts.length/n+(evidence.length?25*evidence.filter(v=>v>=0&&v<=18).length/evidence.length:0):0,cuts.length+' recorded fits and '+evidence.length+' comparable measurements. '+m.fitGuidance],
   [owned.length?50+45*d.filter(x=>x.occasions.some(v=>norm(v)===norm(b.occasion))).length/n:0,b.occasion+' · '+d.filter(x=>x.occasions.length).length+' pieces have recorded occasion tags.'],
   [owned.length?50+35*styles/n+adjust+(prefs.get('style:'+norm(b.style))||0):0,styles+' recorded style matches. Explicit feedback adjustment '+Math.round(adjust+(prefs.get('style:'+norm(b.style))||0))+'.'],
   [coverage/3*100,coverage+' of 3 base positions covered by wearable owned clothing. '+recent+' selected items worn on the planning date.'],
   [owned.length?43+28*comfortable/n+(f.length?18*f.reduce((v,x)=>v+(b.temp>=25||b.comfort==='Runs hot'?x.air:b.temp<16||b.comfort==='Runs cold'?x.warmth:x.dry),0)/(5*f.length):0)+Math.min(11,(n-recent)*3):0,b.comfort+' · '+comfortable+' comfortable-cut tags. '+f.length+' fabrics with known handling traits.'],
   [!purchases.length?100:estimates.length!==purchases.length?48:b.cap!=null&&estimates.reduce((s,v)=>s+v.maxPKR,0)>b.cap?25:80,!purchases.length?'Owned selection requires PKR 0 in new clothing.':estimates.length+' of '+purchases.length+' additions have comparable recorded costs.']
  ];
  return keys.map((key,i)=>({key,value:clamp(values[i][0]),weight:m.stylist.preferences.weights[key],reason:values[i][1]}));
 }
 function shopping(ix,b,m,weights){
  if(!b.additions)return [];
  return W.gaps(ix,{...b,mode:b.mode},m.itemDefaults).filter(r=>!r.duplicate).map(r=>{
   const g=r.g,prices=ix.items.filter(x=>x.details.subcategory===g.details.subcategory&&x.details.price!=null).map(x=>x.details.price);
   return {name:g.name,category:g.details.category,colour:E.named(g.hex),fabric:g.details.fabric,fit:g.details.fit,priority:r.priority,reason:r.combos.length?'Adds a checked outfit with your current pieces.':'No complete compatible combination yet. Defer until the need is clear.',source:prices.length?'Range of recorded local purchases in the same subcategory':'No comparable recorded purchase',companions:r.companions,combinations:r.combos.length,minPKR:prices.length?Math.min(...prices):null,maxPKR:prices.length?Math.max(...prices):null,season:g.details.seasons[0]};
  }).filter(x=>!(b.cap!=null&&x.minPKR!=null&&x.minPKR>b.cap)).sort((a,z)=>Number(z.season===b.season)-Number(a.season===b.season)||z.combinations-a.combinations)
   .slice(0,weights.has('spend')||weights.has('duplicate')?1:3);
 }
 function makeCard(pieces,missing,b,m,ix,weights,id,adds=[]){
  const owned=pieces.map(p=>ix.by.get(p.item)),known=owned.filter(g=>g.details.colourKnown),f=owned.map(g=>g.details.fabric).filter(Boolean);
  const guidance=b.temp>=27||b.humidity>=70?'Open-weave cotton or linen offers airflow. Check opacity in daylight.':b.temp<=18?'A fine knit over a smooth base allows an outer layer to slide freely.':'A light removable layer adjusts between the classroom and outdoors.';
  const occasionGuide=({
   University:'Choose an easy seated rise and test backpack clearance at the shoulder seam.',
   Summer:'Allow airflow at the underarm and seat when walking outdoors.',
   Winter:'Try the shirt and knit together before choosing the coat width.',
   'Old Money':'Use a clean collar, a quiet palette and an existing fine knit before considering an upgrade.',
   Eastern:'Check the kameez hem and side slits while seated, with enough ease over the shalwar.',
   Formal:'Check collar closure and sleeve length with the jacket worn for the meeting.',
   'Gym and casual':'Test reach and squat depth. Choose secure footwear and avoid a restrictive waistband.'
  })[b.mode]||'Check movement while seated and walking.';
  const uncertain=[...missing.map(x=>'Missing or unsuitable · '+x)];
  if(!owned.length)uncertain.push('No owned base is available; add or confirm garments in the wardrobe.');
  if(!m.profile.undertone||/unconfirmed|unknown|determined/i.test(m.profile.undertone))uncertain.push('Undertone is unconfirmed. Compare the top near your face in daylight.');
  if(!known.length)uncertain.push('No confirmed garment colour in this selection.');
  if(b.anchorMissing)uncertain.push('The requested shirt is absent from your active wardrobe.');
  return {id:id(),type:b.focus||'Outfit',summary:owned.length?b.style+' · '+owned.slice(0,3).map(g=>g.name).join(' / '):'No wearable outfit for this brief',season:b.season,occasion:b.occasion,style:b.style,
   pieces:pieces.map(p=>{const g=ix.by.get(p.item);return {...p,name:g.name,hex:g.hex.toUpperCase(),previewHex:g.hex.toUpperCase(),width:100,length:100};}),purchases:adds,palette:[...new Set(known.map(g=>g.hex.toUpperCase()))],
   fit:m.fitGuidance+' '+occasionGuide,fabric:(f.length?'Recorded · '+[...new Set(f)].join(', ')+'. ':'')+guidance,factors:evaluate(owned,b,m,ix,adds,weights),grooming:grooming(m,b),uncertainty:uncertain,alternatives:[]};
 }
 function rank(ix,b,m,id,random=Math.random,limit=3){
  const weights=learned(m),used=new Set(),out=[],p={...m.profile,styles:[b.style,...m.profile.styles],bodyMeasures:m.bodyMeasures};
  const c={...b,mode:b.mode==='Gym and casual'?'Gym':b.tradition==='Eastern'?'Eastern':b.mode,tolerance:b.comfort},locks=b.locks.map(id=>ix.by.get(id)).filter(Boolean);
  // Record broader dress-code tags as eligible for their specific occasions.
  const family={'Presentation':['Formal','University'],'Interview':['Formal','Work'],'Meeting':['Formal','Work'],'University event':['University','Campus'],'Examination':['University','Campus'],'Family gathering':['Everyday','Family gatherings','Eid']};
  const pool=ix.active.map(g=>{const tags=g.details.occasions;if(!tags.length||!family[c.occasion]?.some(x=>tags.map(norm).includes(norm(x))))return g;return {...g,details:{...g.details,occasions:[...tags,c.occasion]}};});
  let active=pool.filter(g=>(b.tradition!=='Western'||g.details.category!=='Eastern clothing')&&!W.conflict(g,c));
  const allowed=new Set(active.map(x=>x.id)),badLock=b.locks.filter(id=>!allowed.has(id));
  if(badLock.length)return [makeCard([],badLock.map(id=>'Locked piece · '+(ix.by.get(id)?.name||'deleted garment')),b,m,ix,weights,id)];
  const perSlot=new Map();
  for(const g of active){const k=W.slot(g);if(!perSlot.has(k))perSlot.set(k,[]);perSlot.get(k).push({g,s:W.score(g,c,ix,p,m.notebook,b.day)+(weights.get('item:'+g.id)||0)+(weights.get('colour:'+g.hex)||0)+(weights.get('fabric:'+norm(g.details.fabric))||0)+(g.details.category==='Eastern clothing'?(weights.get('eastern')||0):0)+(c.rain!=='Dry'&&W.slot(g)==='Footwear'&&/grip|water.resist|rubber|rain/i.test([g.name,...g.details.tags].join(' '))?5:0)});}
  for(const a of perSlot.values())a.sort((a,b)=>b.s-a.s);
  const shortlist=[...new Map([...locks,...[...perSlot.values()].flatMap(a=>a.slice(0,10).map(x=>x.g))].map(g=>[g.id,g])).values()];
  const ctxLocks=locks.map(g=>({item:g.id,slot:W.slot(g)}));
  const scope={...ix,active:shortlist};const extras=shopping(ix,b,m,weights);
  const candidates=[...perSlot.values()].flatMap(a=>a.slice(0,4).map(v=>v.g)).filter(g=>!ctxLocks.some(p=>p.slot===W.slot(g))&&['Shirt or T-shirt','Trousers','Footwear','Sweater','Jacket or coat'].includes(W.slot(g)));
  for(let i=0;i<=Math.min(22,candidates.length);i++){
   const seed=candidates[i-1],fixed=seed?[...ctxLocks,{slot:W.slot(seed),item:seed.id}]:ctxLocks;
   if(seed&&locks.some(g=>!W.harmonize(g,seed)))continue;
   const a=W.generate(scope,c,p,m.notebook,fixed,b.day,random);
   if(locks.some(g=>!a.pieces.some(v=>v.item===g.id)))continue;
   if(b.layers==='Light')a.pieces=a.pieces.filter(p=>!['Sweater','Jacket or coat'].includes(p.slot)||b.locks.includes(p.item));
   if(b.layers==='Add a layer'&&!a.pieces.some(p=>p.slot==='Sweater'||p.slot==='Jacket or coat')){
    const layer=shortlist.find(g=>['Sweater','Jacket or coat'].includes(W.slot(g))&&a.pieces.every(p=>W.harmonize(g,ix.by.get(p.item))));
    if(layer)a.pieces.push({slot:W.slot(layer),item:layer.id});else a.missing.push('Requested layer');
   }
   const sig=signature(a);if(used.has(sig))continue;used.add(sig);out.push(makeCard(a.pieces,a.missing,b,m,ix,weights,id));
  }
  if(!out.length)out.push(makeCard([],['Compatible base'],b,m,ix,weights,id));
  const sorted=out.sort((a,c)=>score(c)-score(a)||c.pieces.length-a.pieces.length).slice(0,limit);
  if(extras.length){const a=sorted[0];sorted.push({...a,id:id(),purchases:extras,summary:'Optional additions · '+extras.map(r=>r.name).join(', '),factors:evaluate(a.pieces.map(p=>ix.by.get(p.item)),b,m,ix,extras,weights)});}
  sorted.forEach(c=>{c.alternatives=sorted.filter(x=>x!==c).map(x=>x.id);});return sorted;
 }
 function answer(q,c,ix,m){
  const {b,language}=q,names=c.pieces.map(p=>p.name).join(' + '),has=!!names,u=language==='Urdu',r=language==='Roman Urdu';
  if(!q.known)return u?'موقع، موسم یا کسی لباس کا نام بتائیں۔':r?'Mauqa, mausam ya kisi kapray ka naam batayein.':'Which occasion, season or garment should I work around?';
  let a=u?(has?'آپ کی الماری سے یہ انتخاب ہے۔ '+names:'اس وقت دستیاب کپڑوں سے مکمل انتخاب ممکن نہیں۔'):r?(has?'Aap ki wardrobe se yeh combination hai. '+names:'Abhi available kapron se poora outfit nahin banta.'):(has?'From your wardrobe, try '+names+'.':'Your available wardrobe does not cover this brief.');
  const add=(en,ro,ur)=>{a+=' '+(u?ur:r?ro:en);};
  if(b.focus==='Shopping')add('The optional purchase card uses your recorded costs and checked companions.','Khareedari ki alag card par apne record ki qeemat aur outfits dekhein.','خریداری کے الگ کارڈ پر درج قیمت اور موزوں کپڑے دیکھیں۔');
  if(b.focus==='Grooming') {const choice=(c.grooming||[]).filter(x=>/Hair|Beard|Eyewear/.test(x)).map(x=>x.split(' · ')[1].split('.')[0]).join(' / ');add('Grooming choices · '+(choice||'enable grooming in preferences'), 'Grooming ke options · '+(choice||'preferences mein grooming on karein'),'گرومنگ کے انتخاب · '+(choice||'ترجیحات میں گرومنگ فعال کریں'));}
  if(b.focus==='Fit'||b.focus==='Alterations')add(c.fit+' Compare the shirt seam, sleeve and trouser break before pinning.','Shoulder seam, aasteen aur trouser ki lambai try karke pin karein.','کندھے کی سلائی، آستین اور پتلون کی لمبائی پہن کر دیکھیں۔');
  if(b.focus==='Layering'){
   const pairs=b.both?ix.ledger.outfits.slice(-2):[], layers=ix.active.filter(g=>['Sweater','Jacket or coat'].includes(W.slot(g))&&W.canWear(g)&&!W.conflict(g,{...b,mode:b.mode})&&pairs.every(o=>o.pieces.every(p=>ix.by.has(p.item)&&W.harmonize(g,ix.by.get(p.item)))));
   const desc=b.both&&pairs.length<2?'Save two outfits for a joint comparison.':layers.length?layers.slice(0,3).map(g=>g.name).join(', '):'—';
   add('Compatible layers · '+desc,'Matching layers · '+desc,'موزوں تہیں · '+desc);
  }
  if(b.focus==='Colour')add('Compare the recorded palette in daylight.','Rang qudrati roshni mein compare karein.','رنگ قدرتی روشنی میں دیکھیں۔');
  if(b.focus==='Outfit')add('The card shows availability, fit and weather evidence.','Card par mausam, fit aur availability ki wajah dekhein.','موسم اور فٹنگ کی تفصیل کارڈ میں دیکھیں۔');
  return a;
 }
 function outline(pixels,width,height){
  const corners=[0,width-1,(height-1)*width,height*width-1].map(i=>[0,1,2].map(j=>pixels[i*4+j]));
  const bg=[0,1,2].map(j=>corners.map(c=>c[j]).sort((a,b)=>a-b)[1]);
  if(corners.some(c=>Math.max(...c.map((v,j)=>Math.abs(v-bg[j])))>50))return null;
  let minX=width,minY=height,maxX=-1,maxY=-1,count=0;const spans=Array.from({length:height},()=>[width,-1]);
  for(let y=0;y<height;y++)for(let x=0;x<width;x++){const i=(y*width+x)*4;if(Math.max(...bg.map((v,j)=>Math.abs(pixels[i+j]-v)))<32)continue;minX=Math.min(minX,x);maxX=Math.max(maxX,x);minY=Math.min(minY,y);maxY=Math.max(maxY,y);spans[y][0]=Math.min(spans[y][0],x);spans[y][1]=Math.max(spans[y][1],x);count++;}
  const h=maxY-minY+1,w=maxX-minX+1;if(h<8||w<6||count<width*height*.06||count>width*height*.88)return null;
  function band(frac){const row=spans[Math.round(minY+(h-1)*frac)];return Math.max(0,row[1]-row[0]+1);}
  const upper=band(.32),lower=band(.78);return {height:h,width:w,upper,lower};
 }
 return {outline,modes,styles,keys,feedback,planTypes,brief,modeBrief,interpret,grooming,learned,evaluate,makeCard,rank,score,signature,answer};
})();
