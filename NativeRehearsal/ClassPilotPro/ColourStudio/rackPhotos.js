'use strict';
const photoCache=new Map(),photoQueue=new Map();
let photoObserver,reading=0,stream=null;
const jpegSrc=bytes=>'data:image/jpeg;base64,'+bytes;
function b64(buffer){
 const a=new Uint8Array(buffer),pieces=[];for(let i=0;i<a.length;i+=16384)pieces.push(String.fromCharCode(...a.subarray(i,i+16384)));return btoa(pieces.join(''));
}
function blobFrom(asset){const s=atob(asset.data),a=new Uint8Array(s.length);for(let i=0;i<s.length;i++)a[i]=s.charCodeAt(i);return new Blob([a],{type:asset.mime});}
function showThumbnail(node,data){if(!node.isConnected)return;const img=new Image();img.alt='Garment photograph';img.src=jpegSrc(data);node.replaceChildren(img);}
function enqueuePhoto(node){
 const id=node.dataset.photo,data=R.pending.get(id)?.small||photoCache.get(id);
 if(data){showThumbnail(node,data);return;}
 if(photoQueue.has(id)){photoQueue.get(id).add(node);return;}
 photoQueue.set(id,new Set([node]));pumpPhotos();
}
function pumpPhotos(){
 if(reading>=4)return;
 const entry=[...photoQueue].find(([,nodes])=>!nodes.loading);
 if(!entry)return;
 const [id,nodes]=entry;if(![...nodes].some(n=>n.isConnected)){photoQueue.delete(id);pumpPhotos();return;}
 nodes.loading=true;reading++;
 native('wardrobeImage',{id,size:'thumbnail'}).then(a=>{
  photoCache.set(id,a.data);while(photoCache.size>48)photoCache.delete(photoCache.keys().next().value);
  nodes.forEach(n=>showThumbnail(n,a.data));
 }).catch(()=>nodes.forEach(n=>{n.title='Saved photograph could not be read';})).finally(()=>{reading--;photoQueue.delete(id);pumpPhotos();});
}
function observePhotos(){
 photoObserver?.disconnect();
 if(typeof IntersectionObserver==='function'){
  photoObserver=new IntersectionObserver(entries=>entries.forEach(e=>{if(e.isIntersecting){photoObserver.unobserve(e.target);enqueuePhoto(e.target);}}),{rootMargin:'130px'});
 }
 document.querySelectorAll('[data-photo]').forEach(n=>photoObserver?photoObserver.observe(n):enqueuePhoto(n));
 const v=$('rackVideo');if(v&&stream)v.srcObject=stream;else if(stream)stopCamera();
}
function stopCamera(){stream?.getTracks().forEach(t=>t.stop());stream=null;}
async function processLocal(file,params){
 if(typeof Worker==='function'){
  let worker;
  try{worker=new Worker('rackImageProcessing.js');return await new Promise((ok,fail)=>{worker.onmessage=e=>e.data.result?ok(e.data.result):fail(Error(e.data.error));worker.onerror=()=>fail(Error('Worker unavailable'));worker.postMessage({file,params});});}catch(_){}finally{worker?.terminate();}
 }
 await new Promise(ok=>setTimeout(ok,0));return GarmentProcessing.process(file,params);
}
function guessPhoto(file,result){
 const name=(file.name||'').replace(/[-_.]/g,' ').toLowerCase(),colours=E.extract(result.pixels);
 const matches=[['kurta','Eastern clothing','Kurta'],['shalwar','Eastern clothing','Shalwar kameez'],['sneaker','Footwear','Sneakers'],['loafer','Footwear','Loafers'],['jogger','Trousers','Joggers'],['trouser','Trousers','Formal trousers'],['jeans','Trousers','Jeans'],['chino','Trousers','Chinos'],['coat','Winter clothing','Coat'],['sweater','Winter clothing','Sweater'],['polo','Tops','Polo shirt'],['shirt','Tops','Casual shirt'],['watch','Accessories','Watch'],['bag','Accessories','Bag']];
 const hit=matches.find(([key])=>name.includes(key));
 const cat=hit?.[1]||(result.ratio<.58?'Trousers':'');const winter=cat==='Winter clothing';
 return {cat,sub:hit?.[2]||'',colours,pattern:result.pattern,style:cat==='Eastern clothing'?'Modern Eastern':result.pattern==='Solid'?'Minimalist':'Smart Casual',fit:/slim|relaxed|regular/i.exec(name)?.[0]||'',season:winter?'Winter':/linen|summer/i.test(name)?'Summer':''};
}
function photoEditor(g){
 const arr=g.details.images,s=R.suggestions;const p=arr.includes(R.photoEdit)?(R.pending.get(R.photoEdit)||R.photoSource):null;
 return '<div class="dropzone" id="photoDrop">'+field('Drop photos here or choose files','<input id="rackFiles" type="file" accept="image/jpeg,image/png,image/webp" multiple>')+
 '<label><input id="keepPhotoOriginal" type="checkbox" '+(R.keepOriginal?'checked':'')+'> Keep originals for this import (up to 6 MiB each)</label></div>'+
 (navigator.mediaDevices?.getUserMedia?actionsRow(btn('Use camera','startCamera')):'<small>Camera capture is unavailable in this viewer.</small>')+
 (stream?'<video muted autoplay playsinline id="rackVideo"></video>'+actionsRow(btn('Capture garment','captureRack'),btn('Close camera','stopRackCamera')):'')+
 arr.map((id,i)=>'<div class="photoedit"><div class="thumbnail" style="width:80px;height:76px" data-photo="'+id+'"></div><small>Photo '+(i+1)+'</small>'+btn('Edit / crop','editRackPhoto',id)+btn('Replace…','replaceRackPhoto',id)+(i?btn('Earlier','earlierPhoto',id):'')+(i+1<arr.length?btn('Later','laterPhoto',id):'')+btn('Remove','removePhoto',id)+'</div>').join('')+
 '<input type="file" id="rackReplacement" accept="image/jpeg,image/png,image/webp" hidden>'+
 (p?detailBlock('Crop and rotate', '<img class="photoStage" alt="Edited garment photo" src="'+jpegSrc(p.large)+'">'+fields(input('Crop zoom','photoZoom',p.params.zoom||1,'range','min="1" max="4" step=".05"'),input('Horizontal crop centre','photoX',p.params.x??.5,'range','min="0" max="1" step=".02"'),input('Vertical crop centre','photoY',p.params.y??.5,'range','min="0" max="1" step=".02"'),select('Rotation','photoTurn',[[0,'0°'],[1,'90°'],[2,'180°'],[3,'270°']],p.params.rotation||0))+'<label><input id="photoBG" type="checkbox" '+(p.params.remove?'checked':'')+'> Remove plain background</label>'+actionsRow(btn('Apply photo edits','applyRackCrop'),btn('Suggest attributes','wantRecognition')),true):'')+
 (s?panel('Review photo suggestions',strip(s.colours)+fact('Sampled colours',s.colours.map(E.named).join(', '))+fact('Category and subcategory',[s.cat,s.sub].filter(Boolean).join(' · ')||'Uncertain')+fact('Pattern / possible style',s.pattern+' · '+s.style)+fact('Possible fit / season',(s.fit||'Needs a fitting')+' · '+(s.season||'Needs confirmation'))+note('Colours and pattern come from a centre sample. Category, fit and season use filename clues or broad shape. Review each value before saving.')+actionsRow(btn('Apply suggestions to draft','acceptRecognition'),btn('Dismiss','dismissRecognition'))):'');
}
async function createDraftPhoto(file,keep,replace=null){
 if(!file||!['image/png','image/jpeg','image/webp'].includes(file.type))throw Error('Choose JPEG, PNG or WebP images.');
 const arr=R.draft.details.images;if(!replace&&arr.length>=12)throw Error('An item can hold 12 reference photos.');
 if(keep&&file.size>6*1024*1024)throw Error('For this size, turn off original retention or choose a smaller original.');
 if(keep&&[...R.pending.values()].filter(p=>p.keep&&p.id!==replace).reduce((n,p)=>n+p.raw.size,0)+file.size>18*1024*1024)throw Error('Save this batch before keeping more originals.');
 const params={},result=await processLocal(file,params),id=rid(),p={id,file,raw:file,keep,params,small:b64(result.thumbnail),large:b64(result.preview),guess:guessPhoto(file,result)};
 if(replace){const i=arr.indexOf(replace);if(i<0)throw Error('Reopen the photo before replacing it.');arr.splice(i,1,id);R.pending.delete(replace);}else arr.push(id);
 R.pending.set(id,p);R.photoEdit=id;R.photoSource=null;R.suggestions=null;
}
async function importRackFiles(files,replace=null){try{for(const f of files){await createDraftPhoto(f,R.keepOriginal,replace);if(replace)break;}}finally{render();}}
async function pendingPayloads(ids){
 const media=[];for(const id of ids){const p=R.pending.get(id);if(!p)continue;const a={id,thumbnail:p.small,preview:p.large};if(p.keep){a.original=b64(await p.raw.arrayBuffer());a.mime=p.raw.type;}media.push(a);}return media;
}
actions.editRackPhoto=async id=>{
 if(R.pending.has(id)){R.photoEdit=id;R.suggestions=null;render();return;}
 const a=await native('wardrobeImage',{id,size:'preview'}),file=new File([blobFrom(a)],'Edited garment.jpg',{type:'image/jpeg'});
 const result=await processLocal(file,{});R.photoEdit=id;R.suggestions=null;R.photoSource={id,file,params:{},large:a.data,keep:a.kept,guess:guessPhoto(file,result)};render();
};
actions.applyRackCrop=async()=>{const p=R.pending.get(R.photoEdit)||R.photoSource,params={zoom:+val('photoZoom'),x:+val('photoX'),y:+val('photoY'),rotation:+val('photoTurn'),remove:$('photoBG').checked};
 const r=await processLocal(p.file,params);
 if(!R.pending.has(p.id)){
  const old=p.id,newID=rid();if(p.keep){const raw=await native('wardrobeImage',{id:old,size:'original'});p.raw=blobFrom(raw);}
  R.draft.details.images=R.draft.details.images.map(id=>id===old?newID:id);p.id=newID;R.photoEdit=newID;R.pending.set(newID,p);R.photoSource=null;
 }
 Object.assign(p,{params,small:b64(r.thumbnail),large:b64(r.preview),guess:guessPhoto(p.file,r)});R.suggestions=null;render();if(params.remove&&!r.removed)inform('No distinct plain background was found.');};
