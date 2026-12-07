'use strict';
$('navigation').innerHTML=Object.entries(Rgroups).map(([name,items])=>'<optgroup label="'+esc(name)+'">'+options(Object.entries(items),ui.view)+'</optgroup>').join('');
$('rackNav').innerHTML=Object.entries(Rgroups).map(([name,items])=>'<h3>'+esc(name)+'</h3>'+Object.entries(items).map(([k,n])=>btn(n,'dest',k)).join('')).join('');
const renderRoom=render;
render=function(){renderRoom();if(!model)return;if(ui.view!=='photo')R.openPhoto=null;const active=routes[ui.view]?ui.view:'all';$('navigation').value=active;
 document.querySelectorAll('#rackNav button').forEach(b=>{if(b.dataset.v===active)b.setAttribute('aria-current','page');else b.removeAttribute('aria-current');});observePhotos();};
const finishRestore=actions.restoreRack;
actions.restoreRack=async()=>{await finishRestore();photoCache.clear();R.outfit=null;R.draft=null;R.pending.clear();R.maintenance.clear();R.generation=null;};
function updateForm(el){
 if(R.draft&&el.dataset.bind){
  const k=el.dataset.bind,v=el.value,d=R.draft.details;
  if(['name','role','hex'].includes(k))R.draft[k]=k==='hex'?E.hex(v):v;
  else if(['favourite','colourKnown'].includes(k))d[k]=v==='yes';
  else if(['secondary','styles','seasons','occasions','tags'].includes(k))d[k]=csv(v);
  else if(k==='measurements')R.measureText=v;else d[k]=v;
 }
 if(R.outfit){if(el.id==='outName')R.outfit.name=el.value;if(el.id==='outNotes')R.outfit.notes=el.value;if(el.id==='outFav')R.outfit.favourite=el.value==='yes';}
 if(['careDay','careText','careStatus','alterNote','alterDate','wearTarget','wearDate','wearSeason'].includes(el.id))R[el.id]=el.value;
}
let timer;
document.addEventListener('input',e=>{const el=e.target;updateForm(el);
 if(el.id==='rackSearch'){R.query=el.value;R.page=0;clearTimeout(timer);timer=setTimeout(()=>{if(!el.isConnected)return;const caret=el.selectionStart;render();$('rackSearch').focus({preventScroll:true});$('rackSearch').setSelectionRange(caret,caret);},120);}
});
document.addEventListener('click',e=>{const b=e.target.closest('[data-action]');if(b&&actions[b.dataset.action])run(()=>actions[b.dataset.action](b.dataset.v));});
document.addEventListener('change',e=>{const el=e.target;updateForm(el);
 if(el.id==='navigation'){if(!busy)actions.dest(el.value);return;}
 if(el.dataset.membership){const d=R.draft.details;d.collections=el.checked?[...new Set([...d.collections,el.dataset.membership])]:d.collections.filter(id=>id!==el.dataset.membership);return;}
 if(el.dataset.laundry){if(el.checked)R.maintenance.add(el.dataset.laundry);else R.maintenance.delete(el.dataset.laundry);render();return;}
 if(el.dataset.bind==='category'||el.dataset.bind==='subcategory'){
  const d=R.draft.details;R.draft.role=W.role(d.category,d.subcategory);$('g_role').value=R.draft.role;$('gSubs').innerHTML=options(W.catalogue[d.category]||[],d.subcategory);
 }
 if(el.dataset.bind==='hex'){R.draft.details.colourKnown=true;$('g_colourKnown').value='yes';}
 if(el.id==='keepPhotoOriginal')R.keepOriginal=el.checked;
 if(el.id==='rackFiles'||el.id==='rackReplacement'){const files=[...el.files],replace=el.id==='rackReplacement'?R.replacing:null;if(files.length)run(()=>importRackFiles(files,replace));}
 if(el.id==='personalPhoto'&&el.files.length){const f=el.files[0];run(async()=>{if(!['image/png','image/jpeg','image/webp'].includes(f.type)||f.size>24*1024*1024)throw Error('Choose a JPEG, PNG or WebP under 24 MiB.');const url=URL.createObjectURL(f),im=new Image();im.src=url;try{await im.decode();}catch(e){URL.revokeObjectURL(url);throw e;}if(R.personal)URL.revokeObjectURL(R.personal);R.personal=url;render();});}
 const fn=changes[el.dataset.change];if(fn)run(()=>fn(el.value));
});
document.addEventListener('dragstart',e=>{const b=e.target.closest('[data-item]');if(b)e.dataTransfer.setData('application/x-lifex-garment',b.dataset.item);});
document.addEventListener('dragover',e=>{const zone=e.target.closest('.rackSlot,.dropzone');if(zone||e.dataTransfer.types.includes('Files'))e.preventDefault();if(zone)zone.classList.add('dropping');});
document.addEventListener('dragleave',e=>e.target.closest('.dropping')?.classList.remove('dropping'));
document.addEventListener('drop',e=>{e.preventDefault();document.querySelectorAll('.dropping').forEach(n=>n.classList.remove('dropping'));const z=e.target.closest('.rackSlot,.dropzone');if(!z)return;if(z.dataset.slot)run(()=>choosePiece(e.dataTransfer.getData('application/x-lifex-garment'),z.dataset.slot));else if(e.dataTransfer.files.length)run(()=>importRackFiles([...e.dataTransfer.files]));});
window.addEventListener('pagehide',()=>{stopCamera();if(R.personal)URL.revokeObjectURL(R.personal);});
window.ColourUI={refresh:()=>{if(!busy)reload().catch(e=>inform(e.message||String(e)));}};
reload(true).catch(e=>{$('main').innerHTML=note('Open the personal wardrobe inside LIFE X to access your local records.');inform(e.message||String(e));});
