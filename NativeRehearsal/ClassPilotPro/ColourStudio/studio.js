'use strict';
const C=ColourCatalogue,E=ColourEngine;
const views={home:'Colour Intelligence Dashboard',profile:'Personal Complexion Profile',analysis:'Undertone Analysis',seasons:'Twelve-Season Analysis',palette:'Personal Colour Palette',drape:'Colour Draping Studio',matcher:'Outfit Colour Matcher',weather:'Seasonal Colour Guide',eastern:'Eastern Colour Guide',accessories:'Accessory Colour Guide',capsule:'Capsule Colour Planner',saved:'Saved Colour Combinations',learn:'Visual Learning Guide'};
const screen={}, actions={}, changes={};
const ui={view:'home',group:C.groups[0],selected:'Navy blue',basket:[],season:'',answers:[],samples:{},sample:'skin',light:'Indirect daylight',filtered:false,photoResult:null,analysisImage:'',drapeImage:'',photoKey:'',unsavedPhoto:false,drapePair:0,drapeHex:C.comparisons[0].map(E.value),brightness:[0,0],intensity:[1,1],anchor:E.value('Deep teal'),mode:'Neutral-based',anchorRole:'Top',role:'Top',outfit:null,extracted:[],garmentImage:'',weather:'',eItem:'Kurta',eEvent:'University',eStyle:'Contemporary',eWeather:'Summer',acc:'Eyeglasses',finish:'',lesson:'Colour wheel',hue:160,sat:42,lightness:46};
let model, busy=false, noticeTimer;
const $=id=>document.getElementById(id);
function esc(v){return String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
const native=(action,args={})=>window.webkit.messageHandlers.colour.postMessage({action,...args});
const uid=()=>{const b=crypto.getRandomValues(new Uint8Array(16));b[6]=(b[6]&15)|64;b[8]=(b[8]&63)|128;const s=Array.from(b,x=>x.toString(16).padStart(2,'0')).join('');return [s.slice(0,8),s.slice(8,12),s.slice(12,16),s.slice(16,20),s.slice(20)].join('-');};
const clone=v=>JSON.parse(JSON.stringify(v));
const btn=(label,a,value='',cls='')=>'<button type="button" class="'+esc(cls)+'" data-action="'+esc(a)+'" data-v="'+esc(value)+'">'+esc(label)+'</button>';
const options=(list,selected)=>list.map(x=>{const [v,label]=Array.isArray(x)?x:[x,x];return '<option value="'+esc(v)+'"'+(String(v)===String(selected)?' selected':'')+'>'+esc(label)+'</option>';}).join('');
const field=(label,html)=>'<label class="field">'+esc(label)+html+'</label>';
const select=(label,id,list,selected,bind=false)=>field(label,'<select id="'+esc(id)+'"'+(bind?' data-change="'+esc(id)+'"':'')+'>'+options(list,selected)+'</select>');
const input=(label,id,value,type='text',extra='')=>field(label,'<input type="'+type+'" id="'+id+'" value="'+esc(value)+'" '+extra+'>');
const val=id=>$(id).value.trim();
const strip=colours=>'<div class="strip" aria-hidden="true">'+colours.map(x=>'<span style="background:'+E.hex(x)+'"></span>').join('')+'</div>';
const dot=x=>'<i class="dot" style="--c:'+E.hex(x)+'"></i>';
const hexButton=(x,action)=>'<button data-action="'+action+'" data-v="'+E.hex(x)+'">'+dot(x)+esc(E.named(x))+' <code>'+E.hex(x)+'</code></button>';
const title=(name,description)=>'<div class="title"><div><div class="eyebrow">STYLE X &nbsp;/&nbsp; Colour studio</div><h1>'+esc(name)+'</h1><p>'+esc(description)+'</p></div></div>';
const panel=(name,body)=>'<section class="panel">'+(name?'<h2>'+esc(name)+'</h2>':'')+body+'</section>';
const fact=(label,v)=>'<div class="fact"><small>'+esc(label)+'</small><strong>'+esc(v||'Unconfirmed')+'</strong></div>';
const swatch=c=>'<button class="swatch" data-action="showColour" data-v="'+esc(c.name)+'"><span class="ink" style="background:'+E.hex(c.hex)+'"></span><span class="caption"><b>'+esc(c.name)+'</b><code>'+c.hex+'</code></span></button>';
const swatches=list=>'<div class="swatches">'+list.map(swatch).join('')+'</div>';
const note=v=>'<p class="note">'+esc(v)+'</p>';
const actionsRow=(...items)=>'<div class="actions">'+items.join('')+'</div>';
const tags=list=>'<div class="tags">'+list.map(x=>'<span class="tag">'+esc(x)+'</span>').join('')+'</div>';
function inform(msg){$('notice').textContent=msg;clearTimeout(noticeTimer);noticeTimer=setTimeout(()=>{$('notice').textContent='';},4200);}
function appear(){const root=document.documentElement;root.dataset.theme=model.theme;if(model.seasonal)root.style.setProperty('--seasonBlur',(model.solid||model.notebook.neutral?0:model.seasonal.blur*model.glass)+'px');root.style.setProperty('--glass',model.glass);root.classList.toggle('neutral',model.notebook.neutral);root.classList.toggle('solid',model.solid);root.classList.toggle('noMotion',model.reduceMotion);}
function render(){if(!model)return;appear();$('navigation').value=ui.view;$('main').innerHTML='<div class="stack">'+screen[ui.view]()+'</div>';}
function go(view){if(!views[view])return;ui.view=view;render();window.scrollTo(0,0);$('main').focus({preventScroll:true});}
function adopt(next){
  const changed=!model||model.bookRev!==next.bookRev||model.profileRev!==next.profileRev;
  if(model&&model.notebook.photoID!==next.notebook.photoID&&!ui.unsavedPhoto){ui.drapeImage='';ui.photoKey='';}
  model=next;appear();return changed;
}
async function reload(force=false){const changed=adopt(await native('state'));if(changed||force)render();if(ui.view==='drape')await fetchPortrait();}
async function fetchPortrait(){const id=model.notebook.photoID;if(id&&!ui.unsavedPhoto&&id!==ui.photoKey){ui.photoKey=id;try{const img=await native('readPhoto');if(ui.photoKey===id&&!ui.unsavedPhoto){ui.drapeImage=img?'data:image/jpeg;base64,'+img:'';if(ui.view==='drape')render();}}catch(e){ui.photoKey='';throw e;}}}
async function saveBook(edit){const v=clone(model.notebook);edit(v);await native('saveNotebook',{rev:model.bookRev,value:v});await reload(true);}
async function saveProfile(edit){const p=model.profile;const v={complexion:p.complexion,skinTone:p.skinTone,undertone:p.undertone,styles:[...p.styles],traits:clone(p.traits)};edit(v);await native('saveProfile',{rev:model.profileRev,value:v});await reload(true);}
async function addSet(name,category,colours){if(!name.trim())throw Error('Give the palette a name.');await saveBook(n=>n.palettes.push({id:uid(),name:name.trim(),category,colours:[...new Set(colours.map(E.hex))]}));inform('Palette saved.');}
async function toggleHex(key,x){x=E.hex(x);await saveBook(n=>{n[key]=n[key].includes(x)?n[key].filter(v=>v!==x):[...n[key],x];});}
async function pick(purpose){const data=await native('pick',{purpose});return data?'data:image/jpeg;base64,'+data:'';}
async function run(fn){if(busy)return;busy=true;try{await fn();}catch(e){inform(e.message||String(e));try{await reload();}catch(_){} }finally{busy=false;}}
function outfitArt(o,interactive=true){
  const path=(role,d)=>'<path '+(interactive?'data-role="'+role+'" tabindex="0" role="button" aria-label="Edit '+role+'" ':'')+'fill="'+E.hex(o.colours[role])+'" stroke="#505a51" stroke-width="1.3" stroke-linejoin="round" d="'+d+'"><title>'+role+' · '+E.hex(o.colours[role])+'</title></path>';
  return '<svg class="'+(interactive?'outfit':'illustration')+'" viewBox="0 0 330 235" aria-label="Flat lay of an eight-piece outfit">'+
    path('Layer','M39 31l27-10 21 0 25 11 17 57-18 6-10-25 1 62-56 0 2-60-12 29-18-8z')+
    path('Top','M54 37l12-6q11 12 21 0l12 6-3 22-8-3 2 51H59l2-51-8 4z')+
    path('Trousers','M155 27l58 3-2 80-9 79-22-1 1-95-11 93-22-3 1-82z')+
    path('Belt','M154 29l59 3-1 7-59-3z')+
    path('Shoes','M25 178q8-1 15 7l18 9q6 7-3 10l-32-4q-5-2-3-10z M73 178q10-1 16 8l17 10q5 6-4 9l-32-6q-4-4 0-11z')+
    path('Bag','M246 147l7-7 1-10q2-24 17-22 15 0 16 25l1 7 8 5 4 59-59-1z M261 140h19q-1-24-10-24-8 0-9 24z')+
    path('Watch','M261 26l11 0 1 16q8 6 5 15l-5 5-1 13h-11l-1-14q-13-8-2-19z')+
    path('Glasses','M36 146q13-6 27-1l3 2 4-2q15-3 27 1l-3 10q-4 7-17 4l-6-11h-7l-4 9q-10 5-19-1z')+
    '<g stroke="#555f52" fill="none" opacity=".65"><path d="m47 39 8 7m43-9-4 7M76 42v57m80-52 12-7m42 9-13-7m-15-3-2 47M252 153h39m-30-104q5-6 11 0"/></g></svg>';
}
const navCards=[['palette','◐','Personal palette','Swatches, pairings and favourites'],['drape','◒','Draping studio','Compare two colours near the face'],['matcher','◇','Outfit matcher','Build around a garment you own'],['analysis','◓','Undertone analysis','Guided comparisons and photo sampling'],['capsule','▤','Capsule planner','Plan around your wardrobe and budget'],['learn','◎','Visual learning guide','Explore hue, patterns and harmony']];
screen.home=()=>{
  const p=model.profile,n=model.notebook,list=E.ranked(C.colours.filter(c=>c.groups.includes('Everyday colours')),p,n).slice(0,6), study=E.seed(n.weather==='Winter'?8:n.weather==='Monsoon'?5:6,p,n);
  return '<section class="hero"><div class="herotext"><div class="eyebrow">Personal colour intelligence</div><h1>The colour<br><i>studio.</i></h1><p>'+esc(p.name||'Your profile')+' · '+esc(p.location)+'<br>Build a palette around the colours you wear, the clothes you own and the light you see them in.</p>'+btn('Explore my palette','go','palette')+'</div><div class="study"><small>WARDROBE STUDY &nbsp;/&nbsp; '+esc(n.weather.toUpperCase())+'</small>'+outfitArt(study,false)+strip(['Top','Trousers','Layer','Shoes','Watch'].map(k=>study.colours[k]))+'</div></section>'+
  '<div class="sectionhead"><h2>Your workbench</h2>'+btn('Edit profile','go','profile')+'</div><div class="three">'+navCards.map(([id,icon,name,sub])=>'<button class="folio" data-action="go" data-v="'+id+'"><span class="medallion" aria-hidden="true">'+icon+'</span><span><b>'+name+'</b><small>'+sub+'</small></span><span class="arrow" aria-hidden="true"></span></button>').join('')+'</div>'+
  '<div class="sectionhead"><h2>Everyday rotation</h2><small>'+esc(n.weather)+' · '+n.favourites.length+' favourites</small></div>'+swatches(list)+
  panel('Studio settings','<div class="fields">'+input('Glass intensity','glass',model.glass,'range','min="0" max="1" step=".01" data-change="glass"')+field('Evaluation background',btn(n.neutral?'Neutral grey · on':'Use neutral grey','neutral'))+'</div>');
};
