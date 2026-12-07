'use strict';
globalThis.ColourEngine = (() => {
  const C=ColourCatalogue, clamp=(n,lo,hi)=>Math.max(lo,Math.min(hi,n));
  function hex(input) {
    const s=String(input).trim().replace(/^#/,'');
    if(!/^(?:[a-f0-9]{3}|[a-f0-9]{6})$/i.test(s)) throw Error('Enter a three- or six-digit HEX colour.');
    return '#'+(s.length===3?[...s].map(c=>c+c).join(''):s).toUpperCase();
  }
  const bytes=v=>hex(v).slice(1).match(/../g).map(x=>parseInt(x,16));
  const rgb=a=>'#'+a.map(x=>clamp(Math.round(x),0,255).toString(16).padStart(2,'0')).join('').toUpperCase();
  function hsl(x) {
    const [r,g,b]=bytes(x).map(v=>v/255), mx=Math.max(r,g,b),mn=Math.min(r,g,b), d=mx-mn,l=(mx+mn)/2;
    const h=d===0?0:mx===r?(g-b)/d:mx===g?(b-r)/d+2:(r-g)/d+4;
    return [(h*60+360)%360,d===0?0:d/(1-Math.abs(2*l-1)),l];
  }
  function fromHSL(h,s,l) {
    h=((h%360)+360)%360;s=clamp(s,0,1);l=clamp(l,0,1);
    const f=n=>{const k=(n+h/30)%12;return l-s*Math.min(l,1-l)*Math.max(-1,Math.min(k-3,9-k,1));};
    return rgb([f(0),f(8),f(4)].map(v=>v*255));
  }
  function fromHSV(h,s,v) {
    h=((h%360)+360)%360;s=clamp(s,0,1);v=clamp(v,0,1);
    const channel=n=>{const k=(n+h/60)%6;return 255*v*(1-s*Math.max(0,Math.min(k,4-k,1)));};
    return rgb([channel(5),channel(3),channel(1)]);
  }
  function lab(x) {
    const [r,g,b]=bytes(x).map(v=>(v/=255)<=.04045?v/12.92:((v+.055)/1.055)**2.4);
    const f=v=>v>.008856?Math.cbrt(v):7.787*v+16/116;
    const X=f((.4124564*r+.3575761*g+.1804375*b)/.95047),Y=f(.2126729*r+.7151522*g+.072175*b),Z=f((.0193339*r+.119192*g+.9503041*b)/1.08883);
    return [116*Y-16,500*(X-Y),200*(Y-Z)];
  }
  const labs=C.colours.map(c=>lab(c.hex)),distance=(a,b)=>Math.hypot(...a.map((v,i)=>v-b[i]));
  function nearest(x) {
    const sample=lab(x); let best=0,dist=Infinity;
    labs.forEach((v,i)=>{const n=distance(v,sample);if(n<dist){best=i;dist=n;}});
    return C.colours[best];
  }
  const named=(x)=>{const c=nearest(x);return c.hex===hex(x)?c.name:'Near '+c.name.toLowerCase();};
  const value=n=>C.byName[n].hex;
  function adjust(x,brightness,intensity) {const [h,s,l]=hsl(x);return fromHSL(h,s*intensity,l+brightness);}
  function rankSeason(p) {
    const t=p.traits||{}, temp=String(p.undertone||'').toLowerCase();
    const known=['warm','cool'].includes(temp);
    const evidence=[known,t.depth&&t.depth!=='Unconfirmed',t.intensity&&t.intensity!=='Unconfirmed',t.contrast&&t.contrast!=='Unconfirmed'].filter(Boolean).length;
    const scores=C.seasons.map(s=>({season:s,score:(known?(s.temp===temp?5:-4):0)+(t.depth===s.depth?3:0)+(t.intensity===s.intensity?3:0)+(t.contrast===s.contrast?2:0)}));
    return {evidence,rank:scores.sort((a,b)=>b.score-a.score),confidence:evidence<2?'Insufficient evidence':evidence<4?'Tentative':'Comparison suggested'};
  }
  function reasons(c,p,n) {
    const t=p.traits||{},temp=String(p.undertone||'').toLowerCase(),r=[];
    if(n.tested.includes(c.hex))r.push([12,'You marked this colour as working in real life.']);
    if(n.favourites.includes(c.hex))r.push([7,'It is one of your favourites.']);
    const season=C.seasons.find(s=>s.name===t.season);
    if(season&&[...season.primary,...season.secondary,...season.neutral,...season.accent].includes(c.name))r.push([5,'It appears in your selected '+season.name+' palette.']);
    if(['warm','cool'].includes(temp)&&c.temp===temp)r.push([3,'Its '+c.temp+' direction matches your recorded undertone.']);
    if(!['warm','cool'].includes(temp))r.push([0,'Compare it near the face in daylight and keep the result you prefer.']);
    const light=lab(c.hex)[0],sat=hsl(c.hex)[1];
    if((t.depth==='Light'&&light>68)||(t.depth==='Deep'&&light<42))r.push([2,'Its depth matches your recorded preference.']);
    if((['Muted','Soft'].includes(t.intensity)&&sat<.35)||(t.intensity==='Vibrant'&&sat>.55))r.push([2,'Its intensity follows your selected colour direction.']);
    if(C.weather[n.weather]?.names.includes(c.name))r.push([1,'An option for your '+n.weather.toLowerCase()+' rotation.']);
    if((p.styles||[]).some(s=>['Minimalist','Old Money','Classic Menswear'].includes(s))&&c.groups.includes('Essential neutrals'))r.push([2,'A repeatable base for your preferred tailoring styles.']);
    if((p.styles||[]).includes('Modern Eastern')&&c.groups.includes('Eastern clothing colours'))r.push([1,'Works as a kurta or waistcoat colour.']);
    return r;
  }
  const ranked=(list,p,n)=>list.slice().sort((a,b)=>reasons(b,p,n).reduce((s,r)=>s+r[0],0)-reasons(a,p,n).reduce((s,r)=>s+r[0],0));
  const harmonyNotes={
    'Monochromatic':'One hue repeats across different lightness levels. Vary texture to separate the layers.',
    'Analogous':'Neighbouring hues form a quiet progression. Let one occupy most of the outfit.',
    'Complementary':'The two main hues sit opposite on the wheel. Mute the smaller accent for a softer pairing.',
    'Split-complementary':'Two accents flank the opposite hue. Move one accent to a small accessory.',
    'Triadic':'Three hue families sit roughly a third of a wheel apart. Give the quieter shades more fabric area.',
    'Neutral-based':'One anchor colour sits against versatile neutrals. Change the near-face piece first.',
    'High-contrast':'A deliberate light–dark separation defines the silhouette. Lower it with a mid-tone layer.',
    'Low-contrast':'Similar lightness keeps transitions quiet. Change texture to keep edges readable.',
    'Tonal':'Related hues and neighbouring tones create continuity. Vary fabric texture and depth.'
  };
  function outfit(anchor,mode,p,n) {
    const top=hex(anchor),[rawH,s,l]=hsl(top), h=s<.08?hsl(value('Navy blue'))[0]:rawH;
    const warm=String(p.undertone||'').toLowerCase()==='warm';
    let bottom=warm?value('Beige'):value('Stone grey'),layer=value('Navy blue');
    const tone=(a,b,c)=>fromHSL(h+a,b,c);
    switch(mode) {
    case 'Monochromatic':bottom=tone(0,s, l>.45?.26:.68);layer=tone(0,s*.7,l>.45?.4:.48);break;
    case 'Analogous':bottom=tone(-30,.24,.35);layer=tone(30,.36,.51);break;
    case 'Complementary':bottom=tone(180,.28,l>.55?.31:.65);layer=tone(0,.18,.26);break;
    case 'Split-complementary':bottom=tone(150,.25,.41);layer=tone(210,.38,.59);break;
    case 'Triadic':bottom=tone(120,.29,.36);layer=tone(240,.48,.53);break;
    case 'High-contrast':bottom=l>.48?value('Charcoal'):value('Off-white');layer=l>.48?value('Navy blue'):value('Light beige');break;
    case 'Low-contrast':bottom=tone(14,Math.min(s,.16),clamp(l+.035,.05,.96));layer=tone(-12,Math.min(s,.24),clamp(l-.06,.04,.95));break;
    case 'Tonal':bottom=tone(10,s*.7,clamp(l*.75+.07,.12,.79));layer=tone(-9,s*.8,clamp(l+.14,.19,.9));break;
    case 'Neutral-based': if(n.weather==='Winter') {bottom=value('Charcoal');layer=warm?value('Camel'):value('Cool grey');}break;
    default: throw Error('Select a supported harmony.');
    }
    const leather=warm?'Medium brown':'Dark brown',metal=warm?'Gold':p.undertone==='Cool'?'Silver':'Gunmetal';
    const colours={Top:top,Trousers:bottom,Layer:layer,Shoes:value(leather),Belt:value(leather),Watch:value(metal),Glasses:value(warm?'Tortoiseshell':'Charcoal'),Bag:value('Chocolate brown')};
    const garments={Top:'Shirt or T-shirt',Trousers:'Straight trousers',Layer:n.weather==='Winter'?'Sweater':'Light jacket',Shoes:'Loafers',Belt:'Leather belt',Watch:'Watch case',Glasses:'Frame',Bag:'Everyday bag'};
    return {name:mode+' outfit',harmony:mode,colours,garments};
  }
  function seed(i,p,n) {
    const [name,top,trousers,layer,shoes,shirt,pants,foot]=C.seeds[i],o=outfit(value(top),'Neutral-based',p,n);
    Object.assign(o.colours,{Trousers:value(trousers),Layer:value(layer),Shoes:value(shoes)});
    Object.assign(o.garments,{Top:shirt,Trousers:pants,Shoes:foot,Layer:i===7?'Waistcoat':i>=8?'Sweater':o.garments.Layer});o.name=name;return o;
  }
  function anchoredOutfit(anchor,role,mode,p,n) {
    const o=outfit(anchor,mode,p,n);
    if(role!=='Top'){const alternative=o.colours[role];o.colours[role]=o.colours.Top;o.colours.Top=alternative;}
    return o;
  }
  function adaptOutfit(original,p,n) {
    const o={...original,colours:{...original.colours},garments:{...original.garments}}, notes=[];
    const options=[nearest(o.colours.Top),...compatible(o.colours.Trousers,p,n)];
    const choice=ranked(options,p,n)[0];o.colours.Top=choice.hex;
    notes.push('Near the face: '+choice.name+'. '+(reasons(choice,p,n)[0]?.[1]||'Try this with the trouser colour.'));
    o.garments.Layer=n.weather==='Winter'?'Textured sweater':n.weather==='Monsoon'?'Quick-drying overshirt':'Light cotton layer';
    if((p.styles||[]).includes('Modern Eastern')&&/kurta|kameez/i.test(o.garments.Top))o.garments.Layer=n.weather==='Winter'?'Khaddar waistcoat':'Cotton waistcoat';
    for(const role of C.roles){
      const piece=(n.wardrobe||[]).filter(g=>(!g.details||["Available","Recently worn"].includes(g.details.status))&&g.role===role)
        .map(g=>({g,delta:distance(lab(g.hex),lab(o.colours[role]))})).sort((a,b)=>a.delta-b.delta)[0];
      if(piece&&piece.delta<24){o.colours[role]=piece.g.hex;o.garments[role]=piece.g.name;notes.push('Reused '+piece.g.name+' for '+role.toLowerCase()+'.');}
    }
    delete o.id;o.name=original.name+' · '+n.weather;return {outfit:o,note:notes.join(' ')};
  }
  function compatible(x,p,n) { return ranked(nearest(x).pairs.map(k=>C.byName[k]),p,n); }
  const drapeQs=[
    {pair:['White','Ivory'],left:'cool',right:'warm',prompt:'Which white would you wear next to your face in the same daylight?'},
    {pair:['Warm beige','Cool grey'],left:'warm',right:'cool',prompt:'Which neutral feels more harmonious around your eyes and jaw?'},
    {pair:['Silver','Gold'],left:'cool',right:'warm',prompt:'Which metal do you prefer beside bare skin in neutral light?'},
    {pair:['Dusty blue','Cobalt'],left:'Muted',right:'Vibrant',prompt:'Which intensity keeps attention on your face?'},
    {pair:['Light blue','Navy blue'],left:'Light',right:'Deep',prompt:'Which depth feels easier to repeat at the neckline?'}
  ];
  function questionnaire(answers) {
    const votes=answers.map((a,i)=>a==='left'?drapeQs[i].left:a==='right'?drapeQs[i].right:null);
    const warm=votes.filter(x=>x==='warm').length,cool=votes.filter(x=>x==='cool').length;
    const both=answers.slice(0,3).filter(a=>a==='equal').length, diff=warm-cool;
    const undertone=Math.abs(diff)>=2?(diff>0?'Warm':'Cool'):both>=2?'Neutral':warm&&cool?'Mixed':'';
    const confidence=Math.abs(diff)===3?'Moderate':undertone?'Low':'Unconfirmed';
    return {undertone,confidence,intensity:votes[3]||'Unconfirmed',depth:votes[4]||'Unconfirmed',evidence:warm+' warm, '+cool+' cool, '+both+' equally preferred comparisons. Repeat in indirect daylight.'};
  }
  // Opaque sRGB samples only; 4-bit quantization, local modal clusters and minimum colour separation.
  function extract(rgba) {
    const bins=new Map();
    for(let i=0;i+3<rgba.length;i+=4) {
      if(rgba[i+3]<220)continue;
      const r=rgba[i],g=rgba[i+1],b=rgba[i+2],key=(r>>4)*256+(g>>4)*16+(b>>4);
      const bin=bins.get(key)||[0,0,0,0];bin[0]++;bin[1]+=r;bin[2]+=g;bin[3]+=b;bins.set(key,bin);
    }
    const found=[];
    for(const [count,r,g,b] of [...bins.values()].sort((a,b)=>b[0]-a[0])) {
      const x=rgb([r/count,g/count,b/count]);if(found.every(other=>distance(lab(other),lab(x))>14))found.push(x);
      if(found.length===3)break;
    }
    if(!found.length)throw Error('Choose an opaque area of the garment.');return found;
  }
  function photoAnalysis(samples,quality) {
    if(!samples.skin||!samples.grey)throw Error('Sample the cheek and a genuinely neutral grey reference in the same light.');
    if(quality.filtered||quality.light!=='Indirect daylight')return {usable:false,why:'Filters or mixed lighting can shift the result. Retake in indirect daylight with filters off.'};
    const skin=bytes(samples.skin),ref=bytes(samples.grey),avg=ref.reduce((a,b)=>a+b)/3,cast=Math.max(...ref)-Math.min(...ref);
    if(Math.min(...ref)<32||Math.max(...ref)>237||cast>60||Math.max(...skin)>247||Math.max(...skin)<48)return {usable:false,why:'Clipping, low exposure or a strong colour cast makes this sample unreliable. Retake the photo.'};
    const fix=x=>rgb(bytes(x).map((v,i)=>v*avg/ref[i]));
    const L=lab(fix(samples.skin))[0], band=v=>v<19?'Low':v<39?'Medium':'High';
    const diff=k=>samples[k]?band(Math.abs(L-lab(fix(samples[k]))[0])):'Unconfirmed';
    const contrasts=['hair','brow','eye'].filter(k=>samples[k]).map(k=>Math.abs(L-lab(fix(samples[k]))[0]));
    return {usable:true,depth:L<42?'Deep':L>72?'Light':'Medium',contrast:contrasts.length?band(Math.max(...contrasts)):'Unconfirmed',browContrast:diff('brow'),eyeContrast:diff('eye'),confidence:'Low',why:'Grey-reference adjusted sample estimates depth and contrast only. Camera processing and reflected colour remain sources of uncertainty.'};
  }
  const capsuleTypes=['Minimalist wardrobe','University wardrobe','Summer wardrobe','Winter wardrobe','Formal wardrobe','Gym and casual wardrobe','Eastern wardrobe'];
  function capsulePlan(cfg,wardrobe,p,n) {
    const eastern=cfg.kind==='Eastern wardrobe'||cfg.style==='Modern Eastern',formal=cfg.kind==='Formal wardrobe',gym=cfg.kind==='Gym and casual wardrobe',winter=cfg.kind==='Winter wardrobe';
    const rotation=winter?['Layer','Top','Trousers','Shoes','Top','Layer','Bag']:['Top','Trousers','Shoes','Top','Layer','Trousers','Bag'];
    const preferred=cfg.preferred.length?cfg.preferred:n.favourites, season=winter?'Winter':cfg.kind==='Summer wardrobe'?'Summer':n.weather;
    const options=ranked(C.weather[season].names.map(x=>C.byName[x]),p,n).map(x=>x.hex);
    const count=clamp(Math.floor(cfg.count)||1,1,60), used=new Set(),rows=[];
    let reserved=0;
    for(let i=0;i<count;i++) {
      const role=rotation[i%rotation.length],candidates=wardrobe.filter(g=>(!g.details||["Available","Recently worn"].includes(g.details.status))&&g.role===role&&!used.has(g.id));
      const garment=candidates.find(g=>preferred.includes(g.hex))||candidates[0];
      if(garment){used.add(garment.id);rows.push({...garment,status:'Owned'});continue;}
      const neutral=cfg.style==='Minimalist'||cfg.style==='Old Money';
      const anchor=(preferred.length?preferred:options)[i%(preferred.length||options.length)];
      const colour=role==='Top'?anchor:role==='Layer'?(winter?value('Camel'):options[1]):role==='Trousers'?(neutral?value('Stone grey'):options[2]):value('Dark brown');
      const names={Top:eastern?'Kurta':gym?'Training tee':formal?'Dress shirt':cfg.kind==='University wardrobe'?'Campus polo':'Shirt',Trousers:eastern?'Straight trousers':gym?'Training trousers':formal?'Formal trousers':'Chinos',Shoes:eastern?'Peshawari chappal':formal?'Derbies':'Sneakers',Layer:eastern?'Waistcoat':winter?'Sweater':'Overshirt',Bag:'Everyday bag'};
      const priced=cfg.quote!=null, fits=priced&&(cfg.budget==null||reserved+cfg.quote<=cfg.budget);
      const status=!priced?'Get quote':fits?'Within estimate':'Defer';
      if(fits)reserved+=cfg.quote;
      rows.push({role,name:names[role],hex:colour,status});
    }
    return {rows,reserved,owned:used.size};
  }
  const easternItems=['Shalwar kameez','Kurta','Straight trousers','Waistcoat','Traditional formalwear','Peshawari chappal','Khussa'];
  const events=['University','Everyday wear','Eid','Weddings','Family gatherings','Formal occasions'];
  function eastern(item,event,style,weather,p,n) {
    const festive=['Eid','Weddings','Formal occasions'].includes(event), w=weather==='Winter';
    const minimal=style==='Minimalist',modern=style==='Contemporary';
    const tops=minimal?['Off-white','Stone grey']:festive?['Ivory','Deep teal']:modern?['Dusty blue','Sage green']:['Cream','Light olive'];
    const top=ranked(tops.map(x=>C.byName[x]),p,n)[0].name;
    const o=outfit(value(top),'Neutral-based',p,{...n,weather});
    Object.assign(o.garments,{Top:item==='Kurta'?'Kurta':item==='Traditional formalwear'?'Formal kameez':'Kameez',Trousers:item==='Shalwar kameez'?'Shalwar':'Straight trousers',Layer:'Waistcoat',Shoes:item==='Peshawari chappal'?'Peshawari chappal':item==='Khussa'||festive?'Khussa':'Peshawari chappal'});
    o.colours.Trousers=value(minimal?top:'Cream');o.colours.Layer=value(w?'Dark brown':festive?'Forest green':modern?'Stone grey':'Navy blue');
    o.name=style+' · '+item+' · '+event;
    const fabric=w?'Brushed khaddar or a wool-blend waistcoat over cotton.':weather==='Monsoon'?'Airy quick-drying cotton and a raised hem.':'Lawn or cotton-linen with a light unlined waistcoat.';
    return {outfit:o,note:fabric+' '+(festive?'Repeat one metal in the fastening and watch.':event==='University'?'Choose a washable base and walking-friendly footwear.':'Use a repeatable base and let texture carry the detail.')};
  }
  return {hex,bytes,rgb,hsl,fromHSL,fromHSV,lab,nearest,named,value,adjust,rankSeason,reasons,ranked,harmonyNotes,outfit,anchoredOutfit,adaptOutfit,seed,compatible,drapeQs,questionnaire,extract,photoAnalysis,capsuleTypes,capsulePlan,easternItems,events,eastern};
})();
