'use strict';
const navGroups=Object.entries(groups8);
$('navigation').innerHTML=navGroups.map(([group,items])=>'<optgroup label="'+esc(group)+'">'+options(Object.entries(items),ui.view)+'</optgroup>').join('');
$('rackNav').innerHTML=navGroups.map(([group,items])=>'<h3>'+esc(group)+'</h3>'+Object.entries(items).map(([id,name])=>link8(name,id)).join('')).join('');
const renderWorkspace=render,photoCache=new Map();
let photoWatch,started=false;
async function loadPhoto8(img){
 const shopping=img.dataset.shopphoto,id=shopping||img.dataset.garmentphoto,key=(shopping?'s':'g')+id;
 if(!photoCache.has(key)){
  const result=shopping?await native('shopPhoto',{id}):await native('wardrobeImage',{id,size:'thumbnail'});
  const url=shopping?(result?'data:image/jpeg;base64,'+result:''):(result?.data?'data:'+result.mime+';base64,'+result.data:'');
  if(!url)return;
  if(photoCache.size>=24)photoCache.delete(photoCache.keys().next().value);
  photoCache.set(key,url);
 }
 if(img.isConnected)img.src=photoCache.get(key);
}
render=function(){
 if(!model?.shopping)return;
 const root=document.documentElement,s=s8().settings;
 root.style.setProperty('--radarBlur',(model.solid?0:12*model.glass)+'px');
 root.style.setProperty('--radarAlpha',model.solid?1:1-(1-s.opacity/100)*model.glass);
 renderWorkspace();
 document.querySelectorAll('#rackNav button').forEach(b=>{if(b.dataset.v===ui.view)b.setAttribute('aria-current','page');else b.removeAttribute('aria-current');});
 photoWatch?.disconnect();
 photoWatch=new IntersectionObserver(rows=>rows.filter(r=>r.isIntersecting).forEach(r=>{photoWatch.unobserve(r.target);loadPhoto8(r.target).catch(e=>inform(e.message));}));
 document.querySelectorAll('img[data-shopphoto],img[data-garmentphoto]').forEach(el=>photoWatch.observe(el));
 syncNotifications8().catch(e=>inform(e.message));
};
actions.go8=go;
actions.backup8=()=>native('bookExport');
actions.restore8=async()=>{photoCache.clear();await native('bookRestore');};
changes.glass8=async v=>{await native('glass',{value:Number(v)});await reload(true);};
changes.opacity8=v=>save8(b=>{b.settings.opacity=Number(v);});
changes.month8=v=>{if(/^\d{4}-\d{2}$/.test(v)&&v>='1900-01'&&v<='2200-12'){A.month=v;render();}};
document.addEventListener('click',e=>{const b=e.target.closest('[data-action]');if(b&&actions[b.dataset.action])run(()=>actions[b.dataset.action](b.dataset.v));});
document.addEventListener('change',e=>{
 const el=e.target;
 if(el.id==='navigation'){go(el.value);return;}
 if(el.dataset.checkocc){run(()=>save8(b=>{const o=b.occasions.find(x=>x.id===el.dataset.checkocc),step=o.steps[Number(el.dataset.n)];o.done=o.done.filter(x=>x!==step);if(el.checked)o.done.push(step);}));return;}
 const fn=changes[el.dataset.change];if(fn)run(()=>fn(el.value));
});
document.addEventListener('dragstart',e=>{const b=e.target.closest('[data-dragentry]');if(b)e.dataTransfer.setData('text/plain',b.dataset.dragentry);});
document.addEventListener('dragover',e=>{if(e.target.closest('[data-dropday]'))e.preventDefault();});
document.addEventListener('drop',e=>{const cell=e.target.closest('[data-dropday]');if(!cell)return;e.preventDefault();const id=e.dataTransfer.getData('text/plain');if(s8().entries.some(x=>x.id===id))run(()=>move8(id,cell.dataset.dropday));});
window.ColourUI={refresh:async()=>{
 if(!started||busy)return;
 try{
  const next=await native('state');
  if(!next.shopping){await native('shopInit');await reload(true);return;}
  const outside=JSON.stringify([model.timetable,model.routine8,model.supplies8,model.scheduleActivities,model.calendarDay])!==JSON.stringify([next.timetable,next.routine8,next.supplies8,next.scheduleActivities,next.calendarDay]);
  const changed=adopt(next);if(changed||outside)render();
 }catch(e){inform(e.message);}
}};
window.addEventListener('pagehide',()=>photoWatch?.disconnect());
(async()=>{try{await native('shopInit');await reload(true);started=true;}catch(e){$('main').innerHTML=note('Could not open the shopping notebook. '+(e.message||e));}})();
