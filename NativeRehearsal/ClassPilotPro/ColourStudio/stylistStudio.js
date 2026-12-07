'use strict';
const T=StylistEngine,sections6={'Consultation':{stylistHome:'AI Stylist Dashboard',chat6:'Stylist Conversation',daily6:'Daily Outfit Recommendations',gen6:'Smart Outfit Generator'},'Studio':{advanced6:'Advanced Outfit Builder',analysis6:'Outfit Analysis',virtual6:'Virtual Styling Studio'},'Library':{learn6:'Personal Style Learning',saved6:'Saved Recommendations',plans6:'Style Plans'},'Settings':{provider6:'AI Provider Settings',prefs6:'Recommendation Preferences'}};
Object.keys(Rgroups).forEach(k=>delete Rgroups[k]);Object.assign(Rgroups,sections6);Object.assign(routes,...Object.values(sections6));Object.assign(views,routes);ui.view='stylistHome';
const S={brief:null,results:[],chat:'',search:'',question:'',name:'',filter:'',selected:'',compare:'',edit:null,photo:null,attrs:null,plan:null,planRev:null,planKind:T.planTypes[0],planStart:'',provider:null,diagnostic:'',requestStatus:'',newChat:false,lang:'Auto',working:false,generationRev:'',pick:'',vMode:'Flat lay'};
const book6=()=>model.stylist;
function idMap(cards=book6().cards){return new Map(cards.map(c=>[c.id,c]));}
function b6(){if(!S.brief)S.brief=T.brief(model);return {...S.brief,day:today()};}
function rank6(b=b6(),count=3){return T.rank(ix(),b,model,rid,Math.random,count);}
function remember(book,cards){const ids=new Set(book.cards.map(c=>c.id));for(const c of cards)if(!ids.has(c.id)){book.cards.push(clone(c));ids.add(c.id);}}
function prune(book){
 const used=new Set([...book.saved,...book.chats.flatMap(c=>c.turns.flatMap(t=>t.cards)),...book.plans.flatMap(p=>p.days.map(d=>d.card).filter(Boolean)),...book.feedback.map(f=>f.card)]);
 const by=idMap(book.cards);for(const id of used)for(const a of by.get(id)?.alternatives||[])used.add(a);
 book.cards=book.cards.filter(c=>used.has(c.id));
}
async function save6(edit,extra={},rev=model.bookRev){
 const b=clone(book6());edit(b);prune(b);
 await native('stylistSave',{value:b,rev,...extra});await reload(true);
}
function cardBy(id){return S.results.find(c=>c.id===id)||idMap().get(id)||(S.planCards||[]).find(c=>c.id===id);}
function family(c){return [c,...c.alternatives.map(cardBy).filter(Boolean)];}
function useResults(cards){S.results=cards;S.generationRev=model.bookRev;S.selected=cards[0]?.id||'';}
function notifyBusy(t){const n=$('notice');n.textContent=t;n.classList.toggle('stylingBusy',!!t);}
async function pending6(title,work){S.working=true;$('main').setAttribute('aria-busy','true');$('skeleton6').hidden=false;notifyBusy(title);await new Promise(ok=>requestAnimationFrame(()=>requestAnimationFrame(ok)));try{return await work();}finally{S.working=false;$('main').setAttribute('aria-busy','false');$('skeleton6').hidden=true;notifyBusy('');}}
window.stylistProgress=n=>{if(S.working)notifyBusy('Receiving provider response · '+n+' bytes');};
const heading6=(name,sub)=>'<div class="title"><div><div class="eyebrow">STYLE X &nbsp;/&nbsp; Personal stylist</div><h1>'+esc(name)+'</h1><p>'+esc(sub)+'</p></div></div>';
function pieceArt(p,geometry=false){
 const g=ix().by.get(p.item),resolved=g||{name:p.name,role:({'Trousers':'Trousers','Footwear':'Shoes','Bag':'Bag','Jacket or coat':'Layer','Sweater':'Layer'})[p.slot]||'Top',details:{category:'',subcategory:''}};
 const art=plainGar({...resolved,hex:p.previewHex});return '<div class="pieceArt" style="--w:'+Number(p.width)/100+';--h:'+Number(p.length)/100+'">'+art+'</div>';
}
function visuals(c,mode='Flat lay'){
 if(!c.pieces.length)return '<div class="emptyOut">No owned pieces in this selection</div>';
 if(mode==='Layered')return '<div class="layerboard">'+layerArt6(c)+'</div>';
 return '<div class="lookStrip">'+c.pieces.map(p=>'<figure>'+(mode==='Photo collage'&&ix().by.get(p.item)?.details.images.length?thumb(ix().by.get(p.item)):pieceArt(p,true))+'<figcaption>'+esc(p.name)+'</figcaption></figure>').join('')+'</div>';
}
function layerArt6(c){
 const place={'Base layer':[57,14,.9],'Shirt or T-shirt':[55,15,.91],Trousers:[55,72,.91],Sweater:[50,13,.98],'Jacket or coat':[48,11,1],Footwear:[68,143,.7],Belt:[68,67,.72],Watch:[156,60,.31],Eyewear:[91,2,.42],Bag:[158,60,.6],'Additional accessories':[26,58,.45]};
 return '<svg viewBox="0 0 265 230" role="img" aria-label="Illustrated outfit layers"><ellipse cx="127" cy="27" rx="12" ry="16" fill="#9da89d"/>'+c.pieces.map(p=>{const [x,y,k]=place[p.slot],g=ix().by.get(p.item);return g?'<g transform="translate('+x+' '+y+') scale('+k*p.width/100+' '+k*p.length/100+')" opacity=".86">'+plainGar({...g,hex:p.previewHex}).replace(/^<svg[^>]*>|<\/svg>$/g,'')+'</g>':'';}).join('')+'</svg>';
}
function spending(s){return s.minPKR==null?'No recorded price range':numMoney(s.minPKR)+' – '+numMoney(s.maxPKR);}
function recCard(c,expanded=false){
 const owned=c.pieces.map(p=>{const g=ix().by.get(p.item);return fact(p.slot,p.name+(g?(W.canWear(g)?' · owned':' · currently '+g.details.status):' · removed since recommendation'));}).join('');
 return '<article class="rec6"><div class="between"><div><small>'+esc(c.type)+' · '+esc(c.occasion)+'</small><h3>'+esc(c.summary)+'</h3></div><div class="score6">'+T.score(c)+'<small>/ 100</small></div></div>'+
 visuals(c)+strip(c.palette)+tags([c.season,c.style,c.purchases.length?'Optional purchases':'Owned selection · PKR 0 new spend'])+
 (c.uncertainty.length?note(c.uncertainty.join(' ')):'')+
 detailBlock('Outfit, fit and compatibility',owned+fact('Open positions',W.slots.filter(s=>!c.pieces.some(p=>p.slot===s)).join(' · ')||'All filled')+fact('Fit guidance',c.fit)+fact('Fabric guidance',c.fabric)+c.factors.map(f=>fact(f.key+' · '+f.value+'/100 · weight '+f.weight,f.reason)).join('')+c.grooming.map(t=>note(t)).join(''),expanded)+
 (c.purchases.length?detailBlock('Suggested purchases',c.purchases.map(s=>fact(s.priority+' · '+s.name,[s.category,s.colour,s.fabric,s.fit].join(' · '))+note(s.reason+' '+s.combinations+' checked new outfits. '+spending(s)+'. '+s.source+'.')+fact('Recorded companions',s.companions.map(display).join(', ')||'None in a complete checked outfit')).join(''),true):'')+
 actionsRow(btn(book6().saved.includes(c.id)?'Remove favourite':'Save recommendation','star6',c.id),btn('Customize','edit6',c.id),btn('Preview','preview6',c.id),btn('Give feedback','feedback6',c.id))+'</article>';
}
const deskArt=()=>'<svg viewBox="0 0 300 230" role="img" aria-label="Tailored jacket, colour swatches and folded trousers"><rect width="300" height="230" fill="#d7cfb6"/><path d="M34 25h231v180H34z" fill="#e8e2d0" stroke="#a39d84"/><g transform="rotate(-5 100 110)"><path d="m58 66 29-17 18 4 18-4 28 16 17 76-14 4-13-42 4 78-81 0 5-79-15 43-14-6z" fill="#496056" stroke="#34453e"/><path d="m87 50 16 78 19-78-17 4z" fill="#e7deca"/><path d="m87 51-9 30 11 5-5 9 19 33m20-76 9 29-12 7 5 7-22 33v49m10-62 23-3" fill="none" stroke="#a9b3a0"/></g><path d="M189 82h43l4 77-18 2-8-52-4 54-19-2z" fill="#999375" stroke="#6d705a"/><circle cx="182" cy="48" r="10" fill="#40564c"/><circle cx="207" cy="48" r="10" fill="#a28264"/><circle cx="232" cy="48" r="10" fill="#c5b898"/><path d="M173 186h66m-66 6h42" stroke="#928e79"/></svg>';
screen.stylistHome=()=>{
 const p=model.profile,b=book6();return '<section class="atelier"><div class="copy"><div class="eyebrow">'+esc(p.name||'Personal styling')+' &nbsp;/&nbsp; '+esc(s5().season)+'</div><h1>The personal<br><i>stylist.</i></h1><p>'+esc(p.location)+' · '+ix().active.length+' active wardrobe pieces</p>'+btn('Start a consultation','chatNew')+'</div><div class="closetArt">'+deskArt()+'</div></section>'+
 '<div class="three">'+panel('Today’s outfit',note(s5().activity+' · '+s5().temperature+' °C · '+s5().humidity+'% humidity')+goB('See daily choices','daily6'))+panel('Your style plans',note(b.plans.length+' saved plans')+goB('Open planner','plans6'))+panel('Saved recommendations',note(b.saved.length+' favourites')+goB('Open saved looks','saved6'))+'</div>'+
 panel('Styling profile',tags([p.body||'Body shape unconfirmed',p.face+(p.provisional?' · provisional':''),p.complexion||'Complexion unrecorded',p.undertone||'Undertone unconfirmed',...p.styles])+detailBlock('Profile and grooming context',fact('Age / gender / height',[p.age,p.gender,model.height&&model.height+' cm'].filter(Boolean).join(' · '))+fact('Occupation and lifestyle',model.occupation+' · '+model.groom.lifestyle)+fact('Natural tone / current complexion',(p.skinTone||'Unknown')+' · '+(p.complexion||'Unknown'))+fact('Body evidence',model.bodyEvidence)+fact('Measurements (cm)',Object.entries(model.bodyMeasures).map(([k,v])=>k+' '+v).join(', ')||'No optional measurements')+fact('LOOKS X choices',Object.values(model.groom.selected).join(' · ')||'No selections recorded')+fact('Budget',model.budget||model.seasonal.spending))+actionsRow(btn('Edit shared profile','editIdentity'),goB('Recommendation preferences','prefs6')))+
 panel('Local data',actionsRow(btn('Export notebook backup…','backupRack'),btn('Restore notebook backup…','restoreRack')));
};
function controls6(){
 const b=b6(),options=['University','Presentation','Examination','University event','Meeting','Interview','Formal','Everyday','Family gathering','Gym'];
 return fields(select('Styling mode','mode6',T.modes,b.mode,true),select('Fashion style','style6',[...new Set([b.style,...T.styles,...model.profile.styles])],b.style,true),select('Occasion','occasion6',[...new Set([b.occasion,...options])],b.occasion,true),select('Season','season6',seasons5,b.season,true),input('Temperature °C','temp6',b.temp,'number','min="-50" max="60" data-change="temp6"'),input('Humidity %','humidity6',b.humidity,'number','min="0" max="100" data-change="humidity6"'),select('Weather','rain6',['Dry','Showers','Steady rain'],b.rain,true),select('Tradition','trad6',['Any','Eastern','Western'],b.tradition,true),select('Layering','layers6',['Weather-based','Add a layer','Light'],b.layers,true),select('Comfort','comfort6',['Balanced','Runs hot','Runs cold','Room to move'],b.comfort,true),input('New clothing budget · PKR','budget6',b.cap??'','number','min="0" max="100000000" data-change="budget6"'),select('Purchase suggestions','buy6',[['no','Owned clothing only'],['yes','Include separate suggestions']],b.additions?'yes':'no',true))+
 detailBlock('Lock garments',note('Choose one garment per position. An unavailable lock stays flagged until released.')+'<div class="checks">'+ix().items.map(g=>'<label><input type="checkbox" data-lock6="'+g.id+'" '+(b.locks.includes(g.id)?'checked':'')+'> '+esc(g.name)+' · '+esc(W.slot(g))+' · '+esc(g.details.status)+'</label>').join('')+'</div>');
}
for(const [k,p] of [['style6','style'],['occasion6','occasion'],['season6','season'],['rain6','rain'],['trad6','tradition'],['layers6','layers'],['comfort6','comfort']])changes[k]=v=>{S.brief={...b6(),[p]:v};};
for(const [k,p,min,max] of [['temp6','temp',-50,60],['humidity6','humidity',0,100],['budget6','cap',0,1e8]])changes[k]=v=>{if(!v&&p==='cap'){S.brief={...b6(),cap:null};return;}if(v===''||!Number.isFinite(+v)||+v<min||+v>max){render();throw Error('Enter a number in the displayed range.');}S.brief={...b6(),[p]:+v};};
changes.buy6=v=>{S.brief={...b6(),additions:v==='yes'};};changes.mode6=v=>{S.brief=T.modeBrief(b6(),v,s5());render();};
actions.generate6=()=>pending6('Comparing owned pieces…',()=>{useResults(rank6());render();});
actions.today6=()=>{S.brief={...T.brief(model),day:today()};return actions.generate6();};
const resultPanels=()=>S.results.map((c,i)=>'<div class="sectionhead"><h2>'+(c.purchases.length?'Optional additions':'Look '+(i+1))+'</h2></div>'+recCard(c)).join('');
screen.gen6=()=>heading6('Smart outfit generator','Set the brief and lock the pieces you want to keep.')+panel('Outfit brief',controls6()+actionsRow(btn('Generate ranked looks','generate6','','primary'),btn('Ask configured provider…','rankOnline')))+resultPanels();
screen.daily6=()=>{if(!S.results.length)useResults(rank6({...T.brief(model),day:today()}));return heading6('Daily outfit recommendations',today()+' · '+model.profile.location)+actionsRow(btn('Refresh from today’s conditions','today6'),goB('Change brief','gen6'))+resultPanels();};
actions.star6=async id=>{const c=cardBy(id);await save6(b=>{if(b.saved.includes(id))b.saved=b.saved.filter(x=>x!==id);else{remember(b,family(c));b.saved.push(id);}});};
screen.saved6=()=>heading6('Saved recommendations','Your favourite outfits retain their saved palette and silhouette settings.')+(book6().saved.length?book6().saved.map(id=>recCard(cardBy(id))).join(''):note('Save a recommendation from a conversation, daily outfits or the generator.'));
actions.feedback6=id=>{S.pick=id;go('learn6');};
