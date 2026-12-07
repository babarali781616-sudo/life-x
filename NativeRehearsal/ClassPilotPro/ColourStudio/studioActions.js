'use strict';
const lessons={
 'Colour wheel':['Turn the hue around the wheel. Use one hue for the shirt and the opposite hue in a small accessory.','رنگوں کا دائرہ دیکھیں۔ قمیص کے رنگ کے مقابل رنگ کو چھوٹے اسکارف یا ٹائی میں آزمائیں۔'],
 'Warm and cool':['Compare a warm beige shirt and a cool grey layer in the same light. Notice which you prefer near your face.','ایک ہی روشنی میں گرم بیج اور ٹھنڈا سرمئی رنگ چہرے کے قریب رکھ کر دیکھیں۔'],
 'Hue, saturation and brightness':['Hue chooses the family. Saturation controls vividness. Brightness sets the maximum RGB channel. Lower it to darken the sample.','رنگت سے رنگ کا خاندان بدلتا ہے۔ شدت کم کرنے سے رنگ مدھم اور روشنی بڑھانے سے ہلکا ہوتا ہے۔'],
 'Colour contrast':['Compare the lightness of the top and trousers. Larger differences draw a clearer dividing line.','قمیص اور پتلون کے ہلکے اور گہرے پن میں زیادہ فرق لباس کے حصوں کو نمایاں کرتا ہے۔'],
 'Colour harmony':['The shirt, trousers and layer use three hues spaced around the wheel. Keep the brightest colour on the smallest area.','دائرے پر برابر فاصلے کے تین رنگ آزمائیں۔ سب سے شوخ رنگ کم حصے پر رکھیں۔'],
 'Neutral clothing combinations':['Try one coloured shirt with stone trousers and a navy layer. Repeat a leather finish in shoes and belt.','رنگین قمیص کے ساتھ سادہ پتلون اور نیوی جیکٹ پہنیں۔ جوتے اور بیلٹ میں ایک ہی رنگ دہرائیں۔'],
 'Pattern coordination':['Pair a wider stripe with a quieter solid. If using two patterns, change their scale and repeat one colour.','چوڑی دھاری کے ساتھ سادہ کپڑا آزمائیں۔ دو نقشوں میں پیمانہ بدلیں اور ایک رنگ مشترک رکھیں۔'],
 'Tonal dressing':['Use a related hue for every garment, varying lightness and fabric texture to keep the pieces distinct.','ایک ہی رنگ کے مختلف ہلکے اور گہرے شیڈ پہنیں۔ کپڑے کی بناوٹ بدلنے سے تہیں واضح رہتی ہیں۔'],
 'Seasonal colour analysis':['Compare soft, clear, light and deep versions beside your face. Keep the version you like under repeatable lighting.','چہرے کے پاس مدھم، شوخ، ہلکے اور گہرے رنگ ایک ہی روشنی میں آزمائیں۔ اپنی پسند نوٹ کریں۔']
};
function teaching(){
 const h=ui.hue,s=ui.sat/100,l=ui.lightness/100,x=E.fromHSV(h,s,l),mode={'Colour harmony':'Triadic','Colour contrast':'High-contrast','Tonal dressing':'Tonal','Colour wheel':'Complementary'}[ui.lesson]||'Neutral-based';
 const o=E.outfit(x,mode,model.profile,model.notebook);
 if(ui.lesson==='Warm and cool'){o.colours.Top=E.value('Warm beige');o.colours.Layer=E.value('Cool grey');}
 const chips=ui.lesson==='Seasonal colour analysis'?[E.fromHSL(h,.18,.65),E.fromHSL(h,.8,.55),E.fromHSL(h,s,.78),E.fromHSL(h,s,.25)]:[o.colours.Top,o.colours.Trousers,o.colours.Layer];
 return '<div class="study">'+outfitArt(o,false)+strip(chips)+'</div>'+(ui.lesson==='Pattern coordination'?'<div class="pattern" style="background:repeating-linear-gradient(60deg,'+x+' 0 12px,#dbdccc 12px 24px)"></div>':'')+'<code>'+x+' · hue '+h+'° · saturation '+ui.sat+'% · lightness '+ui.lightness+'%</code>';
}
screen.learn=()=>title(views.learn,'Explore one principle at a time and see it applied to clothing.')+
 panel('Colour lessons',select('Topic','lesson',Object.keys(lessons),ui.lesson,true)+'<div class="two"><div class="column"><div class="wheel" id="wheel" role="slider" tabindex="0" aria-label="Hue wheel" aria-valuemin="0" aria-valuemax="359" aria-valuenow="'+ui.hue+'"></div>'+
 [['Hue','hue',359],['Saturation','sat',100],['Brightness','lightness',100]].map(([label,id,max])=>input(label,id,ui[id],'range','min="0" max="'+max+'" data-lesson="'+id+'"')).join('')+'</div><div class="column" id="teaching">'+teaching()+'</div></div>'+note(lessons[ui.lesson][0])+'<p class="urdu" lang="ur" dir="rtl">'+esc(lessons[ui.lesson][1])+'</p>');
