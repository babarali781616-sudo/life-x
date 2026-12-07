'use strict';
$('navigation').innerHTML='<optgroup label="Seasonal fashion">'+options(Object.entries(rooms),ui.view)+'</optgroup><optgroup label="Shared colour workspace">'+options(Object.entries(views).filter(([k])=>!rooms[k]),ui.view)+'</optgroup>';
$('navigation').value=ui.view;
document.addEventListener('input',event=>{
 const el=event.target;
 if(el.dataset.outpath&&sUI.draft){
   const keys=el.dataset.outpath.split('.');let target=sUI.draft;
   for(const k of keys.slice(0,-1))target=target[k];
   target[keys[keys.length-1]]=el.type==='color'?E.hex(el.value):el.value;
   if(el.type==='color'){const art=$('outfitEditor').querySelector('.clothOutfit');art.innerHTML=A.flatlay(sUI.draft);}
 }
 if(el.dataset.measure){
   const v=el.value.trim();if(v==='')delete sUI.numbers[el.dataset.measure];else sUI.numbers[el.dataset.measure]=Number(v);
   sUI.cardText='';document.querySelector('.tailorcard')?.closest('.panel')?.remove();
 }
 if(el.dataset.shape!==undefined){
   const i=Number(el.dataset.shape),dims=sUI.dimensions||A.comparisons[sUI.shape].slice(1);dims[2*i]=Number($('width'+i).value);dims[2*i+1]=Number($('length'+i).value);sUI.dimensions=dims;
   $('shape'+i).innerHTML=shapePair(i,dims);$('shapeValue'+i).value=dims[i*2]+'% width · '+dims[i*2+1]+'% length';
 }
});
