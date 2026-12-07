'use strict';
function eastResult(){return F.eastern(sUI.cut,sUI.collar,sUI.waistcoat,sUI.shoe,sUI.event,sUI.easternSeason,pers(),book(),prefs().neck);}
screen.eastWear=()=>{
 const r=eastResult();return intro(rooms.eastWear,'Build a Pakistani menswear combination around cut, neckline, fabric, event and footwear.')+
 panel('Design choices',inside(choose('Kameez silhouette','cut',F.cuts,sUI.cut),choose('Neckline','collar',F.collars,sUI.collar),choose('Waistcoat','waistcoat',F.waistcoats,sUI.waistcoat),choose('Footwear','shoe',F.feet,sUI.shoe),choose('Occasion','eastEvent',E.events,sUI.event),choose('Conditions','eastSeason',levels,sUI.easternSeason),choose('Your neck proportions','neck',['Unmeasured','Shorter','Balanced','Longer'],prefs().neck)))+
 panel('Complete combination','<div class="two">'+shareArt(r.o)+'<div>'+['Top','Trousers','Layer','Shoes'].map(k=>fact(r.o.garments[k],E.named(r.o.colours[k]))).join('')+'</div></div>'+fact('Cut and movement',r.silhouette)+fact('Collar and face',r.collarGuide)+fact('Waistcoat length and closure',r.waist)+fact('Fitting checkpoints',r.fitting)+actionsRow(...r.cloth.map(n=>btn(n,'openFabric',n)))+btn('Edit this combination','editEasternWear','','primary'));
};
function customDetails(name,season,occasion,fit,why,o,fabric){return {template:name,season,occasion,fit,explanation:why,low:season==='Winter'?5:16,high:season==='Winter'?20:32,fabrics:{Top:fabric,Trousers:CampusLibrary.fabric(o.garments.Trousers,season),Layer:CampusLibrary.fabric(o.garments.Layer,season),Shoes:CampusLibrary.fabric(o.garments.Shoes,season)}};}
actions.editEasternWear=()=>{const r=eastResult(),o=r.o;o.name=sUI.cut+' · '+sUI.event;o.seasonal=customDetails('Eastern design',sUI.easternSeason,sUI.event,r.silhouette,r.collarGuide,o,r.cloth[0]);openDraft(o);};
changes.neck=v=>saveSeason(s=>s.neck=v);
for(const k of ['cut','collar','waistcoat','shoe'])changes[k]=v=>{sUI[k]=v;render();};
changes.eastEvent=v=>{sUI.event=v;render();};changes.eastSeason=v=>{sUI.easternSeason=v;render();};
function collectionOutfit(c){
 const o=E.outfit(E.value(c.palette[0]),'Neutral-based',pers(),book());o.name=c.name+' study';Object.assign(o.garments,{Top:c.top,Trousers:c.bottom,Layer:c.layer,Shoes:c.shoes,Watch:c.accessory});o.colours.Trousers=E.value(c.palette[1]);o.colours.Layer=E.value(c.palette[2]);
 o.seasonal=customDetails(c.name,prefs().season,prefs().activity,c.fit,c.principle,o,c.fabric);return o;
}
screen.collection=()=>{
 const c=FC.collections.find(x=>x.name===sUI.collection),o=collectionOutfit(c),s=prefs();return intro(rooms.collection,'Twelve approaches to menswear, each with a practical campus example and an affordable way to try it.')+
 panel('Collection',choose('Style direction','sCollection',FC.collections.map(c=>c.name),c.name)+
 '<div class="two">'+shareArt(o)+'<div>'+fact(c.name,c.principle)+fact('Complete outfit',[c.top,c.bottom,c.layer,c.shoes].join(' · '))+strip(c.palette.map(E.value))+'</div></div>'+
 inside(fact('Fit',c.fit),fact('Fabrics',c.fabric),fact('Shoes and accessories',c.shoes+' · '+c.accessory),fact('Student-budget alternative',c.budget),fact('Common fitting mistake',c.mistake))+
 fact('Seasonal adaptation',s.season==='Winter'?'Layer '+c.layer.toLowerCase()+' over '+c.top.toLowerCase()+'. Test the armhole with both pieces on.':s.season==='Monsoon'?'Keep the '+c.bottom.toLowerCase()+' clear of puddles and swap delicate footwear for wet-grip soles.':'Carry the '+c.layer.toLowerCase()+' for cooled rooms. Choose a lighter version of the '+c.top.toLowerCase()+'.')+actionsRow(btn('Edit visual outfit','editCollection'),btn('Explore the cloth','openFabric',c.fabric)));
};
changes.sCollection=v=>{sUI.collection=v;render();};actions.editCollection=()=>openDraft(collectionOutfit(FC.collections.find(c=>c.name===sUI.collection)));
function stableRecord(value){
 if(Array.isArray(value))return value.map(stableRecord);
 if(value&&typeof value==='object')return Object.fromEntries(Object.keys(value).sort().map(k=>[k,stableRecord(value[k])]));
 return value;
}
function revisionOf(o){return o?JSON.stringify(stableRecord(o)):null;}
function openDraft(o){sUI.base=revisionOf(o.id?o:null);sUI.draft=clone(o);go('campus');$('outfitEditor')?.scrollIntoView();}
actions.openTemplate=id=>{const t=CL.list.find(t=>t.id===id);sUI.campusGroup=t.group;openDraft(F.outfit(t,pers(),book()));};
function draftInput(label,id,value,path,type='text',max=150){return input(label,id,value,type,'data-outpath="'+path+'" maxlength="'+max+'"');}
function outfitEditor(o){
 const d=o.seasonal;return '<section class="panel" id="outfitEditor"><h2>Outfit fitting sheet</h2><div class="two">'+shareArt(o)+'<div>'+draftInput('Outfit name','sName',o.name,'name')+tags([d.season,d.occasion,d.low+'–'+d.high+' °C'])+fact('Shared profile',pers().name+' · '+(pers().undertone||'Undertone unconfirmed'))+'</div></div>'+
 C.roles.map((r,i)=>'<div class="wearrow"><b>'+esc(r)+'</b>'+draftInput('Garment / substitution','gar'+i,o.garments[r]||r,'garments.'+r)+draftInput('Fabric / finish','fab'+i,d.fabrics[r]||'','seasonal.fabrics.'+r)+draftInput('Colour','col'+i,o.colours[r],'colours.'+r,'color')+'</div>').join('')+
 inside(draftInput('Season','sOutSeason',d.season,'seasonal.season'),draftInput('Occasion','sOccasion',d.occasion,'seasonal.occasion'),draftInput('Lower °C','sLow',d.low,'seasonal.low','number'),draftInput('Upper °C','sHigh',d.high,'seasonal.high','number'))+
 draftInput('Fit recommendations','sFit',d.fit,'seasonal.fit','text',500)+draftInput('Styling explanation','sWhy',d.explanation,'seasonal.explanation','text',500)+actionsRow(btn('Save outfit','saveSeasonOut','','primary'),btn('Adapt a copy to my colours and wardrobe','adaptSeasonOut'),jump('Open shared saved combinations','saved'))+'</section>';
}
screen.campus=()=>{
 const n=book(),saved=n.outfits.filter(o=>o.seasonal),list=F.rank(CL.list.filter(t=>t.group===sUI.campusGroup),pers(),n,prefs()),offset=sUI.page*5;
 return intro(rooms.campus,'Browse 60 editable templates. Your conditions, colours and preferences sort the options within each collection.')+
 panel('University templates',choose('Collection','campusGroup',CL.groups,sUI.campusGroup)+'<div class="cardgrid">'+list.slice(offset,offset+5).map(t=>'<div class="mini">'+strip([t.tc,t.bc,t.lc,t.sc].map(E.value))+'<h3>'+esc(t.name)+'</h3><small>'+esc(t.occasion)+' · '+t.low+'–'+t.high+' °C</small>'+btn('Open fitting sheet','openTemplate',t.id)+'</div>').join('')+'</div>'+actionsRow(...(offset>0?[btn('Previous templates','sPage','-1')]:[]),'<small>'+String(offset+1)+'–'+Math.min(offset+5,list.length)+' of '+list.length+'</small>',...(offset+5<list.length?[btn('Next templates','sPage','1')]:[])))+
 panel('Saved seasonal outfits',saved.length?saved.map(o=>'<div class="lineitem"><span>'+esc(o.name)+'</span>'+actionsRow(btn('Edit saved outfit','sOpenSaved',o.id),btn('Delete','sDelete',o.id))+'</div>').join(''):'<p>Open a fitting sheet to save your first outfit.</p>')+(sUI.draft?outfitEditor(sUI.draft):'');
};
changes.campusGroup=v=>{sUI.campusGroup=v;sUI.page=0;render();};actions.sPage=v=>{sUI.page+=Number(v);render();};
actions.sOpenSaved=id=>openDraft(book().outfits.find(o=>o.id===id));
actions.sDelete=async id=>{if(sUI.draft?.id===id)sUI.draft=null;await saveBook(n=>n.outfits=n.outfits.filter(o=>o.id!==id));};
actions.saveSeasonOut=async()=>{
 const o=clone(sUI.draft);
 if(o.id&&sUI.base!==revisionOf(book().outfits.find(v=>v.id===o.id)))throw Error('This outfit changed in the library. Reopen the saved version before editing.');
 if(!o.name.trim()||!o.seasonal.fit.trim()||!o.seasonal.explanation.trim())throw Error('Fill in the outfit name, fit and styling explanation.');
 if(o.seasonal.low===''||o.seasonal.high==='')throw Error('Enter both temperatures.');
 o.seasonal.low=Number(o.seasonal.low);o.seasonal.high=Number(o.seasonal.high);
 if(!Number.isFinite(o.seasonal.low)||!Number.isFinite(o.seasonal.high)||o.seasonal.low>o.seasonal.high)throw Error('Check the outfit temperature range.');
 for(const k of Object.keys(o.seasonal.fabrics))if(!o.seasonal.fabrics[k])delete o.seasonal.fabrics[k];
 o.id=o.id||uid();await saveBook(n=>{const i=n.outfits.findIndex(v=>v.id===o.id);if(i<0)n.outfits.push(o);else n.outfits[i]=o;});sUI.base=revisionOf(o);sUI.draft=o;render();inform('Outfit saved to the shared library.');
};
actions.adaptSeasonOut=()=>{const current=sUI.draft,r=E.adaptOutfit(current,pers(),{...book(),weather:prefs().season==='Winter'?'Winter':prefs().season==='Monsoon'?'Monsoon':'Summer'});r.outfit.seasonal=clone(current.seasonal);r.outfit.seasonal.explanation=r.note.slice(0,500);r.outfit.seasonal.fabrics.Layer=CL.fabric(r.outfit.garments.Layer,prefs().season);sUI.draft=r.outfit;render();};
screen.shapes=()=>{
 const k=sUI.shape,def=A.comparisons[k],dims=sUI.dimensions||def.slice(1),labels=k.split(' / ');
 return intro(rooms.shapes,'Compare garment outlines on the same reference form. The sliders change the cloth, while the body reference stays fixed.')+
 panel('Cut comparison',choose('Study','sShape',Object.keys(A.comparisons),k)+'<div class="drapes">'+[0,1].map(i=>'<div class="tile"><h3>'+esc(labels[i])+'</h3><div id="shape'+i+'">'+shapePair(i,dims)+'</div>'+input('Width index','width'+i,dims[2*i],'range','min="70" max="130" data-shape="'+i+'"')+input('Length index','length'+i,dims[2*i+1],'range','min="70" max="130" data-shape="'+i+'"')+'<output id="shapeValue'+i+'">'+dims[2*i]+'% width · '+dims[2*i+1]+'% length</output></div>').join('')+'</div>'+note('Indices are relative to the reference garment. Use a fitting to establish actual dimensions.')+btn('Reset comparison','resetShape'));
};
function shapePair(i,dims){const kind=A.comparisons[sUI.shape][0];return '<div class="shapePair">'+[false,true].map(side=>'<figure>'+A.shape(kind,dims[i*2],dims[i*2+1],side,i?'#9B8971':'#779387')+'<figcaption>'+(side?'Side':'Front')+'</figcaption></figure>').join('')+'</div>';}
changes.sShape=v=>{sUI.shape=v;sUI.dimensions=null;render();};actions.resetShape=()=>{sUI.dimensions=null;render();};
function tailorPayload(){return {purpose:sUI.tailorPurpose,fabric:sUI.tailorFabric,weight:sUI.tailorWeight,fit:sUI.tailorFit,layering:sUI.tailorLayer,numbers:sUI.numbers};}
screen.tailoring=()=>{
 const choices=model.tailorChoices,i=choices.indexOf(sUI.tailorPurpose),keys=model.tailorFields[i];return intro(rooms.tailoring,'Generate, save and print English/Urdu instructions through the shared Phase 02 Tailor Assistant.')+
 panel('Fitting brief',inside(choose('Garment purpose','tailorPurpose',choices,sUI.tailorPurpose),choose('Cloth','tailorFabric',FB.list.map(f=>f.name),sUI.tailorFabric),choose('Actual thickness','tailorWeight',['Light','Medium','Heavy'],sUI.tailorWeight),choose('Desired fit','tailorFit',['Regular','Tailored','Relaxed'],sUI.tailorFit),choose('Fitting layers','tailorLayer',['Single layer','Over shirt','Over knit'],sUI.tailorLayer))+
 '<h3>Known finished garment measurements</h3><p>Enter centimetres from an actual garment. Use full circumferences for girths. Blank values remain open for the fitting.</p>'+
 inside(...keys.map((k,i)=>input(k+' (cm)','m'+i,sUI.numbers[k]??'','number','min=".1" max="1000" step=".1" data-measure="'+esc(k)+'"')))+actionsRow(btn('Generate fitting card','sTailorPreview','','primary'),btn('Edit body measurements','editIdentity')))+
 (sUI.cardText?panel('Fitting card','<div class="tailorcard">'+esc(sUI.cardText)+'</div>'+actionsRow(btn('Save to Tailor Assistant','sTailorSave'),btn('Print / Save PDF…','sTailorPrint'))):'')+fact('Cards in the shared Tailor Assistant',String(model.cardCount));
};
for(const k of ['tailorPurpose','tailorFabric','tailorWeight','tailorFit','tailorLayer'])changes[k]=v=>{sUI[k]=v;sUI.cardText='';if(k==='tailorPurpose')sUI.numbers={};render();};
for(const [key,action] of [['sTailorPreview','tailorPreview'],['sTailorSave','tailorSave'],['sTailorPrint','tailorPrint']])actions[key]=async()=>{const result=await native(action,{value:tailorPayload(),rev:model.bookRev,profileRev:model.profileRev});sUI.cardText=result;if(action==='tailorSave'){await reload(true);inform('Bilingual card saved to Tailor Assistant.');}else render();};
