'use strict';
const X=RadarEngine, W=WardrobeEngine;
const groups7={'Research desk':{radar:'Fashion Radar Dashboard',current:'Current Trends',emerging:'Emerging Trends',future:'Future Fashion Forecasts',world:'International Fashion',pakistan:'Pakistani Fashion'},'Field guides':{shapes:'Clothing Shape Trends',colours:'Colour Trends',fabrics:'Fabric Trends',grooming:'Grooming Trends',timeless:'Timeless Fashion'},'Personal collection':{summer:'Summer 2027 Planner',winter:'Winter 2027–2028 Planner',boards:'Personal Fashion Moodboard',saved:'Saved Trends'},'Library':{sources:'Research Sources',settings:'Trend Settings'}};
const pages7=Object.assign({},...Object.values(groups7));
Object.assign(views,pages7,{record:'Research record'});ui.view='radar';
const U={filters:{},detail:'',board:'',editing:'',compare:[],shape:'Straight fit',family:'Trousers',fabric:'Seersucker',refreshing:false,progress:'',lead:null,attach:'',page:0};
const book=()=>model.radar,j=()=>book().journal,pref=()=>j().preferences;
let index7,idxRev;
function ix(){if(idxRev!==model.bookRev){idxRev=model.bookRev;index7=W.build(model.notebook.wardrobe,model.ledger,model.itemDefaults);}return index7;}
const id7=()=>uid().toUpperCase(),date7=()=>new Date().toISOString().slice(0,10);
const heading=(t,d)=>'<div class="title"><div><div class="eyebrow">STYLE X &nbsp;/&nbsp; Fashion Radar</div><h1>'+esc(t)+'</h1><p>'+esc(d)+'</p></div></div>';
const grid=(...a)=>'<div class="fields">'+a.join('')+'</div>';
const fold=(name,body)=>'<details class="fold"><summary>'+esc(name)+'</summary>'+body+'</details>';
const goto7=(s,id)=>btn(s,'goto7',id);
const bodyText=t=>'<p>'+esc(t)+'</p>';
const card7=(t,b)=>'<article class="paper7"><h3>'+esc(t)+'</h3>'+b+'</article>';
const period7=e=>e.season+' '+e.year+(e.through!==e.year?'–'+e.through:'');
function displays(list){return list.length?list.map(g=>g.name).join(', '):'None recorded';}
function fact7(k,v){return fact(k,String(v));}
function filters(){
 const f=U.filters, all=book().trends,ev=all.flatMap(t=>t.evidence),years=[...new Set([2026,2027,2028,2029,2030,...ev.flatMap(e=>[e.year,e.through]),...(f.year?[Number(f.year)]:[])])].sort();
 const choose=(k,name,opts)=>select(name,'rf_'+k,[['','Any'],...opts],f[k]||'',true);
 return fold('Filter research'+(Object.values(f).filter(Boolean).length?' · '+Object.values(f).filter(Boolean).length+' active':''),grid(choose('year','Relevant year',years),input('Other year','otherYear',f.year||'','number','min="1900" max="2200" data-change="otherYear"'),choose('season','Season',X.seasons),choose('category','Category',X.categories),choose('region','Region',[...new Set(all.map(t=>t.region))]),choose('source','Source',[...new Set(ev.map(e=>e.source))]),choose('confidence','Confidence',['Corroborated','Documented','Limited']),choose('relevance','Personal relevance',['Owned alternative','Strong fit','Try or adapt','Evidence limited']))+btn('Clear filters','unfilter'));
}
function filtered(list){const f=U.filters;return list.flatMap(t=>{
 if((f.category&&f.category!==t.category)||(f.region&&f.region!==t.region))return [];
 const evidence=t.evidence.filter(e=>X.relevant(e,Number(f.year))&&X.hasSeason(e,f.season)&&(!f.source||e.source===f.source));
 if(!evidence.length)return [];
 const copy={...t,evidence},a=X.assessment(copy,model,ix()),rel=a.label==='Insufficient evidence'?'Evidence limited':a.owned.length?'Owned alternative':a.score>=75?'Strong fit':'Try or adapt';
 return (!f.relevance||rel===f.relevance)&&(!f.confidence||a.confidence===f.confidence)?[copy]:[];
 });}
