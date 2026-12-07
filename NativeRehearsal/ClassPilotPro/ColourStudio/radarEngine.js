'use strict';
globalThis.RadarEngine=(()=>{
 const classes=['Established Trend','Emerging Trend','Future Forecast','Timeless Fashion','Declining Trend','Experimental Trend'];
 const categories=['Clothing shape','Colour','Fabric','Footwear','Grooming','Eastern wear','Accessories'];
 const seasons=['All seasons','Spring','Summer','Autumn','Winter','Spring/Summer','Autumn/Winter'];
 const factors=['Body shape','Clothing proportions','Personal colour','Regional climate','Lifestyle','Personal style','Budget','Existing wardrobe','Comfort','Versatility','Longevity'];
 const alerts=['Relevant menswear','Seasonal collections','Pakistani clothing','Colour discoveries','Saved trend updates','Planning reminders','Garment recommendations'];
 const kinds=['Runway observation','Editorial forecast','Editorial advice','Documented appearance','Adoption evidence','Comparative research','Brand collection'];
 const newest=t=>[...t.evidence].sort((a,b)=>b.verified.localeCompare(a.verified)||b.published.localeCompare(a.published))[0];
 const host=e=>new URL(e.url).hostname.toLowerCase().replace(/^(www\.|images\.)/,'');
 const hasSeason=(e,s)=>!s||s==='All seasons'||e.season==='All seasons'||e.season===s||e.season.split('/').includes(s)||s.split('/').includes(e.season);
 const relevant=(e,year)=>!year||(e.year<=year&&e.through>=year);
 const ageDays=(date,now)=>Math.floor((Date.parse(now)-Date.parse(date))/86400000);
 function status(t,now=new Date().toISOString().slice(0,10)){
  const latest=newest(t),period=t.evidence.filter(e=>e.year<=latest.through&&e.through>=latest.year&&hasSeason(e,latest.season));
  const divergent=period.some(e=>['Declining Trend','Emerging Trend'].includes(e.classification)&&period.some(f=>e.classification!==f.classification&&['Declining Trend','Emerging Trend'].includes(f.classification)));
  const older=ageDays(latest.verified,now)>180, publishers=new Set(period.map(host)).size;
  const confidence=divergent||older?'Limited':publishers>=2?'Corroborated':latest.kind==='Runway observation'||latest.kind==='Documented appearance'||latest.kind==='Brand collection'?'Documented':'Limited';
  return {latest,divergent,older,publishers,confidence};
 }
 const summer=[
 ['Summer shirt','shirt','Regular shoulder, room through the chest','Cotton-linen blend','Dusty blue','Leave room at the upper arm when carrying a bag.','Straight chinos and simple trainers'],
 ['Polo shirt','polo','Straight, untucked hem','Piqué cotton','Navy blue','The sleeve should sit clear of the elbow.','Flat-front chinos and loafers'],
 ['T-shirt','tee','Clean crew neck, regular sleeves','Jersey cotton','Ivory','Check the collar and side seams after washing.','Straight trousers and trainers'],
 ['Summer trousers','trousers','Straight leg, little break','Seersucker','Cool grey','Sit down to check thigh room and knee movement.','Plain shirt and low-profile shoes'],
 ['Chinos','chinos','Mid-rise, shallow taper','Lightweight cotton twill','Warm beige','Leave enough hem opening to clear the shoe.','Polo and trainers'],
 ['Eastern clothing','kurta','Straight kurta with side vents','Lawn','Ivory','Check opacity and stride length in daylight.','Plain trousers and flat sandals'],
 ['Footwear','shoes','Secure heel, roomy toe box','Breathable upper','Chocolate brown','Walk with your usual socks before deciding.','Chinos or plain Eastern trousers'],
 ['Eyewear','frames','Comfortable bridge, moderate frame','Lightweight frame','Chocolate brown','Check temple pressure and lens protection.','Plain polo and chinos'],
 ['Accessories','belt','Adjustable belt with simple buckle','Woven webbing','Navy blue','Check sitting comfort and loop width.','Summer trousers and a tucked shirt']];
 const winter=[
 ['Crew-neck sweater','sweater','Regular chest, ribbed hem','Cotton-rich fine knit','Cool grey','Check the armhole over your base shirt.','Oxford shirt, sweater and chinos'],
 ['Knitwear','knit','Fine-gauge cardigan','Knitwear','Navy blue','Button over a shirt without pulling.','Tee, cardigan and straight trousers'],
 ['Quarter-zip','quarter','Straight hem, soft collar','Cotton-rich fine knit','Navy blue','Test the collar against the neck.','Tee, quarter-zip and chinos'],
 ['Sweater vest','vest','Shallow V with a close shoulder','Lightweight knitwear','Chocolate brown','Avoid bunching of the shirt sleeve.','Button-down, vest and trousers'],
 ['Overshirt','overshirt','Roomy over one base layer','Flannel','Olive green','Raise both arms while wearing a tee.','Tee, overshirt and denim'],
 ['Harrington jacket','harrington','Hip-length jacket','Cotton twill','Navy blue','Sit down and check hem tension.','Polo, Harrington and chinos'],
 ['Bomber jacket','bomber','Regular body, elastic hem','Cotton blend','Olive green','The cuff should sit at the wrist.','Crew neck, bomber and straight trousers'],
 ['Coat','coat','Knee-length, easy armhole','Wool blend','Charcoal','Test your thickest intended layer.','Shirt, fine knit and coat on cold mornings'],
 ['Blazer','blazer','Natural shoulder, two-button front','Wool blend','Navy blue','Fasten without pulling across the chest.','Oxford shirt, trousers and loafers'],
 ['Winter trousers','trousers','Straight, moderate break','Corduroy','Chocolate brown','Allow sitting ease through the seat.','Fine knit and walking shoes'],
 ['Winter Eastern clothing','kurta','Straight kameez with layering ease','Khaddar','Ivory','Check shoulder mobility under a waistcoat.','Kameez, shalwar and removable waistcoat'],
 ['Seasonal footwear','shoes','Closed walking shoe, grippy sole','Durable upper','Chocolate brown','Test traction and heel security.','Straight trousers with washable socks']];
 const traits={
  trousers:['Summer trousers','Straight leg, little break'],vest:['Sweater vest','Shallow V with a close shoulder'],blue:['Polo shirt','Use as a small accent'],waistcoat:['Winter Eastern clothing','Allow shirt ease under the waistcoat'],check:['Blazer','Keep checks in scale with your existing pieces'],coat:['Coat','Leave room for a removable knit'],shoes:['Footwear','Check heel grip'],seersucker:['Summer trousers','Allow the fabric to drape']};
 const alias={tee:/\btee\b|t-shirt/i,shoes:/shoe|sneaker|loafer|trainer|sandal|boot/i,frames:/frame|glasses|eyewear/i,kurta:/kurta|kameez|shalwar/i,trousers:/trouser|chino|pants|jeans/i,blue:/blue|navy|cobalt/i,check:/check|houndstooth/i,vest:/vest|waistcoat/i};
 function match(ix,key){const re=alias[key];return ix.active.filter(g=>{const str=ix.tokens.get(g.id)||'';return re?re.test(str):str.includes(String(key).toLowerCase());});}
 function palette(m,fallback){
  const n=m.notebook,p=m.profile,confirmed=n.tested.length?n.tested:n.favourites;
  if(confirmed.length){const ref=ColourEngine.lab(ColourEngine.value(fallback));
   return confirmed.reduce((best,c)=>{const distance=Math.hypot(...ColourEngine.lab(c).map((v,i)=>v-ref[i]));return distance<best.distance?{c,distance}:best;},{c:confirmed[0],distance:Infinity}).c;}
  const selected=ColourCatalogue.seasons.find(s=>s.name===p.traits?.season);
  if(selected){const group=[fallback,...selected.neutral,...selected.primary].map(c=>ColourCatalogue.byName[c]).filter(Boolean);return ColourEngine.ranked(group,p,n)[0].hex;}
  return ColourEngine.value(fallback);
 }
 function coordinating(ix,owned,row,colour){
  if(!owned.length&&!row)return [];
  const key=row?.[1],role=key==='shoes'?'Shoes':key==='frames'?'Glasses':key==='belt'?'Belt':['trousers','chinos'].includes(key)?'Trousers':['coat','harrington','bomber','blazer','overshirt','vest','sweater','knit','quarter'].includes(key)?'Layer':'Top';
  const anchors=owned.length?owned:[{role,hex:colour,details:{colourKnown:true,subcategory:row[0]}}];
  const ids=new Set(owned.map(g=>g.id));
  return ix.active.filter(g=>!ids.has(g.id)&&WardrobeEngine.canWear(g)&&anchors.some(o=>WardrobeEngine.slot(g)!==WardrobeEngine.slot(o)&&WardrobeEngine.harmonize(g,o)));
 }
 function distinctSlots(list){const used=new Set();return list.filter(g=>{const slot=WardrobeEngine.slot(g);if(used.has(slot))return false;used.add(slot);return true;});}
 function assessment(t,m,ix,asof){
  const st=status(t,asof),e=st.latest,season=e.season,fit=m.profile.body||'',prefs=m.radar.journal.preferences;
  const known=m.notebook.tested.length+m.notebook.favourites.length>0;
  const row=[...summer,...winter].find(x=>x[0]===traits[t.keyword]?.[0]||x[1]===t.keyword);
  const publisherColour=t.category==='Colour'?e.referenceHex:null;
  const delta=(h,v)=>Math.hypot(...ColourEngine.lab(h).map((x,i)=>x-ColourEngine.lab(v)[i]));
  const fabric=row&&FabricBook.byName[row[3]],owned=publisherColour?ix.active.filter(g=>g.details.colourKnown&&delta(g.hex,publisherColour)<=16):match(ix,t.keyword),groom=t.category==='Grooming',east=t.region==='Pakistan',formal=/eid|formal|coat|blazer/i.test(t.title+' '+e.summary);
  const desired=(m.profile.styles||[]).some(s=>east?s==='Modern Eastern':/classic|smart|minimal|quiet|old money|clean|university/i.test(s));
  const actualColour=palette(m,row?.[4]||'Navy blue'),compatible=coordinating(ix,owned,row,actualColour);
  const climate=prefs.city||m.profile.location||'Location unset', hot=/pakistan|punjab|gujranwala|gujrat|lahore/i.test(climate)&&/summer/i.test(season);
  const measured=Object.keys(m.bodyMeasures||{}).length>0, neutral=50;
  const details=[
    [fit&&!groom?(fit==='Trapezoid'&&/trousers|vest|waistcoat/.test(t.keyword)?80:65):neutral,groom?'Grooming guidance comes from LOOKS X.':(fit||'Body shape unconfirmed')+' · '+(row?.[2]||'Check fit in a mirror.')],
    [measured&&row?75:neutral,(m.height?m.height+' cm. ':'')+(measured?'Compare the garment against your recorded measurements. ':'Measure a comfortable garment first. ')+(row?.[5]||'Test movement before deciding.')],
    [publisherColour&&known?Math.round(Math.max(25,95-Math.min(...[...m.notebook.tested,...m.notebook.favourites].map(h=>delta(h,publisherColour))))):known&&t.category!=='Colour'?78:neutral,(known?'Personal palette option · '+ColourEngine.named(actualColour):'No confirmed palette match.')+' Natural tone '+(m.profile.skinTone||'unconfirmed')+'. Current complexion '+(m.profile.complexion||'unconfirmed')+'; undertone '+(m.profile.undertone||'unconfirmed')+'.'],
    [fabric?(hot&&fabric.warmth>3?32:hot&&fabric.air>=4?85:68):neutral,climate+' · '+(fabric?fabric.season+', '+fabric.advantage:'Material or conditions unconfirmed.')],
    [formal?48:m.occupation?78:neutral,(m.occupation||'Lifestyle unspecified')+(formal?' · occasion styling requires a separate campus trial.':' · check comfort for commuting.')],
    [desired?82:neutral,(m.profile.styles||[]).join(', ')||'No preferred style selected.'],
    [owned.length?96:fabric&&/high|premium/i.test(fabric.cost)?36:neutral,owned.length?'Reuse an owned piece first.':(m.budget||'Budget unspecified')+' · price and local stock unverified.'],
    [owned.length?96:compatible.length?78:neutral,owned.length+' recorded alternatives; '+compatible.length+' coordinating garments.'],
    [groom?70:fabric?(fabric.air>=4&&hot?86:66):neutral,groom?(m.groom?.maintenance||'Unspecified')+' maintenance. Compare with your '+(m.groom?.texture||'unconfirmed')+' texture, '+(m.groom?.hairline||'unconfirmed')+' hairline and '+(m.groom?.beard||'unconfirmed')+' beard preference.':(fabric?.limitation||'Try walking, sitting and reaching.')],
    [compatible.length>=2?90:formal?42:68,compatible.length?compatible.map(g=>g.name).slice(0,5).join(', '):'Test a second outfit before buying.'],
    [e.classification==='Timeless Fashion'?90:e.classification==='Experimental Trend'||e.classification==='Future Forecast'?40:65,e.classification==='Future Forecast'?'Forecast adoption is uncertain.':'Useful life depends on your rotation, fit and maintenance.']];
  const score=Math.round(details.reduce((sum,d,i)=>sum+d[0]*prefs.weights[i],0)/Math.max(1,prefs.weights.reduce((a,b)=>a+b,0)));
  let label=st.divergent||st.older?'Insufficient evidence':owned.length?'Already own a suitable alternative':formal?'Better for special occasions':score>=75?'Excellent wardrobe addition':t.keyword==='trousers'&&fit?'Suitable with minor alterations':score>=48?'Worth experimenting with':'Low practical priority';
  if(!row&&!groom&&!owned.length&&st.confidence==='Limited')label='Insufficient evidence';
  return {label,score,details,owned,compatible,row,fabric,colour:actualColour,...st};
 }
 function plan(row,period,m,ix){
  const [name,key,shape,material,fallback,fit,example]=row,owned=match(ix,key);
  const solid=owned.filter(g=>!['Archived','Donated','Sold'].includes(g.details.status));
  const mates=coordinating(ix,solid,row,palette(m,fallback));
  const colour=palette(m,fallback),refs=m.radar.trends.filter(t=>t.keyword===key||t.keyword===material.toLowerCase()).flatMap(t=>t.evidence.filter(e=>(relevant(e,2027)||(period.startsWith('Winter')&&relevant(e,2028)))&&hasSeason(e,period.startsWith('Winter')?'Winter':'Summer')));
  const evidence=[...new Set(refs.map(e=>e.id))],garments=[...new Set([...solid.slice(0,1),...distinctSlots(mates).slice(0,3)].map(g=>g.id))];
  const place=m.radar.journal.preferences.city||m.profile.location||'your area';
  const f=FabricBook.byName[material],reason=(f?f.advantage:fit)+'. '+(period.startsWith('Winter')?'Check the morning temperature in '+place+' and add a removable layer.':'Check ventilation and the local temperature in '+place+' before a warm commute.');
  const priority=solid.length?'Use owned item first':/Coat|Blazer|Eyewear|Accessories/.test(name)?'Consider if needed':'Try on if there is a wardrobe gap';
  return {name,key,shape,material,fit,example,reason,priority,colour,owned:solid,mates,evidence,garments,refs,
   advice:[shape,material,ColourEngine.named(colour),fit,example,reason,priority].join(' · ')};
 }
 function answer(question,m,ix){
  if(!/\bradar\b|trend|forecast|next year|straight.fit.*relaxed|202[7-9]|203\d|which current hair|pakistani eastern|remain useful|natural hairline/i.test(question))return '';
  if(!m.radar)return 'Open Fashion Radar X once to initialize the local research library.';
  const q=question.toLowerCase(),yr=Number(q.match(/\b(20\d\d)\b/)?.[1])||(q.includes('next year')?new Date().getFullYear()+1:0);
  const seasonal=/summer|winter/.exec(q)?.[0],local=/pakistani|eastern/.test(q),hair=/hair|groom/.test(q);
  let ts=m.radar.trends.filter(t=>(!hair||t.category==='Grooming')&&(!local||t.region==='Pakistan')&&(!/emerging/.test(q)||newest(t).classification==='Emerging Trend')&&t.evidence.some(e=>relevant(e,yr)&&(!seasonal||hasSeason(e,seasonal[0].toUpperCase()+seasonal.slice(1)))));
  if(/shirt shape|straight.fit|trouser/.test(q))ts=ts.filter(t=>t.category==='Clothing shape'&&(!/trouser/.test(q)||t.keyword==='trousers'));
  if(/recreate|existing wardrobe/.test(q))ts=ts.filter(t=>match(ix,t.keyword).length);
  if(/forecast|colour|color/.test(q))ts=ts.filter(t=>(!/forecast/.test(q)||newest(t).classification==='Future Forecast')&&(!/colour|color/.test(q)||t.category==='Colour'));
  if(/shirt shape/.test(q))ts=ts.filter(t=>/shirt|collar|sleeve/.test(t.title.toLowerCase()));
  const t=ts.sort((a,b)=>assessment(b,m,ix).score-assessment(a,m,ix).score)[0];
  let opinion=hair?'LOOKS X suggests '+(m.lookChoices?.hair||'a low-maintenance cut')+' for your recorded '+(m.groom.hairline||'unassessed')+' hairline and '+m.groom.texture+' texture.':local?'Try a straight cotton kurta with comfortable trousers for class.':/straight.fit|trouser/.test(q)?'Try a straight leg first and compare a relaxed pair seated and walking.':/shirt shape/.test(q)?'Start with a regular shoulder seam and an untucked hem that clears the hips.':'Check your current wardrobe before choosing a new piece.';
  if(seasonal&&yr===2027){const rows=seasonal==='winter'?winter:summer;const p=plan(rows[0],seasonal==='winter'?'Winter 2027–2028':'Summer 2027',m,ix);opinion=p.name+' · '+p.advice+(p.owned.length?' Owned option: '+p.owned[0].name+'.':'');}
  if(t){const e=t.evidence.find(e=>relevant(e,yr)&&(!seasonal||hasSeason(e,seasonal[0].toUpperCase()+seasonal.slice(1))))||newest(t);
   return 'Personal styling opinion: '+opinion+' '+(e.kind==='Editorial forecast'?'Published forecast':'Research finding')+': '+e.summary.slice(0,650)+' '+e.uncertainty.slice(0,460)+' ['+e.source+', '+e.published+' · '+e.id+'] '+e.url+' · Personal fit: '+assessment(t,m,ix).label+'.';}
  return 'Personal styling opinion: '+opinion+' The local library has no matching verified observation for this question.';
 }
 return {classes,categories,seasons,kinds,alerts,factors,summer,winter,newest,host,ageDays,hasSeason,relevant,status,assessment,plan,match,answer};
})();
