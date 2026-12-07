'use strict';
function startEdit6(c){S.versionName=book6().saved.includes(c.id)?c.summary.slice(0,130)+' alternate':'';S.edit=clone(c);S.editRev=model.bookRev;S.editSlot=c.pieces[0]?.slot||W.slots[1];S.brief={...b6(),style:c.style,season:c.season,occasion:c.occasion};go('advanced6');}
actions.edit6=id=>startEdit6(cardBy(id));
function currentEdit(){if(!S.edit){S.edit=clone((S.results.length?S.results:rank6())[0]);S.editRev=model.bookRev;}return S.edit;}
function editOwned(){
 const b=b6(),draft=currentEdit(),pieces=draft.pieces,stale=pieces.find(p=>!ix().by.has(p.item)||!W.canWear(ix().by.get(p.item)));if(stale)throw Error('Replace or remove the unavailable piece '+stale.name+'.');
 const local=new Map(pieces.map(p=>[p.item,p])),c=T.makeCard(pieces.map(({slot,item})=>({slot,item})),[],b,model,ix(),T.learned(model),rid);
 for(const p of c.pieces){const v=local.get(p.item);Object.assign(p,{width:v.width,length:v.length,previewHex:v.previewHex});}
 c.palette=[...new Set(c.pieces.filter(p=>ix().by.get(p.item).details.colourKnown||p.previewHex!==p.hex).map(p=>p.previewHex))];
 const coloured=c.pieces.map(p=>({...ix().by.get(p.item),hex:p.previewHex}));c.factors=T.evaluate(coloured,b,model,ix(),[],T.learned(model));
 c.summary=(S.versionName||'').trim()||c.summary;return c;
}
function editablePieces(c){
 return c.pieces.map((p,i)=>'<div class="savedRow">'+fact(p.slot,p.name)+fields(input('Preview colour','tone_'+p.item,p.previewHex,'color','data-lookedit="previewHex" data-key="'+p.item+'"'),input('Illustrated width %','wide_'+p.item,p.width,'range','min="75" max="125" data-lookedit="width" data-key="'+p.item+'"'),input('Illustrated length %','long_'+p.item,p.length,'range','min="75" max="125" data-lookedit="length" data-key="'+p.item+'"'))+actionsRow(btn('Remove','remove6',p.item),i?btn('Move down','down6',p.item):'',i<c.pieces.length-1?btn('Move up','up6',p.item):'')+'</div>').join('');
}
screen.advanced6=()=>{
 const c=currentEdit();
 return heading6('Advanced outfit builder','Adjust a look, keep selected garments fixed and save an alternate version.')+
 panel('Working look','<div id="editArt6">'+visuals(c)+'</div>'+fields(select('Start from saved wardrobe outfit','rackSource',[['','Select an outfit'],...ld().outfits.map(o=>[o.id,o.name])],'',true),select('Position','replacePos6',W.slots,S.editSlot||W.slots[1],true),select('Owned replacement','replaceId6',ix().active.filter(W.canWear).map(g=>[g.id,g.name]),S.replaceId||''))+actionsRow(btn('Place or replace','replace6'),btn('Preview this draft','draftPreview6')))+
 panel('Colour, silhouette and layer order',editablePieces(c)||note('Choose an owned piece to begin.'))+
 detailBlock('Matching brief and garment locks',controls6()+btn('Regenerate around locks','regen6'),true)+
 panel('Save version',input('Version name','version6',S.versionName||'','text','maxlength="140"')+actionsRow(btn('Save alternate version','saveVersion6','','primary'),btn('Save to wardrobe outfits','saveRack6')));
};
changes.replacePos6=v=>{S.editSlot=v;};changes.rackSource=id=>{if(!id)return;const o=savedOut(id);if(o.pieces.some(p=>!ix().by.has(p.item)))throw Error('The saved outfit contains a removed garment. Choose a current outfit.');const c=T.makeCard(o.pieces,[],b6(),model,ix(),T.learned(model),rid);c.summary=o.name;startEdit6(c);};
actions.replace6=()=>{const c=currentEdit(),id=val('replaceId6'),slot=val('replacePos6'),g=ix().by.get(id);if(!g)throw Error('Select an available garment.');if(c.pieces.some(p=>(p.slot===slot||p.item===id)&&b6().locks.includes(p.item)))throw Error('Release the position’s lock before replacing it.');
 c.pieces=c.pieces.filter(p=>p.item!==id&&(p.slot!==slot||slot===W.slots[10]));c.pieces.push({slot,item:id,name:g.name,hex:g.hex,previewHex:g.hex,width:100,length:100});render();};
