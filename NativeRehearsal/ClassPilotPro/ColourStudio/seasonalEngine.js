'use strict';
globalThis.SeasonalEngine=(()=>{
 const C=ColourCatalogue,E=ColourEngine, L=CampusLibrary;
 const bands=['Very cold','Cold','Cool','Mild to warm','Hot','Very hot'];
 function band(t,cuts){
  if(!Number.isFinite(t)||cuts.length!==5||cuts.some((v,i)=>!Number.isFinite(v)||(i&&v<=cuts[i-1])))throw Error('Enter five increasing temperature boundaries.');
  if(t>cuts[4])return 5;for(let i=0;i<4;i++)if(t<cuts[i])return i;return 4;
 }
 function conditions(s){
  const outside=s.setting!=='Indoor',moving=s.activity==='Gym'||(outside&&['Walk','Cycle'].includes(s.commute)),rain=outside&&s.rain!=='Dry';
  const shifts=[];
  if(s.temperature>=23&&s.humidity>=65)shifts.push([3,'humid air']);
  if(outside&&s.wind>=19)shifts.push([-3,'exposed wind']);
  if(moving)shifts.push([2,'activity']);if(s.airConditioned&&s.setting!=='Outdoor')shifts.push([-3,'air conditioning']);
  if(s.tolerance!=='Balanced')shifts.push([s.tolerance==='Runs cold'?-3:3,s.tolerance.toLowerCase()]);
  const actual=band(s.temperature,s.thresholds),effective=band(s.temperature+shifts.reduce((a,x)=>a+x[0],0),s.thresholds);
  const base=effective<2?'Merino base or a thermal top':effective===2?'Long-sleeve cotton or a light merino tee':s.humidity>=65?'Open-weave cotton-linen shirt':'Light poplin, lawn or piqué';
  const middle=effective<2?(moving?'Thin zip fleece':'Merino sweater or compact fleece'):effective===2?'Fine cardigan or sweater vest':s.airConditioned?'Packable fine cardigan':'Skip the insulating layer';
  const outer=rain?'Ventilated rain shell':effective===0?'Wool-blend coat or insulated jacket':effective===1?'Field jacket or light puffer':outside&&s.wind>=19?'Unlined wind-resistant jacket':effective===2?'Removable overshirt':'Carry a light layer only if needed';
  return {actual,effective,shifts,base,middle,outer,shoe:rain?'Textured wet-grip sole and quick-drying upper':s.activity==='Gym'?'Training shoes suited to the session':['Interview','Presentation','Formal'].includes(s.activity)?'Clean loafers or formal shoes':outside&&moving?'Cushioned walking sneakers':'Loafers or minimalist sneakers',
   travel:rain?'Keep the hem above puddles and carry dry socks. Air the shoes after travel.':s.commute==='Cycle'?'Keep trouser hems away from the chain and test reach at the bars.':s.commute==='Bus'?'Choose a seated-friendly rise and a layer that folds into a bag.':s.commute==='Walk'?'Walk a flight of stairs before deciding on the outer layer.':'Test the shoulder and hem while seated in the car.',
   rhythm:s.season==='Spring'||s.season==='Autumn'?'Wear the removable layer in the morning. Fold it into the bag as the afternoon warms.':s.season==='Monsoon'?'Check drying time and wet opacity. Unzip the shell when the rain eases.':effective>=4?'Choose ventilated cloth and leave the shirt free at the waist.':'Fasten the outer layer outside and remove one layer in the lecture hall.'};
 }
 function fit(p,s,height){
  const shape=(p.body||'').toLowerCase(),hot=conditions(s).effective>=4;
  const shoulder=shape==='trapezoid'?'Follow the natural shoulder with a tailored or regular cut and a gentle waist taper.':shape.includes('inverted')?'Follow the shoulder tip and pair a clean upper line with a straight leg.':shape==='rectangle'?'Try a lightly defined waist and compare the result with a straight cut.':'Start at the natural shoulder and pin the waist to your preferred ease.';
  return shoulder+' '+(hot?'Leave ventilation at the chest and thigh.':'Check reaching and sitting over the intended layers.')+' '+(height>0?'At your recorded '+Math.round(height)+' cm, compare hip-length jackets and a mid-thigh coat in a mirror before pinning.':'Compare jacket and coat hems on the wearer before pinning.');
 }
 function phaseColour(p,n,season){const w=season==='Winter'?'Winter':season==='Monsoon'?'Monsoon':'Summer';return E.ranked(C.weather[w].names.map(k=>C.byName[k]),p,{...n,weather:w});}
 function outfit(t,p,n){
  const o=E.outfit(E.value(t.tc),'Neutral-based',p,n);o.name=t.name;
  Object.assign(o.garments,{Top:t.top,Trousers:t.trousers,Layer:t.layer,Shoes:t.shoes,Watch:'Simple watch',Belt:'Plain belt',Bag:t.occasion==='University'?'Campus bag':'Structured bag',Glasses:'Everyday frames'});
  Object.assign(o.colours,{Trousers:E.value(t.bc),Layer:E.value(t.lc),Shoes:E.value(t.sc)});
  o.seasonal={template:t.id,season:t.season,occasion:t.occasion,fit:t.fit,explanation:t.explanation,low:t.low,high:t.high,
   fabrics:Object.fromEntries(['Top','Trousers','Layer','Shoes'].map(k=>[k,L.fabric(o.garments[k],t.group)]))};
  return o;
 }
 function rank(list,p,n,s){
  const feel=conditions(s),colours=phaseColour(p,n,s.season).map(c=>c.name);
  const directions={'Old Money':/polo|pleated|harrington|loafers/i,'Quiet Luxury':/linen|fine cardigan|merino|knitted/i,'Minimalist':/crew-neck|minimalist|straight trousers/i,'Smart casual':/oxford|polo|chinos/i,'Classic Menswear':/oxford|dress trousers|blazer/i,'Modern Eastern':/kurta|kameez|waistcoat/i,'Traditional Pakistani':/shalwar|khussa/i,'Athleisure':/athletic|henley|sneakers/i,'Streetwear':/relaxed|bomber|denim/i,'Formal':/formal|blazer|derbies/i};
  const studentBudget=/student|budget|under rs/i.test([s.spending,p.budget].join(' '));
  const score=t=>{
   const gap=Math.max(0,t.low-s.temperature,s.temperature-t.high);
   let v=15-gap*.9+(t.season===s.season?7:0)+(t.occasion===s.activity?9:0);
   v+=feel.effective>=4&&t.group==='Summer'?4:feel.effective<=2&&t.group==='Winter'?4:0;
   v+=s.rain!=='Dry'&&/rain-friendly/i.test(t.shoes)?8:0;
   v+=colours.includes(t.tc)?2:0;v+=n.tested.includes(E.value(t.tc))?6:0;
   const garments=[t.top,t.trousers,t.layer,t.shoes].join(' ');
   const matches=(p.styles||[]).filter(style=>directions[style]?.test(garments)).length;
   v+=Math.min(3,matches);
   if(studentBudget&&FabricBook.byName[L.fabric(t.top,t.group)]?.cost.startsWith('Low'))v+=1;
   if(/student/i.test(p.occupation||'')&&s.activity==='University'&&/walk|sneaker|chinos/i.test(garments))v+=1;
   if(p.body==='Trapezoid'&&feel.effective>=4&&/linen|regular|relaxed/i.test(t.top))v+=1;
   v+=/gym/i.test(s.lifestyle)&&/athletic|henley/i.test(t.top)?2:0;
   v+=/student|budget/i.test(s.spending)&&/cotton|tee|polo/i.test(t.top)?1:0;
   return v;
  };
  return list.map(t=>({t,score:score(t)})).sort((a,b)=>b.score-a.score).map(x=>x.t);
 }
 const capsuleKinds=['Summer wardrobe','Winter wardrobe','Transitional wardrobe','Eastern wardrobe','University wardrobe','Formal wardrobe'];
 function capsule(cfg,n,p,s){
  const winter=cfg.kind==='Winter wardrobe',east=cfg.kind==='Eastern wardrobe',formal=cfg.kind==='Formal wardrobe',trans=cfg.kind==='Transitional wardrobe';
  const choices=phaseColour(p,n,winter?'Winter':cfg.kind==='Summer wardrobe'?'Summer':s.season);
  const preferred=cfg.preferred.length?cfg.preferred:n.favourites;
  const tops=Math.max(2,Math.min(8,Math.ceil((cfg.laundryDays??4)/2)+1)),cycle=['Top','Trousers','Shoes',...(winter||trans?['Layer']:[]),...Array(tops-1).fill('Top'),'Trousers','Layer','Bag'];
  const used=new Set(),rows=[];let allocated=0;
  const ownedByRole=new Map();
  for(const g of n.wardrobe){
   if(g.details&&!["Available","Recently worn"].includes(g.details.status))continue;
   if(!ownedByRole.has(g.role))ownedByRole.set(g.role,[]);
   ownedByRole.get(g.role).push({garment:g,lab:E.lab(g.hex)});
  }
  const quiet=['Minimalist','Old Money','Quiet Luxury','Classic Menswear'].includes(cfg.style), modern=cfg.style==='Modern Eastern';
  for(let i=0;i<cfg.count;i++){
   const role=cycle[i%cycle.length],category=i<Math.min(cycle.length-1,Math.max(3,tops+1))?'Essential':i<cycle.length*2?'Optional':'Premium';
   const col=role==='Top'?(preferred[i%Math.max(preferred.length,1)]||choices[i%choices.length].hex):role==='Trousers'?E.value(quiet?'Stone grey':east?'Cream':'Navy blue'):role==='Layer'?choices[1].hex:E.value('Dark brown');
   const target=E.lab(col);let owned=null,best=Infinity;
   for(const candidate of ownedByRole.get(role)||[]){
    if(used.has(candidate.garment.id))continue;
    const delta=candidate.lab.reduce((sum,x,j)=>sum+(x-target[j])**2,0);
    if(delta<best){best=delta;owned=candidate.garment;}
   }
   const name={Top:east||modern?'Cotton kurta':formal?'Poplin dress shirt':winter?'Oxford shirt':trans?'Chambray shirt':cfg.kind==='University wardrobe'?'Washable campus polo':'Breathable shirt',Trousers:east?'Straight trousers':formal?'Dress trousers':'Versatile chinos',Shoes:east?'Peshawari chappal':formal?'Formal shoes':'Minimalist sneakers',Layer:east?'Waistcoat':winter?'Merino or cotton-rich sweater':trans?'Unlined overshirt':'Fine cardigan',Bag:'Campus tote'}[role];
   if(owned){used.add(owned.id);rows.push({...owned,category,status:'Owned'});continue;}
   const can=cfg.quote!=null&&(cfg.budget==null||allocated+cfg.quote<=cfg.budget);
   if(can)allocated+=cfg.quote;
   rows.push({role,name,hex:col,category,status:cfg.quote==null?'Get local quote':can?'Within estimate':'Defer'});
  }
  return {rows,allocated,owned:used.size,combinations:rows.filter(r=>r.role==='Top'&&r.status!=='Defer').length*rows.filter(r=>r.role==='Trousers'&&r.status!=='Defer').length};
 }
 const cuts=['Traditional regular fit','Modern tailored fit','Straight-cut kameez','Short kurta','Long kurta','Contemporary minimalist'];
 const collars=['Band collar','Mandarin collar','Traditional shirt collar','Round neck','Minimal button placket','Contemporary collar'];
 const waistcoats=['Tailored waistcoat','Traditional waistcoat','Modern minimalist waistcoat','Textured waistcoat','Formal wedding waistcoat'];
 const feet=['Peshawari chappal','Khussa','Loafers','Minimalist sneakers','Formal shoes'];
 function eastern(cut,collar,waistcoat,shoe,event,weather,p,n,neck){
  const o=E.eastern(cut.includes('kurta')?'Kurta':'Shalwar kameez',event,cut==='Traditional regular fit'?'Traditional':cut.includes('minimalist')?'Minimalist':'Contemporary',weather,p,n).outfit;
  Object.assign(o.garments,{Top:cut,Trousers:cut==='Traditional regular fit'?'Gathered shalwar':'Straight trousers',Layer:waistcoat,Shoes:shoe});
  const silhouette=['More room through chest and shalwar gathers. Pin fullness evenly.','Follow the natural shoulder and leave waist ease when seated.','A straight side line falls cleanly from chest to hip.','An upper-thigh hem exposes more trouser. Check side slits seated.','A longer line covers more of the leg. Check stride and stair clearance.','A plain placket and clean side seams draw attention to drape.'][cuts.indexOf(cut)];
  const neckFit=neck==='Shorter'?'Try a low stand with an open top button.':neck==='Longer'?'Trial a taller stand and check chin clearance.':'Pin a sample collar and turn the head before choosing stand height.';
  const collarGuide=['Leave fingertip clearance at the band.','Round the ends and test the short collar stand.','Check point spread under the waistcoat.','Stabilise the curved edge so it lies flat.','Keep the narrow placket straight and avoid button strain.','Pin the asymmetry or unusual closure on a sample first.'][collars.indexOf(collar)];
  const cloth=weather==='Winter'?['Khaddar','Heavyweight cotton','Wool blend','Winter wash-and-wear']:['Lawn','Medium-weight cotton','Cotton blend','Cotton-linen blend','Lightweight wash-and-wear'];
  return {o,cloth,silhouette,collarGuide:collarGuide+' '+neckFit+' '+(p.face==='Diamond'?'For the recorded diamond shape, compare a soft point with a low band in the mirror. ':'')+(p.provisional?'Face shape is provisional. ':'')+(event==='Weddings'?'Test the closed neckline with the formal waistcoat.':'Test comfort at the top button during a full class.'),
   waist:waistcoat+' · '+(waistcoat.includes('wedding')?'Use a subtle lustre and keep other trims quiet.':waistcoat.includes('Textured')?'Pair the texture with a smooth kameez.':waistcoat.includes('Traditional')?'Check the closed front over shalwar gathers.':'A clean front should lie flat over the underlying placket.')+' End around the hip or waistband as appropriate to the base. Pin button position seated and check that shoulders cover the base seam neatly.',
   fitting:'Pin the shoulder at the tip, check chest and waist seated, mark the kameez hem and side slits in a full stride. Finish sleeves at the wrist, leave cuff clearance and space buttons clear of chest strain. Pin shalwar gathers, trouser rise, thigh room and ankle opening with the actual footwear.'};
 }
 return {bands,band,conditions,fit,phaseColour,outfit,rank,capsule,capsuleKinds,cuts,collars,waistcoats,feet,eastern};
})();
