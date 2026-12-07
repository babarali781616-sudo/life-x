'use strict';
function inventory(){
 const category=groupOf[ui.view]||'',list=W.search(ix(),{category,season:R.filterSeason,status:R.filterStatus,favourite:R.filterFav,archived:R.archived,text:R.query,collection:R.collection}),max=Math.max(0,Math.ceil(list.length/24)-1);R.page=Math.min(R.page,max);
 const cols=ld().collections;return intro(routes[ui.view]||'All Clothing','Browse actual owned records. Search names, colours, brands, materials, collections and tags.')+
 panel('Filter inventory',fields(input('Search','rackSearch',R.query,'search','autocomplete="off"'),select('Status','filterStatus',[['','Active items'],...W.statuses],R.filterStatus,true),select('Season','filterSeason',[['','Any season'],'Summer','Winter','Spring','Autumn','Monsoon','Transitional','All seasons'],R.filterSeason,true),select('Collection','collectionFilter',[['','All collections'],...cols.map(c=>[c.id,c.name])],R.collection,true),select('View','rackLayout',['Gallery','List'],R.layout,true))+
 actionsRow(btn(R.filterFav?'Show all favourites and others':'Favourites only','filterFav'),btn('Reset filters','clearFilters'),btn('Add garment','newItem','','primary')))+
 '<div class="sectionhead"><h2>'+list.length+' '+(list.length===1?'item':'items')+'</h2><small>'+esc(category||'All categories')+'</small></div><div class="'+(R.layout==='List'?'racklist':'rackgrid')+'">'+list.slice(24*R.page,24*R.page+24).map(g=>garcard(g)).join('')+'</div>'+
 (!list.length?note('No items match this view. Adjust the filters or add a garment you own.'):'')+actionsRow(...(R.page?[btn('Previous','rackPage','-1')]:[]),'<small>Page '+(R.page+1)+' / '+(max+1)+'</small>',...(R.page<max?[btn('Next','rackPage','1')]:[]));
}
for(const key of ['all',...Object.keys(groupOf)])screen[key]=inventory;
for(const [k,r] of [['filterStatus','filterStatus'],['filterSeason','filterSeason'],['collectionFilter','collection'],['rackLayout','layout']])changes[k]=v=>{R[r]=v;R.page=0;render();};
actions.filterFav=()=>{R.filterFav=!R.filterFav;R.page=0;render();};
actions.clearFilters=()=>{Object.assign(R,{query:'',collection:'',filterSeason:'',filterStatus:'',filterFav:false,page:0});render();};
actions.rackPage=v=>{R.page+=Number(v);render();};
function dataField(label,key,value,type='text',attrs=''){return input(label,'g_'+key,value??'',type,'data-bind="'+key+'" '+attrs);}
function dataSelect(label,key,choices,value){return field(label,'<select data-bind="'+key+'" id="g_'+key+'">'+options(choices,value)+'</select>');}
function annotated(label,key,value,max=2000){return field(label,'<textarea id="g_'+key+'" data-bind="'+key+'" maxlength="'+max+'">'+esc(value||'')+'</textarea>');}
const csv=v=>String(v||'').split(',').map(x=>x.trim()).filter(Boolean);
function detailBlock(name,body,open=false){return '<details'+(open?' open':'')+'><summary>'+esc(name)+'</summary>'+body+'</details>';}
function editor(){
 const g=R.draft;if(!g)return intro('Garment editor','Choose or add a garment to start.');const d=g.details,stored=ix().by.has(g.id);
 const categoryOptions=[...new Set([...Object.keys(W.catalogue),...ix().items.map(g=>g.details.category),d.category])];
 const idList=(id,list)=>'<datalist id="'+id+'">'+list.map(x=>'<option value="'+esc(x)+'"></option>').join('')+'</datalist>';
 return intro(stored?'Edit garment':'Add a garment','Name and category are enough to start. Record other details when you know them.')+
 panel('Garment profile',fields(dataField('Item name','name',g.name,'text','maxlength="150" required'),dataField('Category · custom allowed','category',d.category,'text','list="gCats" maxlength="80"')+idList('gCats',categoryOptions),dataField('Subcategory','subcategory',d.subcategory,'text','list="gSubs" maxlength="180"')+idList('gSubs',W.catalogue[d.category]||[]),dataSelect('Shared wardrobe role','role',C.roles,g.role),dataSelect('Dress tradition','system',['Unspecified','Eastern','Western','Fusion'],d.system),dataSelect('Availability','status',W.statuses,d.status))+
 fields(dataField('Primary colour','hex',g.hex,'color'),dataSelect('Primary colour recorded','colourKnown',[['yes','Yes'],['no','Undetermined']],d.colourKnown?'yes':'no'),dataSelect('Favourite','favourite',[['no','No'],['yes','Yes']],d.favourite?'yes':'no'))+
 detailBlock('Fabric, colour and fit',fields(dataField('Secondary HEX colours, comma separated','secondary',d.secondary.join(', ')),dataField('Pattern','pattern',d.pattern),dataField('Brand','brand',d.brand),dataField('Fabric','fabric',d.fabric,'text','list="gFabrics"')+idList('gFabrics',FabricBook.list.map(f=>f.name)),dataField('Fibre composition','composition',d.composition),dataField('Weight in GSM','gsm',d.gsm,'number','min="1" max="5000"'),dataField('Size','size',d.size),dataField('Fit','fit',d.fit),dataField('Measurements in cm · Chest=98, Waist=80','measurements',R.measureText??Object.entries(d.measurements).map(([k,v])=>k+'='+v).join(', '))))+
 detailBlock('Season, occasion and tags',fields(dataField('Seasons, comma separated','seasons',d.seasons.join(', '),'text','placeholder="Summer, Spring"'),dataField('Lowest suitable °C','low',d.low,'number','min="-50" max="60"'),dataField('Highest suitable °C','high',d.high,'number','min="-50" max="60"'),dataField('Style categories','styles',d.styles.join(', ')),dataField('Occasions','occasions',d.occasions.join(', ')),dataField('Custom tags','tags',d.tags.join(', '))))+
 detailBlock('Purchase and condition',fields(dataField('Purchase date','purchased',d.purchased,'date'),dataField('Price in PKR','price',d.price,'number','min="0" step=".01"'),dataField('Purchase location','place',d.place),dataField('Condition','condition',d.condition),dataField('Care reminder date','reminder',d.reminder,'date'))+annotated('Personal notes','notes',d.notes))+
 detailBlock('Collections','<div class="checks">'+ld().collections.map(c=>'<label><input data-membership="'+c.id+'" type="checkbox" '+(d.collections.includes(c.id)?'checked':'')+'> '+esc(c.name)+'</label>').join('')+'</div>')+
 detailBlock('Alteration history',d.alterations.map(a=>fact(a.day,a.text)).join('')+fields(input('Alteration date','alterDate',R.alterDate||today(),'date'),input('Work performed','alterNote',R.alterNote||'','text','maxlength="500"'))+btn('Add alteration to draft','addAlter')))+
 panel('Reference photos',photoEditor(g))+
 actionsRow(btn(stored?'Save changes':'Confirm ownership and save','saveItem','','primary'),btn('Cancel','cancelEdit'));
}
screen.editGarment=editor;
const startEdit=editGar;editGar=function(g){R.measureText=null;R.alterNote='';R.alterDate=today();startEdit(g);};
actions.addAlter=()=>{const day=val('alterDate'),text=val('alterNote');if(!day||!text)throw Error('Enter a date and alteration.');R.draft.details.alterations.push({id:rid(),day,text});R.alterNote='';render();};
actions.cancelEdit=()=>{R.pending.clear();R.processing=null;R.draft=null;go('all');};
actions.saveItem=async()=>{
 const g=clone(R.draft),d=g.details;if(!g.name.trim()||!d.category.trim())throw Error('Enter an item name and category.');
 if(R.editRev!==model.bookRev)throw Error('The wardrobe changed since this draft opened. Reopen the item before saving.');
 g.name=g.name.trim();d.category=d.category.trim();g.hex=E.hex(g.hex);if(d.secondary.some(c=>!/^#[0-9A-Fa-f]{6}$/.test(c)))throw Error('Enter secondary colours as six-digit HEX values.');d.secondary=d.secondary.map(E.hex);
 if(R.measureText!==null){d.measurements={};for(const token of csv(R.measureText)){const parts=token.split('='),k=parts[0].trim(),v=Number(parts[1]);if(parts.length!==2||!k||!Number.isFinite(v)||v<=0||v>1000||Object.hasOwn(d.measurements,k))throw Error('Enter unique dimensions as Chest=98 in centimetres.');d.measurements[k]=v;}}
 for(const k of ['price','low','high','gsm']){if(d[k]===''||d[k]==null)delete d[k];else {d[k]=Number(d[k]);if(!Number.isFinite(d[k]))throw Error('Check '+k+'.');}}
 if(d.low!=null&&d.high!=null&&d.low>d.high)throw Error('The lower temperature exceeds the upper temperature.');
 const media=await pendingPayloads(d.images),copies=[];
 d.images=d.images.map(source=>{if(!R.copyPhotos.has(source))return source;const destination=rid();copies.push({source,destination});return destination;});
 await command({op:'item',item:g,copies},media,R.editRev);
 R.selected=g.id;R.pending.clear();R.processing=null;R.draft=null;go('item');inform('Garment saved to your wardrobe.');
};
screen.item=()=>{
 const g=ix().by.get(R.selected);if(!g)return panel('Garment unavailable',goB('Return to inventory','all'));
 const d=g.details,u=W.usage(ix(),g.id),cp=W.costPerWear(g,u.count),others=ix().active.filter(o=>o.id!==g.id&&W.slot(o)!==W.slot(g)&&W.canWear(o)&&W.harmonize(o,g)).slice(0,6);
 const factors=W.factors([{slot:W.slot(g),item:g.id}],ix(),ctx(),p5(),n5());const dims=Object.entries(d.measurements).map(([k,v])=>k+' '+v+' cm');
 return intro(g.name,d.subcategory||d.category)+panel('Item details','<div class="two"><div>'+thumb(g)+tags([d.status,d.favourite?'Favourite':'Owned',d.system])+'</div><div>'+fact('Colour',d.colourKnown?E.named(g.hex)+' · '+g.hex:'Unrecorded')+fact('Fabric / composition / weight',[d.fabric,d.composition,d.gsm&&d.gsm+' GSM'].filter(Boolean).join(' · '))+fact('Size and fit',[d.size,d.fit].filter(Boolean).join(' · '))+fact('Recorded cost per wear',cp==null?(d.price==null?'Price unrecorded':'No recorded wears'):numMoney(cp))+'</div></div>'+actionsRow(btn('Edit garment','editItem',g.id,'primary'),btn('Duplicate','duplicateItem',g.id),btn(d.status==='Archived'?'Unarchive':'Archive','archiveItem',g.id),btn('Record wear','wearOne',g.id),btn('Delete…','deleteItem',g.id))+
 fields(fact('Recorded wears',String(u.count)),fact('Last worn',u.last||'No recorded wear'),fact('Measurements',dims.join(' · ')),fact('Brand / condition',[d.brand,d.condition].filter(Boolean).join(' · ')),fact('Purchase',[d.purchased,d.place,d.price!=null?numMoney(d.price):''].filter(Boolean).join(' · ')),fact('Seasons & temperature',[...d.seasons,d.low!=null||d.high!=null?(d.low??'…')+' to '+(d.high??'…')+' °C':''].filter(Boolean).join(' · ')))+tags([...d.styles,...d.occasions,...d.tags,...ld().collections.filter(c=>d.collections.includes(c.id)).map(c=>c.name)])+fact('Notes',d.notes)+fact('Alterations',d.alterations.map(x=>x.day+' · '+x.text).join(' / '))+
 (d.images.length?'<div class="rackgrid">'+d.images.map((id,i)=>'<div class="mini"><div class="thumbnail" data-photo="'+id+'"></div>'+btn('View photo '+(i+1),'openPhoto',id)+'</div>').join('')+'</div>':''))+
 panel('Styling notes',factors.filter((_,i)=>[0,1,2,3,5,6].includes(i)).map(([k,v])=>fact(k,v)).join('')+measurementAdvice(g)+fact('Wearable pieces to compare',others.map(o=>o.name).join(' · '))+btn('Generate around this piece','lockGar',g.id));
};
function measurementAdvice(g){const recorded=Object.entries(g.details.measurements).flatMap(([k,v])=>{const base=model.bodyMeasures?.[k.toLowerCase()];return base&&['chest','waist','hips','neck'].includes(k.toLowerCase())?[k+' · garment minus recorded body '+(v-base).toFixed(1)+' cm']:[];});return recorded.length?note(recorded.join(' / ')+'. Verify the same measuring method and try it seated.'):'';}
function collectionEditor(c){
 return panel(c.isNew?'New collection':'Edit collection',fields(input('Name','cName',c.name,'text','maxlength="150"'),input('Icon or symbol','cIcon',c.icon,'text','maxlength="32" list="collectionIcons"')+'<datalist id="collectionIcons">'+options(['Leaf','Fold','Hanger','Sun','Star','Book','Moon','Suitcase','☀','✦','◑','❧'],c.icon)+'</datalist>' ,input('Accent colour','cHex',c.hex,'color'),select('Cover garment','cCover',[['','Use collection colour'],...ix().active.map(g=>[g.id,g.name])],c.cover||''))+actionsRow(btn('Save collection','saveCollection','','primary'),btn('Cancel','cancelCollection')));
}
screen.collections=()=>intro('Collections','File a garment in several collections while keeping one inventory record.')+actionsRow(btn('New collection','newCollection','','primary'))+(R.collectionEdit?collectionEditor(R.collectionEdit):'')+
 '<div class="cardgrid">'+ld().collections.map(c=>{const cover=ix().by.get(c.cover),count=ix().active.filter(g=>g.details.collections.includes(c.id)).length;return '<div class="mini">'+(cover?thumb(cover):strip([c.hex]))+'<small>'+esc(c.icon)+' · '+count+' active items</small><h3>'+esc(c.name)+'</h3>'+actionsRow(btn('Browse','showCollection',c.id),btn('Edit','editCollection',c.id),btn('Delete…','delCollection',c.id))+'</div>';}).join('')+'</div>';
actions.newCollection=()=>{R.collectionEdit={isNew:true,id:rid(),name:'',icon:'Fold',hex:'#657A65'};R.colRev=model.bookRev;render();};
actions.editCollection=id=>{R.collectionEdit=clone(ld().collections.find(c=>c.id===id));R.colRev=model.bookRev;render();window.scrollTo(0,0);};
actions.cancelCollection=()=>{R.collectionEdit=null;render();};
actions.saveCollection=async()=>{const c={id:R.collectionEdit.id,name:val('cName'),hex:E.hex(val('cHex')),icon:val('cIcon'),cover:val('cCover')||null};if(!c.name)throw Error('Name the collection.');await command({op:'collection',collection:c},[],R.colRev);R.collectionEdit=null;render();};
actions.showCollection=id=>{R.collection=id;R.page=0;R.query='';R.filterSeason='';R.filterStatus='';R.filterFav=false;go('all');};
actions.delCollection=async id=>{if(await confirmAction('Remove collection?','The garments remain in your inventory.'))await command({op:'deleteCollection',id});};