actions.remove6=id=>{if(b6().locks.includes(id))throw Error('Release this lock before removing the garment.');S.edit.pieces=S.edit.pieces.filter(p=>p.item!==id);render();};
function reorder6(id,step){const a=currentEdit().pieces,i=a.findIndex(p=>p.item===id),j=i+step;if(i>=0&&j>=0&&j<a.length)[a[i],a[j]]=[a[j],a[i]];render();}
actions.down6=id=>reorder6(id,-1);actions.up6=id=>reorder6(id,1);
actions.regen6=()=>pending6('Comparing alternatives around your locks…',()=>{const prev=currentEdit(),b=b6(),cards=rank6(b);if(b.locks.some(id=>!cards[0].pieces.some(p=>p.item===id)))throw Error('A locked garment is unavailable for these conditions. Change the brief or release it.');for(const c of cards)for(const p of c.pieces){const old=prev.pieces.find(v=>v.item===p.item);if(old&&b.locks.includes(p.item))Object.assign(p,{width:old.width,length:old.length,previewHex:old.previewHex});}useResults(cards);S.edit=clone(cards[0]);S.editRev=model.bookRev;render();});
actions.saveVersion6=async()=>{const c=editOwned();await save6(b=>{remember(b,[c]);b.saved.push(c.id);},{},S.editRev);S.edit=c;S.editRev=model.bookRev;S.selected=c.id;go('saved6');};
actions.saveRack6=async()=>{const c=editOwned();if(!c.pieces.length)throw Error('Add at least one garment.');await command({op:'outfit',outfit:{id:rid(),name:(S.versionName||c.summary).slice(0,150),notes:c.fit,favourite:false,pieces:c.pieces.map(({slot,item})=>({slot,item}))}},[],S.editRev);S.editRev=model.bookRev;inform('Saved to the Phase 05 wardrobe.');};
actions.preview6=id=>{S.selected=id;S.previewDraft=false;go('virtual6');};actions.draftPreview6=()=>{S.previewDraft=true;go('virtual6');};
screen.virtual6=()=>{
 const options=resultOptions(),c=S.previewDraft?currentEdit():cardBy(S.selected)||cardBy(options[0]?.[0]),other=cardBy(S.compare);
 return heading6('Virtual styling studio','Compare outfit proportions, colour and layering. Confirm actual fit with the garments on.')+panel('Preview controls',fields(select('First outfit','first6',[['draft','Working draft'],...options],S.previewDraft?'draft':c?.id,true),select('Compare with','second6',[['','Single outfit'],...options],S.compare,true),select('Display','view6',['Flat lay','Photo collage','Layered','Silhouettes'],S.vMode,true))+
 (c?actionsRow(btn('Adjust colour, lengths and widths','adjust6')):''))+
 '<div class="'+(other?'two':'')+'">'+[c,other].filter(Boolean).map(o=>panel(o.summary,visual6(o))).join('')+'</div>'+(!c?note('Generate an outfit or select the working draft.'):'')+
 panel('Personal reference',field('Local photo, session only','<input type="file" id="personalPhoto" accept="image/jpeg,image/png,image/webp">')+(R.personal?'<div class="portraitLayout"><img src="'+R.personal+'" alt="Unchanged personal reference"><div>'+(c?visual6(c):'')+'</div></div>'+btn('Remove reference','clearPersonal'):''));
};
function visual6(o){if(S.vMode!=='Silhouettes')return visuals(o,S.vMode);
 return '<div class="lookStrip">'+o.pieces.map(p=>{const kind={'Base layer':'shirt','Shirt or T-shirt':ix().by.get(p.item)?.details.category==='Eastern clothing'?'kameez':'shirt',Trousers:'trousers',Sweater:'sweater','Jacket or coat':'jacket'}[p.slot];return '<figure>'+(kind?FashionArt.shape(kind,p.width,p.length,false,p.previewHex):pieceArt(p))+'<figcaption>'+esc(p.name)+'</figcaption></figure>';}).join('')+'</div>';}
