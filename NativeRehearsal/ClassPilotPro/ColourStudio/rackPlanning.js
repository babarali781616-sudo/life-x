'use strict';
const seasons5=['Winter','Spring','Summer','Monsoon','Autumn'];
function comboNames(ids){return ids.map(id=>display(id)).join(' + ');}
screen.capsules=()=>{
 const c=W.context(R.capsuleMode,s5()),a=W.capsule(ix(),R.capsuleCount,c,p5(),n5(),today()),covered=new Set(a.combos.flat());
 return intro('Capsule wardrobe','Plan a rotation from wearable garments that suit this brief.')+
 panel('Capsule brief',fields(select('Context','capMode',['Summer','Winter','University','Eastern','Formal'],R.capsuleMode,true),select('Piece count','capSize',[10,15,20,30,'Custom'],[10,15,20,30].includes(R.capsuleCount)?R.capsuleCount:'Custom',true),input('Custom count','capN',R.capsuleCount,'number','min="1" max="100"'))+btn('Generate capsule','buildCap'))+
 panel('Included pieces',tags([a.selected.length+' of '+R.capsuleCount+' owned items',c.season,c.temp+' °C'])+(a.shortfall?note(a.shortfall+' positions unfilled by available, suitable inventory.'):'')+
 a.selected.map(g=>fact(g.name,covered.has(g.id)?'Completes a compatible top, lower garment and footwear combination.':W.slot(g)+' · available for this brief'+(g.details.fabric?' in '+g.details.fabric:'')+'.')).join(''))+
 panel('Checked combinations',note('Showing up to 30 compatible combinations. A shalwar kameez covers both the top and lower garment.')+
 (a.combos.length?a.combos.map(ids=>fact('Outfit',comboNames(ids))).join(''):note('A compatible base or footwear position is missing.')));
};
changes.capMode=v=>{R.capsuleMode=v;render();};changes.capSize=v=>{if(v==='Custom'){$('capN').focus();return;}R.capsuleCount=+v;render();};actions.buildCap=()=>{const n=Number(val('capN'));if(!Number.isInteger(n)||n<1||n>100)throw Error('Choose 1 to 100 pieces.');R.capsuleCount=n;render();};
screen.gaps=()=>{
 const rows=W.gaps(ix(),ctx(),model.itemDefaults),limit=({'Under Rs 3,000':2999,'Rs 3,000–7,999':7999,'Rs 8,000–14,999':14999})[model.budget]??Infinity;
 return intro('Wardrobe gap analysis','Compare potential additions with pieces you already own. Suggestions stay outside your inventory.')+
 panel('Student budget',fact('Personal clothing budget',model.budget||'Unrecorded')+note('Estimates use the median recorded price of owned items in the same subcategory. A local quote will give you a current price.'))+
 ['Essential','Useful','Optional','Luxury','Already covered'].map(level=>{
 const group=rows.filter(r=>r.priority===level);return panel(level,group.length?group.sort((a,b)=>Number((a.estimate??0)>limit)-Number((b.estimate??0)>limit)||b.combos.length-a.combos.length).map(({g,duplicate,companions,combos,estimate})=>
 detailBlock(g.name,fact('Colour · fabric · fit',[E.named(g.hex),g.details.fabric,g.details.fit].join(' · '))+fact('Suitable season',g.details.seasons.join(', '))+fact('Owned companions',companions.map(display).join(', ')||'No complete compatible outfit yet')+
 fact('Checked potential outfits',String(duplicate?0:combos.length)+(combos.length===30?' · sample limit reached':''))+
 fact('Estimated price',estimate==null?'No comparable recorded purchase':numMoney(estimate)+(estimate>limit?' · above personal budget':''))+
 (duplicate?note('Similar item already owned · '+duplicate.name):combos.length?note('Example · '+combos[0].map(id=>id===g.id?g.name:display(id)).join(' + ')):note('Defer this addition until it fills a demonstrated need.')),true)).join(''):note('No suggestions in this group.'));}).join('');
};
function historyPrefix(){if(!R.periodDate)R.periodDate=today().slice(0,7);return R.period==='Year'?R.periodDate.slice(0,4):R.periodDate;}
function wearTarget(value){R.wearTarget=value;R.wearDate=today();R.wearSeason=s5().season;go('history');}
actions.wearOne=id=>wearTarget('g'+id);actions.wearOut=id=>wearTarget('o'+id);
screen.history=()=>{
 const prefix=historyPrefix(),a=W.periods(ix(),prefix),owned=ix().items,allTargets=[['','Select a garment or outfit'],...owned.map(g=>['g'+g.id,g.name]),...ld().outfits.map(o=>['o'+o.id,'Outfit · '+o.name])];
 const ranked=[...a.items].sort((x,y)=>y[1]-x[1]);const events=a.events.slice().sort((x,y)=>y.day.localeCompare(x.day));
 return intro('Clothing usage history','Log the date you wore a garment or an outfit. Each garment counts once per entry.')+
 panel('Record a wear',fields(select('Garment or outfit','wearTarget',allTargets,R.wearTarget||''),input('Date worn','wearDate',R.wearDate||today(),'date','max="'+today()+'"'),select('Season worn','wearSeason',seasons5,R.wearSeason||s5().season))+btn('Record wear','saveWear','','primary'))+
 panel('Monthly and yearly usage',fields(select('Period','wearPeriod',['Month','Year'],R.period,true),input('Reference month','wearMonth',R.periodDate,'month','data-change="wearMonth"'))+
 '<div class="numbers">'+stat('Recorded entries',a.events.length)+stat('Different garments',a.items.size)+stat('Garment wears',ranked.reduce((n,v)=>n+v[1],0))+'</div>'+
 fact('Seasonal use',Array.from(a.seasons,([s,v])=>s+' · '+v).join(', ')||'No entries')+fact('Frequently worn',ranked.slice(0,5).map(([id,v])=>display(id)+' · '+v).join(', ')||'No entries')+
 fact('Least worn this period',ix().active.slice().sort((x,y)=>(a.items.get(x.id)||0)-(a.items.get(y.id)||0)).slice(0,5).map(g=>g.name+' · '+(a.items.get(g.id)||0)).join(', ')||'No inventory')+fact('Favourite outfits',ld().outfits.filter(o=>o.favourite).map(o=>o.name).join(', ')||'None selected')+
 fact('Repeated outfit combinations',a.repeat.filter(([ids])=>ids.includes('|')).slice(0,10).map(([ids,v])=>comboNames(ids.split('|'))+' × '+v).join(' / ')||'No repeated outfits'))+
 panel('Lifetime cost per wear',detailBlock('Browse costs',owned.map(g=>{const u=W.usage(ix(),g.id),cp=W.costPerWear(g,u.count);return fact(g.name,(cp!=null?numMoney(cp):g.details.price==null?'Price unrecorded':'No recorded wears')+' · '+u.count+' wears'+(u.last?' · last '+u.last:''));}).join('')||note('No recorded garments.')))+
 panel('Wear entries · '+prefix,events.length?events.slice(R.histPage||0,(R.histPage||0)+30).map(w=>'<div class="savedRow">'+fact(w.day+' · '+w.season,w.title)+note(comboNames(w.items))+btn('Remove entry…','removeWear',w.id)+'</div>').join('')+actionsRow((R.histPage||0)>0?btn('Previous entries','histPage','-30'):'',(R.histPage||0)+30<events.length?btn('More entries','histPage','30'):''):note('No recorded wears for this period.'));
};
changes.wearPeriod=v=>{R.period=v;R.histPage=0;render();};changes.wearMonth=v=>{if(!v)return;R.periodDate=v;R.histPage=0;render();};
actions.histPage=v=>{R.histPage=(R.histPage||0)+Number(v);render();};
actions.saveWear=async()=>{const key=val('wearTarget'),day=val('wearDate'),season=val('wearSeason'),id=key.slice(1),g=key.startsWith('g')?ix().by.get(id):null,o=key.startsWith('o')?savedOut(id):null;
 if(!g&&!o||!day||day>today())throw Error('Choose an owned garment or outfit and a date up to today.');
 const items=g?[id]:o.pieces.map(p=>p.item);if(items.some(id=>!ix().by.has(id)))throw Error('This outfit contains a deleted garment. Update it before logging another wear.');
 const wear={id:rid(),day,season,title:(g||o).name,items,outfit:o?.id||null};await command({op:'wear',wear});R.wearTarget='';R.periodDate=day.slice(0,7);R.histPage=0;render();inform('Wear recorded.');};
