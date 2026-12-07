'use strict';
const sourceDate=(label,id,date)=>input(label,id,date||'','date');
function editor7(){
 const lead=U.lead||{},existing=book().trends.find(t=>t.id===U.attach);
 return panel(existing?'Attach an independent observation':'Review a source',note('Read the original and enter your own short summary. Record the collection presentation only when documented. Use the same trend when another publisher describes it.')+
 grid(select('Trend record','attach7',[['','New trend'],...book().trends.map(t=>[t.id,t.title])],U.attach,true),input('Trend title','tTitle',existing?.title||'','text','maxlength="140"'),select('Category','tCat',X.categories,existing?.category||'Clothing shape'),input('Region','tRegion',existing?.region||'International'),input('Wardrobe matching term','tKey',existing?.keyword||'shirt'))+
 grid(input('Publisher','eSource',lead.url?(new URL(lead.url).hostname==='images.dawn.com'?'Dawn Images':'The Guardian'):''),input('Original HTTPS URL','eUrl',lead.url||'','url'),sourceDate('Publication date','ePub',lead.published),sourceDate('Collection presentation, if known','eShown',''),sourceDate('Verification date','eCheck',date7()))+
 grid(input('Relevant / forecast start year','eYear','','number','min="1900" max="2200"'),input('Through year, if different','eThrough','','number','min="1900" max="2200"'),select('Collection or forecast season','eSeason',X.seasons,'All seasons'),select('Evidence type','eKind',X.kinds,'Runway observation'),select('Classification','eClass',X.classes,'Established Trend'))+
 input('Publisher-specified HEX, colour records only','eHex','','text','placeholder="#RRGGBB" maxlength="7"')+textArea('What the source documents','eSummary','',1500)+textArea('Limits or conflicting evidence','eCaveat','',1000)+actionsRow(btn('Save reviewed evidence','review7','','primary'),U.lead||U.attach?btn('Clear selection','clearReview'):''));
}
screen.sources=()=>{const r=book(),old=r.trends.flatMap(t=>t.evidence.filter(e=>X.ageDays(e.verified,date7())>180).map(e=>t.title+' · '+e.source)),log=r.history.slice(-25).reverse();
 return heading(pages7.sources,'The library stores original citations and short reviewed observations. Online discovery is optional.')+
 panel('Publisher feeds',grid(fact7('Access','Guardian menswear + Dawn Images · personal RSS reader'),fact7('Last successful feed refresh',r.lastSuccess||'Never refreshed'),fact7('Schedule',pref().cadence),fact7('Progress',U.progress||'Idle'))+actionsRow(btn(U.refreshing?'Reading feed…':'Refresh feed','refresh7','','primary'),U.refreshing?btn('Cancel refresh','cancel7'):'')+note('Guardian menswear supplies international leads. Dawn Images is filtered for clothing and style. Only headline metadata is retained. Review an original before adding evidence.'))+
 panel('Research inbox',r.inbox.length?r.inbox.slice((U.inboxPage||0)*25,((U.inboxPage||0)+1)*25).map((l,i)=>fold(l.title,bodyText(l.published+' · '+new URL(l.url).hostname)+actionsRow(btn('Open article','url7',l.url),btn('Review article','lead7',String((U.inboxPage||0)*25+i))))).join('')+actionsRow((U.inboxPage||0)>0?btn('Previous headlines','inboxPage','-1'):'',((U.inboxPage||0)+1)*25<r.inbox.length?btn('More headlines','inboxPage','1'):''):note('No articles waiting for review.'))+
 editor7()+panel('Research history',log.length?log.map(h=>fold(h.timestamp.slice(0,16).replace('T',' ')+' UTC · '+h.outcome,bodyText(h.detail)+fact7('New records or leads',h.newCount)+fact7('Duplicates skipped',h.duplicateCount))).join(''):note('No research activity has been recorded on this Mac.'))+
 panel('Source verification',note('Verification older than 180 days is marked for review. Publication age is displayed separately.')+(old.length?tags(old):note('No expired verification dates.'))+
 r.trends.map(t=>fold(t.title,t.evidence.map(e=>fact7(e.source,e.published+' · verified '+e.verified)+actionsRow(btn('Open original','url7',e.url),btn('Mark rechecked','recheck7',e.id))).join(''))).join(''));
};
actions.recheck7=async id=>{await native('radarRecheck',{rev:model.bookRev,id});await reload(true);};
actions.attach7=id=>{U.attach=id;U.lead=null;go('sources');$('tTitle').focus();};
changes.attach7=id=>{U.attach=id;render();};
actions.inboxPage=step=>{U.inboxPage=Math.max(0,(U.inboxPage||0)+Number(step));render();};
actions.clearReview=()=>{U.attach='';U.lead=null;render();};
actions.lead7=n=>{U.lead=book().inbox[Number(n)];U.attach='';render();$('tTitle').focus();};
actions.review7=async()=>{const old=book().trends.find(t=>t.id===val('attach7')),year=Number(val('eYear')),e={id:id7(),source:val('eSource'),referenceHex:val('eHex').toUpperCase()||null,url:val('eUrl'),published:val('ePub'),shown:val('eShown'),verified:val('eCheck'),year,through:Number(val('eThrough'))||year,season:val('eSeason'),kind:val('eKind'),classification:val('eClass'),summary:val('eSummary'),uncertainty:val('eCaveat')};
 const t={id:old?.id||id7(),title:old?.title||val('tTitle'),category:old?.category||val('tCat'),region:old?.region||val('tRegion'),keyword:old?.keyword||val('tKey'),evidence:[e]};
 if(!t.title||!e.summary||!e.uncertainty||!e.published||!e.url.startsWith('https://')||year<1900||e.verified>date7())throw Error('Complete the dated citation, relevance period, summary and uncertainty.');
 await native('radarReview',{rev:model.bookRev,value:t});U.attach='';U.lead=null;await reload(true);inform('Reviewed evidence saved.');
 const saved=book().trends.find(x=>x.id===t.id||x.title.toLowerCase()===t.title.toLowerCase()),a=X.assessment(saved,model,ix()),relevant=a.owned.length>0||a.score>=60;
 await digest7([...(relevant?['Relevant menswear','Garment recommendations']:[]),...(e.shown?['Seasonal collections']:[]),...(t.region==='Pakistan'?['Pakistani clothing']:[]),...(t.category==='Colour'?['Colour discoveries']:[]),...(j().bookmarks.includes(saved.id)?['Saved trend updates']:[])]);
};
async function digest7(labels){
 if(pref().notifications==='Off')return;
 const active=labels.filter(l=>pref().categories.includes(l));
 if(active.length||book().pendingAlerts?.length)await native('radarDigest',{labels:active});
}
window.radarProgress=source=>{if(U.refreshing){U.progress='Reading '+source+'…';if(ui.view==='sources')render();}};
async function refresh7(){if(U.refreshing)return;U.refreshing=true;U.progress='Connecting to the publisher';render();
 try{U.progress=await native('radarRefresh');}catch(e){U.progress=e.message||String(e);}
 finally{U.refreshing=false;await reload(true);inform(U.progress);}
}
function due7(){
 if(!model?.radar||document.hidden||U.refreshing||busy)return;
 const ds={Weekly:7,'Every two weeks':14,Monthly:30,Seasonal:90}[pref().cadence];
 if(ds){const last=[...book().history].reverse().find(h=>['Feed verified','Feed checked','Cancelled','Feed failed'].includes(h.outcome)),wait=['Feed verified','Feed checked'].includes(last?.outcome)?ds*86400000:3600000;
 if(!last||Date.now()-Date.parse(last.timestamp)>=wait)refresh7().catch(e=>inform(e.message));}
 if(j().plans.length||book().pendingAlerts?.length)digest7(j().plans.length?['Planning reminders']:[]).catch(e=>inform(e.message));
}
screen.settings=()=>heading(pages7.settings,'Tune local recommendations, research frequency and the appearance of this workspace.')+
 panel('Research and notifications',grid(input('Planning location override','city7',pref().city,'text','maxlength="120"'),select('Online research frequency','cadence7',['Manual','Weekly','Every two weeks','Monthly','Seasonal'],pref().cadence),select('Notification frequency','alerts7',['Off','Daily','Weekly','Monthly'],pref().notifications))+
 note('Automatic research runs while this workspace is open and visible. Failed requests defer for an hour. Notification permission is requested when enabling a digest.')+
 '<div class="checks7">'+X.alerts.map((name,i)=>'<label><input type="checkbox" id="alert'+i+'" '+(pref().categories.includes(name)?'checked':'')+'> '+esc(name)+'</label>').join('')+'</div>')+
 panel('Personal compatibility weights',grid(...X.factors.map((f,i)=>input(f,'weight'+i,pref().weights[i],'number','min="0" max="5"'))))+
 panel('Planning allocation',grid(...['Timeless %','Contemporary %','Experimental %'].map((n,i)=>input(n,'allocation'+i,pref().allocation[i],'number','min="0" max="100"')))+note('Use a total of 100. These proportions are personal planning preferences.'))+
 panel('Glass and accessibility',grid(input('Shared LIFE X glass intensity','glass7',model.glass,'range','min="0" max="1" step=".01" data-change="glass7"'),input('Radar blur (px)','blur7',pref().blur,'number','min="0" max="24"'),input('Radar surface opacity (%)','opacity7',pref().opacity,'number','min="50" max="100"'))+note('System theme, Reduce Transparency and Reduce Motion are inherited from LIFE X.'))+
 actionsRow(btn('Save settings','settings7','','primary'),btn('Edit shared profile','identity7'),btn('Back up local notebook','backup7'),btn('Restore local notebook','restore7'));
actions.settings7=async()=>{
 const p={city:val('city7'),cadence:val('cadence7'),notifications:val('alerts7'),categories:X.alerts.filter((_,i)=>$('alert'+i).checked),weights:X.factors.map((_,i)=>Number(val('weight'+i))),allocation:[0,1,2].map(i=>Number(val('allocation'+i))),blur:Number(val('blur7')),opacity:Number(val('opacity7'))};
 if(p.allocation.reduce((a,b)=>a+b,0)!==100||p.weights.every(w=>w===0))throw Error('Use a total allocation of 100 and at least one nonzero factor.');
 if(p.notifications!=='Off'&&!p.categories.length)throw Error('Select at least one notification category.');
 if(p.notifications!=='Off'&&pref().notifications==='Off'&&!await native('radarAlerts'))throw Error('Notifications are disabled in macOS Settings.');
 await saveJournal(j=>j.preferences=p);inform('Radar settings saved.');setTimeout(due7,150);
};
actions.backup7=()=>native('bookExport');actions.restore7=async()=>{await native('bookRestore');await reload(true);};actions.identity7=()=>native('editIdentity');
changes.glass7=async v=>{await native('glass',{value:Number(v)});await reload(true);};