changes.first6=id=>{S.previewDraft=id==='draft';S.selected=id;render();};changes.second6=v=>{S.compare=v;render();};changes.view6=v=>{S.vMode=v;render();};
actions.adjust6=()=>{const c=S.previewDraft?currentEdit():cardBy(S.selected)||cardBy(resultOptions()[0]?.[0]);if(c)startEdit6(c);};
const attr6=['Category','Primary colour','Secondary colours','Pattern','Visible proportions','Possible fit','Layering','Colour coordination','Occasion','Style'];
screen.analysis6=()=>{
 const stored=book6().study,a=S.attrs||stored?.attributes;
 return heading6('Outfit analysis','Study a garment or a complete outfit in a local photograph. Correct the observations before saving.')+
 panel('Photograph',field('Select a local clothing or outfit photo','<input id="studyInput" type="file" accept="image/jpeg,image/png,image/webp">')+(S.photo?'<img class="photoStage" alt="Local outfit study" src="'+jpegSrc(S.photo)+'">':stored?btn('Load saved photograph','loadStudy'):'')+
 note('Colour and pattern are sampled from the image. Perspective, lighting and occlusion affect the result. Fit, layering and occasion are hypotheses.'))+
 (a?panel('Editable observations',fields(...attr6.map((k,i)=>input(k,'attr'+i,a[k],'text','maxlength="180" data-attr6="'+i+'"')))+
 note('Compare the shoulder seam, sleeve clearance and trouser break while moving. Use the care label for fibre information and a tape for dimensions.')+actionsRow(btn('Save corrected analysis locally','saveStudy','','primary'),btn('Discard draft','discardStudy'))):'')+
 (stored?btn('Delete saved photograph and observations…','eraseStudy'):'');
};
async function analyse6(file){
 if(!file)return;const result=await processLocal(file,{}),g=guessPhoto(file,result),col=g.colours,similar=col.length>=2?W.harmonize({hex:col[0],details:{colourKnown:true}},{hex:col[1],details:{colourKnown:true}}):null;
 const preview=b64(result.preview),im=new Image();im.src=jpegSrc(preview);await im.decode();
 const canvas=document.createElement('canvas'),k=Math.min(1,96/Math.max(im.width,im.height));canvas.width=Math.max(1,Math.round(im.width*k));canvas.height=Math.max(1,Math.round(im.height*k));
 const context=canvas.getContext('2d',{willReadFrequently:true});context.drawImage(im,0,0,canvas.width,canvas.height);
 const edge=T.outline(context.getImageData(0,0,canvas.width,canvas.height).data,canvas.width,canvas.height);
 const proportion=edge?'Visible subject '+(edge.width/edge.height).toFixed(2)+' width/height · upper/lower spans '+edge.upper+'/'+edge.lower+' image units':'Outline uncertain against this background';
 const possible=g.fit||(edge&&edge.upper&&edge.lower?((edge.lower<edge.upper*.8?'Possibly tapered':edge.lower>edge.upper*1.2?'Possibly flared':'Possibly straight')+' outline · confirm on-body fit'):'Uncertain · check movement in person');
 S.photo=preview;S.studyRev=model.bookRev;S.hasNewPhoto=true;S.attrs=Object.fromEntries(attr6.map((k,i)=>[k,[
 g.cat||'Uncertain · enter garment or complete outfit',col[0],col.slice(1).join(', ')||'No distinct secondary sample',g.pattern,
 proportion,possible,
 col.length>1?'Several colour blocks; confirm whether they are separate layers':'Layer boundaries uncertain; identify base and outer pieces',similar==null?'One dominant sample':similar?'Sampled colours share a compatible base':'Try a quieter supporting colour',
 'Unconfirmed · compare coverage and dress code',g.style+' · possible direction'][i]]));render();
}
actions.loadStudy=async()=>{S.photo=await native('stylistStudyImage');S.attrs=clone(book6().study.attributes);S.hasNewPhoto=false;S.studyRev=model.bookRev;render();};
actions.discardStudy=()=>{S.photo=null;S.attrs=null;S.hasNewPhoto=false;render();};
actions.saveStudy=async()=>{if(!S.attrs&&book6().study)S.attrs=clone(book6().study.attributes);if(!S.attrs)throw Error('Import a photo first.');
 const id=S.hasNewPhoto?rid():book6().study.photo,extra=S.hasNewPhoto?{jpeg:S.photo}:{};
 await save6(b=>{b.study={photo:id,attributes:clone(S.attrs)};},extra,S.studyRev||model.bookRev);S.hasNewPhoto=false;S.studyRev=model.bookRev;inform('Corrected photograph study saved.');};
actions.eraseStudy=async()=>{if(await confirmAction('Delete this photograph?','The study image and its observations will be removed from the notebook.')){await save6(b=>{delete b.study;});actions.discardStudy();}};
