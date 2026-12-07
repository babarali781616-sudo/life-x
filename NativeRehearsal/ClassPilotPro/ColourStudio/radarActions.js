'use strict';
$('navigation').innerHTML=Object.entries(groups7).map(([k,items])=>'<optgroup label="'+esc(k)+'">'+options(Object.entries(items),ui.view)+'</optgroup>').join('');
$('rackNav').innerHTML=Object.entries(groups7).map(([k,items])=>'<h3>'+esc(k)+'</h3>'+Object.entries(items).map(([id,n])=>goto7(n,id)).join('')).join('');
const baseRender=render;
render=function(){
 if(!model?.radar)return;
 const root=document.documentElement;
 root.style.setProperty('--radarBlur',(model.solid?0:pref().blur*model.glass)+'px');
 root.style.setProperty('--radarAlpha',model.solid?1:Math.min(1,1-(1-pref().opacity/100)*model.glass));
 const keepFilter=document.querySelector("#rf_year")?.closest("details")?.open;
 baseRender();if(keepFilter&&$("rf_year"))$("rf_year").closest("details").open=true;lazyPhotos();document.querySelectorAll('#rackNav button').forEach(b=>{if(b.dataset.v===ui.view)b.setAttribute('aria-current','page');else b.removeAttribute('aria-current');});
};
actions.goto7=k=>{U.page=0;go(k);};actions.recordPage=v=>{U.page=Number(v);render();};actions.read7=id=>{U.detail=id;go('record');};
actions.url7=url=>native('radarSource',{url});
actions.mark7=async id=>{await saveJournal(b=>{b.bookmarks=b.bookmarks.includes(id)?b.bookmarks.filter(v=>v!==id):[...b.bookmarks,id];});};
actions.unfilter=()=>{U.filters={};render();};
changes.family7=v=>{U.family=v;U.shape=shapeFamilies[v][0];render();};changes.shape7=v=>{U.shape=v;render();};changes.fabric7=v=>{U.fabric=v;render();};
for(const k of ['year','season','category','source','region','confidence','relevance'])changes['rf_'+k]=v=>{U.filters[k]=v;U.page=0;render();};
changes.otherYear=v=>{if(v&&(!Number.isInteger(Number(v))||v<1900||v>2200))throw Error('Enter a year from 1900 to 2200.');U.filters.year=v;render();};
document.addEventListener('click',e=>{const b=e.target.closest('[data-action]');if(!b)return;const a=b.dataset.action;if(a==='cancel7'){native('radarCancel').catch(e=>inform(e.message));return;}if(a==='refresh7'){refresh7().catch(e=>inform(e.message));return;}if(actions[a])run(()=>actions[a](b.dataset.v));});
document.addEventListener('change',e=>{const el=e.target;if(el.id==='navigation'){U.page=0;go(el.value);return;}const fn=changes[el.dataset.change];if(fn)run(()=>fn(el.value));});
let initialized=false;
window.ColourUI={refresh:()=>{if(initialized&&!busy&&!U.refreshing)reload().catch(e=>inform(e.message));}};
(async()=>{try{await native('radarInit');await reload(true);initialized=true;due7();}catch(e){$('main').innerHTML=note('Fashion Radar could not open the local notebook. '+(e.message||e));}})();
const dueTimer=setInterval(()=>{if(initialized)due7();},900000);
document.addEventListener('visibilitychange',()=>{if(initialized&&!document.hidden)due7();});
window.addEventListener('pagehide',()=>{clearInterval(dueTimer);photoObserver?.disconnect();if(U.refreshing)native('radarCancel').catch(()=>{});});