actions.removeWear=async id=>{if(await confirmAction('Remove wear entry?','Usage counts and cost per wear will be recalculated.')){R.histPage=0;await command({op:'deleteWear',id});}};
screen.laundry=()=>{
 const list=ix().items.filter(g=>!R.careFilter||g.details.status===R.careFilter),page=Math.min(R.carePage||0,Math.max(0,Math.ceil(list.length/40)-1));R.carePage=page;
 const selected=ix().items.filter(g=>R.maintenance.has(g.id));
 return intro('Laundry and maintenance','Group hostel laundry by care label, colour and drying space.')+
 panel('Laundry board',fields(select('Filter by current status','careFilter',[['','All garments'],...W.statuses],R.careFilter||'',true),select('New status','careStatus',W.statuses,R.careStatus||'Needs washing'),input('Care date','careDay',R.careDay||today(),'date'),input('Care note','careText',R.careText||'','text','maxlength="380"'))+
 '<div class="checks">'+list.slice(page*40,page*40+40).map(g=>'<label><input data-laundry="'+g.id+'" type="checkbox" '+(R.maintenance.has(g.id)?'checked':'')+'> '+esc(g.name)+' · '+esc(g.details.status)+'</label>').join('')+'</div>'+
 actionsRow(page?btn('Previous','carePage','-1'):'',(page+1)*40<list.length?btn('Next','carePage','1'):'',btn('Update selected garments','applyCare','','primary')))+
 panel('Cleaning reminders',note('Set a care reminder date in a garment’s purchase and condition section. Local reminders use 6 pm on the selected day.')+btn(ld().remindersOn?'Turn off local reminders':'Enable local reminders…','careNotifications')+
 ix().active.filter(g=>g.details.reminder).map(g=>fact(g.details.reminder,g.name)).join(''))+
 panel('Hostel care guide',fields(select('Care topic','careTopic',careTopics.map(([k],i)=>[i,k]),R.careTopic,true))+note(careTopics[R.careTopic][1])+selected.map(g=>{const f=FabricBook.byName[g.details.fabric];return f?fact(g.name+' · '+f.name,f.care||'Follow the garment label.') :'';}).join(''))+
 panel('Care log',selected.length?selected.map(g=>detailBlock(g.name,g.details.care.map(n=>fact(n.day,n.text)).join('')||note('No care entries yet.'),true)).join(''):note('Select a garment on the board to inspect its care history.'));
};
changes.careFilter=v=>{R.careFilter=v;R.carePage=0;render();};changes.careTopic=v=>{R.careTopic=+v;render();};actions.carePage=v=>{R.carePage+=+v;render();};
actions.applyCare=async()=>{const ids=[...R.maintenance],day=val('careDay'),status=val('careStatus'),note=val('careText');if(!ids.length||!day)throw Error('Select garments and a care date.');await command({op:'batch',ids,status,day,note});inform('Care records saved.');};
actions.careNotifications=async()=>{if(ld().remindersOn)await command({op:'reminders',enabled:false});else await native('wardrobeNotifications');};