function cards7(list,empty='No reviewed records match this selection.'){
 if(!list.length)return note(empty);
 const paged=!['radar','record'].includes(ui.view),page=paged?Math.min(U.page,Math.floor((list.length-1)/60)):0;
 return '<div class="cards7">'+list.slice(page*60,(page+1)*60).map(t=>{const s=X.status(t),e=s.latest;
 return '<article class="paper7"><small>'+esc(period7(e))+' · '+esc(t.region)+'</small><h3>'+esc(t.title)+'</h3>'+tags([e.classification,s.confidence])+bodyText(e.summary)+actionsRow(btn('Read evidence','read7',t.id),btn(j().bookmarks.includes(t.id)?'Unsave':'Save','mark7',t.id))+'</article>';}).join('')+'</div>'+(paged&&list.length>60?actionsRow(page>0?btn('Previous records','recordPage',String(page-1)):'',note('Page '+(page+1)+' of '+Math.ceil(list.length/60)),(page+1)*60<list.length?btn('More records','recordPage',String(page+1)):''):'');
}
const sections7={current:['Established Trend','Reviewed observations for the selected period.'],emerging:['Emerging Trend','An observed direction can change as new evidence arrives.'],future:['Future Forecast','Published predictions are displayed with their source and forecast period.'],world:['International','International collections, forecasts and editorial evidence.'],pakistan:['Pakistan','Eastern wear, Eid and everyday dressing. Local stock requires a separate check.'],saved:['Saved','Bookmarked records from your research library.']};
function categoryList(k){let all=filtered(book().trends),ref=U.filters.year?Number(U.filters.year):new Date().getFullYear();
 if(k==='current')return all.filter(t=>X.newest(t).classification===X.classes[0]&&t.evidence.some(e=>X.relevant(e,ref)));
 if(k==='saved')return all.filter(t=>j().bookmarks.includes(t.id));
 const rule=sections7[k][0];return all.filter(t=>t.region===rule||X.newest(t).classification===rule);
}
for(const k of Object.keys(sections7))screen[k]=()=>heading(pages7[k],sections7[k][1])+(k==='pakistan'?note('Planning location · '+(pref().city||model.profile.location)+'. Check Gujranwala or Gujrat shop stock and prices directly.'): '')+filters()+cards7(categoryList(k));
function art7(){return '<div class="art7" aria-label="Original illustration of three garment silhouettes"><div class="looks7">'+[['shirt',88,'#acb9ad'],['jacket',100,'#9b674e'],['trousers',102,'#474c59']].map(([s,w,c])=>FashionArt.shape(s,w,100,false,c)).join('')+'</div><div class="legend7"><span>SHIRT</span><span>LAYER</span><span>TROUSER</span></div></div>';}
screen.radar=()=>{
 const list=filtered(book().trends),ev=list.flatMap(t=>t.evidence),ranked=list.map(t=>[X.assessment(t,model,ix()),t]).sort((a,b)=>b[0].score-a[0].score),year=new Date().getFullYear();
 const count=(key,pred)=>fact7(key,list.filter(pred).length),up=list.filter(t=>t.evidence.some(e=>e.kind==='Runway observation'&&e.year>year)),decl=list.filter(t=>X.newest(t).classification==='Declining Trend');
 return '<section class="cover7"><div><div class="eyebrow">Menswear research · Personal edition</div><h1>Fashion <i>Radar.</i></h1><p>'+esc(model.profile.name)+' · '+esc(pref().city||model.profile.location)+'</p><p>Follow a silhouette from the runway to your own wardrobe.</p>'+goto7('Open research library','sources')+'</div>'+art7()+'</section>'+filters()+
 '<div class="metrics7">'+fact7('Reviewed trends',list.length)+fact7('Independent publishers',new Set(ev.map(X.host)).size)+fact7('Saved trends',list.filter(t=>j().bookmarks.includes(t.id)).length)+fact7('Last successful feed refresh',book().lastSuccess?.slice(0,10)||'Never refreshed')+'</div>'+
 panel('Personal recommendations',ranked.length?ranked.slice(0,2).map(([a,t])=>card7(t.title,tags([a.label])+bodyText(a.details[7][1]+' '+a.details[0][1])+btn('Read evidence','read7',t.id))).join(''):note('No records match your filters.'))+
 panel('Research by subject','<div class="metrics7">'+count('Current',t=>X.newest(t).classification===X.classes[0]&&t.evidence.some(e=>X.relevant(e,year)))+
 X.classes.slice(1).map(c=>count(c,t=>X.newest(t).classification===c)).join('')+X.categories.map(c=>count(c,t=>t.category===c)).join('')+['Pakistan','International'].map(c=>count(c,t=>t.region===c)).join('')+'</div>')+
 panel('Upcoming collection seasons',cards7(up,'No upcoming collection season is documented in this selection.'))+
 panel('Declining trends',cards7(decl,'No documented decline in this selection.'))+goto7('Explore timeless essentials','timeless');
};
screen.record=()=>{
 const t=book().trends.find(x=>x.id===U.detail);if(!t)return note('This record is unavailable.');
 const a=X.assessment(t,model,ix()),e=a.latest,sorted=[...t.evidence].sort((x,y)=>(x.shown||x.published).localeCompare(y.shown||y.published));
 return heading(t.title,t.region+' · '+t.category)+tags([e.classification,a.confidence,period7(e)])+bodyText(e.summary)+note(e.uncertainty)+
 actionsRow(btn(j().bookmarks.includes(t.id)?'Unsave trend':'Save trend','mark7',t.id),btn('Add to moodboard','boardTrend',t.id),btn('Attach evidence','attach7',t.id))+
 panel('Evidence timeline',note('Dates mark recorded events and publications. A forecast period carries uncertainty.')+sorted.map(v=>fold((v.shown||v.published)+' · '+v.kind+' · '+v.source,grid(fact7('Publication',v.published),fact7('Collection presentation',v.shown||'Unrecorded'),fact7(v.kind==='Editorial forecast'?'Forecast period':'Relevant period',period7(v)),fact7('Verified',v.verified),fact7('Classification',v.classification))+bodyText(v.summary)+(t.category==='Colour'?(v.referenceHex?bodyText('Publisher HEX · '+v.referenceHex)+strip([v.referenceHex]):note('The source specifies no verified sRGB HEX.')):'')+note(v.uncertainty)+btn('Open original source','url7',v.url))).join('')+note((a.divergent?'Sources disagree on direction. ':'')+(a.older?'Verification is over 180 days old. ':'')+a.publishers+' publisher(s) for this period.'))+
 (t.category==='Colour'?panel('Personal colour comparison',note(e.referenceHex?'Compare the cited colour in daylight before committing to a garment.':'No official digital swatch is available. Use your own tested colour as an alternative.')+grid(fact7('Personal alternative',E.named(a.colour)+' · '+a.colour),fact7('Try on',a.row?.[0]||'A small accessory'),fact7('Owned colour matches',displays(a.owned)))+strip([a.colour,...(e.referenceHex?[e.referenceHex]:[])])):'')+panel(a.label,bodyText('Suitability '+a.score+'/100 · adjustable weights. Unknown factors use a neutral midpoint.')+grid(...X.factors.map((f,i)=>fact7(f,a.details[i][1]))))+
 panel('Wardrobe comparison',grid(fact7('Owned alternatives',displays(a.owned)),fact7('Compatible owned pieces',displays(a.compatible)),fact7('Care',a.fabric?.care||'Check the garment label'),fact7('Recorded cost per wear',a.owned.map(g=>{const v=W.costPerWear(g,W.usage(ix(),g.id).count);return g.name+' · '+(v==null?'insufficient price or wear history':'PKR '+v.toFixed(2));}).join(', ')||'Insufficient price or wear history'),fact7('Lower-cost option',a.owned.length?'Restyle '+a.owned[0].name:'Try an existing neutral base or borrow for the occasion.')))+
 goto7('Back to dashboard','radar');
};
const shapeFamilies={Shirts:['Slim fit','Tailored fit','Regular fit','Relaxed fit','Oversized fit','Boxy fit','Cropped hem','Band collar','Spread collar','Short sleeve','Long sleeve','Dropped shoulder','Set-in shoulder','Long hem'],Trousers:['Straight fit','Slim straight','Tapered fit','Relaxed fit','Wide leg','Pleats','High rise','Mid rise','Cropped length','Narrow ankle opening','Full break','No break'],Outerwear:['Harrington jacket','Bomber jacket','Overshirt','Blazer','Overcoat','Knitwear','Sweater vest','Quarter-zip','Hip length','Long jacket']};
function cutNotes(c,family){
 const n=c.toLowerCase();
 if(/collar/.test(n))return 'Fasten the collar and rotate your head. A band collar sits low; a spread collar leaves space for a tie.';
 if(/sleeve|shoulder/.test(n))return 'Raise your arm with a backpack. A dropped seam adds upper-arm volume; a set-in seam follows the shoulder point.';
 if(/rise|pleat/.test(n))return 'Check the waistband when seated. Pleats should close when standing and release across the thigh in motion.';
 if(/break|ankle|cropped|length|long hem/.test(n))return family==='Trousers'?'Pin the hem over your usual shoe. A full break folds once at the front; no break clears the shoe.':'Pin the proposed hem and test sitting, reaching and the length of the layer below.';
 if(/slim|taper|tailor/.test(n))return 'Check the narrowest point while sitting. Let out the side seam if the cloth pulls or the knee binds.';
 if(/relaxed|oversized|boxy|wide/.test(n))return 'Keep the shoulder or waistband secure. Compare extra volume with a straighter companion and check the hem on stairs.';
 if(family==='Outerwear')return (X.winter.find(r=>n.includes(r[1])||r[0].toLowerCase()===n)?.[5]||'Try over the thickest base you plan to wear.')+' Keep room for a removable layer.';
 return 'Start with a straight reference garment and check side seams while walking and sitting.';
}
screen.shapes=()=>{
 const lower=U.family==='Trousers',wide=/wide|relaxed|over|boxy|drop/i.test(U.shape)?122:/slim|narrow|taper/i.test(U.shape)?82:100,length=/crop|no break/i.test(U.shape)?87:/long|full break|coat/i.test(U.shape)?115:100;
 const keys=lower?['trousers','chinos']:U.family==='Shirts'?['shirt','polo']:['coat','vest','overshirt','blazer'];
 return heading(pages7.shapes,'Compare garment proportions and read dated observations for each garment family.')+panel('Clothing Shape Studio',grid(select('Garment family','family7',Object.keys(shapeFamilies),U.family,true),select('Construction or cut','shape7',shapeFamilies[U.family],U.shape,true))+ '<div class="shape7">'+FashionArt.shape(lower?'trousers':U.family==='Shirts'?'shirt':'jacket',wide,length,false,'#a7ae99')+FashionArt.shape(lower?'trousers':U.family==='Shirts'?'shirt':'jacket',wide,length,true,'#a7ae99')+'</div>'+grid(fact7('Fitting note',model.fitGuidance),fact7('Adjustment for '+U.shape,cutNotes(U.shape,U.family)),fact7('Campus & season',U.family==='Outerwear'?'Try over a thin base for cool mornings.':'Choose breathable cloth and allow movement for campus walks.'),fact7('Owned examples',displays([...new Set(keys.flatMap(k=>X.match(ix(),k)))]))))+note('Family research below covers specific cuts named in the sources. A diagram represents a fit study.')+filters()+cards7(filtered(book().trends.filter(t=>keys.includes(t.keyword))),'No documented records for this garment family.');
};
screen.colours=()=>heading(pages7.colours,'Keep forecast colours alongside the personal palette confirmed in the Colour Studio.')+filters()+cards7(filtered(book().trends.filter(t=>t.category==='Colour')))+panel('Personal palette',note('A publisher’s colour name may have no verified HEX. Swatches below are personal garment alternatives.')+((model.notebook.tested.length||model.notebook.favourites.length)?strip([...model.notebook.tested,...model.notebook.favourites].slice(0,12)):note('No personally confirmed colours yet.'))+grid(...['Neutral','Accent','Earth tone','Pastel','Saturated','Formal','Eastern','Pattern combination'].map((k,i)=>{const c=['Navy blue','Cobalt','Olive green','Muted lavender','Emerald','Charcoal','Ivory','Dusty blue'][i],hex=E.value(c);return fact7(k,c+' · '+hex+' · '+(i===7?'pair with ivory':C.byName[c].garments||'personal alternative'));}))+note('For a blue accent, try a polo, scarf or small accessory. Owned blue alternatives · '+displays(X.match(ix(),'blue'))));
screen.fabrics=()=>{const f=FabricBook.byName[U.fabric];return heading(pages7.fabrics,'Compare research on cloth with construction and care guidance from the Fabric Encyclopedia.')+filters()+cards7(filtered(book().trends.filter(t=>t.category==='Fabric')))+panel('Fabric Encyclopedia',select('Material','fabric7',FabricBook.list.map(x=>x.name),f.name,true)+grid(...[['Season',f.season],['Airflow',f.air+'/5'],['Warmth',f.warmth+'/5'],['Durability',f.wear+'/5'],['Weight',f.gsm+' GSM'],['Care',f.care],['Budget band',f.cost],['Regional check',f.identify]].map(([k,v])=>fact7(k,v))))+note('Local availability depends on the shop. For suede-style, performance or recycled textiles, check fibre labels and construction. Environmental claims require separate documentation.');};
screen.grooming=()=>heading(pages7.grooming,'Cosmetic styling guidance from your shared LOOKS X observations.')+filters()+cards7(filtered(book().trends.filter(t=>t.category==='Grooming')),'No reviewed grooming trend matches this selection.')+panel('Personal grooming references',grid(...Object.entries({'Shared profile':[model.profile.age&&model.profile.age+' years',model.profile.gender].filter(Boolean).join(' · '),'Face shape':model.profile.face+(model.profile.provisional?' · provisional':''),'Hairline':model.groom.hairline,'Natural texture':model.groom.texture,'Density':model.groom.density,'Suggested hairstyle':model.lookChoices.hair,'Beard preference':model.groom.beard,'Beard suggestion':model.lookChoices.beard,'Eyewear / sunglasses':model.lookChoices.frames,'Maintenance':model.groom.maintenance}).map(([k,v])=>fact7(k,v)))+note('Compare short taper, French crop or textured crop with your barber using your natural growth. Use a watch you own and try a fragrance sample before choosing a full bottle.'));
screen.timeless=()=>heading(pages7.timeless,'Local planning guidance for pieces that can work across semesters.')+panel('Your planning mix',grid(...['Timeless','Contemporary','Experimental'].map((n,i)=>fact7(n,pref().allocation[i]+'%')))+goto7('Adjust planning preferences','settings'))+
 panel('Wardrobe essentials',X.summer.filter((_,i)=>[0,1,4,5,6].includes(i)).map(row=>{const p=X.plan(row,'Summer',model,ix());return fold(p.name,bodyText(p.advice)+fact7('Owned alternatives',displays(p.owned))+fact7('Coordinating garments',displays(p.mates))+fact7('Care',FabricBook.byName[p.material]?.care||'Follow the label'));}).join(''))+filters()+cards7(filtered(book().trends.filter(t=>X.newest(t).classification==='Timeless Fashion')),'No published timeless-fashion record matches the filters.');

