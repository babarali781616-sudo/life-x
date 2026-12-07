'use strict';
const W=WardrobeEngine, F=SeasonalEngine;
const Rgroups={'Wardrobe':{rack:'Wardrobe Dashboard',all:'All Clothing',tops:'Tops',pants:'Trousers',winterRack:'Winter Clothing',eastRack:'Eastern Clothing',feet:'Footwear',access:'Accessories',collections:'Collections'},'Outfits':{builder:'Outfit Builder',savedRack:'Saved Outfits',generator:'Outfit Generator',fitting:'Virtual Fitting Studio'},'Planning and care':{capsules:'Capsule Wardrobe',gaps:'Wardrobe Gap Analysis',history:'Clothing Usage History',laundry:'Laundry and Maintenance'}};
const routes=Object.assign({},...Object.values(Rgroups));Object.assign(views,routes,{item:'Garment profile',editGarment:'Edit garment'});ui.view='rack';
const R={query:'',filterStatus:'',filterSeason:'',filterFav:false,archived:false,layout:'Gallery',page:0,collection:'',selected:'',draft:null,pending:new Map(),forms:{},creator:null,outfit:null,outRev:null,mode:'University',locks:new Set(),generation:null,compare:'',fittingID:'',fittingMode:'Flat lay',width:100,length:100,personal:'',maintenance:new Set(),careTopic:0,period:'Month',capsuleCount:10,capsuleMode:'University',merchGroup:'All',slot:W.slots[1],tray:'',recoSeason:null,collectionEdit:null};
const rid=()=>uid().toUpperCase(),p5=()=>({...model.profile,bodyMeasures:model.bodyMeasures}),n5=()=>model.notebook,s5=()=>model.seasonal,ld=()=>model.ledger;
let ixRev=null,currentIndex;
function ix(){if(ixRev!==model.bookRev){currentIndex=W.build(n5().wardrobe,ld(),model.itemDefaults);ixRev=model.bookRev;}return currentIndex;}
function today(){const d=new Date();return [d.getFullYear(),String(d.getMonth()+1).padStart(2,'0'),String(d.getDate()).padStart(2,'0')].join('-');}
const groupOf={tops:'Tops',pants:'Trousers',winterRack:'Winter clothing',eastRack:'Eastern clothing',feet:'Footwear',access:'Accessories'};
const intro=(t,s)=>'<div class="title"><div><div class="eyebrow">STYLE X &nbsp;/&nbsp; Personal wardrobe</div><h1>'+esc(t)+'</h1><p>'+esc(s)+'</p></div></div>';
const fields=(...a)=>'<div class="fields">'+a.join('')+'</div>', goB=(label,k)=>btn(label,'dest',k);
const stat=(k,v)=>'<div class="stat"><small>'+esc(k)+'</small><b>'+esc(v)+'</b></div>';
const numMoney=n=>'PKR '+Number(n).toLocaleString(undefined,{maximumFractionDigits:2});
const display=id=>ix().by.get(id)?.name||(ix().retired.has(id)?ix().retired.get(id).name+' (deleted)':'Unavailable item');
const readable=x=>x||'Unrecorded';
function ctx(mode=R.mode){return {...W.context(mode,s5()),...(R.criteria?.[mode]||{})};}
function plainGar(g){
 const k=W.slot(g),fill=E.hex(g.hex),paths={
 'Trousers':'M53 18h52l1 52-5 54H82l-4-64-6 64H49l1-55z',
 'Footwear':'M25 77q10-17 20-9l15 15 24 8q6 6-4 12l-52-3q-7-3-3-23z M81 59q10-15 18-7l15 15 19 9q6 7-4 10l-46-4q-6-3-2-23z',
 'Bag':'M43 54h13q0-32 23-32 22 0 22 32h13l6 66H39z M65 54h27q0-22-13-22-14 0-14 22z',
 'Belt':'M20 68h120v13H20z M99 65h22v20H99z','Watch':'M69 22h21l1 29q13 14 0 29l-1 31H69l-1-31q-14-15 0-29z','Eyewear':'M16 60q17-7 47-3l9 5h13l8-5q26-4 47 3l-4 17q-6 12-30 8l-12-17H65L53 85q-24 5-32-9z','Additional accessories':'M55 23h18l24 81-12 18-15-9z M75 24h18l-5 33z'};
 const top=/kurta|kameez/i.test(g.details.subcategory)?113:91;
 const d=paths[k]||('M52 31l18-9q10 9 20 0l18 9 18 34-15 8-13-20 2 '+(top-53)+'H57l2-'+(top-53)+'-12 19-15-8z');
 return '<svg viewBox="0 0 160 140" aria-label="'+esc(g.name)+' garment illustration" role="img"><path fill="'+fill+'" fill-rule="evenodd" stroke="#526056" stroke-width="1.5" d="'+d+'"/>'+(k==='Shirt or T-shirt'||k==='Jacket or coat'?'<path d="m69 24 11 13 10-13m-10 13v38" stroke="#6d746b" fill="none"/>':'')+'</svg>';
}
function thumb(g){const id=g.details.images?.[0];return '<div class="thumbnail"'+(id?' data-photo="'+esc(id)+'"':'')+'>'+plainGar(g)+'</div>';}
function garcard(g,drag=false){return '<button class="garcard" data-action="inspect" data-v="'+g.id+'"'+(drag?' draggable="true" data-item="'+g.id+'"':'')+'>'+thumb(g)+'<span class="caption"><b>'+esc(g.name)+'</b><small>'+esc(g.details.subcategory||g.details.category)+' · '+esc(g.details.status)+'</small></span></button>';}
function chips(list){return list.length?'<div class="tags">'+list.map(g=>btn(g.name,'inspect',g.id)).join('')+'</div>':'<small>No recorded items.</small>';}
function wardrobeArt(){return '<div class="closetArt"><svg viewBox="0 0 320 225" role="img" aria-label="Illustration of an open clothes rail"><path d="M27 208h267M40 205V27h238v178" stroke="#5a6959" stroke-width="4" fill="none"/><g stroke="#536556" stroke-width="2" fill="none"><path d="M85 28q-8-9-11 1-1 6 6 8v5l-26 15h51L80 42m61-14q-9-9-12 2 0 6 7 7v5l-26 15h52l-26-15m68-14q-8-9-11 1-1 6 6 8v5l-25 14h51l-26-14"/></g><g stroke="#687469"><path d="m54 57 18-9q7 8 15 0l18 9 7 51-13 4-6-30 2 72H61l2-74-8 30-12-3z" fill="#8c9f87"/><path d="m111 57 16-9q7 7 18 0l17 9 9 44-13 4-8-28 3 64h-35l2-63-8 29-12-4z" fill="#f1e9d7"/><path d="m176 56 17-8q8 8 15 0l18 9 10 55-12 4-9-32 4 85h-39l3-85-8 33-12-4z" fill="#976f58"/></g><path d="M78 62v82m59-83v66m64-63v38" stroke="#677062" fill="none"/></svg></div>';}
async function command(value,media=[],rev=model.bookRev){await native('wardrobeCommand',{value,media,rev});await reload(true);}
function confirmAction(t,s){const d=$('confirmRack');$('confirmTitle').textContent=t;$('confirmText').textContent=s;d.showModal();return new Promise(ok=>{const done=v=>{d.oncancel=null;d.close();ok(v);};$('yesRack').onclick=()=>done(true);$('cancelRack').onclick=()=>done(false);d.oncancel=e=>{e.preventDefault();done(false);};});}
actions.dest=r=>{if(!routes[r])return;R.collection='';R.page=0;go(r);};
actions.inspect=id=>{R.selected=id;go('item');};
screen.rack=()=>{
 const a=W.stats(ix()),owned=ix().active,s=s5(),rotation=W.generate(ix(),ctx('University'),p5(),n5(),[],today(),()=>.5);const hero='<section class="atelier"><div class="copy"><div class="eyebrow">'+esc(p5().name)+' &nbsp;/&nbsp; '+esc(s.season)+'</div><h1>My <i>wardrobe.</i></h1><p>'+owned.length+' active items · '+a.saved+' saved outfits<br>'+esc(p5().location)+'</p>'+btn('Add a garment','newItem')+'</div>'+wardrobeArt()+'</section>';
 return hero+panel('Wardrobe overview','<div class="numbers">'+Object.entries({'Clothing':a.clothes,'Footwear':a.shoes,'Accessories':a.accessories,'Summer':a.summer,'Winter':a.winter,'Eastern':a.eastern,'Western':a.western,'Favourites':a.favourites.length,'Filed or tagged':a.organized+'/'+owned.length,'Saved outfits':a.saved}).map(([k,v])=>stat(k,v)).join('')+'</div>'+fact('Recorded expenditure · includes archived items',numMoney(a.spend)+' across '+a.priced+' priced items'))+
 panel('Today’s rotation',owned.length?note(s.activity+' · '+s.temperature+' °C. '+(rotation.missing.length?'Your available items cover part of a campus outfit. Review missing positions in the generator.':'Your available wardrobe covers a campus outfit.'))+chips(rotation.pieces.map(p=>ix().by.get(p.item)))+actionsRow(goB('Generate from my wardrobe','generator'),goB('Build an outfit','builder')):'<p>Start with a garment you own, or review the examples below.</p>')+
 panel('Your starter examples','<p>Choose an example, edit its details and confirm ownership to add it to your inventory.</p>'+actionsRow(...W.starters.map((s,i)=>btn(s[0],'starter',String(i)))))+
 '<div class="two">'+panel('Recently added',chips(a.recent))+panel('Favourite garments',chips(a.favourites.slice(0,8)))+panel('Most worn',chips(a.frequent))+panel('Least worn',chips(a.rare))+'</div>'+
 panel('Laundry and organization',tags(Object.entries(a.counts).map(([k,v])=>k+' · '+v))+actionsRow(goB('Laundry board','laundry'),goB('Organize collections','collections')))+
 panel('Profile and local data',tags([p5().body,p5().face+(p5().provisional?' · provisional':''),p5().undertone||'Undertone unconfirmed',s.lifestyle])+actionsRow(btn('Edit shared profile','editIdentity'),btn('Export LOOKS X backup…','backupRack'),btn('Restore LOOKS X backup…','restoreRack'))+
 fields(input('Glass intensity','rackGlass',model.glass,'range','min="0" max="1" step=".01" data-change="rackGlass"'),input('Header blur','rackBlur',s.blur,'range','min="0" max="16" step="1" data-change="rackBlur"')));
};
changes.rackGlass=async v=>{await native('glass',{value:Number(v)});await reload(true);};
changes.rackBlur=async v=>{await native('saveSeasonal',{rev:model.bookRev,value:{...s5(),blur:Number(v)}});await reload(true);};
actions.editIdentity=()=>native('editIdentity');actions.backupRack=()=>native('bookExport');actions.restoreRack=()=>native('bookRestore');
function newGar(name='',cat='Tops',sub='',hex='#9CA39A',known=false){return {id:rid(),name,hex,role:W.role(cat,sub),details:{...clone(model.itemDefaults),category:cat,subcategory:sub,colourKnown:known,added:today(),system:cat==='Eastern clothing'?'Eastern':'Unspecified'}};}
function editGar(g){R.pending.clear();R.copyPhotos=new Set();R.keepOriginal=false;R.photoEdit=null;R.photoSource=null;R.processing=null;R.suggestions=null;R.photoParams=null;R.draft=clone(g);R.editRev=model.bookRev;go('editGarment');}
actions.newItem=()=>editGar(newGar('',groupOf[ui.view]||'Tops'));actions.starter=v=>{const [name,cat,sub,c]=W.starters[+v];editGar(newGar(name,cat,sub,E.value(c),true));};
actions.editItem=id=>editGar(ix().by.get(id));
actions.duplicateItem=id=>{const g=clone(ix().by.get(id));g.id=rid();g.name+=' copy';Object.assign(g.details,{alterations:[],care:[],added:today(),reminder:'',status:'Available'});delete g.details.price;g.details.purchased='';editGar(g);R.copyPhotos=new Set(g.details.images);};
actions.deleteItem=async id=>{if(await confirmAction('Delete this garment?','Its photographs are removed. Saved outfits and wear entries retain a named deleted-item reference.')){await command({op:'deleteItem',id});go('all');}};
actions.archiveItem=async id=>{const g=ix().by.get(id);await command({op:'batch',ids:[id],status:g.details.status==='Archived'?'Available':'Archived',day:today()});};
