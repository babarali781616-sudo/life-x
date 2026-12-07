'use strict';
const L=LifestyleEngine,W=WardrobeEngine,groups8={'Shopping':{shop:'Shopping Dashboard',budget:'Fashion Budget',list:'Smart Shopping List',seasonal8:'Seasonal Shopping Plans',compare:'Product Comparison',sim:'Wardrobe Expansion Simulator',quality:'Purchase Quality Guide',wish:'Wishlist',history8:'Purchase History'},'Daily life':{today8:'Today’s Outfit',calendar8:'Outfit Calendar',weekly:'Weekly Outfit Planner',occasion8:'Special Occasion Planner',groom8:'Grooming Inventory',care8:'Laundry and Maintenance'},'Review':{reports8:'Spending and Wardrobe Reports'}};
const nav8=Object.assign({},...Object.values(groups8));Object.assign(views,nav8,{item8:'Shopping item'});ui.view='shop';
const A={date:'',month:'',season:'Summer 2027',activity:'University',calMode:'Week',selected:'',draft:null,pic:'',list:'',listing:'',retail:null,weather:null,city:'Lahore',locks:[],event:'',source:'',pieces:null,rotation:null,kind:'Casual shirt',report:'Month',groom:'',occasion:'',care:'',comparison:'',checksDirty:false};
const s8=()=>model.shopping,sid=()=>uid().toUpperCase(),now8=()=>model.calendarDay||L.day(new Date()),day8=()=>A.date||now8(),month8=()=>A.month||day8().slice(0,7);
let index8,indexKey8;
function ix8(){if(indexKey8!==model.bookRev){indexKey8=model.bookRev;index8=W.build(model.notebook.wardrobe,model.ledger,model.itemDefaults);}return index8;}
const heading8=(h,p)=>'<div class="title"><div><div class="eyebrow">STYLE X &nbsp;/&nbsp; Shopping & calendar</div><h1>'+esc(h)+'</h1><p>'+esc(p)+'</p></div></div>';
const fields8=(...p)=>'<div class="fields">'+p.join('')+'</div>',plain8=t=>'<p>'+esc(t)+'</p>',label8=(k,v)=>fact(k,String(v??'Unrecorded')),link8=(n,k)=>btn(n,'go8',k);
const fold8=(n,t)=>'<details class="fold"><summary>'+esc(n)+'</summary>'+t+'</details>';
const card8=(n,t)=>'<article class="paper7"><h3>'+esc(n)+'</h3>'+t+'</article>';
const area8=(n,id,v='',max=1800)=>field(n,'<textarea id="'+id+'" maxlength="'+max+'">'+esc(v)+'</textarea>');
const money8=(n,id,v)=>input(n,id,v==null?'':v/100,'number','min="0" max="1000000000" step=".01"');
const dateBox=(n,id,v)=>input(n,id,v||'','date');
const names8=gs=>gs.length?gs.map(g=>g.name).join(', '):'None recorded';
const find8=id=>s8().items.find(i=>i.id===id);
const fin8=()=>L.finances(s8(),month8());
const phase8Prefs=()=>'<div class="fields">'+input('Glass intensity','glass8',model.glass,'range','min="0" max="1" step=".01" data-change="glass8"')+input('Panel opacity','opacity8',s8().settings.opacity,'range','min="50" max="100" step="1" data-change="opacity8"')+'</div>';
const period8=()=>input('Reporting month','month8',month8(),'month','min="1900-01" max="2200-12" data-change="month8"');
async function save8(edit,extra={}){
 const b=clone(s8());edit(b);await native('shopSave',{value:b,rev:model.bookRev,...extra});await reload(true);
}
function newItem8(o={}){return {id:sid(),name:'',category:'Clothing',subtype:'Casual shirt',role:'Top',hex:'#273E4A',fabric:'',fit:'Regular',season:'',occasion:'University',priority:'Useful',status:'Wishlist',notes:'',due:'',url:'',target:null,list:null,quantity:1,checks:[],...o};}
function productArt(i){const key=i.role==='Trousers'?'trousers':i.role==='Layer'?'jacket':/kurta|kameez/i.test(i.subtype)?'kameez':'shirt';
 if(['Shoes','Glasses','Belt','Watch','Bag'].includes(i.role)||i.category==='Grooming'){
 const paths={Shoes:'M18 70q4-23 19-25l12 10 12 6q10 6 29 6l7 11-4 8H22z',Glasses:'M12 45q18-8 37-2l6 4 7-4q18-6 36 0l-4 18q-8 7-24 3l-9-13h-9l-6 12q-16 6-28-1z',Watch:'M47 15h16v22q14 9 0 27v24H47V65q-13-15 0-28z',Belt:'M11 41h84v15H11zM68 38h18v21H68z',Bag:'M22 42h15q0-28 18-28 18 0 19 28h14v43H22z',Grooming:'M38 28h32v9l7 7v42H32V44l6-6zM44 13h20v12H44z'};
 return '<svg viewBox="0 0 110 100" aria-label="Item illustration"><path fill="'+esc(i.hex)+'" stroke="#666" d="'+paths[i.category==='Grooming'?'Grooming':i.role]+'"/></svg>';}
 return FashionArt.shape(key,100,100,false,i.hex);
}
function tile8(i){return '<article class="shopTile"><div class="itemImg">'+(i.photo?'<img loading="lazy" alt="'+esc(i.name)+'" data-shopphoto="'+esc(i.photo)+'">':productArt(i))+'</div><div><small>'+esc(i.category)+' · '+esc(i.status)+'</small><h3>'+esc(i.name)+'</h3>'+tags([i.priority,i.season].filter(Boolean))+plain8(L.amount(L.quoted(s8(),i).price))+btn('Open item','edit8',i.id)+'</div></article>';}
function financeStats(f){return '<div class="metrics7">'+label8('Monthly limit',L.amount(f.p.limits.Monthly))+label8('Annual limit',L.amount(f.p.limits.Annual))+label8('Available this month',L.amount(f.available))+label8('Actual spending',L.amount(f.spent))+'</div>';}
function summaries8(rows,none){return rows.length?rows.map(i=>btn(i.name,'edit8',i.id)).join(' '):note(none);}
screen.shop=()=>{
 const f=fin8(),b=s8(),pending=b.items.filter(L.open),reused=b.items.filter(i=>i.status==='Reused'&&i.target!=null),recent=[...b.expenses].sort((a,b)=>b.day.localeCompare(a.day)).slice(0,4);
 const rec=L.recommendations(model,ix8(),model.seasonal.season),gap=rec.filter(r=>!r.a.same.length);
 return '<section class="cover8"><div><div class="eyebrow">Personal wardrobe planning</div><h1>The shopping<br><i>desk.</i></h1><p>'+esc(model.profile.name)+' · '+esc(model.profile.location)+'</p>'+actionsRow(btn('Add a shopping item','new8','','primary'),link8('Plan an outfit','today8'))+'</div><div class="coverArt8">'+productArt({role:'Top',subtype:'Shirt',hex:'#b5bdac'})+productArt({role:'Trousers',subtype:'Chinos',hex:'#596668'})+'</div></section>'+
 period8()+financeStats(f)+panel('Shopping outlook',fields8(label8('Planned · known subtotal',L.amount(f.planned)),label8('Unpriced plans',f.unpriced),label8('Essential purchases',pending.filter(i=>i.priority==='Essential').length),label8('Optional purchases',pending.filter(i=>i.priority==='Optional'||i.priority==='Luxury').length),label8('Saved products',b.items.filter(i=>i.status==='Wishlist').length),label8('Grooming supplies',b.products.filter(i=>!i.archived).length+(model.supplies8||[]).filter(i=>i.owned&&!b.products.some(p=>p.supply===i.id)).length),label8('Planned cost avoided by reuse',L.amount(L.sum(reused,i=>i.target)))))+
 panel('Seasonal requirements & wardrobe gaps',gap.length?gap.slice(0,3).map(r=>card8(r.i.name,plain8(r.a.reasons[0])+btn('Review suggestion','suggest8',r.i.name))).join(''):note('No uncovered catalogue suggestion for this selection.'))+
 panel('Upcoming purchases',summaries8(pending.filter(i=>i.due&&i.due>=now8()).sort((a,b)=>a.due.localeCompare(b.due)).slice(0,6),'No dated purchases are planned.'))+
 panel('Recent spending',recent.length?recent.map(e=>label8(e.day+' · '+e.name,L.amount(e.total))).join(''):note('No confirmed expense recorded.'))+fold8('Appearance and local backup',phase8Prefs()+actionsRow(btn('Back up notebook','backup8'),btn('Restore notebook','restore8')));
};
screen.budget=()=>{
 const f=fin8(),p=f.p,warnings=[...L.categories,...['Summer','Winter']].filter(k=>p.limits[k]!=null&&(f.category[k]??f.seasonal[k])>p.limits[k]);
 return heading8('Fashion budget','Set effective monthly limits in PKR. A blank field leaves that limit open. An explicit zero sets a zero budget.')+period8()+financeStats(f)+panel('Monthly position',budgetMeter8(f)+fields8(label8('Rollover credit',L.amount(f.carry)),label8('Actual annual spending',L.amount(f.annual)),label8('Annual balance',L.amount(f.yearLeft)),label8('Planned, unspent',L.amount(f.planned)),label8('Plans without price',f.unpriced)))+
 panel('Limits effective from '+month8(),fields8(...L.limits.map((k,i)=>money8(k+' limit','cap'+i,p.limits[k])),select('Unused monthly funds','roll8',['Do not roll over','Roll positive balance forward'],p.rollover?'Roll positive balance forward':'Do not roll over'))+btn('Save budget','saveBudget','','primary'))+
 panel('Spending by category',chart8(L.categories.map(k=>[k,f.category[k]])))+panel('Budget checks',note([...(f.remaining!=null&&f.remaining<0?['Monthly limit exceeded.']:[]),...(f.yearLeft!=null&&f.yearLeft<0?['Annual limit exceeded.']:[]),...warnings.map(k=>k+' limit exceeded.'),...(f.available!=null&&f.planned>f.available?['Known plans exceed available funds.']:[])].join(' ')||'No recorded limit exceeded.'))+
 panel('Monthly and annual comparison',fields8(...[L.month(month8(),-1),month8(),String(Number(month8().slice(0,4))-1),month8().slice(0,4)].map(t=>label8(t,L.amount(L.sum(s8().expenses.filter(e=>e.day.startsWith(t)),e=>e.total))))));
};
function budgetMeter8(f){
 const limit=f.p.limits.Monthly;
 if(limit==null || limit+f.carry<=0)return '';
 const pct=Math.round(100*f.spent/(limit+f.carry));
 return '<div class="budgetMeter"><span>Monthly funds used · '+pct+'%</span><div role="meter" aria-label="Monthly funds used" aria-valuemin="0" aria-valuemax="100" aria-valuenow="'+Math.min(100,pct)+'"><i style="width:'+Math.min(100,pct)+'%"></i></div></div>';
}
function chart8(rows){const max=Math.max(1,...rows.map(r=>r[1]));return rows.map(([k,v])=>'<details class="bar8"><summary>'+esc(k)+' <b>'+esc(L.amount(v))+'</b><meter min="0" max="'+max+'" value="'+v+'"></meter></summary>'+note('Recorded share · '+(L.sum(rows,r=>r[1])?Math.round(v/L.sum(rows,r=>r[1])*100):0)+'%')+'</details>').join('');}
actions.saveBudget=async()=>{const limits={};L.limits.forEach((k,i)=>{const n=L.paisa(val('cap'+i));if(n!=null)limits[k]=n;});const m=month8(),rollover=val('roll8').startsWith('Roll positive');await save8(b=>{b.budgets=b.budgets.filter(p=>p.month!==m);b.budgets.push({month:m,limits,rollover});});inform('Budget saved from '+m+'.');};
function newDraft(o){A.draft=newItem8(o);A.pic='';A.selected=A.draft.id;go('item8');}
actions.new8=()=>newDraft();actions.edit8=id=>{A.selected=id;A.draft=null;A.pic='';go('item8');};
const reco8=()=>L.recommendations(model,ix8(),model.seasonal.season,A.activity);
actions.suggest8=name=>{const r=reco8().find(r=>r.i.name===name)||L.recommendations(model,ix8(),'Summer').find(r=>r.i.name===name);if(r)newDraft(r.i);};
actions.dismiss8=async n=>{await save8(b=>{if(!b.dismissed.includes(n))b.dismissed.push(n);});};
function collections8(){return fields8(select('Collection filter','filterList',[['','All collections'],...s8().lists.map(l=>[l.id,l.name])],A.list,true),input('New collection','newList','','text','maxlength="100"'))+btn('Create collection','newList');}
actions.newList=async()=>{const name=val('newList');if(!name)throw Error('Enter a collection name.');const id=sid();await save8(b=>b.lists.push({id,name}));A.list=id;render();};
const pageSize8=32;
function slice8(rows,key){
 const total=Math.ceil(rows.length/pageSize8),page=Math.min(A[key]||0,Math.max(0,total-1)),start=page*pageSize8;
 const controls=total<2?'':actionsRow(page?btn('Previous','page8',key+'|'+(page-1)):'',note('Page '+(page+1)+' of '+total),page+1<total?btn('Next','page8',key+'|'+(page+1)):'');
 return {visible:rows.slice(start,start+pageSize8),controls};
}
actions.page8=value=>{const [key,index]=value.split('|');A[key]=Number(index);render();};
changes.filterList=v=>{A.list=v;A.listPage=A.wishPage=0;render();};
for(const [route,status] of [['list','Planned'],['wish','Wishlist']])screen[route]=()=>{
 const rows=s8().items.filter(i=>(route==='list'?['Planned','Delayed'].includes(i.status):i.status===status)&&(!A.list||i.list===A.list));
 const page=slice8(rows,route+'Page');
 return heading8(nav8[route],route==='list'?'Prioritize wardrobe gaps and review each purchase before recording spending.':'Collect references, retailer links and target prices for later consideration.')+actionsRow(btn('Add item','new8'),link8('Compare retailer listings','compare'))+fold8('Shopping collections',collections8())+
 (rows.length?'<div class="cards7">'+page.visible.map(tile8).join('')+'</div>'+page.controls:note('No matching items.'))+(route==='list'?panel('Personal recommendations',reco8().map(r=>card8(r.i.name,tags([r.a.priority])+plain8(r.a.reasons[0]+' '+r.a.reasons[1])+actionsRow(btn('Review','suggest8',r.i.name),btn('Dismiss','dismiss8',r.i.name)))).join(''))+ (s8().dismissed.length?btn('Restore dismissed suggestions','undoDismiss'):''):'');
};
actions.undoDismiss=()=>save8(b=>b.dismissed=[]);
function info8(i){
 const a=L.assess(i,model,ix8(),L.scene(model,i.occasion,i.season||model.seasonal.season),fin8()),fab=FabricBook.byName[i.fabric],alt=E.compatible(i.hex,model.profile,model.notebook).slice(0,3).map(c=>c.name);
 const prices=ix8().active.filter(g=>g.details.subcategory===i.subtype&&g.details.price!=null).map(g=>Math.round(g.details.price*100));
 const trend=(model.radar?.trends||[]).filter(t=>normalized8(i.name+' '+i.subtype+' '+i.fabric).includes(t.keyword.toLowerCase()));
 return tags([a.priority,i.category])+fields8(label8('Recommendation',a.reasons.join(' ')),label8('Colour · alternatives',E.named(i.hex)+' · '+alt.join(', ')),label8('Fabric & care',fab?fab.name+' · '+fab.care:i.fabric||'Check the label'),label8('Fit & shape',i.fit+' · '+model.fitGuidance),label8('Size guidance',Object.entries(model.bodyMeasures||{}).map(([k,v])=>k+' '+v+' cm').join(', ')||'Measure a comfortable garment and compare the retailer’s size chart.'),label8('Season / occasion',[i.season||'Any',i.occasion||'Everyday'].join(' · ')),label8('Comparable owned price range',prices.length?L.amount(Math.min(...prices))+' – '+L.amount(Math.max(...prices)):'No recorded comparable prices'),label8(a.estimate.label,L.amount(a.cost)),label8('Recorded listing price',s8().listings.filter(l=>l.item===i.id&&!l.comparable).map(l=>{const q=L.activeQuote(l);return l.retailer+' · '+L.amount(L.unitPrice(q))+' on '+q.day+' · '+(q.origin||'User recorded');}).join(' / ')||'Unavailable'),label8('Compatible pieces',names8(a.companions)),label8('Useful outfits checked',a.combos.length+(a.combos.length===120?' or more':'')),label8('Tailoring',/trousers/i.test(i.role)?'Pin the hem over your usual shoes.':'Check the shoulder and cuff before adjusting length.'),label8('Radar evidence',trend.map(t=>t.title+' · '+RadarEngine.newest(t).classification).join(' / ')||'No matching stored research'))+combo8(a);
}
function combo8(a){return a.combos.length?a.combos.slice(0,3).map(ids=>note(ids.map(id=>id==='proposal'?a.g.name:ix8().by.get(id)?.name).filter(Boolean).join(' + '))).join(''):note('No complete wearable combination with the recorded pieces.');}
const normalized8=s=>String(s||'').toLowerCase();
function itemForm(i){return fields8(input('Item name','iName',i.name,'text','maxlength="150"'),select('Category','iCat',L.categories,i.category),input('Garment or product type','iType',i.subtype),select('Wardrobe role','iRole',['Top','Trousers','Layer','Shoes','Belt','Watch','Glasses','Bag'],i.role),input('Colour','iHex',i.hex,'color'),input('Fabric','iFabric',i.fabric),select('Fit','iFit',['Regular','Tailored','Relaxed','Slim','Wide'],i.fit),select('Season','iSeason',['','Summer','Winter','Spring','Autumn','Monsoon','All seasons'],i.season),select('Occasion','iOcc',['',...L.activities],i.occasion),select('Priority','iPriority',L.priorities,i.priority),select('List status','iStatus',['Wishlist','Planned','Delayed'],i.status),select('Collection','iList',[['','None'],...s8().lists.map(l=>[l.id,l.name])],i.list||A.list||''),money8('Target price (PKR)','iTarget',i.target),dateBox('Planned date','iDue',i.due),input('Product HTTPS link','iUrl',i.url,'url'))+area8('Notes','iNote',i.notes);}
screen.item8=()=>{const i=A.draft||find8(A.selected);if(!i)return heading8('Shopping item','Choose an item from a list.');const exists=find8(i.id);
 return heading8(i.name||'New shopping item',i.reason||'Save a plan, compare a quote or confirm an actual purchase.')+(i.photo?'<img class="boardpic" alt="Personal reference" data-shopphoto="'+i.photo+'">':'')+
 (exists?fold8('Personal purchase assessment',info8(i)):'')+
 (L.open(i)?panel('Item details',itemForm(i)+actionsRow(btn(A.pic?'Choose another photo':'Attach reference photo','pick8'),btn('Save item','saveItem8','','primary'))):tags([i.status]))+
 (exists&&L.open(i)?panel('Purchase decision',fields8(money8('Actual total paid, including shipping','paid8',null),dateBox('Purchase date','paidDate',now8()))+actionsRow(btn('Confirm purchase','buy8'),btn('Use existing clothing instead','reuse8'),btn('Archive item','archive8'),btn('Compare prices','itemCompare',i.id))):'');
};
actions.pick8=async()=>{const img=await native('pick',{purpose:'shopping'});if(img){A.pic=img;inform('Photo ready. Save the item to keep it.');}};
actions.saveItem8=async()=>{const old=A.draft||find8(A.selected),photo=A.pic?sid():old.photo;
 const i={...old,name:val('iName'),category:val('iCat'),subtype:val('iType'),role:val('iRole'),hex:val('iHex').toUpperCase(),fabric:val('iFabric'),fit:val('iFit'),season:val('iSeason'),occasion:val('iOcc'),priority:val('iPriority'),status:val('iStatus'),list:val('iList')||null,target:L.paisa(val('iTarget')),due:val('iDue'),url:val('iUrl'),notes:val('iNote'),photo};
 if(!i.name)throw Error('Enter an item name.');await save8(b=>{const n=b.items.findIndex(x=>x.id===i.id);if(n<0)b.items.push(i);else b.items[n]=i;},A.pic?{jpeg:A.pic,photo}:{});A.draft=null;A.pic='';render();inform('Shopping item saved.');};