actions.wantRecognition=()=>{R.suggestions=(R.pending.get(R.photoEdit)||R.photoSource).guess;render();};
actions.dismissRecognition=()=>{R.suggestions=null;render();};
actions.acceptRecognition=()=>{const s=R.suggestions,g=R.draft,d=g.details;g.hex=s.colours[0];d.colourKnown=true;d.secondary=s.colours.slice(1);
 if(s.cat){d.category=s.cat;d.subcategory=s.sub;g.role=W.role(s.cat,s.sub);}d.pattern=s.pattern;if(s.style)d.styles=[s.style];if(s.fit)d.fit=s.fit;if(s.season)d.seasons=[s.season];R.suggestions=null;render();inform('Suggestions applied to this draft. Review and save when ready.');};
actions.replaceRackPhoto=id=>{R.replacing=id;$('rackReplacement').click();};
function movePhoto(id,step){const a=R.draft.details.images,i=a.indexOf(id),j=i+step;if(i>=0&&j>=0&&j<a.length)[a[i],a[j]]=[a[j],a[i]];render();}
actions.earlierPhoto=id=>movePhoto(id,-1);actions.laterPhoto=id=>movePhoto(id,1);
actions.removePhoto=id=>{R.draft.details.images=R.draft.details.images.filter(x=>x!==id);R.pending.delete(id);R.suggestions=null;render();};
actions.startCamera=async()=>{stopCamera();stream=await navigator.mediaDevices.getUserMedia({video:{width:{ideal:960}},audio:false});render();};
actions.stopRackCamera=()=>{stopCamera();render();};
actions.captureRack=async()=>{const v=$('rackVideo');if(!v.videoWidth)throw Error('Wait for the camera preview.');const c=document.createElement('canvas');c.width=v.videoWidth;c.height=v.videoHeight;c.getContext('2d').drawImage(v,0,0);const b=await new Promise(ok=>c.toBlob(ok,'image/jpeg',.85));stopCamera();await importRackFiles([new File([b],'Camera garment.jpg',{type:'image/jpeg'})]);};
views.photo='Garment photograph';
actions.openPhoto=async id=>{const a=await native('wardrobeImage',{id,size:'preview'});R.openPhoto={id,...a};go('photo');};
screen.photo=()=>intro('Garment photograph',display(R.selected))+'<img class="photoStage" alt="Garment reference" src="'+jpegSrc(R.openPhoto.data)+'">'+actionsRow(btn('Return to garment','inspect',R.selected),R.openPhoto.kept?btn('Export original…','originalRack',R.openPhoto.id):'');
actions.originalRack=id=>native('wardrobeOriginal',{id,size:'original'});
