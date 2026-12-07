'use strict';
const periodName=k=>k==='summer'?'Summer 2027':'Winter 2027–2028';
async function saveJournal(edit,extra={}){
 const next=clone(j());edit(next);
 await native('radarSave',{rev:model.bookRev,value:next,...extra});await reload(true);
}
function savedPlans(period){const rows=j().plans.filter(p=>p.period===period);
 return panel('Saved plans',rows.length?rows.map(p=>fold(p.name,bodyText(p.advice)+fact7('Owned pieces',p.garments.map(id=>ix().by.get(id)?.name||'Previously recorded garment').join(', ')||'None linked')+btn('Remove plan','removePlan',p.id))).join(''):note('No plan saved for this period.'));}
for(const k of ['summer','winter'])screen[k]=()=>{
 const season=periodName(k),rows=X[k],tags7=[pref().city||model.profile.location,model.profile.body,model.budget||'Budget unspecified'];
 return heading(pages7[k],k==='summer'?'Plan for warm commutes, lectures and Eastern occasions.':'Build removable layers for cold mornings and milder afternoons.')+tags(tags7)+note('Seasonal advice uses your local profile and wardrobe. Each dated research reference appears separately.')+savedPlans(season)+
 '<div class="cards7">'+rows.map((row,i)=>{const p=X.plan(row,season,model,ix());return card7(p.name,tags([p.priority])+grid(fact7('Shape',p.shape),fact7('Material',p.material))+'<p>'+dot(p.colour)+' '+esc(E.named(p.colour))+' · '+esc(p.colour)+'</p>'+fold('Fit, outfit and evidence',grid(fact7('Fit check',p.fit),fact7('Why it suits this season',p.reason),fact7('Example outfit',p.example),fact7('Owned alternatives',displays(p.owned)),fact7('Coordinating pieces',displays(p.mates)))+(p.refs.length?p.refs.map(e=>bodyText(e.kind+' · '+e.source+' · '+period7(e)+'. '+e.uncertainty)+btn('Read source','url7',e.url)).join(''):note('Practical guidance. No matching seasonal research record.')))+btn('Save plan','plan7',k+'/'+i));}).join('')+'</div>';
};
actions.plan7=async v=>{const [k,n]=v.split('/'),period=periodName(k),p=X.plan(X[k][Number(n)],period,model,ix());await saveJournal(b=>{
 const old=b.plans.find(x=>x.name===p.name&&x.period===period),plan={id:old?.id||id7(),name:p.name,period,advice:p.advice,garments:p.garments,evidence:p.evidence};
 if(old)Object.assign(old,plan);else b.plans.push(plan);
 });inform('Wardrobe plan saved.');};