for(const [act,status] of [['archive8','Archived'],['reuse8','Reused']])actions[act]=async()=>{await save8(b=>b.items.find(i=>i.id===A.selected).status=status);go('list');};
async function thumbnail8(item){
 if(!item.photo||!['Clothing','Footwear','Accessories'].includes(item.category))return null;
 const bytes=await native('shopPhoto',{id:item.photo}),img=new Image();
 img.src='data:image/jpeg;base64,'+bytes;await img.decode();
 const ratio=Math.min(1,200/Math.max(img.naturalWidth,img.naturalHeight)),canvas=document.createElement('canvas');
 canvas.width=Math.max(1,Math.round(img.naturalWidth*ratio));canvas.height=Math.max(1,Math.round(img.naturalHeight*ratio));
 canvas.getContext('2d').drawImage(img,0,0,canvas.width,canvas.height);
 return canvas.toDataURL('image/jpeg',.76).split(',')[1];
}
actions.buy8=async()=>{const i=find8(A.selected),total=L.paisa(val('paid8'));if(total==null)throw Error('Enter the actual amount paid.');await native('shopPurchase',{rev:model.bookRev,thumbnail:await thumbnail8(i),value:{id:i.id,item:i.id,name:i.name,category:i.category,season:i.season,day:val('paidDate'),total,notes:''}});await reload(true);go('history8');inform('Purchase recorded.');};
screen.history8=()=>{const rows=[...s8().expenses].sort((a,b)=>b.day.localeCompare(a.day)),page=slice8(rows,'historyPage');return heading8(nav8.history8,'Each confirmed purchase has one expense. Correct its amount or date here.')+panel('Record an expense',fields8(input('Description','exName',''),select('Category','exCat',L.categories,'Tailoring'),select('Season','exSeason',['','Summer','Winter'],''),money8('Actual PKR','exCost',null),dateBox('Paid on','exDate',now8()))+btn('Record paid expense','manualExpense'))+panel('Purchase ledger',rows.length?page.visible.map(e=>fold8(e.day+' · '+e.name+' · '+L.amount(e.total),fields8(money8('Correct total','cost'+e.id,e.total),dateBox('Correct date','date'+e.id,e.day))+area8('Correction notes','memo'+e.id,e.notes)+btn('Save correction','correct8',e.id))).join('')+page.controls:note('No expenses recorded.'));};
actions.manualExpense=async()=>{const total=L.paisa(val('exCost'));if(total==null||!val('exName'))throw Error('Enter a name and actual amount.');await native('shopPurchase',{rev:model.bookRev,value:{id:sid(),name:val('exName'),category:val('exCat'),season:val('exSeason'),day:val('exDate'),total,notes:''}});await reload(true);};
actions.correct8=async id=>{const e=s8().expenses.find(e=>e.id===id),total=L.paisa(val('cost'+id));if(total==null)throw Error('Enter the actual total.');await native('shopCorrection',{rev:model.bookRev,value:{...e,total,day:val('date'+id),notes:val('memo'+id)}});await reload(true);inform('Expense corrected.');};

