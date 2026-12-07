'use strict';
const enter6=actions.dest;
actions.dest=async r=>{if(r==='provider6'){try{await status6();}catch(e){S.diagnostic=String(e.message||e);}}if(r==='daily6'){useResults(rank6({...T.brief(model),day:today()}));}return enter6(r);};
document.addEventListener('input',e=>{
 const el=e.target;if(el.id==='question6')S.question=el.value;if(el.id==='version6')S.versionName=el.value;
 if(el.dataset.lookedit&&S.edit){const p=S.edit.pieces.find(p=>p.item===el.dataset.key);if(p){p[el.dataset.lookedit]=el.type==='color'?E.hex(el.value):Number(el.value);const art=$('editArt6');if(art)art.innerHTML=visuals(S.edit);}}
 if(el.dataset.attr6!==undefined){if(!S.attrs)S.attrs=clone(book6().study.attributes);S.attrs[attr6[+el.dataset.attr6]]=el.value;}
 if(el.dataset.day6!==undefined&&S.plan){S.plan.days[+el.dataset.day6][el.dataset.prop]=el.value||((el.dataset.prop==='card')?null:'');}
});
document.addEventListener('change',e=>{
 const el=e.target;if(el.dataset.lock6){const b=b6(),id=el.dataset.lock6,slot=W.slot(ix().by.get(id));b.locks=b.locks.filter(x=>x!==id&&(!el.checked||!ix().by.has(x)||W.slot(ix().by.get(x))!==slot));if(el.checked)b.locks.push(id);S.brief=b;render();}
 if(el.id==='studyInput'&&el.files.length)run(()=>pending6('Sampling the photograph locally…',()=>analyse6(el.files[0])));
 if(el.dataset.day6!==undefined&&el.dataset.prop==='card'){S.plan.days[+el.dataset.day6].card=el.value||null;render();}
});
const prevRestore6=actions.restoreRack;actions.restoreRack=async()=>{await prevRestore6();Object.assign(S,{chat:'',edit:null,results:[],plan:null,planCards:[],photo:null,attrs:null,brief:null,pick:'',selected:'',compare:''});};

const baseRender6=render;
render=function(){
 if(model?.wardrobeDraft&&!S.receivedDraft){
  S.receivedDraft=true;const o=model.wardrobeDraft,live=o.pieces.filter(p=>ix().by.has(p.item));
  S.edit=T.makeCard(live,[],b6(),model,ix(),T.learned(model),rid);S.editRev=model.bookRev;S.versionName=o.name;ui.view='advanced6';
 }
 baseRender6();
};