actions.removePlan=async id=>{await saveJournal(b=>{b.plans=b.plans.filter(p=>p.id!==id);});};
const board7=()=>j().boards.find(b=>b.id===U.board)||j().boards[0];
const listGar=()=>[['','None'],...ix().active.map(g=>[g.id,g.name])];
const textArea=(label,id,value='',max=1800)=>field(label,'<textarea id="'+id+'" maxlength="'+max+'">'+esc(value)+'</textarea>');
const csv7=(s)=>s.split(',').map(x=>x.trim()).filter(Boolean);
function tiles7(b,items){
 return '<div class="cards7">'+items.map(i=>{const g=i.garment&&ix().by.get(i.garment),ph=g?.details.images?.[0];
 const pic=i.photo||ph?'<img class="boardpic" loading="lazy" alt="'+esc(i.title)+'" data-'+(i.photo?'board-photo':'garment-photo')+'="'+esc(i.photo||ph)+'">':'';
 const tr=book().trends.find(t=>t.id===i.trend);
 return card7(i.title,pic+(i.colours.length?strip(i.colours):'')+bodyText(i.note)+tags(i.tags)+(tr?btn(tr.title,'read7',tr.id):'')+(i.garment?note(g?.name||'Historical garment reference'):'')+
 actionsRow(btn(U.compare.includes(i.id)?'Unselect':'Compare','compareItem',i.id),btn('Edit','editItem',i.id),btn('Make outfit plan','inspirePlan',i.id),btn('Remove','removeItem',i.id)));}).join('')+'</div>';
}
screen.boards=()=>{
 const b=board7(),item=b?.items.find(i=>i.id===U.editing),selected=U.compare.map(id=>b?.items.find(i=>i.id===id)).filter(Boolean);
 return heading(pages7.boards,'Collect personal references, garments, colour studies and notes on your Mac.')+
 panel('Boards',grid(select('Open board','board7',j().boards.map(b=>[b.id,b.name]),b?.id,true),input('New board name','newBoard','','text','maxlength="100"'))+actionsRow(btn('Create board','createBoard'),b?btn('Export board','exportBoard'):'')+(b?fold('Rename board',input('Board name','rename7',b.name,'text','maxlength="100"')+btn('Save name','renameBoard')):''))+
 (b?panel(b.name,(selected.length===2?panel('Side-by-side comparison',tiles7(b,selected)):'')+(b.items.length?tiles7(b,b.items):note('Add your first reference below.')))+
 panel(item?'Edit reference':'Add a reference',grid(input('Title','itemTitle',item?.title||U.trendTitle||'','text','maxlength="140"'),select('Linked trend','itemTrend',[['','None'],...book().trends.map(t=>[t.id,t.title])],item?.trend||U.pendingTrend||''),select('Owned garment / clothing photograph','itemGar',listGar(),item?.garment||''),input('Tags, separated by commas','itemTags',item?.tags.join(', ')||''),input('Palette HEX, separated by commas','itemPalette',item?.colours.join(', ')||''))+textArea('Notes','itemNote',item?.note||'')+
 actionsRow(btn(U.photo?'Replace selected image':item?.photo?'Replace local photo':'Choose local image','pickBoard'),btn('Save reference','saveItem','','primary'),item?btn('Cancel edit','cancelItem'):'')+(U.photo?note('Local image selected for saving.'):'')):'')+
 savedPlans('Moodboard');
};
function resetItem(){U.editing='';U.pendingTrend='';U.trendTitle='';U.photo=null;}
actions.createBoard=async()=>{const name=val('newBoard'),id=id7();if(!name)throw Error('Enter a board name.');await saveJournal(b=>b.boards.push({id,name,items:[]}));resetItem();U.board=id;U.compare=[];render();};
actions.renameBoard=async()=>{const id=board7().id,name=val('rename7');if(!name)throw Error('Enter a board name.');await saveJournal(b=>b.boards.find(x=>x.id===id).name=name);};
changes.board7=id=>{U.board=id;U.compare=[];U.editing='';U.photo=null;render();};
actions.boardTrend=id=>{resetItem();const t=book().trends.find(t=>t.id===id);U.pendingTrend=id;U.trendTitle=t.title;go('boards');};
actions.editItem=id=>{resetItem();U.editing=id;render();$('itemTitle').focus();};
actions.cancelItem=()=>{resetItem();render();};
actions.pickBoard=async()=>{const s=await native('pick',{purpose:'moodboard'});if(s){U.photo=s;inform('Photo selected. Save the reference to keep it.');}};
actions.saveItem=async()=>{
 const bid=board7().id,b=board7(),old=b.items.find(i=>i.id===U.editing),colours=csv7(val('itemPalette')).map(s=>s.toUpperCase()),title=val('itemTitle');
 if(!title||colours.some(h=>!/^#[0-9A-F]{6}$/.test(h)))throw Error('Enter a title and six-digit HEX colours.');
 const photo=U.photo?id7():old?.photo,item={id:old?.id||id7(),title,note:val('itemNote'),tags:csv7(val('itemTags')),colours,photo,trend:val('itemTrend')||null,garment:val('itemGar')||null};
 await saveJournal(j=>{const board=j.boards.find(x=>x.id===bid),i=board.items.findIndex(x=>x.id===item.id);if(i>=0)board.items[i]=item;else board.items.push(item);},U.photo?{photo,jpeg:U.photo}:{});
 resetItem();render();inform('Reference saved.');
};
actions.compareItem=id=>{U.compare=U.compare.includes(id)?U.compare.filter(x=>x!==id):[...U.compare.slice(-1),id];render();};
actions.removeItem=async id=>{if(!await native('radarConfirmRemove'))return;const bid=board7().id;await saveJournal(j=>{const b=j.boards.find(x=>x.id===bid);b.items=b.items.filter(i=>i.id!==id);});if(U.editing===id)resetItem();U.compare=U.compare.filter(x=>x!==id);render();};
actions.inspirePlan=async id=>{const i=board7().items.find(x=>x.id===id),t=book().trends.find(t=>t.id===i.trend),g=ix().by.get(i.garment);
 const a=t?X.assessment(t,model,ix()):null,mates=g?ix().active.filter(o=>o.id!==g.id&&W.slot(o)!==W.slot(g)&&W.harmonize(o,g)).slice(0,3):a?.owned.slice(0,3)||[];
 const plan={id:id7(),name:i.title,period:'Moodboard',advice:('Inspiration from '+board7().name+'. '+i.note+' '+(g?'Start with '+g.name+'. ':'')+(mates.length?'Pair with '+displays(mates)+'. ':'Try a neutral base and test proportions. ')+(i.colours.length?'Palette '+i.colours.join(', '):'')).slice(0,2400),garments:[...new Set([g,...mates].filter(Boolean).map(o=>o.id))],evidence:t?[X.newest(t).id]:[]};
 await saveJournal(j=>j.plans.push(plan));inform('Outfit plan saved.');
};
async function photoData(i){if(i.photo)return 'data:image/jpeg;base64,'+await native('radarPhoto',{id:i.photo});const id=ix().by.get(i.garment)?.details.images?.[0];if(!id)return '';const a=await native('wardrobeImage',{id,size:'thumbnail'});return 'data:'+a.mime+';base64,'+a.data;}
actions.exportBoard=async()=>{const b=board7(),parts=[];let size=0;
 for(const i of b.items){const img=await photoData(i);size+=img.length;if(size>24000000)throw Error('Export a smaller board or reduce the number of images.');
 const t=book().trends.find(t=>t.id===i.trend);parts.push('<article><h2>'+esc(i.title)+'</h2>'+(img?'<img alt="'+esc(i.title)+'" width="280" src="'+esc(img)+'">':'')+bodyText(i.note)+bodyText(i.tags.join(' · '))+i.colours.map(c=>'<span style="border-bottom:8px solid '+esc(c)+'">'+esc(c)+'</span> ').join('')+(t?bodyText(t.title)+t.evidence.map(e=>bodyText(e.source+' · '+e.url)).join(''):'')+bodyText(ix().by.get(i.garment)?.name||'')+'</article>');}
 const html='<!doctype html><html lang="en"><meta charset="utf-8"><meta http-equiv="Content-Security-Policy" content="default-src '+String.fromCharCode(39)+'none'+String.fromCharCode(39)+'; img-src data:; style-src '+String.fromCharCode(39)+'unsafe-inline'+String.fromCharCode(39)+'"><title>'+esc(b.name)+'</title><style>body{max-width:850px;margin:3em auto;padding:1em;font:18px Georgia;color:#26352f;background:#faf8f1}article{border-top:1px solid #a6aca5;padding:1em 0}p{white-space:pre-wrap}img{max-width:100%}</style><h1>'+esc(b.name)+'</h1>'+parts.join('')+'</html>';
 if(await native('radarExport',{html}))inform('Moodboard exported.');
};
let photoObserver;
function lazyPhotos(){
 photoObserver?.disconnect();if(ui.view!=='boards')return;
 const load=async el=>{try{const id=el.dataset.boardPhoto;if(id){const s=await native('radarPhoto',{id});if(el.isConnected)el.src='data:image/jpeg;base64,'+s;}else{const a=await native('wardrobeImage',{id:el.dataset.garmentPhoto,size:'thumbnail'});if(el.isConnected)el.src='data:'+a.mime+';base64,'+a.data;}}catch(_){el.alt+=' · unavailable';}};
 photoObserver=new IntersectionObserver(entries=>{for(const e of entries)if(e.isIntersecting){photoObserver.unobserve(e.target);load(e.target);}});
 document.querySelectorAll('.boardpic').forEach(el=>photoObserver.observe(el));
}
