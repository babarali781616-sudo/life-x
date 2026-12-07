'use strict';
const savedOut=id=>ld().outfits.find(o=>o.id===id);
function freshOut(name=''){return {id:rid(),name,notes:'',favourite:false,pieces:[]};}
function beginOut(o){R.outfit=clone(o);R.outRev=model.bookRev;go('builder');}
function ensureOut(){if(!R.outfit){R.outfit=freshOut();R.outRev=model.bookRev;}if(!R.outfit.pieces.length&&!R.outfit.name&&!R.outfit.notes&&!savedOut(R.outfit.id))R.outRev=model.bookRev;return R.outfit;}
function choosePiece(id,slot){
 if(!ix().by.has(id)||!W.slots.includes(slot))throw Error('Select an owned garment and a position.');
 const o=ensureOut();o.pieces=o.pieces.filter(p=>p.item!==id&&(p.slot!==slot||slot===W.slots[10]));o.pieces.push({slot,item:id});render();
}
function compat(o,c){return W.factors(o.pieces,ix(),c,p5(),n5()).map(([title,text])=>fact(title,text)).join('');}
function galleryOut(o,mode='Photo collage'){
 if(!o?.pieces.length)return note('Place an owned garment to preview this outfit.');
 return '<div class="collage">'+o.pieces.map(p=>{const g=ix().by.get(p.item);return '<figure>'+(g?(mode==='Flat lay'?'<div class="thumbnail">'+plainGar(g)+'</div>':thumb(g)):'<div class="thumbnail">Deleted item</div>')+'<figcaption>'+esc(display(p.item))+'<br>'+esc(p.slot)+'</figcaption></figure>';}).join('')+'</div>';
}
const outfitOptions=(first='Choose an outfit')=>[['',first],...ld().outfits.map(o=>[o.id,o.name])];
screen.builder=()=>{
 const o=ensureOut(),active=ix().active,selected=active.find(g=>g.id===R.tray)||active[0];
 return intro('Outfit builder','Drag garments from the rail into positions, or place them using the two selectors.')+
 panel('Garment rail','<div class="sourceTray">'+active.slice(0,36).map(g=>garcard(g,true)).join('')+'</div>'+fields(select('Owned garment','traySelect',active.map(g=>[g.id,g.name]),selected?.id,true),select('Outfit position','placeSlot',W.slots,R.slot,true))+actionsRow(btn('Place or replace garment','placePiece'),btn('New outfit','newOut'))) +
 panel('Positions','<div class="rackSlots">'+W.slots.map(k=>{const ps=o.pieces.filter(p=>p.slot===k);return '<section class="rackSlot" data-slot="'+esc(k)+'"><b>'+esc(k)+'</b>'+ps.map(p=>{const g=ix().by.get(p.item);return (g?thumb(g):'')+esc(display(p.item))+btn('Remove','dropPiece',p.item);}).join('')+(!ps.length?'<small>Open position</small>':'')+'</section>';}).join('')+'</div>')+
 panel('Outfit details',fields(input('Outfit name','outName',o.name,'text','maxlength="150"'),select('Favourite','outFav',[['no','No'],['yes','Yes']],o.favourite?'yes':'no'))+field('Personal notes','<textarea id="outNotes" maxlength="2000">'+esc(o.notes)+'</textarea>')+
 detailBlock('Layer order · bottom to top',o.pieces.map((p,i)=>'<div class="between">'+esc(display(p.item))+actionsRow(i?btn('Move down','orderDown',p.item):'',i+1<o.pieces.length?btn('Move up','orderUp',p.item):'')+'</div>').join(''),true)+actionsRow(btn('Save outfit','saveOut','','primary'),btn('Preview draft','fitDraft'),btn('Open advanced stylist','openAdvancedStylist'),btn('Export collage…','exportDraft')))+
 panel('Compatibility · personal override',note('You can keep a preferred combination even when a factor suggests an adjustment.')+compat(o,ctx()));
};
actions.placePiece=()=>choosePiece(val('traySelect'),val('placeSlot'));changes.traySelect=v=>{R.tray=v;};changes.placeSlot=v=>{R.slot=v;};
actions.dropPiece=id=>{R.outfit.pieces=R.outfit.pieces.filter(p=>p.item!==id);render();};
function orderPiece(id,step){const a=R.outfit.pieces,i=a.findIndex(p=>p.item===id),j=i+step;if(i>=0&&j>=0&&j<a.length)[a[i],a[j]]=[a[j],a[i]];render();}
actions.orderDown=id=>orderPiece(id,-1);actions.orderUp=id=>orderPiece(id,1);
actions.newOut=()=>beginOut(freshOut());actions.openOut=id=>beginOut(savedOut(id));
actions.duplicateOut=id=>{const o=clone(savedOut(id));o.id=rid();o.name+=' copy';beginOut(o);};
actions.saveOut=async()=>{const o=ensureOut();if(!o.name.trim()||!o.pieces.length)throw Error('Name the outfit and place at least one item.');await command({op:'outfit',outfit:o},[],R.outRev);R.outRev=model.bookRev;go('savedRack');};
actions.favOut=async id=>{const o=clone(savedOut(id));o.favourite=!o.favourite;await command({op:'outfit',outfit:o});};
actions.deleteOut=async id=>{if(await confirmAction('Delete saved outfit?','Recorded wear entries retain their dates, names and garments.')){await command({op:'deleteOutfit',id});if(R.outfit?.id===id)R.outfit=null;}};
screen.savedRack=()=>intro('Saved outfits','Open an outfit to rename it, adjust a layer or update your notes.')+actionsRow(btn('Build an outfit','newOut','','primary'),goB('Compare in fitting studio','fitting'))+(ld().outfits.length?ld().outfits.map(o=>panel(o.name,galleryOut(o)+note(o.notes)+actionsRow(btn('Open','openOut',o.id),btn('Duplicate','duplicateOut',o.id),btn(o.favourite?'Unfavourite':'Favourite','favOut',o.id),btn('Wear','wearOut',o.id),btn('Preview / compare','fitSaved',o.id),btn('Export collage…','exportOut',o.id),btn('Delete…','deleteOut',o.id)))).join(''):note('Your saved outfits will appear here.'));
function generateRack(){
 const c={...ctx(),previous:R.generation?.pieces.map(p=>p.item)||[]},locks=[...R.locks].filter(id=>ix().by.has(id)).map(id=>({slot:W.slot(ix().by.get(id)),item:id}));
 R.generation=W.generate(ix(),c,p5(),n5(),locks,today(),Math.random);R.genRev=model.bookRev;
}
screen.generator=()=>{
 const c=ctx(),owned=ix().active;if(R.generation&&R.genRev!==model.bookRev)generateRack();
 const a=R.generation,o={pieces:a?.pieces||[]};
 return intro('Outfit generator','Choose a brief and optionally keep one garment in place.')+panel('Generation brief',fields(select('Mode','genMode',W.modes,R.mode,true),select('Season','genSeason',['Spring','Summer','Monsoon','Autumn','Winter'],c.season),input('Temperature °C','genTemp',c.temp,'number','min="-50" max="60"'),input('Humidity %','genHumidity',c.humidity,'number','min="0" max="100"'),input('Occasion','genOcc',c.occasion),select('Lock one garment','lockChoice',[['','No lock'],...owned.map(g=>[g.id,g.name+' · '+g.details.status])],[...R.locks][0]||''))+actionsRow(btn(a?'Regenerate remaining pieces':'Generate outfit','generateRack','','primary')))+
 (a?panel('Generated outfit',galleryOut(o)+(a.missing.length?note('Missing suitable pieces · '+a.missing.join(', ')):note('The main outfit positions are covered.'))+actionsRow(btn('Adjust in builder','useGen'),btn('Preview','fitGen')))+panel('Compatibility',compat(o,c)):'');
};
changes.genMode=v=>{R.mode=v;R.generation=null;render();};
actions.generateRack=()=>{const t=val('genTemp'),h=val('genHumidity'),temp=Number(t),humidity=Number(h);if(!t||!h||!Number.isFinite(temp)||!Number.isFinite(humidity)||temp< -50||temp>60||humidity<0||humidity>100)throw Error('Enter a valid temperature and humidity.');
 (R.criteria??={})[R.mode]={temp,humidity,occasion:val('genOcc'),season:val('genSeason')};R.locks=new Set([val('lockChoice')].filter(Boolean));generateRack();render();};