function sampleArea(img,fx,fy,fraction){
 const w=img.naturalWidth,h=img.naturalHeight;if(!w||!h)throw Error('Wait for the image to open.');
 const sw=Math.min(w,Math.max(1,w*fraction)),sh=Math.min(h,Math.max(1,h*fraction)),sx=Math.max(0,Math.min(w-sw,fx*w-sw/2)),sy=Math.max(0,Math.min(h-sh,fy*h-sh/2));
 const canvas=document.createElement('canvas');canvas.width=Math.min(96,Math.ceil(sw));canvas.height=Math.min(96,Math.ceil(sh));
 const ctx=canvas.getContext('2d',{willReadFrequently:true});ctx.drawImage(img,sx,sy,sw,sh,0,0,canvas.width,canvas.height);return E.extract(ctx.getImageData(0,0,canvas.width,canvas.height).data);
}
function sampleClick(el,evt){const r=el.getBoundingClientRect(),fx=(evt.clientX-r.left)/r.width,fy=(evt.clientY-r.top)/r.height;
 if(el.id==='analysisPhoto'){ui.samples[ui.sample]=sampleArea(el,fx,fy,.012)[0];ui.sample=({skin:'grey',grey:'hair',hair:'brow',brow:'eye',eye:'eye'})[ui.sample];ui.photoResult=null;}
 else{ui.extracted=sampleArea(el,fx,fy,.12);ui.anchor=ui.extracted[0];ui.anchorDraft=ui.anchor;}
 render();
}
actions.go=async id=>{go(id);if(id==='drape')await fetchPortrait();};
actions.neutral=()=>saveBook(n=>n.neutral=!n.neutral);
actions.fav=x=>toggleHex('favourites',x);
actions.tested=x=>toggleHex('tested',x);
for(const id of ['editIdentity','profileExport','profileRestore','bookExport','bookRestore','eraseTraits','eraseNotebook']){
 actions[id]=async()=>{await native(id,{rev:id==='eraseTraits'?model.profileRev:model.bookRev});if(id==='eraseNotebook'&&!(await native('state')).notebook.photoID){ui.drapeImage='';ui.unsavedPhoto=false;ui.photoKey='';}await reload(true);};
}
changes.glass=async v=>{await native('glass',{value:Number(v)});await reload();};
for(const k of ['group','season','role','weather','eItem','eEvent','eStyle','eWeather','finish','lesson','mode','anchorRole','sample','light']){
 changes[k]=v=>{ui[k]=v;if(k==='light')ui.photoResult=null;render();};
}
changes.acc=v=>{ui.acc=v;ui.finish='';render();};
changes.filtered=v=>{ui.filtered=v==='on';ui.photoResult=null;render();};
changes.drapePair=v=>{ui.drapePair=+v;ui.drapeHex=C.comparisons[+v].map(E.value);ui.brightness=[0,0];ui.intensity=[1,1];render();};
for(let i=0;i<2;i++)changes['dhex'+i]=v=>{ui.drapeHex[i]=E.hex(v);render();};
for(let i=0;i<E.drapeQs.length;i++)changes['q'+i]=v=>{ui.answers[i]=v;render();};
changes.rolePicker=v=>{currentOutfit().colours[ui.role]=E.hex(v);render();};
changes.anchorPick=v=>{ui.anchor=E.hex(v);ui.anchorDraft=ui.anchor;render();};
changes.existing=id=>{const g=model.notebook.wardrobe.find(g=>g.id===id);if(g){ui.anchorRole=g.role;ui.anchor=g.hex;ui.anchorDraft=g.hex;render();}};
function updateTeaching(){if($('teaching')){$('teaching').innerHTML=teaching();$('hue').value=ui.hue;$('wheel').setAttribute('aria-valuenow',ui.hue);}}
function wheel(el,e){const r=el.getBoundingClientRect();ui.hue=Math.round((Math.atan2(e.clientY-r.top-r.height/2,e.clientX-r.left-r.width/2)*180/Math.PI+360)%360)%360;updateTeaching();}
document.addEventListener('click',event=>{
 const el=event.target.closest('[data-action],[data-role],#analysisPhoto,#garmentPhoto,#wheel');if(!el)return;
 if(el.dataset.action){const fn=actions[el.dataset.action];if(fn)run(()=>fn(el.dataset.v));}
 else if(el.dataset.role)actions.role(el.dataset.role);else if(el.id==='wheel')wheel(el,event);else run(()=>sampleClick(el,event));
});
// Apply a damped spring only to the hovered workbench card. Swatch pixels stay opaque.
document.addEventListener('pointerover',event=>{
 const card=event.target.closest('.folio');
 if(!card||card.contains(event.relatedTarget)||!card.animate||model.reduceMotion||matchMedia('(prefers-reduced-motion: reduce)').matches)return;
 const frames=Array.from({length:15},(_,i)=>{const t=i/14,displacement=-2.5*(1-Math.exp(-6*t)*Math.cos(10*t));return {transform:'translateY('+displacement+'px)'};});
 card.animate(frames,{duration:260,easing:'linear',fill:'none'});
});
document.addEventListener('keydown',event=>{
 const el=event.target;if(el.dataset.role&&['Enter',' '].includes(event.key)){event.preventDefault();actions.role(el.dataset.role);}
 if(el.id==='wheel'&&['ArrowLeft','ArrowRight','ArrowUp','ArrowDown'].includes(event.key)){event.preventDefault();ui.hue=(ui.hue+(['ArrowRight','ArrowUp'].includes(event.key)?1:-1)+360)%360;updateTeaching();}
});
document.addEventListener('change',event=>{
 const el=event.target;if(el.id==='navigation'){run(()=>actions.go(el.value));return;}
 if(el.dataset.change&&changes[el.dataset.change])run(()=>changes[el.dataset.change](el.value));
 if(el.dataset.drape!==undefined)render();
});
document.addEventListener('input',event=>{
 const el=event.target;if(el.dataset.draft)ui[el.dataset.draft]=el.value;
 if(el.dataset.drape!==undefined){const i=Number(el.dataset.drape);ui.brightness[i]=Number($('bright'+i).value);ui.intensity[i]=Number($('sat'+i).value);const x=drapeColour(i);$('cloth'+i).style.setProperty('--c',x);$('cloth'+i).parentElement.style.setProperty('--drape',x);$('dlabel'+i).textContent=x;}
 if(el.dataset.lesson){ui[el.dataset.lesson]=Number(el.value);updateTeaching();}
});
$('navigation').innerHTML=options(Object.entries(views),'home');
window.ColourUI={refresh:()=>{if(!busy)reload().catch(e=>inform(e.message||String(e)));}};
reload(true).catch(e=>{$('main').innerHTML=note('Open Colour studio inside LIFE X to access the local profile.');inform(e.message||String(e));});