actions.lockGar=id=>{R.locks=new Set([id]);generateRack();go('generator');};
function generatedDraft(){if(!R.generation?.pieces.length)throw Error('Generate at least one owned piece first.');return {...freshOut(R.mode+' outfit'),pieces:clone(R.generation.pieces)};}
actions.useGen=()=>beginOut(generatedDraft());actions.fitGen=()=>{R.outfit=generatedDraft();R.outRev=model.bookRev;actions.fitDraft();};
actions.fitDraft=()=>{R.fittingID='';go('fitting');};actions.fitSaved=id=>{R.fittingID=id;go('fitting');};
function layerArt(o){
 const layers=o.pieces.map(p=>({p,g:ix().by.get(p.item)})).filter(x=>x.g);
 const placements={'Base layer':[65,17,.78],'Shirt or T-shirt':[59,15,.86],Trousers:[59,71,.87],Sweater:[56,13,.92],'Jacket or coat':[52,9,.99],Footwear:[71,130,.71],Belt:[72,67,.73],Watch:[155,56,.32],Eyewear:[92,3,.42],Bag:[152,62,.60],'Additional accessories':[26,50,.42]};
 return '<svg viewBox="0 0 265 230" role="img" aria-label="Illustrative layers, bottom to top"><ellipse cx="128" cy="27" rx="12" ry="15" fill="#9da89d"/>'+layers.map(({p,g})=>{const [x,y,k]=placements[p.slot];return '<g opacity=".85" transform="translate('+x+' '+y+') scale('+k*R.width/100+' '+k*R.length/100+')"><title>'+esc(g.name)+'</title>'+plainGar(g).replace(/^<svg[^>]*>|<\/svg>$/g,'')+'</g>';}).join('')+'</svg>';
}
function fittingArt(o){
 if(!o?.pieces.length)return note('Select a saved outfit or place a garment in the builder.');
 if(R.fittingMode==='Layered')return '<div class="layerboard">'+layerArt(o)+'</div>';
 if(R.fittingMode==='Silhouettes')return '<div class="rackgrid">'+o.pieces.map(p=>{const g=ix().by.get(p.item);if(!g)return '';const k=W.slot(g),kind={'Base layer':'shirt','Shirt or T-shirt':g.details.category==='Eastern clothing'?'kameez':'shirt',Trousers:'trousers',Sweater:'sweater','Jacket or coat':'jacket'}[k];return '<figure>'+(kind?FashionArt.shape(kind,R.width,R.length,false,g.hex):plainGar(g))+'<figcaption>'+esc(g.name)+'</figcaption></figure>';}).join('')+'</div>';
 return galleryOut(o,R.fittingMode);
}
screen.fitting=()=>{
 const o=R.fittingID?savedOut(R.fittingID):R.outfit,b=savedOut(R.compare);
 return intro('Virtual fitting studio','These previews illustrate colour, layering and silhouette. Confirm ease, length and movement when trying on the actual garment.')+
 panel('Fitting controls',fields(select('Preview outfit','fitChoice',outfitOptions('Current builder draft'),R.fittingID,true),select('Compare with','secondFit',outfitOptions('Single outfit'),R.compare,true),select('Display','fitMode',['Flat lay','Photo collage','Layered','Silhouettes'],R.fittingMode,true),input('Illustrative width %','fitWidth',R.width,'range','min="75" max="125" data-change="fitWidth"'),input('Illustrative length %','fitLength',R.length,'range','min="75" max="125" data-change="fitLength"')))+
 '<div class="'+(b?'two':'')+'">'+panel(o?.name||'Builder draft',fittingArt(o))+(b?panel(b.name,fittingArt(b)):'')+'</div>'+
 panel('Personal photo reference',note('Choose a local photograph to view beside the outfit. It stays in this session and keeps its original proportions.')+field('Personal photograph','<input id="personalPhoto" type="file" accept="image/png,image/jpeg,image/webp">')+(R.personal?'<div class="portraitLayout"><img alt="Personal photo reference" src="'+R.personal+'"><div>'+fittingArt(o)+'</div></div>'+btn('Remove personal photo','clearPersonal'):''));
};
for(const [k,key] of [['fitChoice','fittingID'],['secondFit','compare'],['fitMode','fittingMode'],['fitWidth','width'],['fitLength','length']])changes[k]=v=>{R[key]=v;render();};
actions.clearPersonal=()=>{if(R.personal)URL.revokeObjectURL(R.personal);R.personal='';render();};
async function exportCollage(o){
 if(!o?.pieces.length)throw Error('Add a garment before exporting a collage.');
 const columns=Math.min(3,o.pieces.length),w=300,h=250,c=document.createElement('canvas');c.width=w*columns;c.height=76+h*Math.ceil(o.pieces.length/columns);
 const ctx=c.getContext('2d');ctx.fillStyle='#eeeadd';ctx.fillRect(0,0,c.width,c.height);ctx.fillStyle='#233a30';ctx.font='27px Georgia';ctx.fillText(o.name||'My outfit',20,39,c.width-40);ctx.font='13px sans-serif';ctx.fillText('STYLE X  /  Personal wardrobe',20,60);
 for(let i=0;i<o.pieces.length;i++){const p=o.pieces[i],g=ix().by.get(p.item),x=(i%columns)*w,y=76+Math.floor(i/columns)*h;ctx.fillStyle='#d9dccd';ctx.fillRect(x+5,y+3,w-10,h-10);
  if(g){const id=g.details.images[0];if(id){const a=await native('wardrobeImage',{id,size:'preview'}),im=new Image();im.src=jpegSrc(a.data);await im.decode();const scale=Math.min((w-20)/im.width,178/im.height);ctx.drawImage(im,x+(w-im.width*scale)/2,y+8+(178-im.height*scale)/2,im.width*scale,im.height*scale);}
   else{const svg=new DOMParser().parseFromString(plainGar(g),'image/svg+xml');ctx.save();ctx.translate(x+55,y+4);ctx.scale(1.2,1.2);ctx.fillStyle=g.hex;ctx.fill(new Path2D(svg.querySelector('path').getAttribute('d')),'evenodd');ctx.restore();}}
  ctx.fillStyle='#233a30';ctx.font='19px Georgia';ctx.fillText(display(p.item),x+15,y+210,w-30);ctx.font='13px sans-serif';ctx.fillText(p.slot,x+15,y+230,w-30);
 }
 await native('wardrobeCollage',{data:c.toDataURL('image/jpeg',.82).split(',')[1]});
}
actions.exportOut=id=>exportCollage(savedOut(id));actions.exportDraft=()=>exportCollage(R.outfit);

actions.openAdvancedStylist=()=>native('openAdvancedStylist',{value:ensureOut()});
